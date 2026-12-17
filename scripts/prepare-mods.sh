#!/usr/bin/env bash
set -euo pipefail
project="$(cd "$(dirname "$0")/.." && pwd)"
work="${1:?Path to cloned sources}"
report="${2:?Path to audit directory}"
mods="$work/openwrt/hornet-mods"
mkdir -p "$mods/verified" "$mods/signed" "$report/mods"
: > "$mods/names"
docker pull alpine:3.23
docker image inspect alpine:3.23 --format '{{json .RepoDigests}}' > "$report/mods/apk-tool-image.txt"
while read -r name version sha url; do
  [[ -z "$name" || "$name" == \#* ]] && continue
  file="$mods/verified/$name-$version.apk"
  curl --proto '=https' --tlsv1.2 --fail --location --show-error --silent --retry 3 "$url" -o "$file"
  printf '%s  %s\n' "$sha" "$file" | sha256sum -c -
  docker run --rm --user "$(id -u):$(id -g)" -v "$mods/verified:/in:ro" alpine:3.23 \
    apk adbdump --allow-untrusted --format json "/in/$(basename "$file")" \
    > "$report/mods/$name.json"
  actual="$(python3 - "$report/mods/$name.json" "$name" "$version" <<'PY'
import json, re, sys
j=json.load(open(sys.argv[1]))
info=j["info"]
name=info["name"]
assert re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9+_.-]*",name)
assert name.lower()==sys.argv[2].lower(), (name,sys.argv[2])
assert info["version"]==sys.argv[3], info
assert info["arch"] in ("all","noarch"), info
print(name)
PY
)"
  if [[ "$actual" != "$name" ]]; then
    mv "$file" "$mods/verified/$actual-$version.apk"
  fi
  # Extract only into a temporary per-package directory; never execute / install scripts.
  payload="$(mktemp -d)"
  docker run --rm --user "$(id -u):$(id -g)" -v "$mods/verified:/in:ro" -v "$payload:/out" alpine:3.23 \
    apk extract --allow-untrusted --destination /out "/in/$actual-$version.apk"
  (cd "$payload" && find . -printf '%P %y\n' | LC_ALL=C sort) > "$report/mods/$name-files.txt"
  grep -RIlE 'Byte[-_ ]?(Ultra|WRT)|26\.293\.13009|61e876e|github\.com/Byte[-_]' "$payload" \
    | sed "s|$payload/||" > "$report/mods/$name-payload-matches.txt" || true
  rm -rf "$payload"
  printf '%s\n' "$actual" >> "$mods/names"
done < "$project/config/mods.tsv"
test "$(wc -l < "$mods/names")" -eq 2
(cd "$mods/verified" && sha256sum -- *.apk) > "$report/mods/verified-sha256sums"
grep -Ein 'Byte[-_ ]?(Ultra|WRT)|26\.293\.13009|61e876e|github\.com/Byte[-_]' "$report/mods/"*.json > "$report/mods/branding-matches.txt" || true
