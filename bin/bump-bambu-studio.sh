#!/bin/sh
# Update Casks/bambu-studio.rb to the latest upstream release
# (version "<ver>,<build timestamp>" + sha256 of the macOS dmg).
# Usage: bump-bambu-studio.sh [path/to/bambu-studio.rb]
# Env: GH_TOKEN (optional, avoids API rate limits);
#      BAMBU_RELEASE_JSON=<file> to use a saved releases/latest response (testing).
# Works in CI (Linux) and on macOS. Needs curl and python3.
# Fails loudly, changing nothing, if the dmg asset name no longer matches
# Bambu_Studio_v<ver>-<timestamp>.dmg (that is what the cask's url expects).
set -eu
cask=${1:-"$(cd "$(dirname "$0")/.." && pwd)/Casks/bambu-studio.rb"}
repo=bambulab/BambuStudio

json=$(mktemp)
tmp=$(mktemp)
trap 'rm -f "$json" "$tmp"' EXIT
if [ -n "${BAMBU_RELEASE_JSON:-}" ]; then
  cp "$BAMBU_RELEASE_JSON" "$json"
elif [ -n "${GH_TOKEN:-}" ]; then
  curl -fsSL --retry 4 --retry-delay 15 --retry-all-errors --connect-timeout 30 --max-time 1200 -H "Authorization: Bearer $GH_TOKEN" -o "$json" "https://api.github.com/repos/$repo/releases/latest"
else
  curl -fsSL --retry 4 --retry-delay 15 --retry-all-errors --connect-timeout 30 --max-time 1200 -o "$json" "https://api.github.com/repos/$repo/releases/latest"
fi

found=$(python3 -I - "$json" <<'PY'
import json, re, sys
rel = json.load(open(sys.argv[1]))
tag = rel.get("tag_name", "")
pat = re.compile(r'^Bambu_Studio_v(\d+(?:\.\d+)+)-(\d+)\.dmg$')
hits = [m.groups() for a in rel.get("assets", []) if (m := pat.match(a.get("name", "")))]
if len(hits) == 1 and tag == "v" + hits[0][0]:
    print(hits[0][0] + "," + hits[0][1])
PY
)
if [ -z "$found" ]; then
  echo "no single Bambu_Studio_v<ver>-<timestamp>.dmg asset matching the release tag; asset naming may have changed" >&2
  exit 1
fi
new=$found
cur=$(sed -n 's/^  version "\(.*\)"/\1/p' "$cask")

if [ "$new" = "$cur" ]; then
  echo "bambu-studio already at $cur"
  exit 0
fi

ver=${new%,*}
ts=${new#*,}
curl -fsSL --retry 4 --retry-delay 15 --retry-all-errors --connect-timeout 30 --max-time 1200 -o "$tmp" "https://github.com/$repo/releases/download/v$ver/Bambu_Studio_v$ver-$ts.dmg"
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
echo "bambu-studio bumped $cur -> $new"
