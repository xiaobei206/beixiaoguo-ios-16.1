## v1.0.10 · OpenHongGuo v1.1.3 明文媒体 DRM 误判修复（Build 10）

- SwiftPM 精确锁定自有正式 SDK v1.1.3，使用该版本 Release 的 OpenhongguoCore.xcframework，并由 SwiftPM 校验 checksum。
- 修复明文 video_tab 视频因遗留字段 `gear_des_key` / `check_info` 被误识别为 DRM、继而因缺少内容密钥而无法进入播放器的问题；真正加密媒体的标记与 CENC 路径保持不变。
- CI 验证 SDK 单元测试、在线匿名 SDK smoke test、iOS Simulator 构建、iOS Device Archive 与产物 SHA-256。CI 通过不替代真实 iPhone 的播放、切集、PiP 实机验收。

## v1.0.8 · 接收手机接力播放（Build 8 · iOS 16.1+）

- 设置与诊断新增“接收接力播放”，打开后仅在 App 前台广播 `_kaixinguo-handoff._tcp.`。
- 收到 protocol v1 后通过本机 openhongguo 重新查询剧集与分集，再恢复指定集数和播放进度；不接受远端媒体 URL 或密钥。

## v1.0.7 · 升级 openhongguo v1.1.0（Build 7 · iOS 16.1+）

- SwiftPM 精确依赖升级到自有正式 SDK v1.1.0（源码 commit `a2f0299e02a2a7a83d2a70de2ba3cff377d3c9a9`），由 SwiftPM 校验 XCFramework checksum。
- 保留 iOS 16.1 最低部署目标、AVPlayer、CENC/Range 与现有本地用户数据。
- CI 重新执行 iOS 16.1 API 门禁、Swift 单测、真实匿名 SDK smoke test、模拟器 Release、Device Archive、SideStore IPA 结构与 SHA-256 校验。
- SideStore IPA 仍需用户 Apple Account 重签；CI 不替代 iPhone 13 Pro Max / iOS 16.1 真机播放验收。

# 贝小果 iOS 16.1

## v1.0.6 · openhongguo v1.0.8 HEVC DPB 修复（Build 6）

- SwiftPM 精确依赖升级到自有正式 SDK v1.0.8，并由 SwiftPM 校验该版本 OpenhongguoCore.xcframework checksum。
- 同步 HEVC VPS/DPB 感知的 level 归一化修复：level 选择同时考虑画面尺寸、帧率和 VPS 声明的 DPB 容量，避免 1080p 高参考帧流被错误降级。
- 保留本分支 iOS 16.1 目标和现有播放器 / CENC 实现；不修改 AVPlayer、seek、播放进度及本地用户数据。
- CI 重新执行 iOS 16.1 API 门禁、Swift 单测和真实匿名 SDK smoke test、模拟器 Release、Device Archive、SideStore IPA 结构与 SHA-256 校验。
- CI 不替代 iPhone 13 Pro Max / iOS 16.1 真机的 HEVC 播放、音画同步、弹幕和 PiP 验收。

## v1.0.5 · openhongguo v1.0.6

- SwiftPM 精确依赖升级至自有正式 SDK v1.0.6，并由 SwiftPM 校验对应 XCFramework checksum。
- 详情、排行、弹幕采用原生 V5 签名与请求元数据；播放优先尝试 V5 VideoTab，并按 SDK 有界规则回退。
- 保持 iOS 16.1 最低部署目标、现有 AVPlayer、Range/CENC、SideStore IPA 和本地用户数据行为不变。
- CI 继续执行 SDK/业务单测、真实匿名服务 smoke test、模拟器构建、设备 Archive、未签名 IPA 结构及 SHA-256 检查。
- CI 成功不等于真实 iPhone 网络播放、切集或长时间播放已经实机验收。

## v1.0.4 · openhongguo v1.0.5 与手动匿名设备管理

Release candidate: v1.0.4 · SDK v1.0.5 · manual anonymous identity reset.


- SDK 精确依赖升级到自有正式 Release v1.0.5。
- 设置与诊断页新增“更换匿名设备”；只更换本机匿名身份，不删除收藏、历史、播放进度和设置。
- 注册失败时 SDK 会尝试恢复原匿名档案；页面显示成功/失败结果。
- 保持 iOS 16.1 最低部署目标、AVPlayer、Range/CENC 和现有原生交互。
- CI 构建通过不等于真实 iPhone 播放验收；SideStore IPA 仍需 Apple Account 重签。

# 贝小果 iOS 16.1

## v1.0.3 · 同步 openhongguo v1.0.4

- 本次正式发布由包含 `publish-release` 标记的主分支提交触发；构建将上传 CI 验证的 iOS Device Archive 与未签名 SideStore IPA。实机播放仍需用户设备验收。

