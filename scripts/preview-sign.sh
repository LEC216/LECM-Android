#!/usr/bin/env bash
# Only run on a trusted runner, never from a downloaded build artifact.
set +x
set -euo pipefail
umask 077
export LC_ALL=C
fail() { printf '%s\n' "$1" >&2; exit 1; }
[[ ${LECM_PREVIEW_CERT_SHA256:-} =~ ^[0-9a-f]{64}$ ]] || fail 'Missing or invalid LECM_PREVIEW_CERT_SHA256'
verify() {
  "$TOOLS/apksigner" verify --verbose --print-certs "$1" > "$work/signature" || fail 'APK signature verification failed'
  # Both the signer count and the complete set of certificate digests must match.
  grep -Fxq 'Number of signers: 1' "$work/signature" || fail 'Expected exactly one signer'
  local digests
  digests=$(sed -nE 's/^Signer #[0-9]+ certificate SHA-256 digest: ([[:xdigit:]]{64})$/\1/p' "$work/signature")
  [[ ${digests,,} == "$LECM_PREVIEW_CERT_SHA256" ]] || fail 'Preview certificate mismatch'
  printf 'Preview certificate SHA-256 = %s\n' "$LECM_PREVIEW_CERT_SHA256"
}
export -n LECM_PREVIEW_P12_B64 LECM_PREVIEW_PASSWORD
work=$(mktemp -d "${RUNNER_TEMP:?}/lecm-sign.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT
trap 'exit 1' HUP INT TERM
case "$1" in
  verify) verify "$2"; exit ;;
  preflight|sign) ;;
  *) fail 'Use preflight, sign INPUT OUTPUT, or verify APK' ;;
esac
[[ -n ${LECM_PREVIEW_P12_B64:-} ]] || fail 'Missing LECM_PREVIEW_P12_B64'
[[ -n ${LECM_PREVIEW_PASSWORD:-} ]] || fail 'Missing LECM_PREVIEW_PASSWORD'
[[ ${#LECM_PREVIEW_PASSWORD} -ge 24 && $LECM_PREVIEW_PASSWORD =~ ^[[:graph:]]+$ ]] || fail 'Invalid Preview password'
# Do not propagate the encoded key to external tools.
printf '%s' "$LECM_PREVIEW_P12_B64" | base64 --decode > "$work/key.p12" || fail 'Malformed PKCS12 encoding'
unset LECM_PREVIEW_P12_B64
key_args=(-storetype PKCS12 -keystore "$work/key.p12" -storepass:env LECM_PREVIEW_PASSWORD -alias lecm-preview)
run_keytool() {
  LECM_PREVIEW_PASSWORD="$LECM_PREVIEW_PASSWORD" "$JAVA_HOME/bin/keytool" -J-Duser.language=en "$@" "${key_args[@]}" 2>/dev/null
}
run_keytool -list -v > "$work/list" || fail 'Cannot open Preview PKCS12 or alias'
grep -Fxq 'Entry type: PrivateKeyEntry' "$work/list" || fail 'No Preview private key'
run_keytool -exportcert -file "$work/cert.der" >/dev/null || fail 'Cannot export public certificate'
digest=$(sha256sum "$work/cert.der" | cut -d' ' -f1)
[[ $digest == "$LECM_PREVIEW_CERT_SHA256" ]] || fail 'Keystore certificate mismatch'
openssl x509 -inform DER -in "$work/cert.der" -out "$work/cert.pem"
openssl verify -CAfile "$work/cert.pem" "$work/cert.pem" >/dev/null || fail 'Certificate outside validity period'
expiry=$(openssl x509 -in "$work/cert.pem" -noout -enddate)
[[ $(date -u -d "${expiry#notAfter=}" +%s) -ge $(date -u -d 2055-01-01 +%s) ]] || fail 'Certificate expires before 2055'
echo "Preview certificate validated ($expiry)"
if [[ $1 == sign ]]; then
  [[ ! -e $3 ]] || fail 'Refusing to overwrite an APK'
  LECM_PREVIEW_PASSWORD="$LECM_PREVIEW_PASSWORD" "$TOOLS/apksigner" sign \
    --ks "$work/key.p12" --ks-type PKCS12 --ks-key-alias lecm-preview \
    --ks-pass env:LECM_PREVIEW_PASSWORD --key-pass env:LECM_PREVIEW_PASSWORD \
    --v4-signing-enabled false --out "$work/signed.apk" "$2" \
    >/dev/null 2>&1 || fail 'Preview signing failed'
  unset LECM_PREVIEW_PASSWORD
  verify "$work/signed.apk"
  mv "$work/signed.apk" "$3"
fi
