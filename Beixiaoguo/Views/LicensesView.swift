import SwiftUI

struct LicensesView: View {
    var body: some View {
        List {
            Section {
                NavigationLink("CENC / Range 加载器（MIT）") {
                    LicenseTextView(title: "MIT License", resourceName: "CENC-MIT")
                }
                NavigationLink("openhongguo SDK（Apache 2.0）") {
                    LicenseTextView(title: "Apache License 2.0", resourceName: "openhongguo-APACHE-2.0")
                }
            } footer: {
                Text("本页展示随贝小果 App 一起分发的完整许可文本。")
            }
        }
        .navigationTitle("开源许可")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct LicenseTextView: View {
    let title: String
    let resourceName: String
    @State private var content = "正在读取许可文本…"

    var body: some View {
        ScrollView {
            Text(content)
                .font(.system(.footnote, design: .monospaced))
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
                .padding(16)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard let url = Bundle.main.url(forResource: resourceName, withExtension: "txt"),
                  let text = try? String(contentsOf: url, encoding: .utf8) else {
                content = "许可文件未能从 App 资源中读取。"
                return
            }
            content = text
        }
    }
}
