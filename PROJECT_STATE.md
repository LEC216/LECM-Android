# LECM-Android 项目状态

## 2026-12-29 · Android 0.0.23 同步

- 以 iOS 0.0.23 为参考，在 Android 补丁链新增 `0010-lecm-ios-023-engine-parity.patch`、`0011-lecm-direct-server-status.patch` 和 `0012-lecm-023-version.patch`：五标签视频设置、触控编辑器可读性/键位选择/退出修复、光影页刷新事件、服务器状态直连，以及 `versionName 0.0.23`/`versionCode 31`。保留 Android 离线触控、系统文件选择器、沙盒和前台服务；未照搬 Swift/UIKit、DisplayLink、AVAudioSession 或 Keychain/LECAuth。
- 新增 `scripts/apply-lecm-023.sh`，两个手动工作流切换到 0.0.23。固定 Horizon、共享模组、签名 Secret、包名和存档路径不变。已在本地从固定引擎重放 0001/0003/0004/0005、共享补丁、0006–0012，七个 Hmod 校验/ZIP 检查和 `git diff --check` 通过。
- 已重写 README 为 iOS 同结构的 Android 说明。当前环境无 Android SDK/NDK、Cargo 完整工具链或真机，未声称 APK、ARM64 链接、签名、真实联网、音频、光影和覆盖安装回归已通过；LECAuth Android 客户端仍是明确缺口。

## 2026-12-24 01:08 · 切换项目四

- #8 的唯一编译错误已修复，#9 [固定签名测试构建](https://github.com/LEC216/LECM-Android/actions/runs/51389966948) 使用 `b07b1f3` 启动，版本号 0.0.22 不变。用户自行盯构建，尚未收到最终结果；不重复触发。当前切换 LECAuth，安卓待用户反馈构建与真机验收。

## 2026-12-24 01:04 · #8 ARM64 编译错误定点修复

- 用户切回项目二并报告 #8 失败。查真实日志：preflight 成功，native job 158770988389 的前置严格补丁回放、7 Hmod SHA/CRC 与4项预装测试通过；第16步 ARM64 release 编译报唯一错误 E0689，`launcher_pages.rs:610` 的 `inset.min(18.)` 浮点类型不明，签名未执行。按编译器建议只在 0008 补丁中将 `let inset` 标注 `f32`，未改布局、版本、签名、引擎或模组。
- 使用真实 0006/0008 基线严格重放修改后的补丁；从实际修改源码提取表达式，Rust 1.95.0 编译和 125 个卡片高度边界检查全部通过，原未标注版本复现 E0689。尚未重新完整构建 APK 或真机。用户要求修复后继续保持 0.0.22。

## 2026-12-24 00:58 · 项目切换交接

