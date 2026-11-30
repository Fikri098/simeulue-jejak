# Simeulue Jejak

Aplikasi Android offline-first untuk wisatawan baru di Kabupaten Simeulue, Aceh: katalog destinasi, rekomendasi yang dapat dijelaskan, itinerary otomatis, dan panduan peta/GPS.

> **Status saat ini:** implementasi Android MVP selesai. Fase 3–7, P0-A, P1 stabilitas, dan P0-C keamanan rilis/CI telah diselesaikan: fail-fast signing release, override ObjectBox, migrasi Material UI Flutter 3.50, lint ketat, migrasi Drift, izin/guard/bounds peta, sanitasi error + retry/backoff + observabilitas lokal, serta signing tanpa password plaintext dan CI dasar. Bukti terakhir (25 Nov 2026): `dart format` 0 file berubah, `flutter analyze` No issues found!, `flutter test` **77 passed, 0 failed**, `flutter build apk --release` **71.725.565 byte** (define dummy verifikasi), `apksigner verify` v2 true/1 signer, serta `aapt dump permissions` memuat `INTERNET`, `ACCESS_FINE_LOCATION`, dan `ACCESS_COARSE_LOCATION`. Smoke runtime 4 tab dengan TalkBack ON + `font_scale=2.0` telah diulang pada APK P0-A/P1 memakai konfigurasi staging: 4 tab terdeteksi, tanpa banner demo, 0 `E/flutter`/`FATAL EXCEPTION`; rincian di [`docs/17-p0a-smoke-evidence.md`](docs/17-p0a-smoke-evidence.md), [`docs/18-p1-stability-evidence.md`](docs/18-p1-stability-evidence.md), dan [`docs/19-p0c-release-security.md`](docs/19-p0c-release-security.md). Validasi internal PRD/SRS selesai dengan 10 temuan (6 terkoreksi, 4 terbuka) dan siap untuk review pembimbing; rincian di [`docs/20-prd-srs-validation.md`](docs/20-prd-srs-validation.md). Smoke final release lulus: 4 tab, TalkBack ON, 0 `E/flutter`/`FATAL EXCEPTION`; bukti di [`docs/21-final-verification.md`](docs/21-final-verification.md). Rincian bukti lainnya: [`docs/07-testing-plan.md`](docs/07-testing-plan.md). Pembaruan 26–29 Nov 2026: F-07 (label unduhan peta), F-08 (bukti cold start terbatas dan render offline build debug `MODE DEMO`), F-09 (restorasi tab/rencana; PIN tetap terkunci), dan F-10 (kebijakan privasi versi `1.0`, persetujuan lokal, dan hapus data pribadi) telah diterapkan; `dart format` 0 file berubah, `flutter analyze` No issues found!, `flutter test` **88 passed, 0 failed**, dan `flutter build apk --debug` lulus (230.812.236 byte). Rincian F-10 di [`docs/25-f10-privacy-consent.md`](docs/25-f10-privacy-consent.md). Aplikasi tetap **belum production ready** karena NFR-02 `P`, dataset/render rilis nyata, placeholder proposal, dan review pembimbing.

## Keputusan produk

| Aspek | Keputusan |
|---|---|
| Persona utama | Wisatawan pertama kali ke Simeulue |
| Nilai "smart" | Rekomendasi content-based + itinerary otomatis + panduan waypoint offline |
| Real-time | Dibatasi sebagai **sinkronisasi saat online**, bukan WebSocket/live tracking |
| Navigasi | Peta offline + GPS + waypoint terverifikasi, **bukan** turn-by-turn |
| Platform | Android dahulu (APK), iOS menyusul |
| Backend konten | Supabase (Postgres/PostgREST/Storage/RLS) |
| Penyimpanan lokal | Drift/SQLite |
| State management | flutter_riverpod |

## Struktur direktori

```text
docs/01–08            SRS, arsitektur, schema, API, desain, panduan data, testing, evaluasi
docs/09–16            PRD, RTM, analisis sistem, data dictionary, pemetaan roadmap 224 langkah, checklist staging/release
data/templates/       Template pengumpulan & verifikasi data destinasi
data/verified/        3 destinasi terverifikasi + edge + log verifikasi
supabase/migrations/  Migrasi schema Supabase
lib/core/             Geo, database (Drift), config, security
lib/features/         Modul catalog, profile, recommendation, itinerary
test/                 Unit/widget/integration test
```

## Menjalankan (setelah Flutter terpasang)

```powershell
flutter --version          # harus 3.50.0 stable / Dart 3.14.0
flutter pub get
flutter analyze
flutter test
flutter run
```

Konfigurasi Supabase tidak disimpan di source code. Gunakan `--dart-define-from-file` dengan file lokal yang tidak masuk Git; lihat `.env.example`.

## Lisensi & atribut

