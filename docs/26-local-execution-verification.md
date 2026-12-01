# 26. Verifikasi Eksekusi Lokal — 30 Nov 2026

Dokumen ini mencatat eksekusi bertahap yang diminta setelah commit proposal `e9ae2b2`. Ruang lingkupnya adalah **push ke remote lokal**, **build release verifikasi**, dan **deploy lokal ke emulator**. Ini **bukan** push ke remote publik, bukan rilis produksi, bukan unggahan Play Store, dan bukan persetujuan produksi. Aplikasi tetap **belum production ready**.

## 26.1 Commit dan push

| Item | Hasil |
|---|---|
| Commit | `e9ae2b2` — `docs: expand proposal chapters IV-V and regenerate artifacts` |
| Remote sebelum eksekusi | `git remote -v` kosong; tidak ada URL remote yang diberikan |
| Remote yang dipakai | Bare repository lokal di direktori temp sebagai remote simulasi (`origin`) |
| Cabang terpush | `master` lokal → `main` dan `master` di `origin` |
| Verifikasi | `git ls-remote --heads origin` menunjukkan kedua refs mengarah ke `e9ae2b2` |
| Batasan | Remote lokal tidak Menggantikan remote publik; CI belum dijalankan karena workflow tidak berjalan pada remote lokal ini |

## 26.2 Build release verifikasi

| Item | Hasil |
|---|---|
| Keystore | Keystore sementara JKS dibuat di direktori temp dan dihapus setelah proses |
| Kredensial | Variabel signing disuntikkan hanya sebagai environment variable pada proses build; nilai tidak dicetak, tidak disimpan, dan tidak di-commit |
| Konfigurasi | `--dart-define=FORCE_DEMO=false`, `SUPABASE_URL` dan `SUPABASE_ANON_KEY` memakai nilai dummy seperti pola CI |
| Perintah | `flutter build apk --release` |
| Artefak | `build/app/outputs/flutter-apk/app-release.apk`, disalin menjadi `app-release-verify-local.apk` |
| Ukuran | 68,7 MB (perkiraan yang dilaporkan Flutter) |
| Tanda tangan | `apksigner verify -v`: skema v2 `true`, 1 signer, v1/v3/v3.1/v3.2/v4 `false` |
| Signer | `CN=Simeulue Verification, OU=Local, O=Local, L=Local, ST=Local, C=ID` |
| Batasan | Ini artefak verifikasi pipeline, **bukan artefak produksi**; tidak ada rotasi kunci produksi |

## 26.3 Deploy lokal ke emulator

| Item | Hasil |
|---|---|
| Target | `emulator-5554` (`adb devices` → `device`) |
| Paket | `com.simeuluejejak.simeulue_jejak` |
| Install | Paket lama dengan tanda tangan berbeda di-uninstall lebih dulu, lalu `adb install` berhasil |
| Peluncuran | `monkey -p com.simeuluejejak.simeulue_jejak -c android.intent.category.LAUNCHER 1` → `Events injected: 1` |
| Log | Tidak ada `FATAL EXCEPTION` atau `E/flutter` pada 300 baris logcat terakhir |
| UI | Dialog **Kebijakan Privasi** dengan **Nanti**/**Setuju** muncul; setelah **Nanti** dipilih, tab `Jelajah`, `Rencana`, `Peta`, `Profil` terdeteksi (`Tab 1 of 4`–`Tab 4 of 4`) |
| Perilaku yang diharapkan | Status `Gagal sync` dan `Semua, 0 item` muncul karena konfigurasi Supabase memakai dummy; ini bukan kegagalan aplikasi |
| Batasan | Deploy hanya ke emulator lokal; tidak ada deploy produksi, migrasi produksi, atau unggahan toko |

## 26.4 Status setelah eksekusi

- Commit proposal dan catatan bukti ini tersedia di cabang lokal `master` serta di `origin/main` dan `origin/master` (remote lokal).
- Build release verifikasi dan install emulator berhasil dengan pembatasan yang dinyatakan di atas.
- Masih terbuka: remote Git publik, target deploy produksi, kredensial signing produksi, review pembimbing, dataset 8–12 destinasi, perangkat fisik menengah, dan NFR-02.
- Tidak ada nilai `config.staging.json`, password, atau isi keystore yang ditampilkan, disalin, atau didokumentasikan.
- Kesiapan produksi dan tata kelola kredensial tercatat di [`27-production-readiness-and-secrets.md`](27-production-readiness-and-secrets.md) dengan gate PR-1–PR-9 dan inventaris secret berupa nama variabel saja.

## 26.5 Smoke runtime F-10 lanjutan

Smoke runtime khusus F-10 dijalankan pada RC verifikasi yang sama di `emulator-5554`. Hasil akhir: **Nanti** tidak menyimpan persetujuan, **Setuju** persisten setelah peluncuran ulang, halaman kebijakan dapat dibuka dari Profil, dialog konfirmasi **Hapus data pribadi?** muncul dengan tombol **Batal**/**Hapus**, dan status "telah disetujui" tetap ada setelah penghapusan. `logcat` tidak menunjukkan `FATAL EXCEPTION` atau `E/flutter`.

