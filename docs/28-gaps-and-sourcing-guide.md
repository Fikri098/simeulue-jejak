# 28. Kekurangan Kelengkapan Proyek dan Panduan Sumbernya â€” 1 Des 2026

Status dokumen: **panduan internal**, bukan persetujuan pembimbing, bukan bukti rilis produksi, dan bukan izin distribusi. Aplikasi Simeulue Jejak tetap **belum production ready** sampai seluruh kekurangan pada dokumen ini tertutup dengan bukti yang dapat diperiksa.

Dokumen ini menjawab dua hal:

1. **Apa saja yang masih kurang** agar proyek lengkap dan siap dipertanggungjawabkan.
2. **Di mana dan bagaimana mendapatkan atau mencari** data, kredensial, perangkat, maupun keputusan yang dibutuhkanâ€”tanpa mengarang data dan tanpa membocorkan nilai rahasia.

---

## 28.1 Ringkasan kekurangan

| ID | Gate | Kekurangan | Dampak | Status |
|---|---|---|---|---|
| G-01 | PR-6 | Remote GitHub tersedia (`Fikri098/simeulue-jejak`), `main`/`master` sinkron; CI push **hijau** untuk `2644b9e` (run #3) dan `27a2c15` (run #4, 10 Des 2026) | Jejak publik ada; gate CI push terverifikasi. Job signed/deploy ter-skip pada push (per desain: butuh `workflow_dispatch` + secret). | Terpenuhi (push) |
| G-02 | PR-5 | Secret signing dinyatakan sudah diset pemilik di GitHub (9 Des 2026); job `build-release-signed` belum dijalankan dan belum ada artefak signed untuk diverifikasi | Tanda tangan belum terbukti; artefak produksi belum ada | Parsial |
| G-03 | PR-5 | Konfigurasi runtime nyata (Supabase URL + anon key) **belum** diset (konfirmasi pemilik, 9 Des 2026); build masih memakai dummy | Aplikasi belum terhubung ke backend nyata; `build-release-signed` akan gagal di guard secret | Terbuka |
| G-04 | PR-6 | Firebase secrets `FIREBASE_TOKEN`/`FIREBASE_PROJECT`/`FIREBASE_APP_ID` **belum** diset (konfirmasi pemilik, 9 Des 2026) | Deploy internal belum terbukti | Terbuka |
| G-05 | PR-2 | Perangkat fisik Android menengah belum tersedia; tidak ada `adb device` | FR belum terverifikasi di perangkat nyata | Terbuka |
| G-06 | PR-4 | Dataset baru 3 destinasi; target 8â€“12 destinasi terverifikasi belum tercapai | Render offline dan rekomendasi belum diuji dengan data nyata | Terbuka |
| G-07 | PR-3 | NFR-02 terukur 10x pada **emulator** dengan build profile demo (median 1040 ms, 10/10 < 3 s); belum diukur di perangkat fisik dengan build rilis data nyata | Emulator bukan perangkat menengah; angka belum boleh diklaim sebagai NFR-02 final | Parsial |
| G-08 | PR-8 | Placeholder akademik belum diisi | Proposal belum final secara administratif | Terbuka |
| G-09 | PR-8 | Revisi dan persetujuan pembimbing belum ada | Proposal belum disetujui secara akademik | Terbuka |
| G-10 | PR-9 | Runbook backup/restore staging didokumentasikan (`docs/29-backup-restore-runbook.md`), tetapi **belum diuji** pada staging nyata | Prosedur ada; pemulihan belum terbukti | Parsial (draf) |
| G-11 | PR-9 | Draf keputusan observabilitas dibuat (`docs/30-observability-decision.md`); keputusan final pemilik/pembimbing belum ada | Status log masih lokal saja sampai ada keputusan | Parsial (draf) |
| G-12 | PR-9 | Izin eksplisit untuk Play Store internal belum diberikan | Tidak ada unggahan ke Konsol Play | Terbuka |

Gate **PR-1** (format/analyze/test) dan **PR-7** (audit secret) sudah terpenuhi. Keduanya tidak termasuk tabel di atas.

### 28.1.1 Status secret (konfirmasi pemilik, 9 Des 2026)

Hanya status boolean; tidak ada nilai secret yang dicatat di dokumen ini atau di chat.

| Secret | Status | Konsekuensi |
|---|---|---|
| `SIMEULUE_KEYSTORE_BASE64`, `SIMEULUE_STORE_PASSWORD`, `SIMEULUE_KEY_PASSWORD`, `SIMEULUE_KEY_ALIAS` | Sudah diset (dinyatakan pemilik) | Job signed bisa decode keystore, tetapi belum pernah dijalankan |
| `SUPABASE_URL`, `SUPABASE_ANON_KEY` | **Belum** | `build-release-signed` berhenti di pemeriksaan secret; guard `assertReleaseConfig` menolak release tanpa Supabase |
| `FIREBASE_TOKEN`, `FIREBASE_PROJECT`, `FIREBASE_APP_ID` | **Belum** | `deploy-firebase` tidak dapat dijalankan |

Karena G-03 belum tertutup, satu-satunya artefak yang bisa dibuat dan dijalankan sekarang adalah build **demo** (debug) atau **profile** (AOT, demo). Keduanya bukan artefak produksi.


---

## 28.2 Detail dan cara mendapatkan tiap kekurangan

### G-01 â€” Remote Git publik

| Aspek | Keterangan |
|---|---|
| Kriteria selesai | Commit terpush ke host publik, `main`/`master` sinkron, CI host hijau. |
| Sumber | Akun GitHub, GitLab, atau Bitbucket milik Anda/institusi. Buat repositori baru dengan visibilitas sesuai kebijakan. |
| Cara mencari/mendapat | Siapkan SSH key: `ssh-keygen -t ed25519 -C "<email>"`. Tambahkan **public key** ke pengaturan host. Dapatkan URL SSH dari halaman repo. Tambahkan remote: `git remote add public <URL_SSH>`, lalu `git push -u public master:main` dan `git push public master:master`. Aktifkan branch protection pada `main`. |
| Verifikasi | `git remote -v`, `git ls-remote --heads public`, URL run CI. |
| Bukti | Output `ls-remote` dan run CI yang hijau. |
| Larangan | Token/password tidak dikirim ke chat; `origin` lokal tetap dipertahankan sebagai backup. |

### G-02 â€” Keystore produksi dan secret signing

| Aspek | Keterangan |
|---|---|
| Kriteria selesai | Artefak ditandatangani kunci produksi; `apksigner verify -v` v2 `true`; checksum tersimpan; tidak ada secret bocor. |
| Sumber | Keystore produksi dibuat dan dimiliki oleh pemilik proyek, disimpan di secret manager host/perpustakaan kunci institusi. **Bukan** kunci verifikasi ephemeral. |
| Cara mencari/mendapat | Buat keystore di mesin aman dengan `keytool -genkeypair -alias <alias> -keyalg RSA -keysize 2048 -validity 3650 -storetype JKS -keystore <path>` dan jawab prompt langsung di terminal. Encode ke base64 secara lokal: `base64 -w0 <path> > <path>.b64` (Linux) atau `[Convert]::ToBase64String([IO.File]::ReadAllBytes('<path>'))` (PowerShell). Unggah isi base64 ke secret manager sebagai `SIMEULUE_KEYSTORE_BASE64`. Isi juga `SIMEULUE_STORE_PASSWORD`, `SIMEULUE_KEY_PASSWORD`, `SIMEULUE_KEY_ALIAS`. |
| Verifikasi | Jalankan `workflow_dispatch` pada job `build-release-signed`; periksa hasil `apksigner` dan `checksums-signed.txt`. |
| Bukti | URL run CI, hasil verifikasi tanda tangan, checksum. |
| Larangan | Nilai keystore/password tidak dikirim ke chat, tidak di-commit, tidak dicetak di log, tidak diputar tanpa izin. |

### G-03 â€” Konfigurasi runtime nyata

| Aspek | Keterangan |
|---|---|
| Kriteria selesai | Build tidak memakai `https://example.invalid` / `dummy-anon-key`; label demo tidak muncul saat `FORCE_DEMO=false`. |
| Sumber | Dashboard Supabase milik pemilik: Project URL dan **publishable/anon key**. Tidak boleh memakai `service_role` key di aplikasi. |
| Cara mencari/mendapat | Salin URL dan anon key dari Supabase Dashboard â†’ Project Settings â†’ API. Simpan sebagai repository secrets `SUPABASE_URL` dan `SUPABASE_ANON_KEY`. File `config.staging.json` tetap gitignored. |
| Verifikasi | Build signed memakai `--dart-define=SUPABASE_URL="$SUPABASE_URL"` dan `SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY"`; smoke UI menunjukkan data nyata, bukan banner demo. |
| Bukti | Log build (tanpa nilai secret), tangkapan UI/katalog, checksum. |
| Larangan | Jangan menaruh URL/key nyata di Markdown, DOCX, PDF, atau chat. |

### G-04 â€” Firebase App Distribution internal

| Aspek | Keterangan |
|---|---|
| Kriteria selesai | Rilis signed muncul di grup `internal`, tester menginstal dan smoke 4 tab lolos, rollback terdokumentasi. |
| Sumber | Firebase Console: project, Android app dengan package `com.simeuluejejak.simeulue_jejak`, App ID, dan grup tester internal. Token CLI diperoleh dari `firebase login:ci` di mesin pemilik. |
| Cara mencari/mendapat | Buat/akses project Firebase â†’ Add app â†’ Android â†’ catat App ID. Buat grup tester `internal`. Jalankan `firebase login:ci` secara lokal, hasil token disimpan sebagai `FIREBASE_TOKEN`. Isi juga `FIREBASE_PROJECT` dan `FIREBASE_APP_ID`. Jalankan `workflow_dispatch` dengan environment `firebase-internal`. |
| Verifikasi | `firebase appdistribution:releases:list`; instal oleh tester; `uiautomator dump` menunjukkan 4 tab; 0 `E/flutter`/`FATAL EXCEPTION`. |
| Bukti | URL run CI, daftar release, hasil smoke tester. |
| Larangan | Token tidak dikirim ke chat; job tidak dijalankan otomatis pada push. |

### G-05 â€” Perangkat fisik Android menengah

| Aspek | Keterangan |
|---|---|
| Kriteria selesai | FR-01â€“FR-10 terverifikasi pada perangkat fisik menengah, bukan emulator. |
| Sumber | Perangkat pinjaman dari laboratorium, dosen, atau rekan; minimal Android 12, RAM sekitar 4 GB, layar ~1080p. Catat merk/model/OS/RAM. |
| Cara mencari/mendapat | Aktifkan USB debugging, hubungkan via USB, jalankan `adb devices`, setujui prompt RSA. Verifikasi spesifikasi: `adb shell getprop ro.build.version.release`, `adb shell getprop ro.product.model`, `adb shell dumpsys meminfo <package>`. |
| Verifikasi | Logcat bersih, 4 tab berfungsi, TalkBack dan teks besar tetap terbaca. |
| Bukti | `docs/evidence/device_smoke.txt` berisi identitas perangkat dan hasil uji. |
| Larangan | Emulator tidak boleh diklaim sebagai perangkat fisik. |

### G-06 â€” Dataset 8â€“12 destinasi terverifikasi

| Aspek | Keterangan |
|---|---|
| Kriteria selesai | 8â€“12 baris valid di `data/verified/destinations.csv`, seed SQL dihasilkan dan terpasang di staging, label demo hilang saat `FORCE_DEMO=false`. |
| Sumber | Situs resmi pemerintah daerah/dinas pariwisata, peta publik (Google Maps/OpenStreetMap) dengan atribusi, atau observasi lapangan. Setiap baris wajib mencantumkan metode dan sumber. |
| Cara mencari/mendapat | Salin `data/templates/destinations.csv` ke `data/verified/`. Isi kolom: `id, slug, name, category, latitude, longitude, description, opening_hours, price_range, contact, access_status, tags, source_url, source_note, verified_by, verified_at, verification_method, notes, typical_visit_minutes`. Koordinat dapat diambil dari GPS ponsel atau fitur "What's here" peta; jam buka hanya diisi jika sumber menyebutkan; jika tidak, tulis `null`. Isi `travel_edges.csv` dengan label `estimasi_peta` untuk estimasi. Tambahkan baris baru ke `verification_log.csv` (jangan timpa). Jalankan `python scripts/validate_dataset.py`, lalu `python scripts/csv_to_seed.py`. |
| Batas wilayah | Latitude `2.1â€“2.9`, longitude `95.0â€“96.5` (positif). |
| Verifikasi | Validasi lulus, seed SQL dibuat, UI menampilkan destinasi nyata tanpa `"MODE DEMO â€” bukan data nyata"`. |
| Bukti | CSV, `supabase/seeds/0002_verified_seed.sql`, log verifikasi. |
| Larangan | Nama, koordinat, jam buka, harga, dan tanggal verifikasi tidak boleh direka. |

### G-07 â€” Pengukuran NFR-02

| Aspek | Keterangan |
|---|---|
| Kriteria selesai | Cold start terukur 10 kali di perangkat fisik dengan dataset nyata; komputasi â‰¤50 destinasi < 500 ms. |
| Sumber | Perangkat dari G-05 + dataset dari G-06. Acuan metode: `docs/22-f08-performance-offline-evidence.md` dan RTM TC-17/TC-18. |
| Cara mencari/mendapat | Untuk setiap percobaan: `adb shell am force-stop com.simeuluejejak.simeulue_jejak`, lalu `adb shell am start -W -n com.simeuluejejak.simeulue_jejak/.MainActivity`. Catat `TotalTime`/`Fully drawn`. Ulangi 10 kali. Ukur komputasi dengan `flutter test test/performance/benchmark_test.dart` (baseline saat ini 34 ms) dan memori via `dumpsys meminfo`. |
| Aturan keputusan | NFR-02 berubah `P` â†’ `S4` **hanya jika 10/10 percobaan < 3000 ms** di perangkat fisik. Jika ada outlier, tetap `P` dan laporkan apa adanya. |
| Verifikasi | Tabel 10 percobaan, median, maksimum, dan keputusan status. |
| Bukti | `docs/evidence/nfr02_coldstart.txt`, `docs/evidence/nfr02_benchmark.txt`. |
| Larangan | Status tidak boleh dinaikkan demi rilis tanpa bukti. |

### G-08 â€” Identifier dan jadwal akademik

| Aspek | Keterangan |
|---|---|
| Kriteria selesai | Seluruh placeholder di proposal terisi di `.md`, `.docx`, dan `.pdf`. |
| Sumber | Kartu Rencana Studi/transkrip untuk nama dan NIM; data dosen dari fakultas; jadwal seminar dari pengumuman resmi; konversi Hijriah dari kalender terverifikasi. |
| Cara mencari/mendapat | Isi persis placeholder berikut: `[Nama Mahasiswa]`, `[NIM]`, `[Pembimbing I]`, `[Pembimbing II]`, `Hari/Tanggal: [Hari, Tanggal Seminar]`, `[Tahun Hijriah]`. |
| Verifikasi | Pencarian placeholder menghasilkan 0 hasil; `python <path>\verify_proposal.py` â†’ `PASS all proposal checks`. |
| Bukti | Artefak proposal final dan log verifier. |
| Larangan | Nama, NIM, dosen, atau tanggal tidak boleh dikarang. |

### G-09 â€” Revisi dan persetujuan pembimbing

| Aspek | Keterangan |
|---|---|
| Kriteria selesai | Setiap catatan pembimbing ditindaklanjuti; proposal ditandatangani/disetujui. |
| Sumber | File revisi, email, atau anotasi PDF dari pembimbing I/II. |
| Cara mencari/mendapat | Buat log revisi: `ID | Lokasi | Temuan | Tindakan | Status | Bukti`. Terapkan ke `proposal/proposal-bab1-3.md`, lalu regenerasi: `python proposal\build_docx.py`, `proposal\convert_pdf.ps1`, jalankan verifier. |
| Verifikasi | Log revisi berstatus `Diterapkan` semua; verifier lulus; tanda tangan pembimbing tersedia. |
| Bukti | Log revisi + proposal final + lembar persetujuan. |
| Larangan | Sebelum persetujuan, status hanya **siap review**, bukan "disetujui". |

### G-10 â€” Backup dan restore staging

| Aspek | Keterangan |
|---|---|
| Kriteria selesai | Prosedur backup/restore Supabase staging terdokumentasi dan restore diuji. |
| Sumber | Supabase Dashboard â†’ Database â†’ Backups; dokumentasi resmi Supabase; kebijakan retensi institusi. |
| Cara mencari/mendapat | Tetapkan frekuensi backup dan retensi. Lakukan restore ke **staging**, catat setiap langkah dan hasilnya. Simpan sebagai prosedur tertulis. |
| Verifikasi | Restore staging berhasil; catatan berisi tanggal, operator, dan hasil. |
| Bukti | Dokumen prosedur + log restore staging. |
| Larangan | Restore/backup produksi tidak boleh dilakukan tanpa izin terpisah. |

### G-11 â€” Keputusan observabilitas

| Aspek | Keterangan |
|---|---|
| Kriteria selesai | Keputusan crash reporting tertulis dan konsisten dengan kebijakan privasi. |
| Sumber | Keputusan pemilik proyek/pembimbing. Kondisi saat ini: log lokal saja; F-10 sengaja tidak menambah analytics, push, atau crash reporting eksternal. |
| Cara mencari/mendapat | Putuskan: tetap lokal, atau tambah layanan eksternal. Jika ditambah, perbarui teks kebijakan privasi dan persetujuan versi baru terlebih dahulu. |
| Verifikasi | Dokumen keputusan + konsistensi `lib/core/privacy/privacy_policy.dart`. |
| Bukti | Dokumen keputusan. |
| Larangan | Jangan menyisipkan SDK pihak ketiga tanpa persetujuan dan pembaruan consent. |

### G-12 â€” Izin Play Store internal

| Aspek | Keterangan |
|---|---|
| Kriteria selesai | AAB signed diunggah ke trek `internal`, build number tercatat, rollback terujiâ€”hanya setelah izin eksplisit. |
| Sumber | Akun Google Play Console milik pemilik; service account JSON di secret manager; **keputusan tertulis** dari pemilik. |
| Cara mencari/mendapat | Berikan perintah eksplisit yang menyebut trek `internal`, konfirmasi `PLAY_SERVICE_ACCOUNT_JSON` sudah diset, dan larangan upload produksi. Workflow `deploy-play-internal` memakai `workflow_dispatch` + input konfirmasi + environment `play-internal`. |
| Verifikasi | URL run CI, build number, trek `internal`. |
| Bukti | Run CI + catatan rilis. |
| Larangan | Tidak ada upload produksi, rollout publik, atau rotasi kunci tanpa izin. |

---

## 28.3 Checklist penutupan gate

| Gate | Kekurangan terkait | Bukti penutup | Lokasi bukti |
|---|---|---|---|
| PR-1 | â€” | 88 test passed, analyze bersih | `scripts/verify.ps1` log |
| PR-2 | G-05 | Smoke perangkat fisik | `docs/evidence/device_smoke.txt` |
| PR-3 | G-05, G-06, G-07 | 10x cold start + benchmark | `docs/evidence/nfr02_*` |
| PR-4 | G-06 | CSV valid + seed SQL | `data/verified/`, `supabase/seeds/` |
| PR-5 | G-02, G-03 | `apksigner` v2 true + checksum | Run CI `build-release-signed` |
| PR-6 | G-01, G-04 | CI host + Firebase release + rollback | Run CI + `firebase appdistribution:releases:list` |
| PR-7 | â€” | Audit secret lolos | `test/quality/secret_audit_test.dart` |
| PR-8 | G-08, G-09 | Proposal final + revisi | `proposal/` + log revisi |
| PR-9 | G-10, G-11, G-12 | Prosedur + keputusan + izin | `docs/` + run CI Play |

---

## 28.4 Aturan umum pencarian dan penggunaan data

1. **Sumber lebih penting daripada kelengkapan.** Lebih baik kolom kosong dengan alasan daripada data rekaan.
2. **Nilai rahasia tidak pernah dipindah ke chat, docs, Git, atau log.** Yang dibagikan hanya nama variabel dan status boolean.
3. **Setiap data lapangan mencatat:** siapa mengumpulkan, kapan, metode, dan sumber.
4. **Label demo wajib persis:** `"MODE DEMO â€” bukan data nyata"` sampai konfigurasi nyata terpasang.
5. **Validasi internal bukan persetujuan pembimbing** dan bukan klaim produksi.
6. **Status berubah hanya dengan bukti**, bukan karena jadwal terlewat.

---

## 28.5 Status saat ini dan langkah berikutnya

- Commit terakhir lokal saat dokumen diperbarui: lihat `git log -1` (dokumen ini diperbarui setelah `7a3196a`).
- Remote GitHub: `https://github.com/Fikri098/simeulue-jejak.git`; `main` dan `master` sinkron.
- **CI GitHub HIJAU (push, G-01):** run #3 (`48592371371`, `2644b9e`) dan run #4 (`48592433133`, `27a2c15`) sukses 10 Des 2026: `Format, analyze, test` + `Build release (verification config)` sukses; `build-release-signed` dan `deploy-firebase` skipped karena event `push` (butuh `workflow_dispatch`).
- **Secret:** signing dinyatakan sudah diset pemilik (9 Des 2026); `SUPABASE_*` dan `FIREBASE_*` belum (lihat §28.1.1).
- **Smoke emulator 7 Des 2026:** debug APK demo, consent tampil, 4 tab OK, `FATAL=0`, `E/flutter=0` (bukti: `docs/evidence/smoke_2026-12-07_emulator.md`).
- **Build profile (AOT, demo) 11–12 Des 2026:** `app-profile.apk` 94.491.357 byte, SHA-256 `A334527101383A28F6D501DDDB4D4E9C358DB87F72846F5FDB0FCECAFE301163`. Artefak demo, bukan produksi.
- **NFR-02 emulator 12 Des 2026:** 10x cold start build profile demo di `Pixel_7`/`emulator-5554`: min 953 ms, median 1040 ms, max 1243 ms, **10/10 < 3000 ms**; smoke artefak sama consent → 4 tab, `FATAL=0`, `E/flutter=0`. Bukti: `docs/evidence/nfr02_profile_coldstart_emulator_2026-12-12.md`. Ini bukan bukti perangkat fisik maupun build rilis data nyata.
- **Dataset:** `python scripts/validate_dataset.py` lulus (3 destinasi, 3 edge, 1 log); `csv_to_seed.py` menghasilkan `supabase/seeds/0002_verified_seed.sql`; `scripts/dataset_progress.py` melaporkan kurang 5 destinasi dari target 8 (G-06).
- **Signing lokal:** `android/key.properties` hanya berisi placeholder `env:`/metadata non-secret; tidak ada file `*.jks`/`*.keystore` di repo.
- **Perangkat fisik:** belum ada `adb device` fisik; seluruh bukti runtime masih emulator (G-05).
- **Akademik:** placeholder `[Nama Mahasiswa]`, `[NIM]`, `[Pembimbing I]`, `[Pembimbing II]` masih ada (G-08/G-09).
- **PR-9:** draf `docs/29-backup-restore-runbook.md` (G-10, belum diuji) dan `docs/30-observability-decision.md` (G-11, belum disetujui). G-12 belum ada izin eksplisit.
- Aplikasi tetap **belum production ready**.

Langkah berikutnya: tutup G-03 lalu G-02 (secret Supabase + `workflow_dispatch` signed), G-04 (Firebase), G-05/G-07 (perangkat fisik), G-06 (data 8–12), G-08/G-09 (akademik), G-10–G-12 (staging/keputusan/izin). Status production ready hanya dinyatakan jika PR-1–PR-9 seluruhnya berbukti.
