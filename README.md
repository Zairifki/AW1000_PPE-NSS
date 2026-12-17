# HornetWRT PPE-NSS

**Projek firmware Arcadyan AW1000 — Rifki.** Repositori ini berasingan daripada HornetWRT Gen1 dan Hornet Theme.

> Status: konfigurasi calon pembangunan. Belum dikompilasi, belum disahkan pada router dan belum diterbitkan sebagai release. Jangan flash binaan yang belum disahkan.

## Konfigurasi

- OpenWrt PPE-NSS / `qualcommax/ipq807x` / Arcadyan AW1000, NSS firmware 12.5 (stack PPE + nss-wifi-drv, bukan ECM vendor lama).
- Carbon sebagai tema lalai; Footstrap dan Bootstrap turut disertakan. Footstrap File Manager, dashboard modem, SMS, band/cell lock, LED, VoLTE/RJ11 dikekalkan daripada aw1000-feed.
- Hostname: `HornetWRT`; nama firmware: `HornetWRT PPE-NSS`; developer/maintainer: **Rifki**. Pengeluar perkakasan tetap Arcadyan.
- Wi-Fi MY (Malaysia): `HornetWrt_5GHz` dan `HornetWrt_2.4GHz`, WPA2-PSK, kata laluan lalai `password`. Tukar kata laluan Wi-Fi dan root selepas pemasangan. SSH kosong tidak dibenarkan; tetapan pengguna sedia ada tidak ditimpa dengan sengaja.
- CPU governor `performance` pada policy yang menyokongnya, setiap boot; thermal protection kekal.
- Adblock-mod 4.4.2-r7 dan Tailscale-mod 1.0.0-r1, APK sumber dipin dengan SHA-256. Adblock asal dan UI Tailscale asal tidak dipilih; daemon Tailscale dikekalkan. Metadata, dependencies dan konflik masih perlu disahkan melalui workflow prepare dan manifest binaan.

## Workflow manual (belum dijalankan)

1. **Actions → HornetWRT PPE-NSS manual preparation and build → Run workflow**.
2. Pilih `prepare` untuk audit feed, checksum APK, perubahan sumber, dan `make defconfig`; tiada kompilasi firmware. Jangan teruskan jika audit atau defconfig gagal.
3. Semak artifact `hornet-ppe-audit`. Selepas persetujuan berasingan, pilih `build` dan masukkan `BUILD_AW1000` untuk kompilasi sebenar.
4. Calon initramfs, factory, sysupgrade, manifest, maklumat sumber dan checksum disimpan sebagai artifact. Tiada auto-publish atau auto-flash. Jangan gunakan kmod luar daripada kernel/ABI sepadan.

Tiada trigger push, PR atau jadual. Setiap kali bermula daripada checkout bersih; tiada cache silang projek. Catatan ujian dan had dalam [docs/AUDIT.md](docs/AUDIT.md).

## Sumber dan lesen

- [OpenWrt PPE-NSS](https://github.com/JuliusBairaktaris/openwrt-ppe-nss), [NSS packages](https://github.com/JuliusBairaktaris/nss-packages), [Qualcommax builder](https://github.com/JuliusBairaktaris/Qualcommax_NSS_Builder).
- [aw1000-feed](https://github.com/Zairifki/aw1000-feed), fork daripada [XT-Martinez/aw1000-feed](https://github.com/XT-Martinez/aw1000-feed). Driver serta modem UI mengekalkan kredit asal.
- [Carbon](https://github.com/mrjoechen/luci-theme-carbon), [Footstrap](https://github.com/VizzleTF/luci-theme-footstrap), dan pakej asal daripada feed yang disenaraikan dalam `config/extra-feeds.lock`.
- [Adblock-mod](https://github.com/Zairifki/Adblock-mod), [Tailscale-mod](https://github.com/Zairifki/Tailscale-mod).
- Semua lesen pihak ketiga kekal berkuat kuasa; tiada penukaran pengarang upstream. Mod binary mesti mempunyai sumber dan notis lesen yang diperlukan sebelum pengedaran firmware.
