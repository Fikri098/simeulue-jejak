# 21. Verifikasi final aplikasi — 25 Nov 2026 (diperbarui 26–29 Nov 2026)

## 21.1 Tujuan dan ruang lingkup

Mengonfirmasi bahwa APK release terakhir masih berjalan dengan baik setelah seluruh perbaikan (Fase 3–7, P0-A, P1, P0-C) dan koreksi dokumentasi. Ini adalah **verifikasi akhir internal**, bukan deploy, rilis toko, atau persetujuan produksi. Pembaruan F-07 pada 26 Nov 2026 diverifikasi lewat unit test; smoke runtime tidak diulang (§21.8). Pembaruan F-08 (26–27 Nov), F-09 (27 Nov serta verifikasi ulang 29 Nov), dan F-10 (29 Nov) tercatat di §21.9–§21.11; eksekusi lanjutan 30 Nov tercatat di §21.12 dengan batasan yang dinyatakan eksplisit.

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

Catatan historis: screenshot dan UI dump 25 Nov masih menampilkan `Cache peta: unduh region demo (maks. 5.000 tile)`. Temuan F-07 telah dikoreksi pada 26 Nov dengan `MapCacheLabel.download(destinations)`; bukti berupa unit test, bukan smoke runtime baru. Rincian di §21.8 dan [`20-prd-srs-validation.md`](20-prd-srs-validation.md) §20.8.

## 21.5 Verifikasi statik

| Perintah | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | 0 file berubah (26 Nov) |
| `flutter analyze` | No issues found! (26 Nov) |
| `flutter test test/features/maps/map_cache_label_test.dart --reporter compact` | **3 passed, 0 failed** (26 Nov, F-07) |
| `flutter test --reporter compact` | **80 passed, 0 failed** pada 26 Nov (77 pada 25 Nov) |
| `flutter build apk --debug` | Lulus 26 Nov setelah perbaikan `canSignRelease` di `android/app/build.gradle.kts` |
| Cold start artefak rilis 25 Nov | 10 percobaan; 9/10 < 3000 ms; median gabungan 1738 ms; outlier 4411 ms; `Fully drawn` sesi B = `TotalTime` |
| Uji render offline build debug | `Active default network: none`; UI Peta + waypoint + label F-07 + banner demo; cache `fmtc` 276K; 0 `E/flutter`/`FATAL EXCEPTION` |
| Baseline lifecycle F-09 | `am kill`: PID 10008 → 10393, tab `Peta` → `Jelajah`; rotasi landscape: tab `Rencana` tetap terpilih |
| Verifikasi ulang F-09 (29 Nov) | `verify_f09.ps1` exit 0; **83 passed, 0 failed**; TC-32/34/35 `S4`, TC-33 `P`; runtime debug `MODE DEMO` pada APK 29 Nov |

## 21.6 Kesimpulan

Aplikasi **berjalan dengan baik pada cakupan yang diuji**: APK release terpasang, empat tab tetap fungsional dengan TalkBack dan teks besar, tidak ada error Flutter/FATAL, dan pesan kegagalan jaringan tetap aman. Status aplikasi **belum production ready** karena pekerjaan terbuka yang tercatat di [`20-prd-srs-validation.md`](20-prd-srs-validation.md): konsistensi UI-ready rilis pada perangkat fisik menengah, render offline dengan dataset nyata, dan review pembimbing. F-07 telah dikoreksi di kode dan unit test; label barunya tampil pada UI dump F-08. Cold start dan render offline fungsional memiliki bukti terbatas di [`22-f08-performance-offline-evidence.md`](22-f08-performance-offline-evidence.md). F-09 memiliki analisis, baseline runtime, patch, dan verifikasi ulang 29 Nov di [`23-f09-lifecycle-state-restoration.md`](23-f09-lifecycle-state-restoration.md) §23.9; F-09 ditutup untuk ruang lingkup yang disepakati. F-10 (§21.11) menyelesaikan kebijakan privasi/konsent lokal sesuai ruang lingkup yang disepakati; keduanya tidak mengubah status produksi aplikasi.

