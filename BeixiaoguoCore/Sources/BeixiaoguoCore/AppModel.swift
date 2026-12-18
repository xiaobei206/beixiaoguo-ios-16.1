import Combine
import Foundation
import Openhongguo

@MainActor
public final class AppModel: ObservableObject {
    @Published public private(set) var recommendations: [SeriesSummary] = []
    @Published public private(set) var rankingItems: [RankItem] = []
    @Published public private(set) var newReleases: [NewRelease] = []
    @Published public private(set) var hotSearch: HotSearch?
    @Published public private(set) var favorites: [LibraryItem]
    @Published public private(set) var history: [WatchRecord]
    @Published public private(set) var diagnostics: [String] = []
    @Published public private(set) var startupError: String?
    @Published public var lastError: String?
    @Published public private(set) var isLoadingHome = false

    public let player: PlayerManager
    private let client: OpenhongguoClient?
    private let storage: LocalLibraryStore

    public init() {
        let store = LocalLibraryStore()
        storage = store
        favorites = store.load([LibraryItem].self, name: "favorites.json") ?? []
        history = store.load([WatchRecord].self, name: "history.json") ?? []

        var madeClient: OpenhongguoClient?
        var startFailure: String?
        do {
            // The official SDK stores an anonymous-device profile in
            // Application Support/openhongguo/anonymous.json by default.
            madeClient = try OpenhongguoClient.create()
        } catch {
            startFailure = error.localizedDescription
        }
        client = madeClient
        startupError = startFailure
        player = PlayerManager(client: madeClient)
        player.onProgress = { [weak self] progress in
            self?.recordProgress(progress)
        }
        if let startFailure {
            appendDiagnostic("SDK 初始化失败：\(startFailure)")
        }
    }

    public func loadHome(force: Bool = false) async {
        guard !isLoadingHome else { return }
        if !force && !recommendations.isEmpty { return }
        guard let client else {
            lastError = startupError ?? "SDK 尚未初始化"
            return
        }
        isLoadingHome = true
        lastError = nil
        defer { isLoadingHome = false }
        do {
            async let pageRequest = client.discover()
            async let hotRequest = client.hotSearch()
            let (page, hot) = try await (pageRequest, hotRequest)
            recommendations = page.items
            hotSearch = hot
            appendDiagnostic("推荐加载成功：\(page.items.count) 条")
        } catch {
            lastError = error.localizedDescription
            appendDiagnostic("推荐加载失败：\(error.localizedDescription)")
        }
    }

    public func loadRanking() async {
        guard let client else { lastError = startupError ?? "SDK 尚未初始化"; return }
        lastError = nil
        do {
            let result = try await client.shortRank()
            rankingItems = result.items
            appendDiagnostic("排行榜加载成功：\(result.items.count) 条")
        } catch {
            lastError = error.localizedDescription
            appendDiagnostic("排行榜加载失败：\(error.localizedDescription)")
        }
    }

    public func loadNewReleases() async {
        guard let client else { lastError = startupError ?? "SDK 尚未初始化"; return }
        lastError = nil
        do {
            let result = try await client.newReleases()
            newReleases = result.items
            appendDiagnostic("新剧加载成功：\(result.items.count) 条")
        } catch {
            lastError = error.localizedDescription
            appendDiagnostic("新剧加载失败：\(error.localizedDescription)")
        }
    }

