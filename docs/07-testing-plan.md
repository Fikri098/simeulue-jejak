# 7. Testing Plan & Evidence Log

## 7.1 Definisi status

| Status | Arti |
|---|---|
| Belum diimplementasikan | Kode belum ditulis |
| Sudah diimplementasikan | Kode ada, belum dijalankan |
| Sudah diuji | Perintah pengujian dijalankan |
| Lulus pengujian | Semua assertion relevan lulus dan dicatat |
| Sudah di-deploy | Build/artifact dirilis ke target |

Laporan tidak boleh menggunakan status "berjalan" tanpa bukti berupa perintah + hasil.

## 7.2 Matriks pengujian

| Jenis | Objek | Alat | Target |
|---|---|---|---|
| Unit â€” domain | Scoring rekomendasi | `dart test`/`flutter test` | Bobot, ranking, alasan, edge cases |
| Unit â€” domain | Itinerary planner | `flutter test` | Kendala jam buka, locked item, optimasi |
| Unit â€” geo | Haversine & bearing | `flutter test` | Presisi, titik identik, lintas meridian |
| Unit â€” security | Hash PIN | `flutter test` | Salt unik, bukan plaintext |
| Widget | Onboarding, kartu, timeline | `flutter test` | Render, interaksi, label Semantics |
| Integration | Mode pesawat, sync, ganti profil | Perangkat/emulator | Offline flow tidak terblokir |
| API | PostgREST contract | Supabase staging | RLS baca, filter `updated_at` |
| Performa | Rekomendasi + itinerary | Benchmark di test | < 500 ms untuk 50 destinasi |
| Keamanan | Secret & RLS | Audit manual | Tidak ada secret di repo |
| Usability | 5â€“8 wisatawan pemula | SUS + task completion | Lihat [`08-evaluation-plan.md`](08-evaluation-plan.md) |

## 7.3 Perintah dasar

```powershell
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter test --coverage
flutter build apk --release
```

## 7.4 Template bukti

```text
Tanggal       : ...
Perintah      : ...
Lingkungan    : Flutter ..., Dart ..., Windows/perangkat ...
Hasil         : ...
Test count    : ... passed, ... failed
Catatan       : ...
Status        : ...
```

## 7.5 Log eksekusi

