# LECM Android 主页、资源入口与 0.0.23 同步补丁

从 LECM-Android 根目录执行以下命令。引擎在独立临时目录中检出，保留原 MIT 许可和第三方声明。

```sh
set -eu
patch="$PWD/patches/0001-lecm-home-resources.patch"
engine=$(mktemp -d)
git init -q "$engine"
cd "$engine"
git fetch --depth=1 https://github.com/Jotspot/horizon-ios.git 41bdb7d7c8aa518970ffbe54736bea37b8337c68
git checkout --detach FETCH_HEAD
git apply --check --whitespace=error "$patch"
git apply --whitespace=error "$patch"
git diff --check
git diff --stat
printf 'Engine %s\n' "$engine"
```

补丁只修改固定 Horizon 检出中的必要文件。沿用 iOS LECM 的暗色卡片、余烬橙和资源准备流程，并保留 Android 的系统文件选择器、沙盒、前台服务和 NativeActivity 适配。未引入账号、凭据或游戏文件。

- 未准备时，从 Home 进入 Resources，点击 Download resources。安装期间显示已有阶段和校验进度，失败后可在资源页重试。
- 准备完成后，Home 和 Resources 都可点击 Play。原有 `Launcher::action` 再次检查资源，负责下载或启动。其他顶栏入口保持可用。
- `0010-lecm-ios-023-engine-parity.patch` 同步五标签视频设置、触控编辑器可读性/键位选择/退出修复和光影页刷新事件；`0011-lecm-direct-server-status.patch` 让官方服务器状态查询绕过 SRV；`0012-lecm-023-version.patch` 将 Android 包版本设为 `0.0.23`/`versionCode 31`。
- 有工具链时，在应用补丁后的引擎根目录运行下列检查。手动 ARM64 工作流会在资源审计和原生检查前应用本补丁。

```sh
rustfmt --edition 2024 --check crates/horizon-client/src/android/catalog.rs crates/horizon-client/src/android/launcher_pages.rs
python3 -m unittest discover -s tests -p test_android_release_audit.py
cargo check -p horizon-android --target aarch64-linux-android
```
