# 16. Checklist Staging Supabase & Release APK

Dokumen ini melengkapi `docs/07-testing-plan.md` §7.7. Setiap item diisi dengan bukti perintah + hasil.

## A. Staging Supabase (remote)

Prasyarat: akun Supabase, project baru (region terdekat, mis. Singapore).

1. Buat project di dashboard Supabase; catat:
   - `Project URL` → `https://<ref>.supabase.co`
   - `anon (publishable) key` → `sb_publishable_...`
   - `service_role key` → simpan di secret manager, **jangan** di repo.
2. Tautkan CLI:
   ```powershell
   cd C:\fikri\project\apk
   supabase link --project-ref <ref>
   ```
3. Terapkan migrasi + seed (urutan wajib):
   ```powershell
   supabase db push
   # atau manual:
   psql "$env:SUPABASE_DB_URL" -f supabase/migrations/0001_initial.sql
   psql "$env:SUPABASE_DB_URL" -f supabase/seeds/0002_verified_seed.sql
   ```
4. Nonaktifkan demo rows (jika ikut ter-seed):
   ```sql
   UPDATE public.destinations SET is_active = false WHERE source_url IS NULL;
   ```
5. Verifikasi REST + RLS (anon key):
   ```powershell
   curl -s -H "apikey: $env:ANON_KEY" -H "Authorization: Bearer $env:ANON_KEY" `
     "https://<ref>.supabase.co/rest/v1/destinations?is_active=eq.true&select=id,name,source_url"
   # Ekspektasi: 200 OK, 3 baris, source_url terisi.
   ```
6. Verifikasi write ditolak (RLS):
   ```powershell
   curl -s -o /dev/null -w "%{http_code}" -X POST -H "apikey: $env:ANON_KEY" -H "Authorization: Bearer $env:ANON_KEY" `
     -H "Content-Type: application/json" -d '{"name":"x"}' `
     "https://<ref>.supabase.co/rest/v1/destinations"
   # Ekspektasi: 401/403.
   ```
7. Buat `config.staging.json` (gitignored):
   ```json
   {
     "FORCE_DEMO": "false",
     "SUPABASE_URL": "https://<ref>.supabase.co",
     "SUPABASE_ANON_KEY": "sb_publishable_..."
   }
   ```
8. Build + uji APK staging:
   ```powershell
   flutter build apk --debug --dart-define-from-file=config.staging.json
   # Install ke perangkat, verifikasi auto-sync membawa 3 destinasi nyata.
   ```

## B. Release signing

1. Buat keystore (sekali saja, simpan aman + backup):
   ```powershell
   keytool -genkey -v -keystore C:\keys\simeulue-jejak-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias simeulue_jejak
   ```
2. Salin `android/key.properties.example` → `android/key.properties`, isi nilai nyata.
3. Pastikan `key.properties` ada di `.gitignore` (sudah).
4. Build release. File define bersifat gitignored dan tidak boleh dibagikan;
   `FORCE_DEMO=false` ditaruh **terakhir** agar mengalahkan nilai di file:
   ```powershell
   flutter build apk --release `
     --dart-define-from-file <file-konfigurasi-gitignored> `
     --dart-define=FORCE_DEMO=false
   # atau appbundle:
   flutter build appbundle --release `
     --dart-define-from-file <file-konfigurasi-gitignored> `
     --dart-define=FORCE_DEMO=false
   ```
   Release tanpa define akan ditolak `AppConfig.assertReleaseConfig` saat startup.
5. Verifikasi signature (jangan pakai `jarsigner`: build release memakai v2 signing tanpa v1/JAR):
   ```powershell
   $sdk = "$env:LOCALAPPDATA\Android\Sdk"
   # Gunakan JBR bawaan Android Studio; JAVA_HOME lama di C:\fikri\jdk17 tidak valid.
   $env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
   $signer = Get-ChildItem "$sdk\build-tools" -Directory | Sort-Object Name -Descending |
     ForEach-Object { Join-Path $_.FullName 'apksigner.bat' } |
     Where-Object { Test-Path $_ } | Select-Object -First 1
   & $signer verify -v --print-certs build/app/outputs/flutter-apk/app-release.apk
   # Ekspektasi: Verifies; v2 scheme true; Number of signers: 1; CN=rahmadfikri.
   ```

## C. Bukti yang harus dicatat

| Item | Perintah | Hasil yang diharapkan | Status |
|---|---|---|---|
| Staging REST (anon) | `curl .../destinations?is_active=eq.true` | 200 OK, 3 baris (Pulau Pinang, Pulau Mincau, Pantai Lasikin) + source_url | S4 (23 Nov 2026) |
| Staging RLS write | `curl -X POST ...` | 401 + `42501` (row-level security policy violation) | S4 (23 Nov 2026) |
| Release signature | `apksigner verify -v --print-certs ...` | v2 scheme true, 1 signer, SHA-256 `364969eb05f88ae34bac7119a584f798c07ebae71bea6f8cc5ec8c2705f92dda`, DN `CN=rahmadfikri, OU=personal, O=student, L=aceh, ST=aceh, C=62` | S4 (final Fase 7, 24 Nov 2026) |
| Release build | `flutter build apk --release` dengan define verifikasi | APK release signed; **71.725.565 byte** (P1/P0-C, define dummy); artefak P0-A 71.709.181 byte dan Fase 7 71.725.477 byte disimpan sebagai perbandingan | S4 |
| Format & statik final | `dart format lib test`; `dart format --output=none --set-exit-if-changed lib test`; `flutter analyze`; `flutter test` | 0 file berubah; No issues found!; **80 passed, 0 failed** (terbaru 26 Nov 2026 setelah F-07; 25 Nov: 77; P1: 73; P0-A: 66; Fase 7: 52) | S4 |
| Build/signing/runtime pasca Fase 1–2 | `flutter build apk --release`; `apksigner verify`; smoke emulator | **Sudah diulang** di Fase 7 dengan artefak final; lulus | S4 |
| Fail-fast signing | Kredensial env/file tidak tersedia, jalankan release lalu debug | Release gagal lebih awal dengan pesan eksplisit; debug sukses. Guard negatif Fase 3 lulus; P0-C memperkuat pesan "Build release membutuhkan kredensial penandatanganan" dan build env sukses | S3 (negatif Fase 3 S4; belum diulang P0-C) |
| ObjectBox compileSdk | `flutter clean`; `flutter pub get`; `flutter build apk --release` dengan pub-cache `compileSdkVersion 31` | Build sukses karena override repo-side; pub-cache tidak dimodifikasi | S4 (Fase 3) |
| Runtime efek pasca-integrasi | Install `app-release.apk` ke emulator-5554, TalkBack ON + `font_scale=2.0`, buka 4 tab | Jelajah/Rencana/Peta/Profil terpilih sesuai target (23/12/32/19 node Semantics); 0 error logcat; screenshot `docs/evidence/effects_post_*.png` | S4 (24 Nov 2026) |
| Runtime final Fase 7 | Install release APK ke emulator-5556 (`Pixel_10_Pro_XL`, Android release 17), TalkBack ON + `font_scale=2.0`, buka 4 tab | 4 tab & konten terdeteksi; 0 FATAL/Exception/Flutter error di logcat aplikasi; screenshot `docs/evidence/fase7_final_*.png` | S4 (24 Nov 2026) |
| Izin manifest release | `aapt dump permissions build/app/outputs/flutter-apk/app-release.apk` | `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `ACCESS_NETWORK_STATE`, `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | S4 (25 Nov 2026) |
| Guard konfigurasi rilis | `flutter test test/core/config/release_config_test.dart test/quality/android_manifest_test.dart test/features/maps/offline_region_bounds_test.dart` | Release tanpa `FORCE_DEMO=false`/Supabase ditolak; manifest memuat 3 izin; bounds peta berasal dari destinasi (bukan 0°) | S4 (25 Nov 2026) |
| Smoke runtime P0-A (staging) | Install APK staging ke `Pixel_7` / `emulator-5554`, TalkBack ON + `font_scale=2.0`, buka 4 tab, tekan `Unduh` | 4 tab terdeteksi; tanpa banner demo; data nyata tampil; 0 `E/flutter`/`FATAL EXCEPTION`; bukti `docs/17-p0a-smoke-evidence.md` dan `docs/evidence/p0a_smoke_*.png` | S4 (25 Nov 2026) |
| P1 stabilitas: build & signature | `flutter build apk --release` dummy verifikasi + build staging gitignored (nilai tidak dicatat), lalu `apksigner verify -v` | `app-release-p1-verify.apk` dan `app-release.apk` staging masing-masing **71.725.565 byte**; v2 scheme true, 1 signer; artefak kanonik dikembalikan ke dummy verification build | S4 (25 Nov 2026) |
| P1 stabilitas: smoke runtime staging | Install APK staging ke `Pixel_7` / `emulator-5554`, TalkBack ON + `font_scale=2.0`, buka 4 tab, ambil logcat tersanitasi | 4 tab terdeteksi; tanpa banner demo; 0 `E/flutter`/`FATAL EXCEPTION`/`Force finishing`; bukti `docs/18-p1-stability-evidence.md` dan `docs/evidence/p1_stability_*` | S4 (25 Nov 2026) |
| P0-C signing tanpa plaintext | `android/app/build.gradle.kts` + `key.properties` + `test/quality/release_signing_env_test.dart` | Kredensial dari environment variable; password plaintext dihapus; 4 tes lulus; guard rilis tetap gagal tanpa kredensial | S4 (25 Nov 2026) |
| P0-C build env & CI | Build release dengan env var; `.github/workflows/ci.yml` | `app-release-p0c-env-verify.apk` **71.725.565 byte**, v2 true/1 signer; CI verify + build release memakai repository secret, tanpa deploy; bukti `docs/19-p0c-release-security.md` | S4 (25 Nov 2026) |
| Verifikasi final release | Install artefak tersigned ke `Pixel_7` / `emulator-5554`, TalkBack ON + `font_scale=2.0`, buka 4 tab | 4 tab terdeteksi, tanpa banner demo, 0 `E/flutter`/`FATAL EXCEPTION`/`Force finishing`; bukti `docs/21-final-verification.md` | S4 (25 Nov 2026) |

Catatan 25 Nov 2026: guard `AppConfig.assertReleaseConfig` kini menolak release yang memakai `FORCE_DEMO=true` atau tanpa `SUPABASE_URL`/`SUPABASE_ANON_KEY`. Build verifikasi P0-A/P1 memakai define dummy hanya untuk menguji manifest, signing, dan kompilasi rilis; **bukan artefak produksi**. Artefak staging terpisah dibangun dengan file define gitignored sesuai perintah di atas (nilai tidak dicatat) dan **telah di-smoke-test** dua kali (P0-A dan P1): 4 tab terdeteksi dengan TalkBack ON + `font_scale=2.0`, tanpa banner demo, 0 `E/flutter`/`FATAL EXCEPTION`; bukti di [`docs/17-p0a-smoke-evidence.md`](17-p0a-smoke-evidence.md) dan [`docs/18-p1-stability-evidence.md`](18-p1-stability-evidence.md). Setelah smoke P1, `app-release.apk` dikembalikan dari `app-release-p1-verify.apk` agar artefak kanonik memakai konfigurasi dummy verifikasi. Artefak Fase 7 sebelum perbaikan disimpan sebagai `app-release-before-p0a.apk` di folder output. Tidak ada deploy produksi, migrasi produksi, rotasi kunci, atau unggah toko yang dilakukan.

## D. Catatan ObjectBox (solusi final)

Patch pub-cache `objectbox_flutter_libs-4.3.1\android\build.gradle` (`compileSdkVersion 31 -> 37`) **tidak dipakai lagi** dan sudah dikembalikan ke nilai awal `31`. Solusi final berada di repositori, tepatnya `android/build.gradle.kts`:

```kotlin
allprojects {
    // Beberapa project (mis. includeBuild Flutter) sudah dievaluasi saat root
    // dikonfigurasi; untuk itu afterEvaluate tidak bisa didaftarkan lagi.
    if (!state.executed) {
        afterEvaluate {
            if (pluginManager.hasPlugin("com.android.library") ||
                pluginManager.hasPlugin("com.android.application")
            ) {
                extensions.configure<com.android.build.gradle.BaseExtension> {
                    compileSdkVersion(37)
                }
            }
        }
    }
}
```

Bentuk ini diperlukan karena `plugins.withId` ditimpa skrip library, `subprojects { afterEvaluate }` terlambat untuk sebagian proyek, `gradle.projectsEvaluated` terlalu lambat untuk `compileSdk`, dan `gradle.beforeProject` gagal pada Kotlin DSL. Setelah `flutter clean` + `flutter pub get` + `flutter build apk --release`, hash pub-cache tidak berubah dan build lulus. Warning KGP ("applies Kotlin Gradle Plugin") non-fatal; bisa dibiarkan.