| Tanggal | Perintah | Hasil | Status |
|---|---|---|---|
| 18 Nov 2026 | `dart format --output=none --set-exit-if-changed lib test` | Lulus, 0 file berubah | S3/S4 parsial |
| 18 Nov 2026 | `flutter analyze` | No issues found | S4 |
| 19 Nov 2026 | `flutter test` | 18 passed, 0 failed | S4 |
| 19 Nov 2026 | `flutter test` (setelah aksesibilitas) | 31 passed, 0 failed (2 golden + 11 aksesibilitas) | S4 |
| 19 Nov 2026 | `flutter build apk --debug` | Lulus; artifact `build/app/outputs/flutter-apk/app-debug.apk` (230.140.515 byte) | S4 |
| 19 Nov 2026 | `flutter build apk --release` | Lulus; artifact `build/app/outputs/flutter-apk/app-release.apk` (67,9 MB) | S4 |
| 19 Nov 2026 | `supabase start` + `supabase db query` seed | Migrasi `0001_initial.sql` lulus; seed 10 destinasi demo masuk | S4 |
| 19 Nov 2026 | REST `GET /rest/v1/destinations?is_active=eq.true` dengan anon key | 200 OK, 10 baris | S4 |
| 19 Nov 2026 | REST `POST /rest/v1/destinations` dengan anon key | 400/RLS, tulis ditolak | S4 |
| 23 Nov 2026 | `flutter analyze` | No issues found! | S4 |
| 23 Nov 2026 | `flutter test` | 39 passed, 0 failed | S4 |
| 23 Nov 2026 | `flutter build apk --debug --dart-define-from-file=config.local.json` | Lulus; artifact `build/app/outputs/flutter-apk/app-debug.apk` (230.145.712 byte) | S4 |
| 23 Nov 2026 | Supabase seed verified (3 destinasi + 3 edge) + demo rows `is_active=false` | 3 destinasi nyata, 10 demo nonaktif | S4 |
| 23 Nov 2026 | Auto-sync runtime (syncIfOnline) | Diimplementasikan; end-to-end belum dicatat sebagai bukti formal | P |
| 23 Nov 2026 | Auto-sync runtime end-to-end (emulator-5554, TalkBack test) | Label "Online - Sinkron 23/11 18:15"; 3 destinasi nyata termuat (Pulau Pinang + deskripsi nyata + URL sumber); tanpa banner demo | S4 |
| 23 Nov 2026 | Auto-sync staging end-to-end (emulator-5554, project tqflnvxthnfgtbaqkwmt) | Label "Online - Sinkron 23/11 19:17"; 3 destinasi nyata termuat (Pulau Pinang, Pulau Mincau, Pantai Lasikin) dengan deskripsi nyata + URL sumber; tanpa banner demo; tanpa crash | S4 |
| 23 Nov 2026 | `flutter build apk --release` | Lulus; artifact `build/app/outputs/flutter-apk/app-release.apk` (68.2MB) | S4 |
| 23 Nov 2026 | `apksigner verify -v --print-certs ...` | v2 scheme true, 1 signer, cert CN=rahmadfikri | S4 |
| 24 Nov 2026 | Revisi kontrak efek (§5.6/§5.9) + token `AppElevation`/`AppGlass`/`AppParallax` | No issues found (`flutter analyze`) | S4 |
| 24 Nov 2026 | `flutter test` setelah integrasi efek ke 4 tab | 43 passed, 0 failed (39 existing + 4 `test/design/effects_test.dart`) | S4 |
| 24 Nov 2026 | `flutter test --update-goldens test/golden/design_golden_test.dart` | 2 golden diregenerasi setelah `DestinationCard` memakai `InteractiveSurface` | S4 |
| 24 Nov 2026 | Uji runtime efek (parallax/glass/shadow/hover) di emulator-5554 dengan TalkBack ON + font 2.0 | Lulus: 4 tab terpilih sesuai target, node Semantics 23/12/32/19, 0 error logcat; `font_scale=2.0`, `accessibility_enabled=1` | S4 |
| 24 Nov 2026 | `dart format lib test` + `dart format --output=none --set-exit-if-changed lib test` | 49 file dirapikan; pemeriksaan ulang 0 file berubah | S4 |
| 24 Nov 2026 | `flutter analyze` + `flutter test` final pasca-format | No issues found!; 43 passed, 0 failed | S4 |
| 24 Nov 2026 | `flutter build apk --release` final + `apksigner verify -v --print-certs` | 71.643.557 byte (68,3 MB); v2 scheme true, 1 signer, cert CN=rahmadfikri | S4 |
| 24 Nov 2026 | Fase 1–2: `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, `flutter test` | 0 file berubah; No issues found!; 49 passed, 0 failed (penambahan bersih 6 tes: audit +1, startup/retry +1, state sync +3, pagination 250 baris +1) | S4 |
| 24 Nov 2026 | Fase 1–2: build/signing/runtime pasca-perubahan | **Sudah diulang pada Fase 7**: build release, apksigner, dan smoke runtime final lulus; lihat baris Fase 7 di bawah | S4 |
| 24 Nov 2026 | Fase 3: guard signing release | `android/app/build.gradle.kts` melempar `GradleException` saat task release diminta tanpa `android/key.properties`; release gagal dengan pesan "Build release membutuhkan android/key.properties", debug build tetap sukses; `key.properties` dikembalikan (isi tidak ditampilkan) | S4 |
| 24 Nov 2026 | Fase 3: ObjectBox compileSdk tanpa patch pub-cache | `android/build.gradle.kts` memakai `allprojects { if (!state.executed) { afterEvaluate { ... compileSdkVersion(37) } } }`; pub-cache `objectbox_flutter_libs-4.3.1` dikembalikan ke `compileSdkVersion 31` dan hash tidak berubah saat `flutter clean` + `pub get` + build release | S4 |
| 24 Nov 2026 | Fase 4: migrasi Material UI + lint ketat | 22 import `package:flutter/material.dart` → `package:material_ui/material_ui.dart`; `material_ui: ^1.11.1`; dropdown `value:` → `initialValue:`; 3 `ignore_for_file: deprecated_member_use` dihapus; lint ketat ditambahkan; `dart fix --apply` 59 perbaikan/25 file; `flutter analyze` No issues found! | S4 |
| 24 Nov 2026 | Fase 5: strategi migrasi Drift eksplisit | `onUpgrade` menolak downgrade dan upgrade tanpa langkah eksplisit; 0→1 hanya memastikan metadata; `schemaVersion` tidak dinaikkan; `test/core/database/migration_test.dart` 3 tes lulus (total 52) | S4 |
| 24 Nov 2026 | Fase 6: koreksi klaim font desain | `docs/05-design-system.md` menyatakan `PlusJakartaSans`, `Fraunces`, dan `IBMPlexMono` sudah dibundling & aktif via `pubspec.yaml` | S4 |
| 24 Nov 2026 | Fase 7 final: `dart format --output=none --set-exit-if-changed lib test` | 0 file berubah | S4 |
| 24 Nov 2026 | Fase 7 final: `flutter analyze` | No issues found! | S4 |
| 24 Nov 2026 | Fase 7 final: `flutter test --reporter compact` | 52 passed, 0 failed | S4 |
| 24 Nov 2026 | Fase 7 final: `flutter clean`; `flutter pub get`; `flutter build apk --release` | Lulus; `build/app/outputs/flutter-apk/app-release.apk` 71.725.477 byte | S4 |
| 24 Nov 2026 | Fase 7 final: `apksigner verify -v --print-certs` (JAVA_HOME = Android Studio JBR) | v2 scheme true; 1 signer; SHA-256 `364969eb05f88ae34bac7119a584f798c07ebae71bea6f8cc5ec8c2705f92dda`; DN `CN=rahmadfikri, OU=personal, O=student, L=aceh, ST=aceh, C=62` | S4 |
| 24 Nov 2026 | Fase 7 final: smoke runtime release APK di emulator-5556 (Pixel_10_Pro_XL, Android release 17) | TalkBack ON (`com.google.android.marvin.talkback/.TalkBackService`) + `font_scale=2.0`; 4 tab Jelajah/Rencana/Peta/Profil terdeteksi via `uiautomator dump`; screenshot `docs/evidence/fase7_final_*.png`; logcat aplikasi hanya 1 baris GC info, 0 FATAL/Exception/Flutter error | S4 |
| 24 Nov 2026 | Koreksi kontras aksen UI | Token `terracottaInk` (`#A83B20`) dan `coastalGreenInk` (`#17695F`) dipakai untuk teks/ikon/border status/latar tombol; `test/design/contrast_test.dart` 6 tes; `flutter test --reporter compact` 58 passed, 0 failed; golden `destination_card_rec.png` diregenerasi | S4 |
| 25 Nov 2026 | P0-A: izin rilis, guard config, bounds peta | `android/app/src/main/AndroidManifest.xml` menambah `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`; `AppConfig.assertReleaseConfig` + `android_manifest_test.dart` + `release_config_test.dart`; `OfflineRegionBounds` menggantikan hardcode 0°; `flutter analyze` No issues found!; `flutter test --reporter compact` 66 passed, 0 failed; `flutter build apk --release` dengan define verifikasi 71.709.181 byte; `aapt dump permissions` memuat 3 izin; `apksigner verify` v2 true/1 signer | S4 |
| 25 Nov 2026 | Smoke runtime P0-A dengan konfigurasi staging | `Pixel_7` / `emulator-5554`, `sys.boot_completed=1`, `ro.build.version.release=17`; TalkBack ON + `font_scale=2.0`; 4 tab terdeteksi, tanpa banner demo; data nyata `Pulau Pinang 2.628, 96.155` dan status sinkron tampil; tombol `Unduh` ditekan tanpa error; logcat PID 6231: 48 baris, 0 `E/flutter`/`FATAL EXCEPTION`; bukti `docs/17-p0a-smoke-evidence.md` dan `docs/evidence/p0a_smoke_*.png` | S4 |
| 25 Nov 2026 | P1 stabilitas: sanitasi error UI, retry/backoff sinkronisasi, observabilitas lokal | `AppLogger` (ring buffer 50 entri, redaksi URL/token/kunci, tanpa jaringan), `SyncRetryPolicy` (4 percobaan; 30 dtk/60 dtk/120 dtk/240 dtk), `SafeErrorView`, penanganan aman pada Jelajah/Peta/Profil; `dart format --output=none --set-exit-if-changed lib test` 0 file berubah; `flutter analyze` No issues found!; `flutter test --reporter compact` **73 passed, 0 failed** | S4 |
| 25 Nov 2026 | P1 stabilitas: build & signature | `flutter build apk --release` dengan define dummy verifikasi → `app-release-p1-verify.apk` **71.725.565 byte**; build staging memakai file define gitignored → `app-release.apk` **71.725.565 byte** (nilai tidak dicatat); `apksigner verify -v` → v2 scheme true, 1 signer; artefak kanonik dikembalikan ke build dummy | S4 |
| 25 Nov 2026 | Smoke runtime P1 dengan konfigurasi staging | `Pixel_7` / `emulator-5554`, Android 17, TalkBack ON + `font_scale=2.0`; 4 tab terdeteksi, tanpa banner demo, data nyata `Pulau Pinang 2.628, 96.155`; logcat PID 4113: 6.978 baris total, 107 baris aman, 0 `E/flutter`/`FATAL EXCEPTION`/`Force finishing`; bukti `docs/18-p1-stability-evidence.md` dan `docs/evidence/p1_stability_*` | S4 |
| 25 Nov 2026 | P0-C keamanan rilis: signing env + audit | `android/app/build.gradle.kts` membaca `SIMEULUE_STORE_PASSWORD`/`SIMEULUE_KEY_PASSWORD`/`SIMEULUE_KEY_ALIAS`/`SIMEULUE_KEYSTORE_FILE`; password plaintext dihapus dari `android/key.properties`; `test/quality/release_signing_env_test.dart` 4 tes; `dart format` 0 file berubah; `flutter analyze` No issues found!; `flutter test --reporter compact` **77 passed, 0 failed** | S4 |
| 25 Nov 2026 | P0-C build env & CI | Build release memakai env var (nilai tidak dicetak) → `app-release-p0c-env-verify.apk` **71.725.565 byte**, `apksigner verify` v2 true/1 signer; workflow `.github/workflows/ci.yml` memakai repository secret tanpa deploy; repo Git diinisialisasi dengan commit awal tanpa secret; bukti `docs/19-p0c-release-security.md` | S4 |
| 25 Nov 2026 | Validasi internal PRD/SRS/API/RTM | 10 temuan: 6 terkoreksi (FR-10, BR-11/API §4.3, angka build/test, status RTM, dataset, status dokumen), 4 terbuka (kosakata UI peta, cold start/offline penuh, lifecycle, privasi/konsent); verifikasi ulang: format 0 file berubah, analyze No issues found!, **77 passed, 0 failed**; bukti `docs/20-prd-srs-validation.md` | S4 internal; review pembimbing S1 |
| 26 Nov 2026 | F-07: kosakata unduhan peta | Akar masalah: string `region demo` hardcoded di `peta_widgets.dart`, sementara bounds sudah dari destinasi aktif. `MapCacheLabel.download(destinations)` memakai jumlah destinasi aktif dan `MapCacheService.maxTiles`; `map_cache_label_test.dart` 3 tes. `dart format` 0 file berubah; `flutter analyze` No issues found!; `flutter test` **80 passed, 0 failed**. Smoke runtime tidak diulang. | S4 unit test; label baru tampil pada UI dump F-08 |
| 26–27 Nov 2026 | F-08: cold start & render offline | `canSignRelease` diperbaiki agar `flutter build apk --debug` tidak meminta env signing; debug APK `MODE DEMO` terpasang. Cold start artefak rilis 25 Nov diukur 10x: sesi A (gfxstream) 1087–2436 ms; sesi B (swiftshader) `TotalTime` = `Fully drawn` 1417–4411 ms; 9/10 < 3000 ms, median 1738 ms. Uji offline: airplane mode + WiFi/data mati, `Active default network: none`, `ping` gagal; tab Peta menampilkan waypoint/marker/label F-07/banner demo; cache `fmtc` 276K; 0 `E/flutter`/`FATAL EXCEPTION`. Bukti `docs/22` dan `docs/evidence/f08_*`. | S4 terbatas untuk offline build debug demo; cold start P (ada outlier 4411 ms); dataset nyata S1 |
| 27 Nov 2026 | F-09: lifecycle/process-death (baseline) | Tinjauan kode + baseline runtime + patch: `configChanges` mencegah sebagian rekreasi Activity; `am kill` mengubah PID 10008 → 10393 dan tab `Peta` kembali ke `Jelajah`; rotasi landscape mempertahankan tab `Rencana`. Patch `RestorableShell`/`loadLatest` dan test baru diterapkan; bukti di `docs/23` §23.6 + `docs/24` + `evidence/f09_*`. | `S3` baseline gagal; status akhir mengikuti entri 29 Nov |
| 29 Nov 2026 | F-09: verifikasi pasca-patch | `scripts/verify_f09.ps1` exit 0: `dart format` 0 file berubah, `flutter analyze` No issues found!, `flutter test` **83 passed, 0 failed**, `git diff --check` exit 0, `flutter build apk --debug` berhasil (190.324.616 byte). Runtime `MODE DEMO` `Pixel_7`: TC-32 PID 2824 → 4832 dengan tab `Peta` tetap terpilih; TC-33 tab/rencana tetap tampil saat landscape; TC-34 PIN terkunci ulang dengan field kosong; TC-35 tombol **Muat rencana tersimpan** menampilkan 4 stop dan DB tetap 1/4. `E/flutter`/`FATAL`=0. Bukti `docs/evidence/f09_runtime_postfix.txt`. | TC-32 `S4`, TC-33 `P`, TC-34 `S4`, TC-35 `S4`; F-09 ditutup untuk ruang lingkup yang disepakati |
| 29 Nov 2026 | F-10: kebijakan privasi, consent lokal, dan hapus data pribadi | Versi kebijakan `1.0`; dialog pertama kali dengan **Nanti**/**Setuju**, dapat dibaca ulang dari Profil; catatan `privacy_consent:<versi>` di `sync_metadata` tanpa migrasi; izin lokasi tetap on-demand; tombol **Hapus data pribadi** dengan konfirmasi. `dart format` 0 file berubah, `flutter analyze` No issues found!, `flutter test` **88 passed, 0 failed**, `git diff --check` exit 0, `flutter build apk --debug` lulus (230.812.236 byte). Bukti di `docs/25-f10-privacy-consent.md`. | TC-36–TC-40 `S4`; F-10 ditutup untuk ruang lingkup yang disepakati; verifikasi statik/otomatis, belum smoke runtime khusus F-10 |
| 25 Nov 2026 | Smoke final release | Install `app-release.apk` (P0-C env-signing) ke `Pixel_7` / `emulator-5554`, TalkBack ON + `font_scale=2.0`; 4 tab terdeteksi, tanpa banner demo; logcat PID 9409: 6.950 baris, 92 baris aman, 0 `E/flutter`/`FATAL EXCEPTION`/`Force finishing`; bukti `docs/21-final-verification.md` dan `docs/evidence/final_*` | S4 |

## 7.6 Bug tracking

| ID | Deskripsi | Prioritas | Status | Perbaikan | Verifikasi |
|---|---|---|---|---|---|
| F-07 | Label unduhan peta menyebut “demo” | P1 | Terkoreksi (26 Nov) | `MapCacheLabel.download(destinations)` di `lib/features/maps/presentation/map_cache_label.dart` | `map_cache_label_test.dart` 3 passed; `flutter test` 80 passed; label baru tampil pada UI dump F-08 |
| F-08 | Cold start `< 3 s` dan render peta offline penuh belum berbukti | P1 | Sebagian terverifikasi (26–27 Nov) | Perbaikan `canSignRelease` di `android/app/build.gradle.kts`; bukti pengukuran dan uji offline terpisah di `docs/22` | Cold start 10x: 9/10 < 3 s, median 1738 ms, outlier 4411 ms ⇒ P; offline build debug `MODE DEMO` tanpa jaringan lulus (S4 terbatas); dataset nyata tetap S1 |
| F-09 | Tab tidak dipulihkan setelah process death; filter/draft berisiko hilang | P2 | Ditutup untuk ruang lingkup yang disepakati (29 Nov) | `docs/23` §23.9 + `docs/24`: `restorationScopeId` + `RestorableShell`/`RestorationMixin`/`RestorableInt` untuk tab, tombol UI `ItineraryRepository.loadLatest()`; test TC-32/34/35 ditambahkan | TC-32 `S4` (PID 2824 → 4832, `Peta` tetap terpilih); TC-33 `P` (tab/rencana tampil, draft tidak dipulihkan); TC-34 `S4` (PIN terkunci ulang); TC-35 `S4` (rencana tersimpan dimuat, DB 1/4); `flutter test` **83 passed, 0 failed**, 0 `E/flutter`/`FATAL EXCEPTION` |

| F-10 | Privasi/konsent dan penghapusan data pribadi belum ada | P2 | Ditutup untuk ruang lingkup yang disepakati (29 Nov) | `docs/25`: kebijakan versi `1.0`, dialog **Nanti**/**Setuju**, halaman Profil, `privacy_consent:<versi>`, dan `deletePersonalData()` | TC-36–TC-40 `S4`; `flutter test` **88 passed, 0 failed**; `flutter analyze` No issues found!; `flutter build apk --debug` lulus; tidak ada crash reporting eksternal atau perubahan jaringan |

