#!/usr/bin/env bash
# Local fixture only. No game code, remote services, or production credentials.
set +x
set -euo pipefail
umask 077
unset LECM_PREVIEW_P12_B64 LECM_PREVIEW_PASSWORD LECM_PREVIEW_CERT_SHA256
root=$(pwd)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
trap 'exit 1' HUP INT TERM
export RUNNER_TEMP="$work"
cd "$work"
signin() { bash "$root/scripts/preview-sign.sh" "$@"; }
reject() {
  local name=$1
  shift
  if "$@" > "$work/failure" 2>&1; then echo "FAIL accepted: $name"; exit 1; fi
  echo "PASS rejected: $name"
}
mkdir -p engine/tools verified lib/arm64-v8a assets
cp "$ENGINE"/tools/{android_build,check_android_release}.py engine/tools/
sed -i "s/package: name='dev.horizon.android'/package: name='cn.leclove.lecm.android.preview'/" engine/tools/check_android_release.py
cat >AndroidManifest.xml <<'XML'
<manifest xmlns:android="http://schemas.android.com/apk/res/android" package="cn.leclove.lecm.android.preview" android:versionCode="1">
  <uses-sdk android:minSdkVersion="28" android:targetSdkVersion="35"/>
  <application android:label="LECM Android Preview" android:hasCode="false"/>
</manifest>
XML
mkdir -p res/values
echo '<resources><string name="app_name">LECM Android Preview</string></resources>' > res/values/strings.xml
"$TOOLS/aapt2" compile --dir res -o res.zip
"$TOOLS/aapt2" link -I "$ANDROID_JAR" --manifest AndroidManifest.xml -o fixture.apk res.zip
printf 'int fixture(void){ return 42; }' | "$CC_ARM64" -x c - -shared -nostdlib -o lib/arm64-v8a/libfixture.so
echo '{}' > facts.json
zip -q assets/engine-data.zip facts.json
zip -q fixture.apk lib/arm64-v8a/libfixture.so assets/engine-data.zip
audit() { python3 engine/tools/check_android_release.py "$1" --public --aapt2 "$TOOLS/aapt2"; }
export LECM_PREVIEW_PASSWORD="$(openssl rand -hex 32)"
generate() {
  "$JAVA_HOME/bin/keytool" -genkeypair -alias lecm-preview -keyalg RSA -keysize 3072 -validity "$2" \
    -dname CN=DisposableFixture -storetype PKCS12 -keystore "$1" \
    -storepass:env LECM_PREVIEW_PASSWORD -keypass:env LECM_PREVIEW_PASSWORD >/dev/null 2>&1
}
fingerprint() {
  "$JAVA_HOME/bin/keytool" -exportcert -keystore "$1" -alias lecm-preview -storepass:env LECM_PREVIEW_PASSWORD |
    sha256sum | cut -d' ' -f1
}
generate a.p12 15000
generate b.p12 15000
generate short.p12 365
export LECM_PREVIEW_CERT_SHA256="$(fingerprint a.p12)"
export LECM_PREVIEW_P12_B64="$(base64 -w0 a.p12)"
echo "Fixture A SHA256=$LECM_PREVIEW_CERT_SHA256"
signin preflight
( unset LECM_PREVIEW_P12_B64; reject 'missing PKCS12' signin preflight )
( unset LECM_PREVIEW_PASSWORD; reject 'missing password' signin preflight )
( unset LECM_PREVIEW_CERT_SHA256; reject 'missing pin' signin preflight )
( export LECM_PREVIEW_PASSWORD="$(openssl rand -hex 32)"; reject 'wrong password' signin preflight )
( export LECM_PREVIEW_P12_B64="$(base64 -w0 b.p12)"; reject 'key B with pin A' signin preflight )
( export LECM_PREVIEW_P12_B64="$(base64 -w0 short.p12)" LECM_PREVIEW_CERT_SHA256="$(fingerprint short.p12)"; reject 'short validity' signin preflight )
( export LECM_PREVIEW_P12_B64="$(base64 -w0 b.p12)" LECM_PREVIEW_CERT_SHA256="$(fingerprint b.p12)"; signin sign fixture.apk temporary.apk )
reject 'valid signature B with pin A' signin verify temporary.apk
python3 "$root/scripts/preview-payload.py" temporary.apk stripped.zip
"$TOOLS/zipalign" -P 16 4 stripped.zip payload.bin
reject 'unsigned handoff' "$TOOLS/apksigner" verify payload.bin
audit payload.bin >/dev/null
echo 'PASS public audit unsigned payload'
for n in 1 2; do
  signin sign payload.bin "signed$n.apk"
  signin verify "signed$n.apk"
  "$TOOLS/zipalign" -c -P 16 4 "signed$n.apk"
  audit "signed$n.apk" >/dev/null
  echo "PASS fixture $n public audit and alignment"
done
cp signed1.apk tampered.apk
echo invalid > changed.txt
zip -q tampered.apk changed.txt
reject 'modified APK' signin verify tampered.apk
cp signed1.apk private.apk
echo dummy > forbidden.p12
zip -q private.apk forbidden.p12
reject 'private suffix' audit private.apk
reject 'private suffix in handoff' python3 "$root/scripts/preview-payload.py" private.apk invalid.zip
if compgen -G "$work/lecm-sign.*" >/dev/null; then exit 1; fi
echo 'PASS signing temporary directories removed'
"$TOOLS/apksigner" sign --ks a.p12 --v1-signer-name FIXA --ks-pass env:LECM_PREVIEW_PASSWORD --next-signer \
  --ks b.p12 --v1-signer-name FIXB --ks-pass env:LECM_PREVIEW_PASSWORD --v3-signing-enabled false --v4-signing-enabled false \
  --out multiple.apk payload.bin
"$TOOLS/apksigner" verify --verbose multiple.apk | grep -Fx 'Number of signers: 2'
reject 'two valid signers' signin verify multiple.apk
unset LECM_PREVIEW_P12_B64 LECM_PREVIEW_PASSWORD
cp signed1.apk verified/LECM-Android-preview-arm64.apk
export ANDROID_HOME="$work/sdk" JAVA_HOME_17_X64="$JAVA_HOME"
mkdir -p sdk/build-tools
ln -s "$TOOLS" sdk/build-tools/35.0.0
# Execute the workflow's real final validation commands against the fixture.
python3 - "$root/.github/workflows/android-arm64-apk.yml" <<'PY'
from pathlib import Path
import sys, yaml
steps=yaml.safe_load(Path(sys.argv[1]).read_text())['jobs']['sign']['steps']
script=next(s['run'] for s in steps if 'unzip -tq' in s.get('run',''))
Path('verify.sh').write_text(script[:script.index('git apply')]+script[script.index('cd ../verified'):])
PY
(cd engine && bash ../verify.sh)
echo 'PASS final workflow verification'
( export LECM_PREVIEW_CERT_SHA256="$(printf '%064d' 0)"; cd engine; reject 'final workflow pin mismatch' bash ../verify.sh )
grep -q 'certificate SHA-256 核验失败' "$work/failure"
echo 'PASS final rejection confirmed at certificate check'
