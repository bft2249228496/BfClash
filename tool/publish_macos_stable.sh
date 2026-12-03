#!/usr/bin/env bash
set -euo pipefail

[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+\+[1-9][0-9]*$ ]]
tag="v${VERSION%%+*}"
base="BfClash-${VERSION%%+*}-macos-arm64"
archive="release/$base.zip"
feed_branch=macos-update-feed

case "${1:-}" in
  sign)
    (cd release && shasum -a 256 -c SHA256SUMS.txt)
    umask 077
    scratch="$(mktemp -d)"
    trap 'rm -rf "$scratch"' EXIT
    printf '%s\n' "$SPARKLE_PRIVATE_KEY" > "$scratch/key.pem"
    unset SPARKLE_PRIVATE_KEY
    openssl pkey -in "$scratch/key.pem" -pubout -outform DER -out "$scratch/public.der"
    public_key="$(tail -c 32 "$scratch/public.der" | openssl base64 -A)"
    python3 - "$archive" "$public_key" <<'PY'
import plistlib
import sys
from zipfile import ZipFile

archive, key = sys.argv[1:]
with ZipFile(archive) as update:
    metadata = plistlib.loads(update.read("BfClash.app/Contents/Info.plist"))
if metadata.get("SUPublicEDKey") != key:
    raise SystemExit("The Stable signing key does not match the key embedded in the app")
PY
    openssl pkeyutl -sign -rawin -inkey "$scratch/key.pem" -in "$archive" -out "$scratch/signature"
    openssl pkeyutl -verify -rawin -pubin -inkey "$scratch/public.der" -keyform DER \
      -in "$archive" -sigfile "$scratch/signature"
    signature="$(openssl base64 -A -in "$scratch/signature")"
    python3 tool/macos_appcast.py "$VERSION" "$archive" "$signature" > "$RUNNER_TEMP/stable.xml"
    ;;

  publish)
    test "$GITHUB_REF" = refs/heads/main
    git fetch --no-tags origin "refs/tags/$tag"
    test "$(git rev-parse 'FETCH_HEAD^{commit}')" = "$STABLE_SOURCE"
    test "$(gh api "repos/$GITHUB_REPOSITORY/releases/latest" --jq .tag_name)" = "$tag"
    test -s "$RUNNER_TEMP/stable.xml"
    (cd release && shasum -a 256 -c SHA256SUMS.txt)
    (cd release && shasum -a 256 "$base.dmg" "$base.zip" > SHA256SUMS-macos.txt)

    assets="$(gh api "repos/$GITHUB_REPOSITORY/releases/tags/$tag" --jq '.assets')"
    for file in "release/$base.dmg" "$archive" release/SHA256SUMS-macos.txt; do
      name="${file##*/}"
      digest="sha256:$(shasum -a 256 "$file" | cut -d ' ' -f 1)"
      existing="$(jq -c --arg name "$name" '.[] | select(.name == $name)' <<< "$assets")"
      if [[ -z "$existing" ]]; then
        gh release upload "$tag" "$file" --repo "$GITHUB_REPOSITORY"
      else
        test "$(jq -r '.digest' <<< "$existing")" = "$digest"
      fi
      actual="$(gh api "repos/$GITHUB_REPOSITORY/releases/tags/$tag" --jq \
        ".assets[] | select(.name == \"$name\" and .state == \"uploaded\") | .digest")"
      test "$actual" = "$digest"
    done

    test "$(gh api "repos/$GITHUB_REPOSITORY/releases/latest" --jq .tag_name)" = "$tag"
    feed_dir="$(mktemp -d)"
    git worktree add --detach "$feed_dir"
    trap 'git worktree remove --force "$feed_dir"' EXIT
    feed_ref="$(git ls-remote origin "refs/heads/$feed_branch")"
    if [[ -n "$feed_ref" ]]; then
      git -C "$feed_dir" fetch --no-tags origin "refs/heads/$feed_branch"
      git -C "$feed_dir" switch --detach FETCH_HEAD
    else
      git -C "$feed_dir" switch --orphan "$feed_branch"
    fi
    cp "$RUNNER_TEMP/stable.xml" "$feed_dir/stable.xml"
    git -C "$feed_dir" add stable.xml
    if ! git -C "$feed_dir" diff --cached --quiet; then
      git -C "$feed_dir" -c user.name='github-actions[bot]' \
        -c user.email='41898282+github-actions[bot]@users.noreply.github.com' \
        commit -m "Publish macOS Stable update feed for $tag"
      git -C "$feed_dir" push origin "HEAD:refs/heads/$feed_branch"
    fi
    ;;

  *)
    echo "Usage: $0 {sign|publish}" >&2
    exit 2
    ;;
esac
