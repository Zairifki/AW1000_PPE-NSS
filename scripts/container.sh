#!/usr/bin/env bash
set -euo pipefail
project="$(cd "$(dirname "$0")/.." && pwd)"
work="${1:?Path to cloned sources}"
shift
image="${BUILDER_IMAGE:-ghcr.io/openwrt/buildbot/buildworker-v3.11.8:latest}"
docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp -e TERM=dumb \
  -v "$work/openwrt:/work/openwrt" \
  -v "$work/aw1000-feed:/work/aw1000-feed:ro" \
  -v "$work/nss-packages:/work/nss-packages:ro" \
  -v "$work/builder-reference:/work/builder-reference:ro" \
  -v "$project:/work/project:ro" \
  -w /work/openwrt --entrypoint /bin/bash "$image" "$@"
