# LECM Android 主页与资源入口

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

补丁只修改 Android 的 `catalog.rs` 和 `launcher_pages.rs`。沿用 iOS LECM 的暗色卡片、余烬橙和资源准备流程。内置 Geist 字体缺少中文主界面所需字形，暂用英文。未引入图片或游戏文件。

- 未准备时，从 Home 进入 Resources，点击 Download resources。安装期间显示已有阶段和校验进度，失败后可在资源页重试。
- 准备完成后，Home 和 Resources 都可点击 Play。原有 `Launcher::action` 再次检查资源，负责下载或启动。其他顶栏入口保持可用。
- 有工具链时，在应用补丁后的引擎根目录运行下列检查。手动 ARM64 工作流会在资源审计和原生检查前应用本补丁。

```sh
rustfmt --edition 2024 --check crates/horizon-client/src/android/catalog.rs crates/horizon-client/src/android/launcher_pages.rs
python3 -m unittest discover -s tests -p test_android_release_audit.py
cargo check -p horizon-android --target aarch64-linux-android
```
