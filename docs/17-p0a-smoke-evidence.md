# Bukti smoke test P0-A — 25 Nov 2026

## 1. Tujuan

Menguji APK release setelah perbaikan P0-A (izin manifest rilis, guard konfigurasi rilis, dan bounds unduhan peta) dengan konfigurasi staging nyata. Ini **bukan** deploy produksi, migrasi produksi, rotasi kunci, atau unggah Play Store.

## 2. Artefak dan konfigurasi

| Item | Hasil |
|---|---|
| Perintah build | `flutter build apk --release --dart-define-from-file config.staging.json --dart-define=FORCE_DEMO=false` |
| Path artefak | `build/app/outputs/flutter-apk/app-release.apk` |
| Ukuran artefak | 71.709.181 byte |
| Isi define | **Tidak ditampilkan dan tidak disalin ke dokumentasi.** Hanya path file yang dicatat. |
| Verifikasi define | Marker define dummy verifikasi tidak ditemukan di `libapp.so`; marker host Supabase ditemukan. Ini mengonfirmasi artefak memakai konfigurasi staging, bukan artefak dummy. |

## 3. Lingkungan uji

| Item | Nilai |
|---|---|
| Emulator | AVD `Pixel_7`, serial `emulator-5554` |
| `sys.boot_completed` | `1` |
| `ro.build.version.release` | `17` |
| `font_scale` | `2.0` |
| TalkBack | `com.google.android.marvin.talkback/com.google.android.marvin.talkback.TalkBackService`, `accessibility_enabled=1` |
| Izin lokasi | `ACCESS_FINE_LOCATION` dan `ACCESS_COARSE_LOCATION` diberikan via `pm grant` |
| Logcat | Dikosongkan sebelum launch, lalu diambil setelah seluruh navigasi |

Catatan proses: `Pixel_10_Pro_XL` (system image Android 37) terdeteksi tetapi tidak pernah menyelesaikan boot (`adb shell` menggantung dan status menjadi `offline`). Smoke test ini memakai `Pixel_7` yang berhasil boot penuh.

## 4. Prosedur

1. Install APK dengan `adb install -r`; hasil `Success`.
2. Aktifkan TalkBack dan `font_scale=2.0`.
3. Berikan izin lokasi lewat ADB.
4. Force-stop aplikasi, kosongkan logcat, lalu launch `com.simeuluejejak.simeulue_jejak/.MainActivity`.
5.Dump hierarchy dan screenshot pada empat tab.
6. Pada tab Peta, tekan tombol `Unduh` dan amati state selama 15 detik.
7. Ambil logcat dan filter baris milik PID aplikasi serta baris Flutter/FATAL.

## 5. Hasil

| Pemeriksaan | Bukti aktual | Status |
|---|---|---|
| Empat tab hadir | `Jelajah`, `Rencana`, `Peta`, `Profil` muncul sebagai `Tab 1 of 4` … `Tab 4 of 4` pada UI dump | Lulus |
| TalkBack metadata | Setiap tab memiliki `content-desc` bertanda `Tab n of 4` | Lulus |
| Teks besar | `settings get system font_scale` = `2.0`; seluruh tab tetap terdeteksi dan dapat ditekan | Lulus |
| Tidak ada banner demo | Tidak ada teks `MODE DEMO` pada keempat UI dump | Lulus |
| Konten staging nyata | Jelajah menampilkan `Pulau Pinang` dengan koordinat `2.628, 96.155` dan status `Online · Sinkron 21/11 07:00` | Lulus |
| Rencana | `1 hari`, `3 kandidat`, tombol `Susun rencana`, parameter `08:00`–`17:00` | Lulus |
| Peta | Waypoint `Pulau Pinang`, tombol `Posisi saya`, `Reset`, `Unduh` | Lulus |
| Unduhan region | Tombol `Unduh` ditekan; tidak ada exception atau error Flutter pada logcat | Lulus dengan catatan |
| Profil | `Menit tersedia per hari 480 menit`, minat `pantai`, `kuliner`, `budaya`, `sejarah`, `alam`, status PIN belum diset | Lulus |
| Logcat aplikasi | 48 baris untuk PID `6231`; 0 `E/flutter`, 0 `FATAL EXCEPTION`, 0 `Force finishing` | Lulus |
| Baris Flutter | 4 baris, semuanya informatif: Impeller OpenGLES dan geolocator service | Lulus |

