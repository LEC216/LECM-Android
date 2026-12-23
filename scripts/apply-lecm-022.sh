#!/usr/bin/env bash
# Run from the pinned Horizon checkout after Android's existing launcher patches.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
expected=41bdb7d7c8aa518970ffbe54736bea37b8337c68
[[ "$(git rev-parse HEAD)" == "$expected" ]]
# Exact shared engine sources from LECM iOS 0.0.22. Do not reorder or update one platform.
(cd "$root/shared/engine-patches" && sha256sum -c SHA256SUMS)
for name in LECMFoodOverlay LECTravel-after-AppleSkin LECAdmin GalaxyPhysics HorizonShaderSky HorizonShaderCloudHeight; do
    patch="$root/shared/engine-patches/$name.patch"
    git apply --check --whitespace=error "$patch"
    git apply --whitespace=error "$patch"
done
patch="$root/patches/0006-lecm-ios-022-parity.patch"
git apply --check --whitespace=error "$patch"
git apply --whitespace=error "$patch"
patch="$root/patches/0007-lecm-writable-document-root.patch"
git apply --check --whitespace=error "$patch"
git apply --whitespace=error "$patch"
for name in 0008-lecm-responsive-launcher-mod-import 0009-lecm-launcher-chinese-font; do
    patch="$root/patches/$name.patch"
    git apply --check --whitespace=error "$patch"
    git apply --whitespace=error "$patch"
done
git diff --check
bundle=crates/horizon-client/src/android/lecm-bundled-mods
(cd "$bundle" && sha256sum -c SHA256SUMS)
[[ "$(find "$bundle" -maxdepth 1 -type f -name '*.hmod' | wc -l | tr -d ' ')" == 7 ]]
for f in "$bundle"/*.hmod; do unzip -tq "$f"; done
grep -F 'pub const LEVEL: u32 = 11;' crates/horizon-mods/src/api_level.rs