- 00:51 手动启动唯一固定签名 0.0.22 修复版 [测试构建 #8](https://github.com/LEC216/LECM-Android/actions/runs/51386860467)，构建源码 main `81fcc163ef5092892cd88019fce113dc89cdb533`；确认已运行，尚无构建/真机结论。用户明确切换到项目四 LECAuth，并表示自行盯安卓构建；停止自动监控，不重新触发或取消该构建，待用户反馈新版安装验证再继续。

## 2026-12-24 00:48 · 真机 UI 与内置模组修复，0.0.22 不变

- 用户红魔 NX809J 真机截图显示官方服务器在线人数被加入按钮遮住、资源页文字越界且相较 iOS 缺少多项提示、内置模组初始化失败并持续提示重试、文件复制侧栏无 LECM、底部仍有英文。要求逐页高度对齐 iOS、适配不同屏幕、所有提示中文；明确单独允许 Android 增加模组与光影导入按钮，并要求全部修好后仅一次测试构建、版本号保持不变。
- 源码定位内置模组初始化首步调用 hard_link 写自动启用收据；Android SELinux 禁止应用硬链接（固定引擎 document_store 已使用 Android rustix renameat2 NOREPLACE 规避）。0008 改用同一无覆盖原子重命名，保留已有文件、禁用记录、已删除记录与所有七个官方 Hmod。没有真机日志，具体报错仍需新版验证；主机模拟真实 Android 采用的 no-replace 系统调用分支通过四项预装和数据保护测试，原 host 四项也通过。0007 复制目的地根节点补 FLAG_SUPPORTS_CREATE，实际 document_store 主机两项测试通过。Android 导入用上游原生文件选择器、校验/冲突确认，非明确替换时原子无覆盖，自动检查兼容模组，未改变 iOS。
- 逐页对照 iOS 0.0.22 源码和截图：主页同尺寸卡片、文字真实行高、独立按钮居中、在线人数位置与加入确认、资源状态说明；资源页还原标题、下载来源和占用、后台限制、游戏下载/模组/光影三卡及内置保护与路径文字、动态换行随文件数量计算高度；服务器页补充查询/正版认证说明与空态、禁用空列表刷新；设置页补齐档案、画质、距离、省电和灵敏度提示，弹窗随可用区域缩放。导入和文件管理器状态、异常退出、网络失败等提示汉化，原始技术错误保留日志，品牌、路径和文件名不改。0009 使用官方 Google Fonts Noto Sans SC Regular 及原 OFL 许可扩充离线中文字体，从 516 至 593 字形，覆盖实际改动模块 387 个中文字符；原许可不变，源字体 SHA256 a3041811a78c361b1de50f953c805e0244951c21c5bd412f7232ef0d899af0da。
- 固定上游真实目标文件依序回放补丁，0008/0009 严格应用、Rust1.95 语法解析、七 Hmod SHA 完全一致。离屏布局与字体度量 2937 项检查（11 个逻辑视口、125 种卡片高度、0/1/7/30 文件），修复紧凑边界后全部通过。非安卓真机截图，不等同于产品链接或运行通过。仅 Android 仓库改动，Horizon41bdb7d、Mod API11、版本 0.0.22/versionCode30、固定签名、存档不变。待一次手动 APK 构建和红魔真机验证本地模组初始化、导入、布局及进入游戏；不发布 Release。

## 2026-12-24 00:22 · 文件管理器复制目的地缺少 LECM

- 用户真机红魔 NX809J 复制四个模组后展开系统文件管理器侧栏，未显示 LECM。核验固定上游和实际 0006：Android DocumentsProvider 已注册、当前档案 Mods 映射私有 horizon-mods，但根节点 flags=18 缺 FLAG_SUPPORTS_CREATE (1)。AOSP DocumentsUI 在 ACTION_PICK_COPY_DESTINATION 中排除缺少该位的根节点。新增 0007 最小修复 flags=19，仅允许系统展示现有目录入口，虚拟根、可写目录白名单、用户文件、模组、引擎、界面和签名均不改。添加回归断言，含可写标志、Mods 支持创建及虚拟根禁止直接写入。
- 独立获取固定上游 document_store.rs，真实 0006 相关 hunk 与 0007 按顺序严格应用通过；静态标志、目录及虚拟根断言核验通过。当前环境无 Cargo，新增 Rust 测试尚未执行，尚未构建 APK 或真机复验。现有 0.0.22 内置四模组无需重复安装。待下一次手动构建后在 NX809J 复验复制目标出现、进入 Mods、复制测试 .hmod 和启动自动识别。\n\n## 2026-12-23 23:00 · 0.0.22 固定签名测试包完成

- 源码提交 `748319270de5dfc87e7ec9a96d82c27357c7c714`（作者及提交者均核验为其实我也没上过学 <02.16@leclove.cn>）。[手动构建 #7](https://github.com/LEC216/LECM-Android/actions/runs/51358070601) 22:53 成功；预检、ARM64 Rust 与 Gradle、七模组校验、资源审计 7 项、预装用户数据保护 3 项、最终签名与上传全部通过。实际最终包名 `cn.leclove.lecm.android.preview`、minSdk 28、arm64-v8a、唯一固定签名证书 SHA256 `b03d0dee98b39b82386f125439691630a3c719f329f527eb64d8800d195012ec`，与 #6 一致。APK SHA256 `163a9e294fcaff5bb4893f5e4cccf38b40afe24444111b5371ca1be353fbe978`。[最终签名 ZIP](https://github.com/LEC216/LECM-Android/actions/runs/51358070601/artifacts/17673339227) 37,734,881 字节，SHA256 `447c5ff134e38b760600a070d2b8b82f07c4977cdfeec637b2bdd08852c26f2b`，2027-03-23 到期。已交付下载链接，用户确认看到、不需重复发送；未发布 Release；线上签名与包体日志核验通过，未独立复验最终 APK。冷启动、覆盖安装、首次档案、游戏进入、真实联网和模组效果仍待真机验证。用户要求切回项目一处理服务器镜像，安卓监控结束；不重复构建。

## 2026-12-23 22:02 · 全面对齐 iOS 0.0.22

- 当前基线 Android main `893dd096e75730e7ce083ab5c7962de07a27ac6a`，iOS 参考 `1f5a1be8f2eb1c1cf884e9c32a3e399185b4c6e2`；两端同固定 Horizon `41bdb7d7c8aa518970ffbe54736bea37b8337c68`、Mod API 11。严格复用四个共同宿主补丁、两个光影修复补丁和七个完全相同的 Hmod；额外将 iOS 已有的统一视频设置、触控编辑工具栏、物品栏上移适配到 Android。保留原版许可、Galaxy Apache-2.0 和 AppleSkin MIT/NOTICE。
- 主页复用原图和新增官方服务器同尺寸卡片、原 iOS 背景图、真实状态请求在线/上限、后台停止发新查询、二次确认加入；普通开始游戏不携带服务器。游戏内多人列表默认 LECM 服务器仅添加一次，不覆盖现有列表或用户删除决定。服务器页与 iOS 一致支持名称/地址、保存/移除、真实状态和确认加入。
- 设置页增加首次离线档案弹窗、昵称验证、多个昵称与当前档案选择；保留旧档案配置，不擅自暴露 Android 专属诊断、在线目录或额外页面。统一四栏、对应图标和余烬橙，启动器竖屏、游戏横屏；只展示 iOS 已有画质和触控设置，渲染比例使用同一引擎配置字段，触控灵敏度范围相同，新档案首装画质采用实际 iOS 0.0.22 源码的默认值，旧配置不覆盖。安卓系统文件提供器用于打开本地 Mods/Shaderpacks，模组文件自动检查并首次启用，保留原文件、旧开关、已删除预装包记录；无在线浏览。安卓文件操作适配系统沙盒，未照搬 UIKit/Metal。
- 原生安装 worker 接 Android dataSync 前台服务（系统通知）、目录内 pending marker 与校验缓存恢复；强制结束或系统资源限制仍可能中断，恢复后重验已有缓存；资源数据尝试 BMCLAPI 并在错误/校验失败回退 Mojang 官方，元数据仍使用官方且固定引擎 JAR 校验不放宽。
- 保留固定签名流程、包名 `cn.leclove.lecm.android.preview`、ARM64、存档及用户数据；APK versionName 0.0.22，versionCode 30（原29，避免覆盖安装降级）。两条手动 GitHub 工作流复用同一 `scripts/apply-lecm-022.sh` 验证共享补丁 SHA、回放与七个 Hmod CRC/SHA/API。旧 Android 签名 Secret/Variable 未读取、未修改。
- 实际验证：固定上游独立 checkout 严格完整补丁回放，ARM64 cargo check（NDK28.2、Rust1.95.0），七个组件 SHA/CRC 完全一致，预装 receipt 三项测试、昵称/服务器合法性两项测试、公开资源审计7项、Android API35 前台服务与 Activity Java 编译检查通过；Noto Sans SC UI 文本字形核验。尚未生成签名 APK 或安卓真机/真实联机验证，不发布 Release。下一步按用户指令构建一次固定签名测试 APK，验证四模组、服务器、后台下载、界面、覆盖安装与存档。

更新日期：2026-12-23

## 当前阶段

Android ARM64 代码检查、原生编译、APK 打包、签名、公开资源审计与最终包体核验均已通过；首个测试 APK 之后的离线触控修复版也已通过构建并上传至 GitHub Actions。目标是现有 LECM 的 Android 移植版，继承其产品功能、界面风格与可复用 Rust 游戏逻辑；仅重新适配 Android 平台所需的系统接口。2026-12-22 23:33（UTC+8）用户确认安卓机实测正常进入世界，首次真机启动里程碑达成。2026-12-23 09:31（UTC+8），中文启动器与长期固定签名的首个真实 APK 构建、签名、资源审计和上传全部通过，待新版本安卓真机测试。10:58 界面对齐固定签名 APK #6 已构建、签名、校验及上传成功，待真机验收。

## 本轮启动器对齐改动

- 用户要求以 iOS LECM 的界面和实际功能为基准。禁止擅自增加功能、页面或在线目录。平台差异仅做必要适配。
- 基于 Android 2c60228，参照 iOS 7264883。0005 接在 0004 后，保留游戏下载。资源页仅提供模组和光影两张本地管理卡，复用系统选择器及当前档案的 horizon-mods（.hmod）和 shaderpacks（.hshader / .zip）。导入后需启用，下次启动加载。Java .jar 不受支持。隐藏在线浏览和资源包入口，不清理原文件。
- 图标和主页背景直接取自 iOS Assets.xcassets 的 LECM-Ember.png 与 ember-valley.jpg，未从游戏包提取。字体沿用 LauncherSC 的 Noto Sans SC 子集和 OFL。引擎、下载源、签名、存档及审计规则不变。
- 通过严格补丁回放、ARM64 cargo check、7 项审计单测、AAPT2 静态资源链接与离屏布局测试。2026-12-23 10:33（UTC+8）用户批准提交与一次固定签名测试 APK 构建；源码已提交 main `0455a58b0350994aa4d90d5d64ba911c23bedb1a`，Git 作者及提交者核验正确；10:37 手动触发一次 [界面对齐固定签名测试 APK #6](https://github.com/LEC216/LECM-Android/actions/runs/51229860735)。10:58（UTC+8）#6 构建完成，11:28 核验：签名预检、原生编译、包体审计与最终签名、上传均成功；实际应用固定 Horizon `41bdb7d7c8aa518970ffbe54736bea37b8337c68` 和 0005，7 项资源审计测试通过。APK 37,123,431 字节，SHA256 `0a9fad9561801a106e65114ab684dddf444df9a7b1a09ee20d92eb3d335e1463`，包名 `cn.leclove.lecm.android.preview`、minSdk 28、arm64-v8a、LECM Android Preview、唯一签名者、ZIP/对齐与公开资源审计通过；证书 SHA256 `b03d0dee98b39b82386f125439691630a3c719f329f527eb64d8800d195012ec` 与 #5 相同。最终 [测试 APK ZIP](https://github.com/LEC216/LECM-Android/actions/runs/51229860735/artifacts/17621276162) 37,107,757 字节，SHA256 `7fdc8a22014aa42ae55397ed49e43fc4b34c5f3bbd17e03b8d352275c9078e9c`，到期 2027-03-23 10:37 UTC+8。内部未签名载荷不是安装包。根据 CI 实际验包日志与产物元数据确认，未独立下载复验 APK。#5 可用同一签名覆盖更新，具体安装与存档、真机运行待验证。未发布 Release。需真机核验桌面图标、首页裁切、下载、本地导入、启停、重启加载及返回。

## 已完成

- 独立仓库 `LEC216/LECM-Android` 与云环境 `LECM-Android` 已连通；已通过实际容器验证远端 `main` 和状态文件可读。
- 基线选用 iOS 项目相同的固定引擎源码 [Jotspot/horizon-ios 41bdb7d](https://github.com/Jotspot/horizon-ios/commit/41bdb7d7c8aa518970ffbe54736bea37b8337c68)。该版本包含 Android NativeActivity、Rust/JNI 输入桥、Vulkan/GLES、手机端资源下载与校验、Android 打包脚本。相关入口：`crates/horizon-android/Cargo.toml`、`crates/horizon-client/src/android_main.rs`、`packaging/android/AndroidManifest.xml`、`tools/android_build.py`。
- 验证任务实际执行 `python3 -m unittest discover -s tests -p test_android_release_audit.py`，7/7 测试通过；未生成 APK。
- 新容器初始 Git 身份继承旧配置；本次容器内已修正并核实全局、作者及提交者身份。新容器仍需核验，不能据此宣称安装脚本永久生效。

- 已提交手动 ARM64 检查工作流 `.github/workflows/android-arm64-check.yml`（初始 `642dca4`，修正 `061ea33`），先后按授权各手动触发一次。GitHub Actions [#1](https://github.com/LEC216/LECM-Android/actions/runs/51022686935) 检出固定引擎成功，工具安装失败；Rust 检查步骤未执行。
- [#2](https://github.com/LEC216/LECM-Android/actions/runs/51032218877) 使用 Ubuntu 24.04、显式 SDK 路径、JDK 17，全部步骤通过。实际日志记录 7 项资源审计测试通过、`cargo check -p horizon-android --target aarch64-linux-android` 完成，约 2 分 31 秒。未执行链接、APK 打包或真机测试。此结果只对应固定引擎版本及工作流提交 `061ea33`。
- `patches/0001-lecm-home-resources.patch` 已在固定引擎的独立检出上应用，差异一致性、空白检查、rustfmt、7 项资源审计及 4 项独立提取的按钮分支测试通过。沿用 iOS LECM 暗色游玩卡和余烬橙，显示 Minecraft Java 26.3，复用 Android 原有资源判定、下载进度、重试和启动路径。

- [#3](https://github.com/LEC216/LECM-Android/actions/runs/51035893557)（`77826f1`）已成功应用主页与资源入口补丁后运行严格差异检查、7 项资源审计测试及 ARM64 `cargo check`（约 2 分 05 秒）。未生成原生库或 APK。

- 第二次 APK 构建 [51041422470](https://github.com/LEC216/LECM-Android/actions/runs/51041422470)（`eddb169`）：固定清单资源准备、原生编译、Gradle 打包、APK v2 签名、ZIP 完整性及两次 `--public` 审计均通过。APK 36,391,604 字节，审计 SHA-256 `8460062bcb804dafd1233b39599f6789afb32b88cc60c59ca08b65c6ee7fb0a6`。最终包体信息核验失败，未上传产物。

- 第三次 APK 构建 [51049791533](https://github.com/LEC216/LECM-Android/actions/runs/51049791533)（`8b98583`）全部步骤通过。已验证实际 APK 36,392,412 字节、包名 `cn.leclove.lecm.android.preview`、minSdk 28、arm64-v8a、显示名 `LECM Android Preview`、APK v2 签名、ZIP 完整性和资源审计。APK SHA-256 `c516004ab2b452160bce26a7bd6768a130f3bd634e0526cdba16d66d1e527980`；[测试包产物](https://github.com/LEC216/LECM-Android/actions/runs/51049791533/artifacts/17544652573) 已成功上传，包括 APK、哈希、许可声明及验证文件。仅临时开发签名，未发布 Release。

## 进行中

- 用户已确认看到测试版界面，反馈与 iOS 版差别较大且为英文。已完成主体资源下载和准备，触控下载阻塞；离线触控修复版构建之后，用户于 23:33 明确确认安卓真机正常进入世界；触控逐项操作、存档退出和重进尚待单独验证。
- 本次纳入已审查的四页中文启动器 0004 v2，SHA256 `8301b094a7e87a17d4fe4a777b7d8f63aeac52a55c4be2daf13cd67ffc3ddd8c`。底部导航、余烬橙、资源下载真实进度、设置分组、服务器地址确认、Noto Sans SC OFL 字体子集；服务器状态和延迟查询未实现。严格回放四个补丁、ARM64 cargo check、7 项资源审计、7 项主机测试、7 种尺寸布局检查及两个独立档案 Settings::load 回读通过。离屏预览使用样例；新版 APK 已于 #5 实际构建产生，真机界面尚待复验。
- 用户 00:01 选择暂缓构建，优先固定 APK 签名。02:13 同一任务恢复后完成样包复验，主控已审阅增量补丁和测试证据（补丁 SHA256 `a39a84bf2b34d21af7750b7cd98f4eb8d53adba29bea64547afaa2c3f52c0ebb`）。使用 Android Build Tools 35.0.0、JDK 21 的带资源表 ARM64 样包，两次独立签名证书 SHA256 相同；包名、minSdk、应用标签、架构、对齐、唯一签名者、资源审计通过。缺 secret/指纹、错密码、错证书、有效期不足、篡改、双签、密钥文件后缀、最终指纹不符均被拒绝。预检、未签名载荷交接、专用签名和最终校验分开；固定引擎及 0004 不变。样包验证后，#5 已验证真实 LECM APK、Actions JDK17 和作业间交接；升级及迁移仍未验证。GitHub 集成读取指定 Secrets/变量元数据返回 403。本次已一并提交固定签名增量（远端 main 源码提交 `43a1924473af449c1926819ec5288cff2170da64`，七个文件与本地审查提交 tree 一致，署名正确）。09:11 手动触发 [固定签名测试 APK #5](https://github.com/LEC216/LECM-Android/actions/runs/51215907050)，预检 job `158193748060` 成功，证书有效期至 2068-01-17，验证用户实际配置的密钥、密码和指纹；原生 job `158193822096` 及最终签名 job `158204609333` 均成功。09:31 日志确认真实 APK 36,467,679 字节，包名 `cn.leclove.lecm.android.preview`、minSdk28、arm64-v8a、LECM Android Preview、唯一签名者、ZIP 完整性、对齐、公开资源审计均通过；证书 SHA256 `b03d0dee98b39b82386f125439691630a3c719f329f527eb64d8800d195012ec` 与用户公开指纹及固定配置一致。APK SHA256 `590e7a838135eb11b68c24d2bd3ec5aa1f938a53220340fe5b21df4d2afedcf7`。最终 [测试包 ZIP](https://github.com/LEC216/LECM-Android/actions/runs/51215907050/artifacts/17615011714) 大小 36,452,548 字节，2027-03-23 09:11 UTC+8 到期；另一个 1 天保留的未签名中间载荷不是安装包。验证基于 CI 最终实际验包日志与产物元数据，未下载复验本地包。尚未验证新版真机运行、首次迁移与以后覆盖更新。09:03 用户已在自己 iPhone 的 iSH 本机生成 RSA3072 专用 PKCS12 `lecm-preview.p12`（3468 字节），验证密码可解锁并计算公开证书 SHA256；用户确认完成私密备份，密码单独保存在系统密码 App，并手动设置两个仓库 Secrets `LECM_PREVIEW_P12_B64`、`LECM_PREVIEW_PASSWORD` 和公开证书 SHA256 变量 `LECM_PREVIEW_CERT_SHA256`。主控未接触密码或私钥，第一项 Secret 名称已通过用户截图确认，其余由用户确认，实际线上预检已通过；不得将私钥写入 Git、聊天、日志或产物；不擅自卸载旧版或删除存档。

## 卡点与待验证

- 早期云容器缺少 Android SDK/NDK、Rust/Cargo、完整 JDK 等工具链。`python3 tools/android_build.py --abi arm64-v8a --check` 在查找 `Android/Sdk/build-tools` 时失败，未进入 Rust 编译。
- Actions #1 使用 `ubuntu-latest` 实际解析为 Ubuntu 26.04，`sdkmanager: command not found`（退出码 127）；未进入 Rust 编译。此 CI 环境错误已在 #2 修正，不再阻塞 ARM64 代码检查。
- 首次 APK 构建在 `android_prepare.py` 调用 `horizon-prepare` 时因 Mojang 26.3 清单 SHA-1 `8a56e718e635b6285e362744be29149f3402cc6c` 不在固定 `research-lock.json` 的允许列表中而失败；资源生成、原生库链接、APK 打包、签名及审计上传皆未执行。引擎锁定清单 SHA-1 为 `11f1aefe473eefba0af62e3286c33b692807b2eb`。不放宽哈希验证。已由第二次打包运行修正并验证。
- 第 2 次打包在最终验证步骤退出码 1；后续使用签名样包复现 Build Tools 35.0.0 的 `minSdkVersion` 与旧核验 `sdkVersion` 不兼容。修复在第三次实际 APK 运行中通过，无剩余 CI 阻塞。
- 真机反馈（首个测试 APK，运行 51049791533，Android 9+ / arm64）。01 检查版本、02 下载资源和音效、03 解包、04 准备世界与注册表均通过。国内外网络都停在 05 Downloading touch controls，显示 0/60。旧版逐个请求 GitHub Raw 上的 Bedrock PNG，任一失败都会阻断收尾。无设备日志，无法确定 DNS、HTTP 或 TLS 原因。上次会话未正常退出的提示也不能证明崩溃原因。

## 已获授权的离线触控补丁

- 基于 Android main `5b4f587`，两个手动工作流都在 0001 后应用 `patches/0003-lecm-offline-touch.patch`。固定引擎及 0001、0002 保持原样。用户已授权提交、推送到 main 并手动构建一次临时开发签名测试 APK，仅上传 Actions 产物，不发布 Release。
- 参考 iOS LECM `7264883` 的 `engine-probe/LECMTouchFallback.rs` 与 `scripts/apply-engine-ios-startup.py`。Android 的 TouchControls::draw 用内置白纹理绘制像素图标、摇杆和方向键，沿用原布局、按压和多指输入。编辑器底板、滑杆及自定义键边框也可无 Bedrock 图集绘制。公开包不加入原始 PNG。
- Android 安装入口 `official_install::install_with_progress` 保留游戏资源校验，04 后直接进入 05 Finishing installation。进度按实际五步显示。原 ready 判定不要求触控文件，旧文件无需删除。原失败重试、暂存目录重建、激活与缓存清理规则不变。上游 iOS 专用并行下载及测试用下载函数不在 Android 启动路径。首次下载游戏主体和重试时查询官方元数据仍需联网。
- 本地验证通过：固定引擎按 0001 → 0003 → 0002 严格回放、YAML 解析、rustfmt、7 项公开资源审计、Rust 1.95 主机触控测试 48 项（含无 PNG、三模式绘制与命中、多指、编辑器）。隔离测试用合成元数据与缓存，禁用下载，真实安装入口在缺少引擎标记时正确报错，保留缓存并重试至 Finalize 和 ready；16 项安装测试串行通过（并行复跑曾出现共享缓存断言失败）。本次 Android ARM64 实际编译与 APK 构建见下；用户已确认真机正常进入世界；触控布局和具体输入功能仍需逐项验证。

- 修复版 [51085084843](https://github.com/LEC216/LECM-Android/actions/runs/51085084843)（`9ea2507`）全部步骤通过，实际 APK 36,375,412 字节、`cn.leclove.lecm.android.preview`、minSdk28、arm64-v8a、LECM Android Preview、签名、ZIP 和公开资源审计通过。SHA256 `ccc77001c61933697dffba636ff9b1da71571bcb4639b9239ce07eca40346194`；[测试包](https://github.com/LEC216/LECM-Android/actions/runs/51085084843/artifacts/17560116984) 已上传，没有 Release。该版本构建后用户报告安卓真机正常进入世界。两次构建证书 SHA256 分别为 `e80df9b0b9a83a2a5fb9a1426744c41c3dee056c4969a031edc61d7ebd28dd02` 与 `01ec6bea56b5b0d36dbbf5ec221fdc63e2a9001b8c3e1f2519127b8df20a8421`，签名不一致，不能直接覆盖旧包。

## 下一步

- 真机已正常进入世界，旧版触控下载阻塞不再妨碍进入世界；后续验收自绘触控可见可操作、保存退出和重新进入。新旧临时签名不一致，保留原应用、下载与存档，避免未备份卸载。固定签名样包与用户本机密钥/备份配置完成；用户已授权并完成源码提交，手动测试构建 #5 已全部通过，已通知用户测试包下载；下一步备份旧版存档后进行首次固定签名迁移，验收中文界面、进入世界、触控和存档；不擅自卸载旧版。另行移植 iOS 的 BMCLAPI 镜像与官方源自动回退，保留 SHA-1 和大小校验（方案已向用户说明，尚未实施）。
- 已通过真机进入世界里程碑；后续检查基本触控、保存退出与重启读档，不宣称具备完整 iOS 功能。下一版如需覆盖安装，先确定稳定签名策略。
- 遵守上游公开打包约束：不提交游戏资源、缓存、账号或签名密钥；公开 APK 仅含合法引擎及允许分发内容，原始资源由设备下载。

## 关键决定

- Android 与 iOS 使用独立仓库、独立云环境、独立项目状态文件；两端 Horizon 引擎基线必须保持一致，共同锁定 `41bdb7d7c8aa518970ffbe54736bea37b8337c68`，不得单独升级。
- 官方上游 `horizon-rust/horizon` 作为参考；先跑通固定基线，再按实际需要引入上游修复。
- 保留固定版本 MIT 许可、署名和第三方声明，并核对后续所引入代码许可；不直接照搬 iOS 平台代码。
- GitHub 账号 LEC216，期望 Git 作者及提交者姓名为其实我也没上过学；提交前核实实际身份。
- 不把源码测试、编译、APK 构建和真机运行混为一谈；不自动发布或上传。
