#!/usr/bin/env bash
set -euo pipefail
project="$(cd "$(dirname "$0")/.." && pwd)"
work="${1:?Fresh work directory}"
report="${2:?Audit report directory}"
mkdir -p "$report"
bash "$project/scripts/clone-sources.sh" "$work"
bash "$project/scripts/audit.sh" "$work" sources "$report"
python3 "$project/scripts/prepare.py" "$work"
bash "$project/scripts/prepare-mods.sh" "$work" "$report"
image=ghcr.io/openwrt/buildbot/buildworker-v3.11.8:latest
docker pull "$image"
docker image inspect "$image" --format '{{json .RepoDigests}}' > "$report/builder-image.txt"
bash "$project/scripts/container.sh" "$work" /work/aw1000-feed/build/inside.sh prepare
bash "$project/scripts/check-config.sh" "$work/openwrt/.config"
# Add runtime CPU policy; automatic start is handled by OpenWrt rootfs setup.
cp -a "$project/overlay/." "$work/openwrt/files/"
chmod 755 "$work/openwrt/files/etc/init.d/hornet-performance"
# Avoid installer that automatically flashes upstream firmware.
find "$work/openwrt/files" -name '*ppe-update*' -print > "$report/unwanted-updaters.txt"
test ! -s "$report/unwanted-updaters.txt"
bash "$project/scripts/audit.sh" "$work" prepared "$report"
