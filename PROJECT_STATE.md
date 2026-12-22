# LECM-Android 项目状态

更新日期：2026-12-22

## 当前阶段

Android 原生基线的 ARM64 代码检查已经通过，首个 LECM 主页与资源入口补丁已提交并通过 ARM64 代码检查，首次 APK 工作流已创建并运行，当前在资源准备阶段失败，尚无 APK。目标是现有 LECM 的 Android 移植版，继承其产品功能、界面风格与可复用 Rust 游戏逻辑；仅重新适配 Android 平台所需的系统接口。不是从零另建 Horizon 启动器。目前只通过 Cargo 目标代码检查，尚未链接原生库、打包 APK 或进行真机运行验证。

## 已完成

- 独立仓库 `LEC216/LECM-Android` 与云环境 `LECM-Android` 已连通；已通过实际容器验证远端 `main` 和状态文件可读。
- 基线选用 iOS 项目相同的固定引擎源码 [Jotspot/horizon-ios 41bdb7d](https://github.com/Jotspot/horizon-ios/commit/41bdb7d7c8aa518970ffbe54736bea37b8337c68)。该版本包含 Android NativeActivity、Rust/JNI 输入桥、Vulkan/GLES、手机端资源下载与校验、Android 打包脚本。相关入口：`crates/horizon-android/Cargo.toml`、`crates/horizon-client/src/android_main.rs`、`packaging/android/AndroidManifest.xml`、`tools/android_build.py`。
- 验证任务实际执行 `python3 -m unittest discover -s tests -p test_android_release_audit.py`，7/7 测试通过；未生成 APK。
- 新容器初始 Git 身份继承旧配置；本次容器内已修正并核实全局、作者及提交者身份。新容器仍需核验，不能据此宣称安装脚本永久生效。

- 已提交手动 ARM64 检查工作流 `.github/workflows/android-arm64-check.yml`（初始 `642dca4`，修正 `061ea33`），先后按授权各手动触发一次。GitHub Actions [#1](https://github.com/LEC216/LECM-Android/actions/runs/51022686935) 检出固定引擎成功，工具安装失败；Rust 检查步骤未执行。
- [#2](https://github.com/LEC216/LECM-Android/actions/runs/51032218877) 使用 Ubuntu 24.04、显式 SDK 路径、JDK 17，全部步骤通过。实际日志记录 7 项资源审计测试通过、`cargo check -p horizon-android --target aarch64-linux-android` 完成，约 2 分 31 秒。未执行链接、APK 打包或真机测试。此结果只对应固定引擎版本及工作流提交 `061ea33`。
- `patches/0001-lecm-home-resources.patch` 已在固定引擎的独立检出上应用，差异一致性、空白检查、rustfmt、7 项资源审计及 4 项独立提取的按钮分支测试通过。沿用 iOS LECM 暗色游玩卡和余烬橙，显示 Minecraft Java 26.3，复用 Android 原有资源判定、下载进度、重试和启动路径。

- [#3](https://github.com/LEC216/LECM-Android/actions/runs/51035893557)（`77826f1`）已成功应用主页与资源入口补丁后运行严格差异检查、7 项资源审计测试及 ARM64 `cargo check`（约 2 分 05 秒）。未生成原生库或 APK。

## 进行中

- 首次 ARM64 测试 APK 工作流 `.github/workflows/android-arm64-apk.yml`（`84f59b7`）已建立，独立包名 `cn.leclove.lecm.android.preview`，预期一次性开发签名；仅手动运行一次 [51040353204](https://github.com/LEC216/LECM-Android/actions/runs/51040353204)，SDK、Gradle、JDK17、Rust 目标及审计测试通过，APK 未生成。
- 安装前内置 Geist 字体缺少主页所需中文字形，界面暂用英文。

## 卡点与待验证

- 本次云容器缺少 Android SDK/NDK、Rust/Cargo、完整 JDK 等工具链。`python3 tools/android_build.py --abi arm64-v8a --check` 在查找 `Android/Sdk/build-tools` 时失败，未进入 Rust 编译。
- Actions #1 使用 `ubuntu-latest` 实际解析为 Ubuntu 26.04，`sdkmanager: command not found`（退出码 127）；未进入 Rust 编译。此 CI 环境错误已在 #2 修正，不再阻塞 ARM64 代码检查。
- 首次 APK 构建在 `android_prepare.py` 调用 `horizon-prepare` 时因 Mojang 26.3 清单 SHA-1 `8a56e718e635b6285e362744be29149f3402cc6c` 不在固定 `research-lock.json` 的允许列表中而失败；资源生成、原生库链接、APK 打包、签名及审计上传皆未执行。引擎锁定清单 SHA-1 为 `11f1aefe473eefba0af62e3286c33b692807b2eb`。不放宽哈希验证。
- Android 资源下载、渲染、输入及真机兼容性均未实际验证。

## 下一步

- 建立首个 ARM64 测试 APK 打包流程，采用固定基线和 LECM 补丁、合规 `--public` 资源路径，保留署名与许可并审计 APK；设备上验证主页 → 资源准备 → 原生启动 → 进入单人世界。首次运行已失败。已添加构建期补丁 `0002-pin-prepare-manifest.patch`，按引擎锁下载并校验官方清单。本地已核对清单 SHA-1、版本、客户端及服务端 JAR 哈希和资产索引请求，未下载 JAR 或资产。已获准再手动构建一次，等待 CI 验证；仅上传通过审计的测试产物到 Actions，未授权发布 Release。
- 遵守上游公开打包约束：不提交游戏资源、缓存、账号或签名密钥；公开 APK 仅含合法引擎及允许分发内容，原始资源由设备下载。

## 关键决定

- Android 与 iOS 使用独立仓库、独立云环境、独立项目状态文件。
- 官方上游 `horizon-rust/horizon` 作为参考；先跑通固定基线，再按实际需要引入上游修复。
- 保留固定版本 MIT 许可、署名和第三方声明，并核对后续所引入代码许可；不直接照搬 iOS 平台代码。
- GitHub 账号 LEC216，期望 Git 作者及提交者姓名为其实我也没上过学；提交前核实实际身份。
- 不把源码测试、编译、APK 构建和真机运行混为一谈；不自动发布或上传。