Tidak ada deploy, migrasi produksi, rotasi kunci, unggah toko, atau nilai `config.staging.json` yang ditampilkan/dicatat.

## 21.7 File bukti dan analisis

| File | Isi |
|---|---|
| `docs/evidence/final_jelajah.png` | Screenshot tab Jelajah |
| `docs/evidence/final_rencana.png` | Screenshot tab Rencana |
| `docs/evidence/final_peta.png` | Screenshot tab Peta |
| `docs/evidence/final_profil.png` | Screenshot tab Profil |
| `docs/evidence/final_window_*.xml` | UI dump keempat tab |
| `docs/evidence/final_logcat_safe.txt` | Logcat aplikasi yang difilter dan disanitasi |
| `docs/evidence/f08_coldstart_raw.txt` | Data mentah 5 percobaan `am start -W` (F-08) |
| `docs/evidence/f08_offline_window_peta.xml` | UI dump tab Peta tanpa jaringan (F-08, `MODE DEMO`) |
| `docs/evidence/f08_offline_peta.png` | Screenshot tab Peta tanpa jaringan (F-08, `MODE DEMO`) |
| `docs/evidence/f08_offline_logcat_safe.txt` | Ringkasan kondisi jaringan, cache, logcat, dan analisis piksel (F-08) |
| `docs/23-f09-lifecycle-state-restoration.md` | Analisis lifecycle/process-death, baseline runtime, patch, dan TC-32–TC-35 (F-09) |
| `docs/24-f09-patch-draft.md` | Draf patch F-09 yang sudah diterapkan; daftar perintah dan kriteria verifikasi |
| `docs/25-f10-privacy-consent.md` | Kebijakan privasi versi `1.0`, consent lokal, dan hapus data pribadi (F-10) |
| `docs/evidence/f09_lifecycle_baseline.txt` | Ringkasan perintah, PID, dan hasil baseline `am kill`/rotasi (F-09, `MODE DEMO`) |
| `docs/evidence/f09_tc32_before.xml` | UI dump tab `Peta` sebelum process death |
| `docs/evidence/f09_tc32_after.xml` | UI dump setelah process death: tab `Jelajah` |
| `docs/evidence/f09_tc33_rotated.xml` | UI dump landscape baseline: tab `Rencana` tetap terpilih |
| `docs/evidence/f09_runtime_postfix.txt` | Ringkasan verifikasi runtime TC-32–TC-35 pasca-patch (29 Nov, `MODE DEMO`) |
| `docs/evidence/f09_verify_final.txt` | Log `verify_f09.ps1`: format, analyze, 83 test, git diff, dan build debug |
| `docs/evidence/f09_tc32_before_fixed.xml` / `docs/evidence/f09_tc32_after_fixed.xml` | UI dump tab `Peta` sebelum/sesudah `am kill` pasca-patch |
| `docs/evidence/f09_tc33_rotated_fixed.xml` | UI dump landscape pasca-patch: `Rencana` dan rencana tetap tampil |
| `docs/evidence/f09_tc35_loaded4.xml` | UI dump setelah **Muat rencana tersimpan** menampilkan judul dan stop |
| `docs/evidence/f09_tc34_after.xml` | UI dump gate PIN setelah process death: field kosong |

## 21.8 Pembaruan F-07 — 26 Nov 2026

| Item | Hasil |
|---|---|
| Akar masalah | String label `region demo` ditulis tetap di `peta_widgets.dart`; bounds sudah dinamis dari `OfflineRegionBounds`. |
| Perbaikan | `MapCacheLabel.download(destinations)` di `lib/features/maps/presentation/map_cache_label.dart`; batas tile dibaca dari `MapCacheService.maxTiles`. |
| Contoh label | `Cache peta: unduh region 2 destinasi aktif (maks. 5.000 tile)`; tanpa lokasi valid: `Cache peta: tidak ada destinasi dengan lokasi valid`. |
| Unit test | `test/features/maps/map_cache_label_test.dart` — 3 passed, 0 failed. |
| Verifikasi penuh | `dart format --output=none --set-exit-if-changed lib test` → 0 file berubah; `flutter analyze` → No issues found!; `flutter test --reporter compact` → 80 passed, 0 failed. |
| Batasan | Tidak ada build rilis/signature baru sebagai bagian F-07; screenshot dan `final_window_*.xml` tetap menjadi bukti 25 Nov. Bukti F-07 adalah unit test label; UI dump F-08 kemudian merekam label baru pada build debug. |

