# 21. Verifikasi final aplikasi — 25 Nov 2026

## 21.1 Tujuan dan ruang lingkup

Mengonfirmasi bahwa APK release terakhir masih berjalan dengan baik setelah seluruh perbaikan (Fase 3–7, P0-A, P1, P0-C) dan koreksi dokumentasi. Ini adalah **verifikasi akhir internal**, bukan deploy, rilis toko, atau persetujuan produksi.

## 21.2 Artefak dan batasan

| Item | Nilai |
|---|---|
| Artefak yang diuji | `build/app/outputs/flutter-apk/app-release.apk` |
| Asal artefak | Build P0-C dengan penandatanganan environment variable; `app-release-p0c-env-verify.apk`, **71.725.565 byte** |
| Konfigurasi define | Dummy verifikasi (`FORCE_DEMO=false`, endpoint invalid); nilai tidak dicetak/disalin |
| Signature | `apksigner verify -v`: `Verifies`, v2 `true`, 1 signer |
| Izin rilis | `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` (bukti P0-A) |

**Batasan penting:** password keystore tidak lagi tersedia di repositori, sehingga build release baru dengan konfigurasi staging memerlukan kredensial dari secret manager pengguna. Smoke final ini memakai artefak tersigned yang sudah ada; jalur bahagia dengan data staging nyata tetap mengacu ke bukti [`17-p0a-smoke-evidence.md`](17-p0a-smoke-evidence.md) dan [`18-p1-stability-evidence.md`](18-p1-stability-evidence.md). Data `Pulau Pinang` yang tampil saat smoke final berasal dari cache Drift perangkat hasil sesi staging sebelumnya, bukan dari endpoint dummy.

## 21.3 Lingkungan uji

| Item | Nilai |
|---|---|
| Emulator | AVD `Pixel_7`, serial `emulator-5554` |
| Android | `sys.boot_completed=1`, `ro.build.version.release=17` |
| Aksesibilitas | TalkBack `com.google.android.marvin.talkback/com.google.android.marvin.talkback.TalkBackService`, `font_scale=2.0` |
| Prosedur | `adb install -r`; `logcat -c`; `am force-stop`; `am start`; navigasi 4 tab via `input tap`; `uiautomator dump` + `screencap`; `logcat -d` |
| PID aplikasi | `9409` |

## 21.4 Hasil

| Pemeriksaan | Hasil | Status |
|---|---|---|
| Instalasi | `Performing Streamed Install` → `Success` | Lulus |
| Empat tab | `Jelajah`, `Rencana`, `Peta`, `Profil` muncul sebagai `Tab 1 of 4` … `Tab 4 of 4` | Lulus |
| TalkBack + `font_scale=2.0` | Semua tab terdeteksi dan dapat ditekan | Lulus |
| Banner demo | `MODE DEMO` tidak muncul (`FORCE_DEMO=false`) | Lulus |
| Jelajah | 3 destinasi, kategori `pantai`, kartu `Pulau Pinang 2.628, 96.155`, status `Online · Sinkron 21/11 07:00 · Menyinkronkan...` | Lulus |
| Rencana | `1 hari`, `3 kandidat`, `4 stop`, `08:00`–`17:00`, tombol `Susun rencana` | Lulus |
| Peta | Waypoint `Pulau Pinang`, tombol `Posisi saya`, `Reset`, `Unduh`; `Posisi belum tersedia.` karena emulator tanpa fix GPS | Lulus dengan catatan |
| Profil | `480 menit`, lima minat, `PIN belum diset`, tombol `Set PIN` | Lulus |
| Sanitasi error | Status sinkron menampilkan teks aman; tidak ada exception mentah di layar | Lulus |
| Logcat | 6.950 baris total; 92 baris terpilih; `E/flutter=0`, `FATAL EXCEPTION=0`, `Force finishing=0` | Lulus |
| Audit isi logcat | Tidak ada pola URL, JWT, `sb_`, `api_key`, `password`, `token=`, atau `pin=` pada file bukti | Lulus |

Kosakata pada Peta masih berbunyi `Cache peta: unduh region demo (maks. 5.000 tile)` walaupun bounds kini berasal dari destinasi aktif. Ini adalah temuan F-07 di [`20-prd-srs-validation.md`](20-prd-srs-validation.md) dan belum diubah.

## 21.5 Verifikasi statik

| Perintah | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | 0 file berubah |
| `flutter analyze` | No issues found! |
| `flutter test --reporter compact` | **77 passed, 0 failed** |

## 21.6 Kesimpulan

Aplikasi **berjalan dengan baik pada cakupan yang diuji**: APK release terpasang, empat tab tetap fungsional dengan TalkBack dan teks besar, tidak ada error Flutter/FATAL, dan pesan kegagalan jaringan tetap aman. Status aplikasi **belum production ready** karena pekerjaan terbuka yang tercatat di [`20-prd-srs-validation.md`](20-prd-srs-validation.md): kosakata UI peta, cold start/render offline penuh, lifecycle/process-death, privasi/konsent, dan review pembimbing.

Tidak ada deploy, migrasi produksi, rotasi kunci, unggah toko, atau nilai `config.staging.json` yang ditampilkan/dicatat.

## 21.7 File bukti

| File | Isi |
|---|---|
| `docs/evidence/final_jelajah.png` | Screenshot tab Jelajah |
| `docs/evidence/final_rencana.png` | Screenshot tab Rencana |
| `docs/evidence/final_peta.png` | Screenshot tab Peta |
| `docs/evidence/final_profil.png` | Screenshot tab Profil |
| `docs/evidence/final_window_*.xml` | UI dump keempat tab |
| `docs/evidence/final_logcat_safe.txt` | Logcat aplikasi yang difilter dan disanitasi |
