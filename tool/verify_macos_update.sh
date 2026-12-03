#!/usr/bin/env bash
set -euo pipefail

sparkle="$1"
version="$2"
source_archive="$3"
build="${version#*+}"
[[ "$build" =~ ^[1-9][0-9]+$ ]]
old_build="$((build - 1))"
openssl="$(brew --prefix openssl@3)/bin/openssl"
scratch="$(mktemp -d)"
server_pid=""
trap 'if [[ -n "$server_pid" ]]; then kill "$server_pid" 2>/dev/null || true; fi; rm -rf "$scratch"' EXIT
stage="$scratch/stage"
installed="$scratch/installed"
feed="$scratch/feed"
mkdir -p "$stage" "$installed" "$feed"

"$openssl" genpkey -algorithm Ed25519 -out "$scratch/signer.pem"
public_key="$("$openssl" pkey -in "$scratch/signer.pem" -pubout -outform DER | tail -c 32 | base64)"
ditto -x -k --sequesterRsrc "$source_archive" "$stage"
candidate="$stage/BfClash Beta.app"
app="$installed/BfClash Beta.app"
/usr/libexec/PlistBuddy -c "Set :SUPublicEDKey $public_key" "$candidate/Contents/Info.plist"
codesign --sign - --force --preserve-metadata=entitlements "$candidate"
codesign --verify --deep --strict "$candidate"

ditto "$candidate" "$app"
plist="$app/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $old_build" "$plist"
codesign --sign - --force --preserve-metadata=entitlements "$app"
codesign --verify --deep --strict "$app"

archive="$feed/$(basename "$source_archive")"
ditto -c -k --sequesterRsrc --keepParent "$candidate" "$archive"
signature="$("$openssl" pkeyutl -sign -rawin -inkey "$scratch/signer.pem" -in "$archive" | base64)"
invalid_signature="$(head -c 64 /dev/zero | base64)"
port=18791
base_url="http://localhost:$port"
render_feed() {
  python3 tool/macos_appcast.py "$version" "$archive" "$1" |
    sed "s|https://github.com/bft2249228496/BfClash/releases/download/v[^/]*/|$base_url/|" > "$feed/$2"
}
render_feed "$signature" correct.xml
render_feed "$invalid_signature" rejected.xml

python3 -m http.server "$port" --bind localhost --directory "$feed" > "$scratch/server.log" 2>&1 &
server_pid=$!
for attempt in {1..20}; do
  if curl --noproxy '*' --fail --silent "$base_url/correct.xml" > /dev/null; then
    break
  fi
  sleep 1
done
curl --noproxy '*' --fail --silent "$base_url/correct.xml" > /dev/null

domain=com.bfclash.client.beta
data="$HOME/Library/Application Support/$domain"
mkdir -p "$data"
printf 'upgrade-preserve-fixture\n' > "$data/upgrade-ci-marker"
defaults write "$domain" upgrade-ci-marker -string 'upgrade-preserve-fixture'
options=(--user-agent-name BfClash-CI --verbose)
"$sparkle" "$app" "${options[@]}" --probe --feed-url "$base_url/correct.xml"
if "$sparkle" "$app" "${options[@]}" --check-immediately \
    --feed-url "$base_url/rejected.xml" > "$scratch/rejected.log" 2>&1; then
  echo 'Sparkle accepted an archive with an invalid signature.'
  exit 1
fi
cat "$scratch/rejected.log"
grep -q 'GET /rejected.xml .* 200' "$scratch/server.log"
grep -q "GET /$(basename "$archive") .* 200" "$scratch/server.log"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$plist")" = "$old_build"
"$sparkle" "$app" "${options[@]}" --check-immediately --feed-url "$base_url/correct.xml"
test "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "$plist")" = "$build"
codesign --verify --deep --strict "$app"
test "$(cat "$data/upgrade-ci-marker")" = 'upgrade-preserve-fixture'
test "$(defaults read "$domain" upgrade-ci-marker)" = 'upgrade-preserve-fixture'
echo 'Sparkle installed the signed build after rejecting the invalid signature, with app data intact.'