## 21.9 Pembaruan F-08 — 26–27 Nov 2026

| Item | Hasil |
|---|---|
| Cold start | Artefak rilis 25 Nov, 10 percobaan: sesi A (gfxstream) 1087–2436 ms; sesi B (swiftshader) 1417–4411 ms; 9/10 < 3000 ms, median gabungan 1738 ms. |
| UI-ready | Sesi B: `Fully drawn` sama dengan `TotalTime`; `TimeToTab` sesi A memasukkan overhead `uiautomator` dan tidak dipakai sebagai klaim. |
| Offline | Build debug `MODE DEMO`, airplane mode + WiFi/data mati, `Active default network: none`; tab Peta menampilkan waypoint, marker, dan panel cache; `fmtc` 276K; 0 error Flutter/FATAL. |
| Batasan | Tidak ada build rilis baru karena env signing tidak tersedia; dataset nyata 8–12 destinasi dan perangkat fisik belum diuji. Satu outlier cold start 4411 ms ⇒ NFR-02 status `P`, bukan `S4`. F-08 sebagian terverifikasi, bukan production ready. |
| Bukti | [`22-f08-performance-offline-evidence.md`](22-f08-performance-offline-evidence.md) dan empat file `docs/evidence/f08_*`. |

## 21.10 Pembaruan F-09 — 27 Nov 2026, diverifikasi 29 Nov 2026

| Item | Hasil |
|---|---|
| Ruang lingkup | Tinjauan kode, spesifikasi test case, baseline runtime `adb`/`uiautomator` pada build debug `MODE DEMO`, penerapan patch sesuai permintaan eksplisit, lalu verifikasi ulang statik, build, dan runtime dengan APK debug baru. |
| Konfigurasi | `configChanges` di `AndroidManifest.xml:16` membuat rotasi/font/locale umumnya tidak merekreasi Activity. Pasca-patch, rotasi landscape mempertahankan tab `Rencana` dan `HARI 1 / 20 min tempuh`; parameter draft sengaja tidak dipulihkan ⇒ `P`. |
| Process death | Baseline `am kill`: PID 10008 → 10393, tab `Peta` → `Jelajah`. Pasca-patch: PID 2824 → kosong → 4832, tab `Peta` tetap `selected="true"`, `E/flutter`/`FATAL` = 0 ⇒ TC-32 `S4`. |
| Keamanan PIN | PIN demo diset lewat UI; setelah `am kill` PID 6815 menampilkan `Masukkan PIN`, field kosong, dan tombol `Buka`; tidak ada PIN plaintext di dump ⇒ TC-34 `S4`. Sesi sengaja tidak dipulihkan. |
| Rencana tersimpan | Setelah `am kill` PID 5715, tombol **Muat rencana tersimpan** menampilkan judul rencana dan 4 stop; DB tetap `itineraries=1`, `itinerary_items=4` ⇒ TC-35 `S4`. |
| Patch | `restorationScopeId` + `_RestorableShell` (`RestorableInt`) untuk tab dan tombol `loadLatest()` di Rencana sudah diterapkan dan diverifikasi; rincian di §23.9. |
| Test case | TC-32 `S4`, TC-33 `P`, TC-34 `S4`, TC-35 `S4`. Saat verifikasi F-09: total test case RTM 35 dan `flutter test --reporter compact` **83 passed, 0 failed** pada 29 Nov (80 pada 26 Nov); angka akhir setelah F-10 ada di §21.11. |
| Statik dan build | `scripts/verify_f09.ps1` exit 0: `dart format` 0 file berubah, `flutter analyze` No issues found!, `git diff --check` exit 0, `flutter build apk --debug` berhasil (190.324.616 byte, 29 Nov 05:29). |
| Batasan | Draft parameter, filter, dan pan/zoom peta tidak dipulihkan; tidak ada autosave. Tidak ada build rilis baru, deploy, rotasi kunci, unggah toko, remote/push, atau commit. Aplikasi tetap belum production ready. |
| Bukti | [`23-f09-lifecycle-state-restoration.md`](23-f09-lifecycle-state-restoration.md) §23.9, [`24-f09-patch-draft.md`](24-f09-patch-draft.md), [`evidence/f09_lifecycle_baseline.txt`](evidence/f09_lifecycle_baseline.txt), [`evidence/f09_runtime_postfix.txt`](evidence/f09_runtime_postfix.txt), dan [`evidence/f09_verify_final.txt`](evidence/f09_verify_final.txt). |

