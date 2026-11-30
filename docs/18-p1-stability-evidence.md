# Bukti stabilitas P1 — 25 Nov 2026

## 1. Tujuan dan ruang lingkup

Dokumen ini mencatat verifikasi perbaikan **P1 stabilitas**: sanitasi pesan error, retry/backoff sinkronisasi, dan observabilitas lokal. Perubahan ini ditujukan agar kegagalan jaringan, cache peta, atau penyimpanan PIN tidak menampilkan exception mentah dan tidak memicu percobaan ulang tanpa batas.

Ruang lingkup **tidak** termasuk deploy produksi, migrasi produksi, rotasi kunci, unggah Play Store, integrasi crash reporting eksternal, analytics, atau perubahan `applicationId`/`versionCode`.

## 2. Perubahan yang diverifikasi

| Area | File | Perubahan |
|---|---|---|
| Observabilitas lokal | `lib/core/observability/app_logger.dart` | Logger tanpa jaringan; ring buffer 50 entri; redaksi URL, JWT, `sb_publishable_`/`sb_secret_`, dan penugasan sensitif; exception dicatat sebagai `runtimeType`, bukan `toString()`. |
| Hook error global | `lib/main.dart` | `runZonedGuarded`, `FlutterError.onError`, `PlatformDispatcher.instance.onError`; startup Supabase/cache peta gagal menghasilkan pesan aman, bukan teks exception. |
| Retry/backoff | `lib/core/sync/sync_retry_policy.dart` | Maksimal 4 percobaan otomatis; jeda 30 dtk, 60 dtk, 120 dtk, 240 dtk; `force: true` mengulang segera dan mereset counter. |
| State sinkronisasi | `lib/app/catalog_provider.dart` | Menunda retry otomatis via `Timer`, melewati eksekusi saat retry masih tertunda, memakai pesan gagal aman, dan menyediakan aksi “Coba lagi”. |
| Service sinkronisasi | `lib/core/sync/sync_service.dart` | Error dicatat internal lewat `AppLogger`; UI hanya menerima `Sinkronisasi gagal. Data lokal tetap dipakai.` |
| UI error bersama | `lib/core/widgets/safe_error_view.dart` | Kartu error dengan Semantics dan tombol retry opsional; kontras teks memakai token `danger`. |
| Jelajah | `lib/features/catalog/presentation/screens/jelajah_screen.dart` | Error katalog dan gagal sync memakai `SafeErrorView` dengan aksi muat ulang/coba lagi. |
| Peta | `lib/features/maps/presentation/screens/peta_screen.dart` | Gagal cache tidak menggantikan peta: tetap memakai tile online + banner aman + retry. Unduhan/reset cache memakai pesan aman dan `SnackBarAction`. |
| Profil | `lib/features/profile/presentation/screens/profil_screen.dart` | Sync Profil dirutekan ke `catalogProvider.notifier`; gagal PIN memakai pesan aman + `SnackBarAction`. |
| Preferensi | `lib/app/profile_provider.dart` | Gagal memuat preferensi dicatat lewat `AppLogger`; UI tetap menerima pesan generik. |

## 3. Verifikasi statik

| Perintah | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | 0 file berubah |
| `flutter analyze` | No issues found! |
| `flutter test --reporter compact` | **73 passed, 0 failed** (00:16) |

Penambahan 7 tes dibanding P0-A (66 tes): 4 tes `test/core/observability/app_logger_test.dart`, 2 tes `test/core/sync/sync_retry_policy_test.dart`, dan 1 tes retry paksa di `test/app/catalog_sync_state_test.dart`.

## 4. Build dan tanda tangan

| Item | Hasil |
|---|---|
| Build verifikasi dummy | `flutter build apk --release --dart-define=FORCE_DEMO=false --dart-define=SUPABASE_URL=https://example.invalid --dart-define=SUPABASE_ANON_KEY=dummy-anon-key` |
| Artefak dummy | `build/app/outputs/flutter-apk/app-release-p1-verify.apk`, **71.725.565 byte** |
| Build smoke staging | `flutter build apk --release --dart-define-from-file=C:\fikri\project\apk\config.staging.json --dart-define=FORCE_DEMO=false`; nilai define **tidak ditampilkan, tidak disalin, dan tidak didokumentasikan** |
| Artefak staging | `app-release.apk` saat smoke, **71.725.565 byte**; dipakai untuk instalasi/emulator saja |
| Verifikasi signature dummy | `apksigner verify -v`: `Verifies`, v2 scheme `true`, 1 signer |
| Artefak kanonik setelah smoke | `app-release.apk` **dikembalikan** dari `app-release-p1-verify.apk` (dummy verification build); signature diverifikasi ulang: `Verifies`, v2 `true`, 1 signer |
| Peringatan build | Plugin `objectbox_flutter_libs` masih memakai KGP; peringatan Gradle non-fatal dan sudah tercatat di `docs/16`. |

Izin rilis tidak berubah dari P0-A, sehingga bukti `aapt dump permissions` (`INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`) tetap berlaku.

## 5. Smoke runtime staging

| Item | Nilai |
|---|---|
| Emulator | AVD `Pixel_7`, serial `emulator-5554` |
| Android | `ro.build.version.release=17`, `sys.boot_completed=1` |
| Aksesibilitas | TalkBack `com.google.android.marvin.talkback/com.google.android.marvin.talkback.TalkBackService`; `font_scale=2.0` |
| Konfigurasi | `config.staging.json` (gitignored); nilai tidak dicatat |
| Prosedur | `adb install -r`; `logcat -c`; `am force-stop`; `am start`; dump/screenshot empat tab; ambil `logcat -d` |
| PID aplikasi | `4113` |

