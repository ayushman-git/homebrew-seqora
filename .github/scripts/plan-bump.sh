#!/usr/bin/env bash
# Decides whether the cask needs a new version, and checks that the DMG and
# AppImage it will point at are the ones the release recorded in SHA256SUMS.txt.
# Writes submit, version, sha256 (DMG) and linux_sha256 (AppImage) to $GITHUB_OUTPUT.
set -euo pipefail

BASE_URL=https://releases.seqora.dev
CASK_FILE=Casks/seqora.rb
OUTPUT=${GITHUB_OUTPUT:-/dev/stdout}

skip() {
  echo "$1"
  echo "submit=false" >> "$OUTPUT"
  exit 0
}

current=$(sed -nE 's/^  version "([^"]+)"$/\1/p' "$CASK_FILE")
[[ -n "$current" ]] || { echo "::error::Could not read the version from $CASK_FILE."; exit 1; }

version=${REQUESTED_VERSION:-}
version=${version#v}
if [[ -z "$version" ]]; then
  version=$(curl --fail --silent --show-error --location "$BASE_URL/channels/tester/latest.json" | jq -r '.version')
fi
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$ ]] || { echo "::error::'$version' is not a release version."; exit 1; }

if [[ "$version" == *-* ]]; then skip "$version is a prerelease; the cask tracks stable releases."; fi
if [[ "$version" == "$current" ]]; then skip "The cask is already at $version."; fi
newest=$(printf '%s\n%s\n' "$current" "$version" | sort -V | tail -n 1)
if [[ "$newest" != "$version" && "${ALLOW_DOWNGRADE:-false}" != true ]]; then
  skip "$version is older than the cask's $current."
fi

# The cask installs the universal DMG on macOS and the x86_64 AppImage on
# Linux, so the release must have both.
release="$BASE_URL/releases/$version"
sums=$(curl --fail --silent --show-error --location "$release/SHA256SUMS.txt")
checksum() {
  awk -v file="$1" '$2 == file || $2 == "*" file { print tolower($1) }' <<< "$sums"
}

download=$(mktemp)
trap 'rm -f "$download"' EXIT
verify() {
  local file=$1 expected actual
  expected=$(checksum "$file")
  [[ "$expected" =~ ^[0-9a-f]{64}$ ]] || { echo "::error::$release/SHA256SUMS.txt has no entry for $file." >&2; exit 1; }
  curl --fail --silent --show-error --location --output "$download" "$release/downloads/$file"
  actual=$(shasum -a 256 "$download" | cut -d ' ' -f 1)
  if [[ "$actual" != "$expected" ]]; then
    echo "::error::$file hashes to $actual, but SHA256SUMS.txt records $expected." >&2
    exit 1
  fi
  echo "$actual"
}
dmg_sha256=$(verify "Seqora_${version}_universal.dmg")
appimage_sha256=$(verify "Seqora_${version}_amd64.AppImage")

echo "Updating the cask from $current to $version (DMG $dmg_sha256, AppImage $appimage_sha256)."
{
  echo "submit=true"
  echo "version=$version"
  echo "sha256=$dmg_sha256"
  echo "linux_sha256=$appimage_sha256"
} >> "$OUTPUT"
