#!/bin/sh
# Update Casks/rapidraw.rb to the latest upstream release (version + both sha256).
# Usage: bump-rapidraw.sh [path/to/rapidraw.rb]
# Set RAPIDRAW_VERSION=x.y.z to force a specific version.
# Works in CI (Linux) and on macOS. Needs curl and python3.
set -eu
cask=${1:-"$(cd "$(dirname "$0")/.." && pwd)/Casks/rapidraw.rb"}
repo=CyberTimon/RapidRAW

if [ -n "${RAPIDRAW_VERSION:-}" ]; then
  new=$RAPIDRAW_VERSION
else
  tag=$(curl -fsSL --retry 4 --retry-delay 15 --retry-all-errors --connect-timeout 30 --max-time 1200 -o /dev/null -w '%{url_effective}' "https://github.com/$repo/releases/latest")
  tag=${tag##*/}
  new=${tag#v}
fi
case $new in
  [0-9]*) ;;
  *) echo "could not determine latest version (got '$new')" >&2; exit 1 ;;
esac
cur=$(sed -n 's/^  version "\(.*\)"/\1/p' "$cask")

if [ "$new" = "$cur" ]; then
  echo "rapidraw already at $cur"
  exit 0
fi

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
hash_of() {
  curl -fsSL --retry 4 --retry-delay 15 --retry-all-errors --connect-timeout 30 --max-time 1200 -o "$tmp" "https://github.com/$repo/releases/download/v$new/02_RapidRAW_v${new}_$1.dmg"
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$tmp" | cut -d' ' -f1
  else
    shasum -a 256 "$tmp" | cut -d' ' -f1
  fi
}
arm=$(hash_of macos-15_aarch64)
intel=$(hash_of macos-15-intel_x64)

python3 -I - "$cask" "$new" "$arm" "$intel" <<'PY'
import re, sys
path, ver, arm, intel = sys.argv[1:]
s = open(path).read()
s = re.sub(r'^  version ".*"$', f'  version "{ver}"', s, count=1, flags=re.M)
s = re.sub(r'(^  sha256 arm:\s+")[0-9a-f]+(")', rf'\g<1>{arm}\g<2>', s, count=1, flags=re.M)
s = re.sub(r'(^         intel:\s+")[0-9a-f]+(")', rf'\g<1>{intel}\g<2>', s, count=1, flags=re.M)
open(path, "w").write(s)
PY
echo "rapidraw bumped $cur -> $new"
