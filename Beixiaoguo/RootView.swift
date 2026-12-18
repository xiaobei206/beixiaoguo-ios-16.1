import SwiftUI
import BeixiaoguoCore

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("beixiaoguo.handoff.receiveEnabled") private var handoffReceiveEnabled = false
    @StateObject private var handoffReceiver = PhoneHandoffReceiver()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack { DiscoverView() }
                .tabItem { Label("推荐", systemImage: "house.fill") }
                .tag(0)
            NavigationStack { RankingView() }
                .tabItem { Label("排行榜", systemImage: "chart.bar.fill") }
                .tag(1)
            NavigationStack { NewReleasesView() }
                .tabItem { Label("新剧", systemImage: "calendar") }
                .tag(2)
            NavigationStack { MineView() }
                .tabItem { Label("我的", systemImage: "person.crop.circle") }
                .tag(3)
            NavigationStack { SearchView() }
                .tabItem { Label("搜索", systemImage: "magnifyingglass") }
                .tag(4)
        }
        .tint(.green)
        .onAppear { syncHandoffReceiver() }
        .onChange(of: scenePhase) { _ in syncHandoffReceiver() }
        .onChange(of: handoffReceiveEnabled) { _ in syncHandoffReceiver() }
        .fullScreenCover(isPresented: Binding(
            get: { model.player.isPresented },
            set: { if !$0 { model.player.dismiss() } }
        )) {
            PlayerScreen()
                .environmentObject(model.player)
        }
    }

    private func syncHandoffReceiver() {
        handoffReceiver.onPlay = { request, completion in
            Task { @MainActor in
                let (accepted, message) = await model.receiveHandoff(
                    seriesID: request.seriesID,
                    episode: request.episode,
                    positionMs: request.positionMs
                )
                if !accepted { model.lastError = message }
                completion(accepted, message)
            }
        }
        handoffReceiver.onError = { message in model.lastError = "接力服务启动失败：" + message }
        if scenePhase == .active && handoffReceiveEnabled { handoffReceiver.start() }
        else { handoffReceiver.stop() }
    }
}
