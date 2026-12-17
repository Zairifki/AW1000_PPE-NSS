#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
grep -q 'ucidef_set_country MY' config/wifi-board-defaults
grep -q 'ucidef_set_wireless 2g "HornetWrt_2.4GHz" "psk2"' config/wifi-board-defaults
grep -q 'ucidef_set_wireless 5g "HornetWrt_5GHz" "psk2"' config/wifi-board-defaults
for package in luci-theme-carbon luci-theme-footstrap luci-theme-bootstrap luci-app-footstrap-files tailscale; do
  grep -qx "CONFIG_PACKAGE_$package=y" config/hornet.config
done
for package in adblock luci-app-adblock luci-app-tailscale-community luci-app-tailscale; do
  grep -qx "CONFIG_PACKAGE_$package=n" config/hornet.config
done
grep -q 'workflow_dispatch:' .github/workflows/firmware.yml
if grep -qE '^  (push|pull_request|schedule):' .github/workflows/firmware.yml; then
  echo 'Unexpected automatic trigger' >&2
  exit 1
fi
grep -q 'test "\$CONFIRM" = BUILD_AW1000' .github/workflows/firmware.yml
test "$(grep -vcE '^#|^$' config/mods.tsv)" -eq 2
# No token, private Wi-Fi profile, or external cache.
grep -q 'CONFIG_CCACHE=n' config/hornet.config
echo "PASS: static project selections, known Wi-Fi defaults, manual-only workflow"
