# Audit pra-kompilasi — 17 Disember 2026

## Keputusan yang boleh disahkan sekarang

Sumber langsung dan pin disemak melalui GitHub. Repositori ini adalah binaan baharu, bukan fork HornetWRT Gen1 lama. Fail konfigurasi `aw1000-feed` menunjukkan feed asal menggunakan cabang PPE-NSS JuliusBairaktaris, LuCI fork Julius, Footstrap, sms-tool 4IceG, awvoice Pr0Luci, AmneziaWG 2Grey, dan sumber modem Quectel/QModem serta xhikarishii seperti dinyatakan dalam README feed. Tiada nama Byte atau URL Byte yang dikenal pasti pada senarai feed langsung dan fail konfigurasi/branding yang diperiksa. Ini **bukan** bukti bahawa tiada hubungan transitif, commit sejarah, kod vendored atau aset Byte.

| Komponen | Sumber terkunci |
|---|---|
| OpenWrt PPE-NSS | `618dace8e8c48f0ffbc206ba30a314d2915bc13d` |
| aw1000-feed | `0dacd1ceb21d2005d79de6b4df10ee4108872f20` |
| NSS feed | `1f60d7e9409930bbd298eae1831c5b76d21eb1d2` |
| Builder | `f318bbf6fe7d0942cc9d42cbeef0fbd4e4757d99` |
| Carbon | `4e89827f5a4bb8cd28951105286149c4ae5380f3` |
| LuCI | `9c746a7ba8f2e8f0624a70d125a81279ed714813` (JuliusBairaktaris fork) |

Dua pin Footstrap asal dalam aw1000-feed tidak boleh dicapai (GitHub API 404). Untuk mengelakkan pin yang gagal dimuat turun, calon ini menggunakan HEAD main yang telah disemak: Footstrap `fa481c3ef698dad754fff26df00177ccb0795c92` dan Footstrap Files `8b63fd83313e5b5baf2ac96ac8e69fdb6ddac84d`. Makefile kedua-duanya tersedia; Footstrap Files menyatakan ia berjalan dengan sebarang tema dan memerlukan luci-base serta cgi-io. Keserasian versi baharu masih perlu diuji.

Semua feed sumber terus dipin dengan Git commit, termasuk mirror rasmi OpenWrt packages, routing, telephony dan video. Mod APK dipin dengan versi serta checksum dari Release GitHub; **belum dimuat turun atau diperiksa dalam workflow ini**. Persekitaran container builder/alpine menggunakan tag dan workflow merekod digest sebenar; tag container belum dikunci dengan digest.

Asas OpenWrt pin menyatakan `KERNEL_PATCHVER:=7.3` dalam target qualcommax; aw1000-feed lebih lama, jadi aplikasi patch, perubahan driver, simbol Kconfig, versi LuCI/AWVoice, kebergantungan dan keserasian ABI mesti diuji. Firmware belum dibina. Tidak boleh menyimpulkan kernel boot berjaya.

## Langkah audit yang sengaja belum dijalankan

- Fresh worktree, `git grep` bagi ByteWRT/Byte-Ultra, versi 26.293.13009 dan SHA 61e876e di checkout asas dan feed dipasang. Rekod commit, remote dan padanan; semak padanan secara manual. Audit sejarah commit dan transitive source download masih berasingan.
- Muat turun APK dengan HTTPS dan SHA-256 terkunci, dump metadata tanpa menjalankan skrip pakej, semak nama, versi, seni bina; salinan dalam rootfs diindeks oleh OpenWrt, ditandatangani dengan kunci binaan jika konfigurasi menuntut tandatangan. Periksa kod dan lesen skrip pakej, dependencies sebenar, konflik dan payload sebelum binaan/distribusi.
- `make defconfig` memeriksa pemilihan modem, CPU/network stack, tema dan pakej konflik. Gagal jika patch atau simbol wajib tidak tersedia. Tiada cache lama/CCACHE atau restore artifact dari projek lain.
- Builder overlay asal membenarkan SSH dengan kata laluan kosong; projek ini menukarnya kepada `PermitEmptyPasswords no`. Default Wi-Fi yang pengguna pilih diketahui umum: wajib tukar selepas akses pertama; jangan dedahkan LuCI/SSH ke WAN.
- URL repo pakej lalai OpenWrt perlu disemak selepas kompilasi; jangan campur kernel package rasmi snapshot dengan ABI PPE-NSS ini. Tiada repo paket custom yang diterbitkan sekarang.
- Rangka kerja uji actual modem, NSS, firewall, VoLTE, WPA2, Carbon/Footstrap, CPU temperature, boot initramfs, keserasian partition dan sysupgrade/rollback sebelum flash. Factory hanya selepas sahkan prosedur peranti yang tepat.
- Semua notis dan source bersesuaian dengan lesen perlu tersedia sebelum release.

## Keputusan reka bentuk

Gunakan pin PPE-NSS semasa yang telah dikenal pasti, bukan firmware Gen1 lama. Pilih dua tema, tambah tema Bootstrap sandaran, simpan dashboard aw1000. Tailscale-mod hanya addon UI: daemon asal diperlukan. Matikan `ALL_NONSHARED` dan CCACHE untuk mengurangkan keluasan binaan dan mengelakkan cache lama. Tiada skrip auto-publish/auto-flash. Syarat mode build dan pengesahan sengaja menghalang kompilasi tersalah mula.

## Semakan statik yang telah dibuat

- URL dan commit GitHub sumber langsung dikenal pasti; dua pin Footstrap yang tidak dapat dicapai diganti dengan commit yang boleh dibaca.
- Syntax check semua skrip shell, Python parsing, YAML parsing dan ujian `tests/static.sh` lulus.
- `scripts/prepare.py` diuji terhadap salinan fail teks dari commit upstream terkunci, termasuk perubahan pakej, board Wi-Fi, tema, hostname dan SSH. Tiada pengkompilasi firmware, container, muat turun APK, `make defconfig` atau GitHub Actions dijalankan.
