#!/usr/bin/env bash
set -euo pipefail
config="${1:?Pass OpenWrt .config}"
for sym in TARGET_qualcommax_ipq807x_DEVICE_arcadyan_aw1000 USE_APK \
  PACKAGE_luci-theme-carbon PACKAGE_luci-theme-footstrap PACKAGE_luci-theme-bootstrap \
  PACKAGE_luci-app-footstrap-files PACKAGE_luci-mod-dashboard \
  PACKAGE_luci-app-aw1000-modem PACKAGE_aw1000-defaults \
  PACKAGE_kmod-qmi_wwan_q PACKAGE_quectel-cm PACKAGE_tailscale \
  PACKAGE_kmod-nss-wifi-drv PACKAGE_kmod-awvoice-fxs PACKAGE_awvoice-phoned; do
  grep -qx "CONFIG_${sym}=y" "$config" || { echo "Required selection missing: $sym" >&2; exit 1; }
done
for sym in PACKAGE_adblock PACKAGE_luci-app-adblock PACKAGE_luci-app-tailscale-community \
  PACKAGE_luci-app-tailscale PACKAGE_uqmi PACKAGE_kmod-usb-net-qmi-wwan; do
  if grep -qE "^CONFIG_${sym}=[ym]" "$config"; then
    echo "Conflicting package selected: $sym" >&2
    exit 1
  fi
done
grep -qx 'CONFIG_VERSION_DIST="HornetWRT PPE-NSS"' "$config"