## 7.7 Batasan pengujian saat ini

- Perangkat/emulator Android tersedia (emulator-5554/5582). TalkBack + font scale maksimal sudah didokumentasikan di §7.8 (pra-efek 23 Nov dan pasca-efek 24 Nov); izin lokasi diberikan saat runtime. Cold start sudah dicatat 10x pada artefak rilis 25 Nov (9/10 < 3 s, satu outlier 4411 ms ⇒ `P`) dan uji render offline dijalankan pada build debug `MODE DEMO` (F-08, `docs/22`); perangkat fisik menengah dan dataset nyata masih `S1`.
- Supabase lokal (port 54331/54332/54333) dan staging `tqflnvxthnfgtbaqkwmt` keduanya sudah diverifikasi: migrasi + seed, REST anon SELECT 200, RLS anon write 401 `42501` (`docs/16`).
- Dataset terverifikasi 3 destinasi Simeulue (klaster percontohan, tahap proposal) sudah di-seed ke Supabase lokal; aplikasi dengan `FORCE_DEMO=false` memakai data nyata, bukan demo. Target akhir 8-12 destinasi (tahap lanjutan).
- Release signing memakai keystore release dengan kredensial dari environment variable/repository secret dan terverifikasi v2/1 signer. `android/key.properties` hanya berisi penanda `env:` untuk password; fallback ke `signingConfigs.debug` sudah dihapus. Fase 3 menambahkan fail-fast, diperkuat P0-C: task release tanpa kredensial env/file gagal lebih awal dengan pesan eksplisit, sedangkan debug build tidak terpengaruh.
- Validasi internal PRD/SRS selesai pada 25 Nov 2026 dan diperbarui untuk F-07/F-08 pada 26 Nov, F-09 pada 27 Nov, serta verifikasi ulang F-09 pada 29 Nov 2026 (`docs/20-prd-srs-validation.md`); finalisasi dengan pembimbing belum dilakukan. Pekerjaan terbuka yang tercatat: UI-ready presisi rilis, render offline dataset nyata/artefak rilis, bukti runtime F-10 pada perangkat, dan evaluasi dataset 8–12 destinasi; F-10 ditutup untuk ruang lingkup yang disepakati pada 29 Nov 2026 (`docs/25`).
- Baseline F-09 memakai `adb`/`uiautomator` dan tetap disimpan sebagai anteseden. Patch F-09 diverifikasi ulang pada 29 Nov setelah `dart.exe` diizinkan; angka 83 passed adalah hasil saat itu. Setelah F-10, verifikasi terakhir 29 Nov menjadi `flutter test` **88 passed, 0 failed**, `flutter analyze` No issues found!, `dart format` 0 file berubah, `git diff --check` exit 0, dan `flutter build apk --debug` lulus (230.812.236 byte). F-10 tidak dijalankan ulang sebagai smoke runtime khusus; verifikasinya dibuktikan lewat unit/widget test di `docs/25`. Tidak ada deploy, build rilis baru, rotasi kunci, atau commit.

