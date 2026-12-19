#!/bin/sh
# Update Casks/creality-scan.rb to the latest macOS release listed on
# https://www.creality.com/download (version + CDN url hash + sha256).
# Usage: bump-creality-scan.sh [path/to/creality-scan.rb]
# Works in CI (Linux) and on macOS. Needs curl and python3.
# Creality has no API, so this scrapes the page; it fails loudly (and changes
# nothing) if the page no longer yields a valid pkg URL.
set -eu
cask=${1:-"$(cd "$(dirname "$0")/.." && pwd)/Casks/creality-scan.rb"}
page_url=https://www.creality.com/download

page=$(mktemp)
tmp=$(mktemp)
trap 'rm -f "$page" "$tmp"' EXIT
curl -fsSL --retry 4 --retry-delay 15 --retry-all-errors --connect-timeout 30 --max-time 1200 -A "Mozilla/5.0" -o "$page" "$page_url"

# Highest CrealityScan_mac_<ver>.pkg on the page -> "<ver> <hash>"
found=$(python3 -I - "$page" <<'PY'
import re, sys
s = open(sys.argv[1], encoding="utf-8", errors="replace").read()
pat = r'https://file2-cdn\.creality\.com/file/([0-9a-f]{32})/CrealityScan_mac_(\d+(?:\.\d+)+)\.pkg'
best = max(re.findall(pat, s), key=lambda m: tuple(map(int, m[1].split("."))), default=None)
if best:
    print(best[1], best[0])
PY
)
if [ -z "$found" ]; then
  echo "could not find a CrealityScan_mac_*.pkg URL on $page_url" >&2
  exit 1
fi
new=${found% *}
hash=${found#* }
cur=$(sed -n 's/^  version "\(.*\)"/\1/p' "$cask")

if [ "$new" = "$cur" ]; then
  echo "creality-scan already at $cur"
  exit 0
fi

url="https://file2-cdn.creality.com/file/$hash/CrealityScan_mac_$new.pkg"
curl -fsSL --retry 4 --retry-delay 15 --retry-all-errors --connect-timeout 30 --max-time 1200 -o "$tmp" "$url"
if command -v sha256sum >/dev/null 2>&1; then
  sha=$(sha256sum "$tmp" | cut -d' ' -f1)
else
  sha=$(shasum -a 256 "$tmp" | cut -d' ' -f1)
fi

python3 -I - "$cask" "$new" "$sha" "$hash" <<'PY'
import re, sys
path, ver, sha, h = sys.argv[1:]
s = open(path).read()
s = re.sub(r'^  version ".*"$', f'  version "{ver}"', s, count=1, flags=re.M)
s = re.sub(r'^  sha256 ".*"$', f'  sha256 "{sha}"', s, count=1, flags=re.M)
s = re.sub(r'(^  url "https://file2-cdn\.creality\.com/file/)[0-9a-f]{32}(/)', rf'\g<1>{h}\g<2>', s, count=1, flags=re.M)
open(path, "w").write(s)
PY
echo "creality-scan bumped $cur -> $new"