- SwiftPM 精确依赖升级到自有正式 SDK v1.0.4，并校验该版本 Release XCFramework checksum。
- 同步 SDK `fallback_api` 编码兼容回退，支持多种兼容编码候选请求并优先 H.264；ByteVC2/VVC-only 模型不再误报为有效画面。
- 保持 iOS 16.1 最低部署目标、AVPlayer、Range/CENC、播放记录、收藏和现有原生交互。
- CI 运行 SDK/业务测试、iOS 16.1 静态 API 门禁、模拟器构建、设备 Archive、未签名 SideStore IPA 结构和 SHA-256 检查。
- SideStore IPA 仍需用户自己的 Apple Account 重签；CI 不代表真实 iPhone 播放验收。

# 贝小果 iOS 16.1

## v1.0.1 · 同步 openhongguo v1.0.4

- SwiftPM 精确依赖升级至自有正式 SDK v1.0.2，并校验 Release XCFramework checksum。
- 同步 V5 播放请求参数、剧集 content_type 和设备画像/签名请求头；保持 iOS 16.1 最低部署目标和现有 AVPlayer/Range/CENC 播放链路。
- CI 版本、IPA、Simulator ZIP、Archive ZIP 和 SHA-256 文件名全部从 `.release-version` 读取，避免继续产出 v1.0.0 文件名。
- SideStore IPA 仍为 CI 未签名包，需由 SideStore 用你的 Apple Account 重签；CI 不代表实机播放验收。

独立维护的原生 SwiftUI iPhone 应用，最低部署版本固定为 **iOS 16.1**。本仓库与现代版 [beixiaoguo-ios](https://github.com/xiaobei206/beixiaoguo-ios) 独立开发，不复制现代项目的 iOS 18 / Observation UI 架构。

## 首发实现

- 五个原生入口：推荐、排行榜、新剧、我的、搜索。
- Combine（`ObservableObject` / `@StateObject`）状态管理；iOS 16 原生 `TabView` 与 `NavigationStack`。
- 自有 [openhongguo v1.0.4](https://github.com/xiaobei206/openhongguo/releases/tag/v1.0.2) 匿名 SDK，精确版本依赖，不要求登录。
- 推荐、热搜建议、排行榜、新剧、搜索、剧集详情、多季/分集列表。
- 本地收藏、观看历史、播放位置记录与详情页进度恢复。
- AVPlayer 播放 progressive MP4 / HLS，支持倍速、可用画质切换、自动下一集和系统播放器控制。
- progressive MP4 通过 AVAssetResourceLoader 处理 HTTP Range；CENC AES-CTR 解密使用自有 CENC 源码模块，并移入整文件/分片/子样本/saio 解密测试。
- 本机 JSON 持久化、图片 URLCache、深浅色外观、基本诊断信息复制。
- 自定义应用图标由构建脚本生成。

## 开源许可

播放器的 CENC 与 Range 加载模块保留现代参考项目的 MIT 版权及许可；正式 SDK 依赖遵守 openhongguo v1.0.4 的 Apache License 2.0。两份完整许可文本也随 App 资源打包，可在“我的 → 设置与诊断 → 开源许可”查看。

## 最低系统与 CI

`project.yml` 明确设置 `IPHONEOS_DEPLOYMENT_TARGET = 16.1`。状态管理、底部导航和播放器均以 iOS 16.1 API 为基础。参阅 [构建及 SideStore 安装说明](docs/BUILD-AND-INSTALL.md)。

GitHub Actions 在 macOS runner 上执行兼容性静态门禁、解析 SDK、Swift 测试（包括开启真实匿名 SDK smoke test）、iOS Simulator 构建、iOS device Archive 和标准未签名 IPA 结构检查。无用户证书的云端构建不会伪造签名；SideStore 导入后的重新签名由用户 Apple Account 完成。

## 明确未交付项

首发播放器不支持 DASH manifest；弹幕、AirPlay 转发专用流媒体服务器、Android 版完整诊断与多集预加载策略尚未移植。CI 成功不等于 iPhone 13 Pro Max / iOS 16.1 实机安装和实际播放已经验证。

- 2026-12-02 SDK v1.0.2 更新后的 iOS 静态门禁、Swift 测试、iOS 16.1 模拟器构建和设备归档已由 GitHub Actions run `46891213335` 全部通过；本提交触发最终 v1.0.1 Release 验证。

- Final release retry: the earlier SDK/test/simulator/device-archive run `46891213335` passed; the final v1.0.1 publishing attempt `46892816230` was cancelled by the runner before producing assets. This commit triggers a clean release build; publication is pending verification.
