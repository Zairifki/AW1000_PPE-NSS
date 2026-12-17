#!/usr/bin/env bash
set -euo pipefail
project="$(cd "$(dirname "$0")/.." && pwd)"
work="${1:?Pass a new empty working directory}"
mkdir -p "$work"
work="$(cd "$work" && pwd)"
if [[ -n "$(find "$work" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
  echo "Refusing to reuse a nonempty build tree: $work" >&2
  exit 1
fi
while read -r name repo sha; do
  [[ -z "$name" || "$name" == \#* ]] && continue
  [[ "$sha" =~ ^[0-9a-f]{40}$ ]] || exit 1
  git init -q "$work/$name"
  git -C "$work/$name" remote add origin "$repo"
  git -C "$work/$name" fetch --depth=1 origin "$sha"
  git -C "$work/$name" checkout --detach FETCH_HEAD
  [[ "$(git -C "$work/$name" rev-parse HEAD)" == "$sha" ]]
done < "$project/config/sources.tsv"
