# Bukti P0-C — keamanan penandatanganan dan CI — 25 Nov 2026

## 1. Tujuan

Menghilangkan password keystore plaintext dari file repositori dan menyiapkan jalur CI yang memakai secret terenkripsi. Tidak ada rotasi kunci, perubahan alias, perubahan `applicationId`, deploy, migrasi produksi, atau unggah Play Store.

## 2. Perubahan

| Area | File | Perubahan |
|---|---|---|
| Signing Gradle | `android/app/build.gradle.kts` | Kredensial dibaca dari environment variable `SIMEULUE_STORE_PASSWORD`, `SIMEULUE_KEY_PASSWORD`, `SIMEULUE_KEY_ALIAS`, `SIMEULUE_KEYSTORE_FILE`; `key.properties` hanya boleh berisi metadata atau penanda `env:...`; guard rilis tetap gagal tanpa kredensial dan tanpa fallback debug. |
| Template lokal | `android/key.properties.example` | Tidak lagi berisicontoh password; hanya penanda `env:` dan daftar variable. |
| File lokal | `android/key.properties` | Nilai `storePassword`/`keyPassword` diganti penanda `env:`; `storeFile` dan `keyAlias` dipertahankan. **Nilai lama tidak ditampilkan, tidak disalin, dan tidak diputar.** |
| CI | `.github/workflows/ci.yml` | Job `verify` (format, analyze, test) + job `build-release` (decode keystore dari secret ke `$RUNNER_TEMP`, build APK verifikasi, upload artefak). Tidak ada job deploy. |
| Uji kualitas | `test/quality/release_signing_env_test.dart` | 4 tes: env var dipakai Gradle, template hanya penanda `env:`, `key.properties` lokal bebas password plaintext, CI memakai repository secret tanpa `echo` nilai. |

Nama repository secret yang wajib diset sebelum workflow release dapat berjalan:

- `SIMEULUE_KEYSTORE_BASE64` — keystore release dalam base64
- `SIMEULUE_STORE_PASSWORD`
- `SIMEULUE_KEY_PASSWORD`
- `SIMEULUE_KEY_ALIAS`

Nilai secret tidak disimpan di repo, tidak dicetak di log, dan tidak didokumentasikan.

## 3. Build lokal tanpa plaintext

Contoh pola aman untuk menyuntikkan password dari secret manager ke environment variable sesi (nilai tidak ditampilkan):

```powershell
function Set-SecretEnv {
  param([string]$Name, [string]$Prompt)
  $secure = Read-Host $Prompt -AsSecureString
  $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
  try {
    Set-Item "env:$Name" -Value ([Runtime.InteropServices.Marshal]::PtrToStringUni($bstr))
  } finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
  }
}

Set-SecretEnv SIMEULUE_STORE_PASSWORD 'Store password'
Set-SecretEnv SIMEULUE_KEY_PASSWORD 'Key password'
$env:SIMEULUE_KEY_ALIAS = '<alias dari secret manager>'
$env:SIMEULUE_KEYSTORE_FILE = '<path absolut keystore>'

flutter build apk --release `
  --dart-define=FORCE_DEMO=false `
  --dart-define=SUPABASE_URL=<dari secret manager> `
  --dart-define=SUPABASE_ANON_KEY=<dari secret manager>
```

CI memakai define dummy (`https://example.invalid` / `dummy-anon-key`) hanya untuk memvalidasi pipeline. Artefaknya diberi nama `app-release-ci-verify` dan **bukan** artefak produksi.

## 4. Verifikasi

| Perintah | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | 0 file berubah |
| `flutter analyze` | No issues found! |
| `flutter test --reporter compact` | **77 passed, 0 failed** pada sesi P0-C (73 sebelumnya + 4 tes P0-C); **80 passed, 0 failed** pada 26 Nov setelah 3 tes F-07 |
| Build release memakai env var (nilai diambil dari `key.properties` lama dalam satu proses, tidak dicetak) | Lulus; `app-release-p0c-env-verify.apk` **71.725.565 byte** |
| `apksigner verify -v` pada artefak env | `Verifies`, v2 scheme `true`, 1 signer |
| Audit secret otomatis | Lulus bersama 77 tes P0-C (80 tes pada 26 Nov); tidak ada password plaintext yang terdeteksi di file teks repo |
| Guard rilis | `build.gradle.kts` melempar `GradleException` bila release diminta tanpa file/env signing; tidak ada fallback `signingConfigs.debug` |

Peringatan Gradle `objectbox_flutter_libs` memakai KGP tetap non-fatal dan sudah tercatat di `docs/16`.

## 5. VCS

Repository Git diinisialisasi di root proyek. `.gitignore` sudah menutup `android/key.properties`, `config.local.json`, `config.staging.json`, `.env*`, `/build/`, `/android/build/`, `/test/golden/failures/`, `/supabase/.branches/`, dan direktori hasil build. Commit awal `197b207` hanya memuat file aman; commit lanjutan `b735762` memindahkan artefak hasil generate ke dalam ignore. Tidak ada secret, keystore, atau APK yang di-commit. Remote, push, dan deploy **tidak dilakukan**.

## 6. Kesimpulan dan sisa pekerjaan

P0-C selesai: password keystore tidak lagi tersimpan plaintext, release build tetap terverifikasi memakai environment variable, dan CI dasar tersedia tanpa langkah deploy. Status aplikasi **belum production ready**. Pekerjaan yang masih terbuka: crash reporting eksternal bila disetujui (tidak ditambahkan pada F-10) serta validasi akhir PRD/SRS dengan pembimbing; kebijakan privasi/konsent lokal telah diselesaikan pada 29 Nov (`docs/25`). Verifikasi pasca-patch F-09 selesai pada 29 Nov (`docs/23` §23.9; TC-32/34/35 `S4`, TC-33 `P`). Kosakata UI peta (F-07) telah dikoreksi pada 26 Nov lewat unit test; label baru kemudian tercatat pada UI dump F-08 (`f08_offline_window_peta.xml`, build debug `MODE DEMO`), bukan pada build rilis baru.