## 7.8 Uji aksesibilitas (TalkBack + ukuran teks)

- Tanggal: 23 Nov 2026 (pra-efek); diulang 24 Nov 2026 (pasca-integrasi efek)
- Perintah: `dart format lib test`; `dart format --output=none --set-exit-if-changed lib test`; `flutter analyze`; `flutter test` (incl. `test/accessibility`, `test/design`); `flutter build apk --release`; `apksigner verify -v --print-certs`; verifikasi runtime di emulator-5554 (TalkBack ON, font_scale=2.0)
- Lingkungan: Flutter 3.50.0 / Dart 3.14.0, Windows, emulator Pixel_7 (emulator-5554/5582), TalkBack com.google.android.marvin.talkback, font scale sistem 2.0x
- Hasil final 24 Nov 2026: format **0 file berubah** setelah perapian; analyze **No issues found!**; **43 passed, 0 failed** (termasuk 11 aksesibilitas + 4 uji efek). Runtime pasca-efek memakai `app-release.apk` yang baru ditandatangani: Jelajah/Rencana/Peta/Profil berturut-turut terpilih sesuai target dengan 23/12/32/19 node Semantics; marker "MODE DEMO", "Susun rencana", "Posisi belum tersedia.", dan tab Profil terdeteksi; 0 error `logcat`. `settings get system font_scale` = 2.0 dan `settings get secure accessibility_enabled` = 1.
- Catatan: bukti 23 Nov 2026 (13/23/23/28 label, 3 destinasi nyata dari staging, tanpa banner demo) tetap valid sebagai pra-efek. Perbaikan aksesibilitas sebelumnya dipertahankan: `app.dart` textScaler menggabungkan skala sistem x preferensi; `Semantics(selected)` + target sentuh >=48 dp; `_StatusChip` `Flexible`; `_ModeTabs`/aksi kartu `Wrap`; `PinGate` scrollable; `_ParamRow` jadi `Column`; kolom waktu Rencana 72 dp.
- Guard efek (24 Nov 2026): `test/design/effects_test.dart` membuktikan `GlassPanel` tidak memakai `BackdropFilter` saat `disableAnimations` atau `textScaler=2.0`, `ParallaxOffset` tidak membuat `Transform` pada kondisi sama, `InteractiveSurface` tetap memancarkan label + `flagsCollection.isSelected == Tristate.isTrue` (API Flutter 3.50), dan `AppElevation` tunduk pada token. Karena font scale runtime 2.0 > batas 1.3, jalur guard blur/parallax aktif saat uji perangkat; shadow transient dan state hover/pressed/focused dibuktikan lewat widget test.
- Status: **S4** — otomatis dan runtime TalkBack device lulus; release build + signature lulus.
- Artefak: `build/app/outputs/flutter-apk/app-release.apk` (71.643.557 byte); screenshot pasca-efek `docs/evidence/effects_post_jelajah.png`, `effects_post_rencana.png`, `effects_post_peta.png`, `effects_post_profil.png`; screenshot pra-efek `talkback_screen.png`. Catatan: release build final memakai default `FORCE_DEMO=true`, sehingga banner "MODE DEMO — bukan data nyata" muncul; bukti data nyata tetap mengacu ke staging 23 Nov 2026.

