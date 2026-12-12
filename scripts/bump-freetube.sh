#!/usr/bin/env bash
# Point Casks/freetube.rb at the newest FreeTube release (FreeTube tags every release as a pre-release)
set -euo pipefail

cask="$(cd "$(dirname "$0")/.." && pwd)/Casks/freetube.rb"
api="repos/FreeTubeApp/FreeTube/releases?per_page=10"

release="$(gh api "$api" --jq '[.[] | select(.draft | not) | select(any(.assets[]; .name | test("mac-arm64\\.dmg$")))][0]')"
tag="$(jq -r .tag_name <<<"$release")"
latest="$(sed -E 's/^v//; s/-beta$//' <<<"$tag")"
current="$(sed -nE 's/^  version "([^"]+)"/\1/p' "$cask")"

if [[ "$latest" == "$current" ]]; then
  echo "FreeTube is already $current"
  exit 0
fi

sha_for() {
  local name="freetube-${latest}-beta-mac-$1.dmg" digest
  digest="$(jq -r --arg n "$name" '.assets[] | select(.name == $n) | .digest // empty' <<<"$release")"
  if [[ "$digest" == sha256:* ]]; then
    echo "${digest#sha256:}"
  else
    curl -fsSL "https://github.com/FreeTubeApp/FreeTube/releases/download/${tag}/${name}" | shasum -a 256 | cut -d' ' -f1
  fi
}

arm="$(sha_for arm64)"
intel="$(sha_for x64)"
[[ ${#arm} -eq 64 && ${#intel} -eq 64 ]] || { echo "Could not get checksums for $tag" >&2; exit 1; }

sed -i.bak -E \
  -e "s/^  version \"[^\"]+\"/  version \"${latest}\"/" \
  -e "s/(sha256 arm: +)\"[0-9a-f]{64}\"/\1\"${arm}\"/" \
  -e "s/(intel: +)\"[0-9a-f]{64}\"/\1\"${intel}\"/" \
  "$cask"
rm -f "$cask.bak"

echo "FreeTube $current -> $latest"
[[ -n "${GITHUB_OUTPUT:-}" ]] && echo "version=$latest" >>"$GITHUB_OUTPUT"
exit 0
