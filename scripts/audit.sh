#!/usr/bin/env bash
set -euo pipefail
work="${1:?Path to cloned sources}"
phase="${2:-sources}"
out="${3:?Report directory}"
mkdir -p "$out"
report="$out/source-$phase.txt"
: > "$report"
# 'byte' alone is a programming term; only explicit branding/names are searched.
pattern='Byte[-_ ]?(Ultra|WRT)|26\.293\.13009|61e876e|github\.com/Byte[-_]'
for d in openwrt aw1000-feed nss-packages builder-reference; do
  printf '\n=== %s ===\n' "$d" >> "$report"
  git -C "$work/$d" log -1 --format='%H %s' >> "$report"
  git -C "$work/$d" remote get-url origin >> "$report"
  if git -C "$work/$d" grep -InEi "$pattern" -- . >> "$report"; then
    echo "Review explicit Byte/version match: $d" >&2
  else
    code=$?; [[ "$code" -eq 1 ]] || exit "$code"
  fi
done
if [[ "$phase" == prepared ]]; then
  cp "$work/openwrt/feeds.conf" "$out/feeds.conf"
  cp "$work/openwrt/.config" "$out/firmware.config"
  for d in "$work/openwrt/feeds/"*; do
    [[ -d "$d/.git" ]] || continue
    printf '\n=== feed %s ===\n' "$(basename "$d")" >> "$report"
    git -C "$d" log -1 --format='%H %s' >> "$report"
    git -C "$d" remote get-url origin >> "$report"
    if git -C "$d" grep -InEi "$pattern" -- . >> "$report"; then
      echo "Review explicit Byte/version match: $d" >&2
    else
      code=$?; [[ "$code" -eq 1 ]] || exit "$code"
    fi
  done
  # Report changes, do not use the upstream checkout as a mutable cache.
  git -C "$work/openwrt" diff --stat >> "$report"
fi