### 5.1 Hasil UI

| Pemeriksaan | Bukti aktual | Status |
|---|---|---|
| Empat tab | `Jelajah`, `Rencana`, `Peta`, `Profil` muncul sebagai `Tab 1 of 4` … `Tab 4 of 4` di keempat dump | Lulus |
| TalkBack + teks besar | `font_scale=2.0`; seluruh tab tetap terdeteksi dan dapat ditekan | Lulus |
| Tidak ada banner demo | Tidak ada `MODE DEMO` di keempat dump | Lulus |
| Jelajah | `Pulau Pinang` dengan koordinat `2.628, 96.155`; status `Online · Sinkron 21/11 07:00`; tombol `Muat ulang katalog` | Lulus |
| Rencana | `1 hari`, `3 kandidat`, `4 stop`, `08:00`–`17:00`, tombol `Susun rencana` | Lulus |
| Peta | Waypoint `Pulau Pinang`, tombol `Posisi saya`, `Reset`, `Unduh`; tanpa kartu error cache menggantikan peta | Lulus |
| Profil | `480 menit`, minat `pantai`/`kuliner`/`budaya`/`sejarah`/`alam`, `PIN belum diset`, tombol `Set PIN` | Lulus |

### 5.2 Logcat aman

| Metrik | Hasil |
|---|---|
| Total baris logcat setelah navigasi | 6.978 |
| Baris terpilih (PID aplikasi + pola error Flutter/FATAL) | 107 |
| `E/flutter` | 0 |
| `FATAL EXCEPTION` | 0 |
| `Force finishing` | 0 |
| File bukti | `docs/evidence/p1_stability_logcat_safe.txt` (header + baris tersanitasi) |

Filter dan sanitisi dilakukan sebelum penyimpanan: URL, token JWT, dan pola kunci Supabase dihapus. Pemeriksaan ulang terhadap file tersebut tidak menemukan pola URL/`sb_`/`eyJ`/`api_key`/`password`/`token=`/`pin=`.

### 5.3 Catatan

- `Posisi belum tersedia.` tetap muncul pada tab Peta karena emulator tidak menyediakan fix GPS pada sesi ini, bukan regresi P1.
- Label `Cache peta: unduh region demo (maks. 5.000 tile)` pada UI dump sesi P1 masih memakai kata “demo” walaupun bounds kini berasal dari destinasi aktif (`OfflineRegionBounds`). Temuan F-07 telah dikoreksi pada 26 Nov melalui `MapCacheLabel.download(destinations)`; bukti berupa unit test di [`20-prd-srs-validation.md`](20-prd-srs-validation.md) §20.8. UI dump historis tidak ditimpa dan smoke tidak dijalankan ulang.
- Tidak ada percobaan nyata yang sengaja memutus Supabase saat smoke; dengan demikian, perilaku retry/backoff dibuktikan lewat tes otomatis, bukan lewat logcat runtime.

## 6. File bukti

| File | Isi |
|---|---|
| `docs/evidence/p1_stability_jelajah.png` | Screenshot tab Jelajah |
| `docs/evidence/p1_stability_rencana.png` | Screenshot tab Rencana |
| `docs/evidence/p1_stability_peta.png` | Screenshot tab Peta |
| `docs/evidence/p1_stability_profil.png` | Screenshot tab Profil |
| `docs/evidence/p1_stability_window_jelajah.xml` | UI dump Jelajah |
| `docs/evidence/p1_stability_window_rencana.xml` | UI dump Rencana |
| `docs/evidence/p1_stability_window_peta.xml` | UI dump Peta |
| `docs/evidence/p1_stability_window_profil.xml` | UI dump Profil |
| `docs/evidence/p1_stability_logcat_safe.txt` | Logcat aplikasi yang difilter dan disanitasi |

## 7. Kesimpulan dan sisa pekerjaan

P1 stabilitas **lulus verifikasi statik, build/signature, dan smoke runtime**: 73 tes lulus pada sesi P1 (77 tes setelah P0-C, 80 tes setelah perbaikan F-07 pada 26 Nov), tidak ada error Flutter/FATAL pada logcat aplikasi, empat tab tetap dapat dipakai dengan TalkBack dan `font_scale=2.0`, serta tidak ada banner demo pada konfigurasi staging. Angka 80 berasal dari verifikasi statik/unit test 26 Nov, bukan smoke runtime baru.

Observabilitas tetap **lokal saja**; tidak ada pengiriman log ke layanan pihak ketiga. Status aplikasi **belum production ready**. P0-C (password keystore plaintext dan CI/VCS) telah diselesaikan terpisah di [`docs/19-p0c-release-security.md`](19-p0c-release-security.md). Pekerjaan yang masih terbuka: crash reporting eksternal bila disetujui (tidak ditambahkan pada F-10) dan validasi akhir PRD/SRS dengan pembimbing; kebijakan privasi/konsent lokal telah diselesaikan pada 29 Nov (`docs/25`). Verifikasi pasca-patch F-09 selesai pada 29 Nov (`docs/23` §23.9; TC-32/34/35 `S4`, TC-33 `P`). Kosakata UI peta (F-07) telah dikoreksi pada 26 Nov; label baru kemudian tercatat pada UI dump F-08 (`f08_offline_window_peta.xml`, build debug `MODE DEMO`), bukan pada smoke rilis baru. Tidak ada deploy, migrasi produksi, rotasi kunci, atau unggah toko yang dilakukan.