- `flutter_map_tile_caching` berlisensi **GPL-3.0**. Jika dependensi ini dipakai, source kode aplikasi harus dirilis dengan lisensi kompatibel. Catatan ini wajib dipertahankan dalam dokumentasi tugas akhir.
- Data destinasi harus dicantumkan sumber dan tanggal verifikasinya. Template tersedia di [`data/templates`](data/templates).

## Status implementasi

| Fitur | Status | Bukti ringkas |
|---|---|---|
| SRS, PRD, RTM, analisis, ERD, API contract | Tersedia; validasi internal selesai (finalisasi menunggu pembimbing) | `docs/01`, `docs/09`–`docs/15`; bukti: [`docs/20-prd-srs-validation.md`](docs/20-prd-srs-validation.md) |
| Template data & migrasi Supabase | Tersedia & diterapkan | `data/templates`, `data/verified`, `supabase/migrations/0001_initial.sql`, `supabase/seeds/0002_verified_seed.sql` |
| Scaffold Flutter & dependency | Sudah diimplementasikan | `flutter pub get` sukses |
| Domain murni Dart (geo, rekomendasi, itinerary) | Sudah diimplementasikan & diuji | `lib/core/geo`, `lib/features/*/domain`, `test/features` |
| Skema Drift & kode generate | Sudah diimplementasikan & generator bersih | `dart run build_runner build` |
| UI aplikasi (Jelajah/Rencana/Peta/Profil) | Sudah diimplementasikan | `lib/features/*/presentation`; runtime 4 tab lulus |
| Peta offline & GPS (widget) | Sudah diimplementasikan; region unduhan dari destinasi | `peta_screen.dart`, marker/bearing/panel tile; `offline_region_bounds.dart` menggantikan bounds hardcode 0° |
| Supabase sync (service) | Sudah diimplementasikan & diuji | `sync_service.dart`; auto-sync runtime 23 Nov 2026 |
| Efek visual (glass, elevasi, parallax, state interaksi) | Sudah diimplementasikan & diuji | `core/widgets/effects_scope.dart` dll.; `effects_test.dart` + runtime 24 Nov 2026 |
| Unit/widget test | 88 passed, 0 failed | `flutter test`; golden + aksesibilitas + efek + kontras + manifest Android + config rilis + bounds peta + audit secret + startup/sync/pagination + migrasi Drift + retry/backoff + logger sanitasi + signing env/CI + privasi/consent + hapus data pribadi |
| Migrasi Drift | Eksplisit & diuji | `app_database.dart` (`onUpgrade`); `test/core/database/migration_test.dart` (3 tes) |
| Build APK release | Lulus & signed | `build/app/outputs/flutter-apk/app-release.apk` (71.725.565 byte, konfigurasi dummy verifikasi); `apksigner verify` v2 true/1 signer; `aapt dump permissions` memuat `INTERNET` + lokasi |
| Smoke runtime P0-A (staging) | Lulus dengan catatan | 4 tab, TalkBack ON, `font_scale=2.0`, tanpa banner demo, 0 `E/flutter`/`FATAL`; bukti: [`docs/17-p0a-smoke-evidence.md`](docs/17-p0a-smoke-evidence.md) |
| Stabilitas P1 (error aman, retry/backoff, logger lokal) | Lulus | 73 tes; build 71.725.565 byte + v2/1 signer; smoke staging 4 tab, 0 `E/flutter`/`FATAL`, logcat aman 107 baris; bukti: [`docs/18-p1-stability-evidence.md`](docs/18-p1-stability-evidence.md) |
| P0-C keamanan rilis & CI | Lulus | Password keystore plaintext dihapus; signing via env var terverifikasi (71.725.565 byte, v2/1 signer); workflow CI `.github/workflows/ci.yml`; 77 tes; bukti: [`docs/19-p0c-release-security.md`](docs/19-p0c-release-security.md) |
| Verifikasi final release | Lulus dengan catatan | Smoke `Pixel_7` 4 tab, TalkBack ON + `font_scale=2.0`, 0 `E/flutter`/`FATAL`; 77 tes; bukti: [`docs/21-final-verification.md`](docs/21-final-verification.md) |
| Guard konfigurasi rilis | Lulus | `AppConfig.assertReleaseConfig` menolak `FORCE_DEMO=true` atau Supabase tanpa define saat `kReleaseMode`; diuji di `release_config_test.dart` |
| Fail-fast signing release | Lulus | `android/app/build.gradle.kts`: release tanpa `android/key.properties` gagal dengan pesan eksplisit; debug tetap jalan |
| Override ObjectBox | Lulus | `android/build.gradle.kts`: `allprojects` + `state.executed` + `afterEvaluate` → `compileSdkVersion(37)` tanpa mempatch pub-cache |

Status lengkap 224 langkah: [`docs/15-roadmap-mapping.md`](docs/15-roadmap-mapping.md).