## 7.9 Verifikasi final Fase 3–7 (24 Nov 2026)

- Lingkungan: Flutter 3.50.0 / Dart 3.14.0, Windows, emulator `Pixel_10_Pro_XL` / `emulator-5556` (Android release 17), TalkBack `com.google.android.marvin.talkback/.TalkBackService`, `font_scale=2.0`.
- Statik: `dart format --output=none --set-exit-if-changed lib test` → 0 file berubah; `flutter analyze` → No issues found!; `flutter test --reporter compact` → **52 passed, 0 failed** (49 tes sebelumnya + 3 tes migrasi).
- Build & tanda tangan: `flutter clean`; `flutter pub get`; `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk` **71.725.477 byte**. `apksigner verify -v --print-certs` dengan `JAVA_HOME=C:\Program Files\Android\Android Studio\jbr` → v2 scheme `true`, 1 signer, SHA-256 `364969eb05f88ae34bac7119a584f798c07ebae71bea6f8cc5ec8c2705f92dda`, DN `CN=rahmadfikri, OU=personal, O=student, L=aceh, ST=aceh, C=62`.
- Runtime: release APK diinstal (`adb install -r`), 4 tab dibuka berturut-turut. `uiautomator dump` memuat label "Jelajah", "Rencana", "Peta", "Profil" beserta konten tiap tab. Marker demo terbaca, termasuk "MODE DEMO — bukan data nyata" dan "Posisi belum tersedia.". Screenshot: `docs/evidence/fase7_final_jelajah.png`, `fase7_final_rencana.png`, `fase7_final_peta.png`, `fase7_final_profil.png`.
- Log: `logcat -d --pid=<app_pid>` hanya berisi 1 baris GC informatif; tidak ada FATAL, AndroidRuntime crash, exception Flutter, atau error dari paket aplikasi.
- Catatan lingkungan: pada Fase 7, smoke final dijalankan pada `Pixel_10_Pro_XL`. Pada sesi P0-A 25 Nov 2026, AVD yang sama terdeteksi tetapi tidak menyelesaikan boot, sehingga smoke diulang pada `Pixel_7` yang berhasil boot penuh; detail di [`docs/17-p0a-smoke-evidence.md`](17-p0a-smoke-evidence.md). Ini tidak mengubah artefak APK.
- Status: **S4** untuk format, analyze, test, release build, signature, dan smoke runtime. Deploy/store submission tetap **tidak dilakukan** (D).
