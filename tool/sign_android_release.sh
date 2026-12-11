#!/usr/bin/env bash
set -euo pipefail

if (($# == 0)); then
  echo 'Usage: bash tool/sign_android_release.sh APK [APK ...]' >&2
  exit 2
fi

: "${ANDROID_HOME:?Set ANDROID_HOME to the Android SDK directory}"
: "${BFCLASH_ANDROID_KEYSTORE:?Set the path to the current release keystore}"
: "${BFCLASH_ANDROID_KEYSTORE_PASSWORD:?Provide the current release keystore password}"

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
identity="$root/android/app/signing"
signer="$ANDROID_HOME/build-tools/36.0.0/apksigner"
expected="$(cat "$identity/release-cert.sha256")"

for apk in "$@"; do
  test -f "$apk"
  entries="$(unzip -Z1 "$apk")"
  abi="$(awk -F / '$1 == "lib" && $3 == "libapp.so" {print $2}' <<< "$entries")"
  case "$abi" in armeabi-v7a|arm64-v8a|x86_64) ;; *) exit 1 ;; esac
  for library in libclash.so librust_api.so; do
    if ! grep -Fxq "lib/$abi/$library" <<< "$entries"; then
      echo "$apk is missing lib/$abi/$library" >&2
      exit 1
    fi
  done
  temp="$(mktemp -d "$(dirname "$apk")/.sign-apk.XXXXXX")"
  trap 'rm -f "$temp/release.apk"; rmdir "$temp"' EXIT
  "$signer" sign --ks "$BFCLASH_ANDROID_KEYSTORE" \
    --ks-key-alias bfclash-release-v2 --ks-pass env:BFCLASH_ANDROID_KEYSTORE_PASSWORD \
    --lineage "$identity/release.lineage" --rotation-min-sdk-version 28 \
    --v1-signing-enabled false --v2-signing-enabled false \
    --v3-signing-enabled true --v4-signing-enabled false \
    --out "$temp/release.apk" "$apk"
  report="$("$signer" verify --print-certs "$temp/release.apk")"
  actual="$(awk -F ': ' '/^Signer #1 certificate SHA-256 digest:/ {print $2}' <<< "$report")"
  test "$actual" = "$expected"
  mv "$temp/release.apk" "$apk"
  rmdir "$temp"
  trap - EXIT
done
