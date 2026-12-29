# LECM · Minecraft Java 版 Android 启动器

<p align="center">
  <img src="docs/launcher.png" alt="LECM Android 启动器图标" width="240">
</p>

LECM 是基于 [Horizon](https://github.com/horizon-rust/horizon) Rust 引擎的第三方预览项目。目标为 **Minecraft: Java Edition 26.3**，当前 Android 构建面向 **ARM64、Android 9（API 28）或更高版本**。项目与 Mojang、Microsoft 无隶属关系。

## 0.0.23

### 当前同步内容

- 启动器主页、资源准备、官方服务器卡片、档案和本地模组/光影入口保持 Android 平台适配。
- 视频设置同步为「常用、画质、光影、性能、高级」五个标签，并保留各标签的滚动位置。
- 增加游戏省电模式、首装画质同步和对应的 Horizon 视频选项。
- 修复 Android 游戏内触控编辑器的工具栏、键位选择、退出路径、可读性和高对比度显示。
- 修复物品栏触控区域的 Android 底部安全间距。
- 官方服务器状态查询使用明确的 `host:port` 直连，不等待 Minecraft SRV 解析。
- 版本号更新为 `0.0.23`，`versionCode` 为 `31`；固定 Horizon 仍为 `41bdb7d7c8aa518970ffbe54736bea37b8337c68`。

这是 Android 的同步版本，不是把 iOS 的 Swift/UIKit/Metal 实现直接搬到 Android。

## 在 Android 上开始

1. 从 [v0.0.23 Release](https://github.com/LEC216/LECM-Android/releases/tag/v0.0.23) 下载已验证的 ARM64 APK；也可以从仓库的 **Actions → LECM Android ARM64 测试 APK** 重新构建。
2. 升级请使用相同签名和应用标识覆盖安装，不要先卸载，以免丢失存档、资源和档案。固定签名由 GitHub Actions Secret 提供，密钥不在仓库中。
3. 首次打开后，在「资源」里点「下载并准备资源」。安装包不含游戏文件；首次准备请保持应用在前台并允许系统通知。资源下载优先使用 BMCLAPI，失败时回退到 Mojang 官方源，校验失败不会放宽。
4. 资源准备好后，在「主页」点「开始游戏」。日常准备和游玩无需连接电脑。

## 模组和光影

在「资源」页使用 Android 系统文件选择器导入你信任的文件。当前档案支持：

- 模组：兼容的 `.hmod` 文件。导入后会校验并提示启用；Java Fabric、Forge 和裸 `.jar` 不支持。
- 光影：`.hshader` 或 `.zip` 文件。导入后在游戏「视频设置 → 光影包」中手动选择；光影兼容性未完整验证。
- 文件管理器：系统 DocumentsUI 可通过 `LECM` 入口访问应用提供的模组目录；应用私有目录中的存档和已导入内容不会被自动清理。

应用内置的七个官方 Hmod 会校验 SHA-256、CRC 和 Mod API 11。不要上传账号凭据、私钥或私人存档来报告模组问题。

## 从源码构建

需要 Linux CI 或等价的 Android 工具链：JDK 17、Android SDK/Build Tools 35.0.0、NDK 28.2.13676358、Rust ARM64 目标和 Python 3。仓库只提交补丁、引擎校验值和允许分发的模组，不提交游戏资源、缓存、账号或签名密钥。

固定引擎检出后，从 Android 仓库根目录依次应用 0001、0003、0004、0005，然后运行：

```sh
bash scripts/apply-lecm-023.sh
```

脚本会核验固定 Horizon、共享引擎补丁、完整 Android 同步补丁、七个 Hmod、Mod API 11 和 `git diff --check`。两个 GitHub Actions 工作流均为手动触发；APK 工作流还会执行 ARM64 编译、Gradle 打包、公开资源审计、固定证书签名和最终包体核验。

## 与 iOS 的差异和限制

- Android 保留系统文件选择器、前台下载服务、Android 沙盒和 NativeActivity；不照搬 iOS 的 Swift/UIKit、Metal、`CADisplayLink`、AVAudioSession 或 Keychain 实现。
- iOS 0.0.23 的 DisplayLink 帧采样、iOS 音频会话修复、LECAuth Keychain 客户端和 iOS 专用资源组装链没有伪装成 Android 已支持功能。Android 的 LECAuth 客户端仍是未实现的同步缺口。
- 本次同步已包含统一视频设置、触控编辑器改进和直连服务器状态查询；光影效果、不同厂商后台限制、覆盖安装迁移、真实联网和所有机型的输入行为仍需真机验收。
- 当前没有保证所有 iOS 0.0.23 功能在 Android 可用，也没有声明已通过 Android 真机的完整回归测试。

## 报告问题

请在 [GitHub Issues](https://github.com/LEC216/LECM-Android/issues) 附上 LECM 版本、设备型号、Android 版本、是否覆盖安装、复现步骤和必要的脱敏日志。不要上传账号凭据、签名材料、私钥、完整存档或未授权的游戏资源。