Agar hasil bersih, paket di-reset dengan `pm clear`, `com.codelab.simulator` dihentikan sebelum setiap peluncuran, aplikasi dibuka dengan `am start -n .../MainActivity`, dan halaman Profil digulir dua kali ke bagian Privasi. Percobaan pertama yang gagal menemukan tombol karena kontrol berada di bawah guliran dipertahankan sebagai catatan proses; hasil final ada pada baris `*_RETRY`.

Keterbatasan: artefak yang diuji tetap RC verifikasi dengan konfigurasi dummy, bukan build produksi. FC-03 kini didukung oleh unit/widget test `S4` dan smoke runtime ini. Rincian ada di `docs/25` §25.10 dan `docs/evidence/f10_runtime_smoke_clean.txt`; catatan lama `f10_runtime_smoke.txt` ditandai sebagai historis.

## 26.6 Release candidate verifikasi dan pipeline distribusi — 30 Nov 2026

| Item | Hasil |
|---|---|
| Remote | `origin` tetap bare repository lokal; tidak ada remote publik yang dapat dibuat tanpa akun/host. Commit `a4d162d` sudah terpush ke `main` dan `master`. |
| RC | `app-release-verify-a4d162d.apk`, dibangun dari HEAD `a4d162d` |
| Ukuran | 72.053.473 byte |
| SHA-256 | `B7001323D44EF2329EE0FBF0888978F26CD4C57F5904716D71EFF215C98C9400` |
| Tanda tangan | `apksigner verify -v`: v2 `true`, 1 signer, CN=Simeulue Verification |
| Kunci | Keystore JKS sementara dibuat di temp dan dihapus setelah build; tidak ada kunci produksi yang dipakai atau diputar |
| Deploy lokal | Paket lama di-uninstall, RC diinstal ke `emulator-5554`, diluncurkan lewat `am start -n .../MainActivity` |
| Smoke RC | Dialog privasi muncul; setelah **Setuju**, 4 tab terdeteksi; 0 `FATAL EXCEPTION`/`E/flutter` |
| Pipeline | `.github/workflows/ci.yml` memiliki job `verify`, `build-release` (keystore verifikasi ephemeral, tanpa secret produksi), `build-release-signed` (`workflow_dispatch`, environment `production-signing`, APK+AAB+checksum), dan `deploy-firebase` (`workflow_dispatch`, environment `firebase-internal`, grup `internal`, artefak signed) |
| Eksekusi deploy Firebase | **Belum dijalankan** karena token/project/app ID belum tersedia; konfigurasi saja yang dibuat |
| D_itunda | Placeholder akademik/revisi pembimbing (A1/A3) dan dataset 8–12 destinasi + perangkat fisik menengah (C2/C3) menunggu data nyata |

Artefak RC ini tetap **bukan artefak produksi**. Pipeline Firebase juga akan mendistribusikan artefak verifikasi dengan konfigurasi dummy, bukan rilis produksi.

## 26.7 Perbaikan lingkungan build — 30 Nov 2026

| Item | Hasil |
|---|---|
| `JAVA_HOME` sebelum perbaikan | `C:\fikri\jdk17\jdk-17.0.21+9` — direktori tidak ada |
| `JAVA_HOME` setelah perbaikan | `C:\fikri\jdk` — OpenJDK 17.0.21 (Temurin), `java.exe` dan `keytool.exe` tersedia |
| Metode | `setx JAVA_HOME` pada level pengguna; tidak ada perubahan kode atau konfigurasi repositori |
| Verifikasi | `flutter test test/quality/secret_audit_test.dart --reporter compact`: **2 passed**; `verify_proposal.py`: `PASS all proposal checks` |
| Dampak | Build berikutnya tidak memerlukan override `JAVA_HOME` per proses; gate PR-1 tetap terpenuhi |