    public func search(_ query: String) async throws -> [SeriesSummary] {
        guard let client else { throw AppError(startupError ?? "SDK 尚未初始化") }
        let normalized = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return [] }
        let page = try await client.search(normalized, options: SearchOptions(pageSize: 30))
        appendDiagnostic("搜索完成：\(normalized)，\(page.items.count) 条")
        return page.items
    }

    public func fetchSeries(_ id: String) async throws -> Series {
        guard let client else { throw AppError(startupError ?? "SDK 尚未初始化") }
        return try await client.getSeries(id)
    }

    public func fetchEpisodes(_ id: String) async throws -> [Episode] {
        guard let client else { throw AppError(startupError ?? "SDK 尚未初始化") }
        let page = try await client.listEpisodes(id, options: EpisodeOptions(pageSize: 200))
        return page.items
    }

    public func fetchSeasons(_ id: String) async throws -> Album {
        guard let client else { throw AppError(startupError ?? "SDK 尚未初始化") }
        return try await client.seasons(id)
    }

    /// Resolves the series locally before accepting an incoming playback handoff.
    public func receiveHandoff(seriesID: String, episode: Int, positionMs: Int64) async -> (Bool, String) {
        guard !seriesID.isEmpty, seriesID.count <= 256, (1...100_000).contains(episode),
              (0...HandoffProtocolV1.maxPositionMs).contains(positionMs) else { return (false, "接力任务参数无效") }
        do {
            async let seriesRequest = fetchSeries(seriesID)
            async let episodesRequest = fetchEpisodes(seriesID)
            let (series, episodes) = try await (seriesRequest, episodesRequest)
            guard let index = episodes.firstIndex(where: { $0.number == episode }) else {
                return (false, "本机片库中找不到第 \(episode) 集")
            }
            guard episodes[index].playable else { return (false, "第 \(episode) 集当前不可播放") }
            await player.play(series: series, episodes: episodes, at: index, resumeAt: Double(positionMs) / 1000.0)
            for _ in 0..<300 {
                if player.avPlayer.timeControlStatus == .playing {
                    appendDiagnostic("接力播放已开始：series=\(seriesID)，episode=\(episode)，positionMs=\(positionMs)")
                    return (true, "电视已开始播放第 \(episode) 集")
                }
                if !player.isLoading, let message = player.errorMessage, !message.isEmpty {
                    appendDiagnostic("接力播放失败：series=\(seriesID)，episode=\(episode)，error=\(message)")
                    return (false, message)
                }
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
            return (false, "播放启动超时，电视未确认开始播放")
        } catch {
            appendDiagnostic("接力任务加载失败：series=\(seriesID)，episode=\(episode)，error=\(error.localizedDescription)")
            return (false, error.localizedDescription)
        }
    }

    public func toggleFavorite(_ item: LibraryItem) {
        if let index = favorites.firstIndex(where: { $0.seriesID == item.seriesID }) {
            favorites.remove(at: index)
        } else {
            favorites.insert(item, at: 0)
        }
        storage.save(favorites, name: "favorites.json")
    }

    public func isFavorite(_ seriesID: String) -> Bool {
        favorites.contains { $0.seriesID == seriesID }
    }

    public func removeHistory(_ seriesID: String) {
        history.removeAll { $0.seriesID == seriesID }
        storage.save(history, name: "history.json")
    }

    public func clearHistory() {
        history.removeAll()
        storage.save(history, name: "history.json")
    }

    public func resetAnonymousDevice() async throws {
        guard let client else { throw AppError(startupError ?? "SDK 尚未初始化") }
        do {
            try await client.resetDevice()
            appendDiagnostic("手动更换匿名设备成功")
        } catch {
            appendDiagnostic("手动更换匿名设备失败：\(error.localizedDescription)")
            throw error
        }
    }

    public func diagnosticReport() -> String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return [
            "贝小果 iOS \(version) (\(build))",
            "系统：\(ProcessInfo.processInfo.operatingSystemVersionString)",
            "最低系统：iOS 16.1",
            "Bundle ID：com.xiaobei206.beixiaoguo",
            "SDK：openhongguo 1.0.5（匿名设备）",
            "自动身份轮换：播放故障时按 SDK 策略；手动更换事件见最近事件",
            "收藏：\(favorites.count)，历史：\(history.count)",
            "启动状态：\(startupError ?? "正常")",
            "",
            "最近事件：",
            diagnostics.suffix(40).joined(separator: "\n")
        ].joined(separator: "\n")
    }

    private func recordProgress(_ progress: ProgressSnapshot) {
        let record = WatchRecord(
            seriesID: progress.seriesID,
            title: progress.title,
            coverURL: progress.coverURL,
            episodeID: progress.episodeID,
            episodeNumber: progress.episodeNumber,
            position: progress.position,
            duration: progress.duration
        )
        history.removeAll { $0.seriesID == progress.seriesID }
        history.insert(record, at: 0)
        if history.count > 100 { history = Array(history.prefix(100)) }
        storage.save(history, name: "history.json")
    }

    private func appendDiagnostic(_ message: String) {
        diagnostics.append("\(ISO8601DateFormatter().string(from: Date()))  \(message)")
        if diagnostics.count > 100 { diagnostics.removeFirst(diagnostics.count - 100) }
    }
}