## 21.11 Pembaruan F-10 — 29 Nov 2026

| Item | Hasil |
|---|---|
| Ruang lingkup | Kebijakan + consent lokal sesuai keputusan pengguna; tanpa crash reporting eksternal, analytics, push, atau perubahan jaringan. |
| Persetujuan | Dialog pertama kali dengan **Nanti**/**Setuju**; **Nanti** tidak menyimpan; catatan `privacy_consent:<versi>` di `sync_metadata`; kebijakan dapat dibaca ulang dari tab Profil. |
| Lokasi | Izin tetap on-demand di `LocationService.currentPosition()` saat tombol lokasi ditekan; alur lama tidak diubah. |
| Hapus data | `deletePersonalData()` menghapus preferensi, rencana, feedback, nama, dan PIN dalam satu transaksi; katalog, region, cache peta, dan consent tetap. |
| Test case | TC-36–TC-40 `S4`. Total test case RTM 40; `flutter test --reporter compact` **88 passed, 0 failed** (83 pada verifikasi F-09). |
| Statik dan build | `dart format` 0 file berubah; `flutter analyze` No issues found!; `git diff --check` exit 0; `flutter build apk --debug` lulus (230.812.236 byte). |
| Batasan | Verifikasi F-10 bersifat internal; smoke runtime khusus F-10 selesai 30 Nov (§21.12), tetapi belum ada build produksi, dataset nyata 8–12 destinasi, perangkat fisik menengah, atau review pembimbing. Aplikasi tetap belum production ready. |
| Bukti | [`25-f10-privacy-consent.md`](25-f10-privacy-consent.md), `privacy_consent_test.dart`, `delete_personal_data_test.dart`, dan `privacy_consent_flow_test.dart`. |

## 21.12 Eksekusi lokal lanjutan — 30 Nov 2026

| Item | Hasil |
|---|---|
| Commit | `e9ae2b2` untuk proposal Bab IV–V dan artefak; `fe58d90` untuk catatan eksekusi lokal |
| Remote | Bare repository lokal dipakai sebagai `origin`; commit terpush ke `main` dan `master`. Remote publik belum tersedia. |
| Build | Release verifikasi dengan keystore sementara: v2 `true`, 1 signer, artefak `app-release-verify-local.apk`. Bukan artefak produksi. |
| Deploy | Install lokal ke `emulator-5554` berhasil setelah paket lama dengan tanda tangan berbeda di-uninstall. |
| Smoke umum | Dialog privasi muncul, 4 tab terdeteksi, 0 `FATAL EXCEPTION`/`E/flutter`. |
| Smoke F-10 | Bersih: **Nanti** tidak persisten, **Setuju** persisten, halaman kebijakan terbuka, dialog hapus muncul, consent tetap tersimpan setelah penghapusan, 0 `FATAL EXCEPTION`/`E/flutter`; lihat `docs/25` §25.10. |
| Tata kelola | `docs/27-production-readiness-and-secrets.md` memuat 9 gate production readiness dan inventaris secret hanya berupa nama variabel, tanpa nilai. |
| Status | Aplikasi tetap **belum production ready**. Tidak ada deploy produksi, unggahan toko, rotasi kunci, atau pengungkapan nilai rahasia. |
| Bukti | [`26-local-execution-verification.md`](26-local-execution-verification.md), `docs/evidence/f10_runtime_smoke_clean.txt` |
