#!/usr/bin/env bash
set -euo pipefail
work="${1:?Cloned sources}"
out="${2:?Output directory}"
bin="$work/openwrt/bin/targets/qualcommax/ipq807x"
mkdir -p "$out"
shopt -s nullglob
for suffix in initramfs-uImage.itb squashfs-sysupgrade.bin squashfs-factory.ubi .manifest; do
  files=("$bin"/*arcadyan_aw1000*"$suffix")
  [[ ${#files[@]} -eq 1 ]] || { echo "Expected exactly one AW1000 $suffix" >&2; exit 1; }
  cp "${files[0]}" "$out/"
done
manifest=("$out"/*.manifest)
for name in $(cat "$work/openwrt/hornet-mods/names") luci-theme-carbon luci-theme-footstrap tailscale; do
  grep -Eq "^$name([[:space:]]|$)" "${manifest[0]}" || { echo "Package absent from image: $name" >&2; exit 1; }
done
if grep -Eq '^(adblock|luci-app-adblock|luci-app-tailscale-community|luci-app-tailscale)([[:space:]]|$)' "${manifest[0]}"; then
  echo 'Conflicting package found in image' >&2
  exit 1
fi
cp "$bin"/{config.buildinfo,feeds.buildinfo,version.buildinfo} "$out/"
for name in kmod-amneziawg amneziawg-tools luci-proto-amneziawg; do
  mapfile -t apks < <(find "$work/openwrt/bin" -type f -name "$name-*.apk")
  [[ ${#apks[@]} -eq 1 ]] || { echo "Expected one optional $name APK" >&2; exit 1; }
  cp "${apks[0]}" "$out/"
done
(cd "$out" && sha256sum -- * > SHA256SUMS && sha256sum -c SHA256SUMS)
