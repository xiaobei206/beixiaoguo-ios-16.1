# 工程说明

## 参考来源与边界

- 产品功能参考自 `xiaobei206/kaixinguo-android`，但 Kotlin / Compose 代码未直接复制。
- 自有 `openhongguo` Swift Package 精确使用 Release v1.0.0；不跟随上游 main。
- `CENC.swift` 与 `StreamLoader.swift` 来自同一所有者的现代版 `beixiaoguo-ios` 仓库。它们是单独的媒体传输/解密模块，不包含现代版的 SwiftUI、Observation 或导航架构。CENC 以 CommonCrypto AES-CTR 解密；StreamLoader 用 AVAssetResourceLoaderDelegate 提供 HTTP Range。
- SwiftUI 页面与应用模型在本仓库独立实现，使用 Combine 和 iOS 16 API。
- CENC 测试沿用自有现代参考仓库中的独立测试向量生成器，使用 CommonCrypto 加密作为独立 oracle，覆盖 senc、子样本、saio 与切片读取。

## 播放路径

1. 通过 SDK `resolvePlayback(episodeID)` 获取播放模型和可选 ContentKey。
2. 从 SDK 文档规定的 hex 字符串解出 AES 密钥。
3. HLS clear stream 由 AVPlayer 直接加载。
4. progressive MP4 由 StreamLoader 代理字节区间；加密内容在数据到达时按原文件偏移进行 CENC AES-CTR 解密。
5. 不将 DASH URL 伪装成可由 AVPlayer 播放的 MP4，也不在密钥不可用时绕过服务端权限。

## 旧系统原则

所有 App target 由 XcodeGen 配置为 iOS 16.1。PackageDescription 的 iOS 16 平台标记代表依赖代码最低覆盖 iOS 16，App target 在 Xcode build settings 和最终 IPA `MinimumOSVersion` 上再精确锁定 16.1。新系统 API 如无旧系统等价实现，不进入核心路径。
