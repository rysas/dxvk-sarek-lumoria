#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
cd "$root"
if [[ ! -e dxvk-sarek/.git ]]; then
  git submodule update --init --quiet --filter=tree:0 dxvk-sarek >&2
fi
git -C dxvk-sarek fetch --quiet --tags origin
latest=$(curl -fsSL https://api.github.com/repos/pythonlover02/DXVK-Sarek/releases/latest \
  | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -1 || true)
if [[ -z $latest ]]; then
  latest=$(git -C dxvk-sarek tag -l 'v*' | grep -E '^v[0-9]+\.[0-9]+(\.[0-9]+)?$' | sort -V | tail -1)
  echo "Couldn't read DXVK-Sarek's latest release from GitHub, using the newest tag $latest" >&2
fi
tag=${1:-$latest}
current=$(git -C dxvk-sarek describe --tags --exact-match HEAD 2>/dev/null || true)
git -C dxvk-sarek checkout -q "$tag"
git add dxvk-sarek
if [[ $tag != "$current" ]]; then
  echo 1 > REVISION
fi
git add REVISION
./build.sh prepare
echo "dxvk-sarek is at $tag. Commit, then tag $(./build.sh name) to release."
