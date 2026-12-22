# LECM-Android 项目状态

更新日期：2026-12-22

## 当前阶段

Android 原生基线验证。计划将 LECM 的 Minecraft Java 26.3 Rust 实现移植至 Android。尚无成功编译的原生库、APK 或真机运行结果。

## 已完成

- 独立仓库 `LEC216/LECM-Android` 与云环境 `LECM-Android` 已连通；已通过实际容器验证远端 `main` 和状态文件可读。
- 基线选用 iOS 项目相同的固定引擎源码 [Jotspot/horizon-ios 41bdb7d](https://github.com/Jotspot/horizon-ios/commit/41bdb7d7c8aa518970ffbe54736bea37b8337c68)。该版本包含 Android NativeActivity、Rust/JNI 输入桥、Vulkan/GLES、手机端资源下载与校验、Android 打包脚本。相关入口：`crates/horizon-android/Cargo.toml`、`crates/horizon-client/src/android_main.rs`、`packaging/android/AndroidManifest.xml`、`tools/android_build.py`。
- 验证任务实际执行 `python3 -m unittest discover -s tests -p test_android_release_audit.py`，7/7 测试通过；未生成 APK。
- 新容器初始 Git 身份继承旧配置；本次容器内已修正并核实全局、作者及提交者身份。新容器仍需核验，不能据此宣称安装脚本永久生效。

## 进行中

- ARM64 Android 原生编译基线，优先复用现有 Android 后端而非移植 SwiftUI/Metal。

## 卡点与待验证

- 本次云容器缺少 Android SDK/NDK、Rust/Cargo、完整 JDK 等工具链。`python3 tools/android_build.py --abi arm64-v8a --check` 在查找 `Android/Sdk/build-tools` 时失败，未进入 Rust 编译。
- Android 资源下载、渲染、输入及真机兼容性均未实际验证。

## 下一步

- 参考固定版本 `.github/workflows/android-source.yml` 的原生检查步骤，准备单一 `arm64-v8a` 手动 Linux CI，安装所需 SDK/NDK/Rust 工具链，运行 `tools/android_build.py --abi arm64-v8a --check --public`，成功后再考虑原生库和安全 APK 打包。CI 尚未建立或执行。
- 遵守上游公开打包约束：不提交游戏资源、缓存、账号或签名密钥；公开 APK 仅含合法引擎及允许分发内容，原始资源由设备下载。

## 关键决定

- Android 与 iOS 使用独立仓库、独立云环境、独立项目状态文件。
- 保留固定版本 MIT 许可、署名和第三方声明，并核对后续所引入代码许可；不直接照搬 iOS 平台代码。
- GitHub 账号 LEC216，期望 Git 作者及提交者姓名为其实我也没上过学；提交前核实实际身份。
- 不把源码测试、编译、APK 构建和真机运行混为一谈；不自动发布或上传。
