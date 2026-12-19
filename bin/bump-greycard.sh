#!/bin/sh
# Update Casks/greycard.rb to the latest upstream release (version + sha256).
# Usage: bump-greycard.sh [path/to/greycard.rb]
# Set GREYCARD_VERSION=x.y.z to force a specific version.
# Works in CI (Linux) and on macOS. Needs curl and python3.
set -eu
cask=${1:-"$(cd "$(dirname "$0")/.." && pwd)/Casks/greycard.rb"}
repo=jessolmstead/greycard

# Follow the /releases/latest redirect to get the tag (no API token needed).
if [ -n "${GREYCARD_VERSION:-}" ]; then
  new=$GREYCARD_VERSION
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
  echo "greycard already at $cur"
  exit 0
fi

url="https://github.com/$repo/releases/download/v$new/greycard-$new-aarch64-macos.tar.gz"
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
curl -fsSL --retry 4 --retry-delay 15 --retry-all-errors --connect-timeout 30 --max-time 1200 -o "$tmp" "$url"
if command -v sha256sum >/dev/null 2>&1; then
  sha=$(sha256sum "$tmp" | cut -d' ' -f1)
else
  sha=$(shasum -a 256 "$tmp" | cut -d' ' -f1)
fi

python3 -I - "$cask" "$new" "$sha" <<'PY'
import re, sys
path, ver, sha = sys.argv[1:]
s = open(path).read()
s = re.sub(r'^  version ".*"$', f'  version "{ver}"', s, count=1, flags=re.M)
s = re.sub(r'^  sha256 ".*"$', f'  sha256 "{sha}"', s, count=1, flags=re.M)
open(path, "w").write(s)
PY
echo "greycard bumped $cur -> $new"