### Catatan

- `Posisi belum tersedia.` muncul pada tab Peta. Izin sudah diberikan, tetapi emulator tidak menyediakan fix GPS pada sesi ini. Ini tidak dianggap sebagai regresi P0-A.
- Label `Cache peta: unduh region demo (maks. 5.000 tile)` pada UI dump sesi ini masih menyebut “demo” walaupun bounds kini dihitung dari destinasi aktif. Ini adalah temuan kosakata UI P1 (F-07), bukan kegagalan fungsi. Label telah dikoreksi pada 26 Nov melalui `MapCacheLabel.download(destinations)`; bukti berupa unit test di [`20-prd-srs-validation.md`](20-prd-srs-validation.md) §20.8. File bukti historis ini tidak ditimpa dan smoke tidak dijalankan ulang.
- Perubahan progress unduhan tidak teramati pada dump 15 detik setelah tombol ditekan. Karena tidak ada error, hasil ini dicatat sebagai “lulus dengan catatan”, bukan klaim bahwa seluruh tile berhasil tersimpan.

## 6. Bukti file

| File | Isi |
|---|---|
| `docs/evidence/p0a_smoke_jelajah.png` | Screenshot tab Jelajah |
| `docs/evidence/p0a_smoke_rencana.png` | Screenshot tab Rencana |
| `docs/evidence/p0a_smoke_peta.png` | Screenshot tab Peta |
| `docs/evidence/p0a_smoke_profil.png` | Screenshot tab Profil |
| `docs/evidence/p0a_smoke_window_jelajah.xml` | UI dump Jelajah |
| `docs/evidence/p0a_smoke_window_rencana.xml` | UI dump Rencana |
| `docs/evidence/p0a_smoke_window_peta.xml` | UI dump Peta sebelum unduhan |
| `docs/evidence/p0a_smoke_window_peta_unduh.xml` | UI dump Peta setelah tombol unduhan ditekan |
| `docs/evidence/p0a_smoke_window_profil.xml` | UI dump Profil |
| `docs/evidence/p0a_smoke_logcat_safe.txt` | 48 baris logcat aplikasi yang telah difilter |

## 7. Kesimpulan

Smoke test P0-A **lulus secara fungsional** pada emulator dengan konfigurasi staging: empat tab dapat dibuka, data nyata tampil tanpa banner demo, TalkBack dan `font_scale=2.0` tidak memblokir navigasi, dan tidak ada error Flutter/FATAL pada logcat aplikasi.

Status keseluruhan aplikasi **belum production ready**. Sanitasi error UI, retry/backoff sinkronisasi, dan observabilitas lokal telah diselesaikan dan diverifikasi pada sesi P1 di [`docs/18-p1-stability-evidence.md`](18-p1-stability-evidence.md). Password keystore plaintext dan CI/VCS telah diselesaikan pada sesi P0-C di [`docs/19-p0c-release-security.md`](19-p0c-release-security.md). Temuan yang masih terbuka: crash reporting eksternal (sengaja tidak ditambahkan pada F-10) dan validasi akhir PRD/SRS dengan pembimbing; kebijakan privasi/konsent lokal telah diselesaikan pada 29 Nov (`docs/25`). Verifikasi pasca-patch F-09 selesai pada 29 Nov (`docs/23` §23.9; TC-32/34/35 `S4`, TC-33 `P`), tetapi tidak mengubah status aplikasi secara keseluruhan. Kosakata UI peta (F-07) telah dikoreksi pada 26 Nov; label baru kemudian tercatat pada UI dump F-08 (`f08_offline_window_peta.xml`, build debug `MODE DEMO`), bukan pada smoke rilis baru.
