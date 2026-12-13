import SwiftUI
import UIKit
import BeixiaoguoCore

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel
    @AppStorage("beixiaoguo.appearance") private var appearance = "system"
    @AppStorage("beixiaoguo.handoff.receiveEnabled") private var handoffReceiveEnabled = false
    @State private var copied = false
    @State private var confirmReset = false
    @State private var resetting = false
    @State private var resetStatus: String?

    var body: some View {
        Form {
            Section("外观") {
                Picker("显示模式", selection: $appearance) {
                    Text("跟随系统").tag("system")
                    Text("浅色").tag("light")
                    Text("深色").tag("dark")
                }
                .pickerStyle(.segmented)
            }

            Section("设备接力") {
                Toggle("接收接力播放", isOn: $handoffReceiveEnabled)
                Text(handoffReceiveEnabled ? "应用在前台时，附近设备可以将剧集、集数和进度接力到本机。" : "关闭时不广播本机接力服务。媒体地址和解密密钥不会通过接力协议传输。")
                    .font(.footnote).foregroundColor(.secondary)
            }

            Section("匿名与隐私") {
                Label("无需注册账号", systemImage: "person.crop.circle.badge.checkmark")
                Text("内容请求由 openhongguo v1.0.4 匿名 SDK 处理。匿名设备档案保存在本机 Application Support；收藏和观看历史仅保存在本机。")
                    .font(.footnote).foregroundColor(.secondary)
            }

            Section("诊断") {
                Button {
                    UIPasteboard.general.string = model.diagnosticReport()
                    copied = true
                } label: {
                    Label(copied ? "诊断信息已复制" : "复制诊断信息",
                          systemImage: copied ? "checkmark" : "doc.on.doc")
                }
                Button {
                    confirmReset = true
                } label: {
                    Label(resetting ? "正在更换匿名设备…" : "更换匿名设备", systemImage: "arrow.clockwise.circle")
                }
                .disabled(resetting || model.startupError != nil)
                if let resetStatus {
                    Text(resetStatus).font(.footnote).foregroundColor(.secondary)
                }
                Text(model.startupError ?? "SDK 初始化正常")
                    .font(.footnote).foregroundColor(.secondary)
                Text("复制不会自动上传日志；请自行决定是否分享诊断内容。")
                    .font(.footnote).foregroundColor(.secondary)
            }

            Section("关于") {
                LabeledContent("应用", value: "贝小果 iOS")
                LabeledContent("版本", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "未知")
                LabeledContent("最低系统", value: "iOS 16.1")
                LabeledContent("Bundle ID", value: "com.xiaobei206.beixiaoguo")
                NavigationLink("开源许可") {
                    LicensesView()
                }
            }
        }
        .confirmationDialog(
            "更换匿名设备？",
            isPresented: $confirmReset,
            titleVisibility: .visible
        ) {
            Button("确认更换", role: .destructive) {
                Task {
                    resetting = true
                    defer { resetting = false }
                    do {
                        try await model.resetAnonymousDevice()
                        resetStatus = "匿名设备更换成功。收藏、观看历史、播放进度和设置均已保留。"
                    } catch {
                        resetStatus = "更换失败，原匿名身份已保留：" + error.localizedDescription
                    }
                }
            }
            Button("取消", role: .cancel) {}
        } message: {
            Text("将重新注册一台匿名设备。不会删除收藏、观看历史、播放进度、缓存或设置；新身份不保证一定能解决上游播放问题。")
        }
        .navigationTitle("设置与诊断")
        .navigationBarTitleDisplayMode(.inline)
    }
}
