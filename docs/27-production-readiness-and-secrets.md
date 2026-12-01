# 27. Kesiapan Produksi dan Tata Kelola Kredensial — 30 Nov 2026

Status dokumen: **rencana tata kelola**, bukan persetujuan produksi, bukan bukti rilis produksi, dan bukan persetujuan pembimbing. Aplikasi tetap **belum production ready** sampai seluruh gate pada dokumen ini terpenuhi dan diverifikasi.

## 27.1 Definisi kesiapan produksi yang diusulkan

| Gate | Kriteria | Status saat ini |
|---|---|---|
| PR-1 | `dart format`, `flutter analyze`, `flutter test` lulus | Terpenuhi: 88 passed, 0 failed; analyze bersih |
| PR-2 | FR-01–FR-10 terverifikasi pada perangkat fisik menengah | Parsial: emulator saja; perangkat fisik belum |
| PR-3 | NFR-02 terukur: 10x cold start, memori, respons | Terbuka: masih `P` |
| PR-4 | Dataset 8–12 destinasi bersumber terverifikasi | Terbuka: baru 3 destinasi |
| PR-5 | Build produksi bertanda tangan kunci produksi | Terbuka: baru artefak verifikasi dengan kunci sementara |
| PR-6 | Deploy internal berhasil dan rollback terdokumentasi | Parsial: job Firebase disiapkan, belum dijalankan |
| PR-7 | Secret tidak ada di Git, log, docs, atau percakapan | Terpenuhi untuk artefak saat ini; audit otomatis lulus |
| PR-8 | Placeholder akademik terisi dan revisi pembimbing selesai | Terbuka |
| PR-9 | Backup/restore staging dan keputusan observabilitas | Terbuka: log masih lokal saja |

## 27.2 Inventaris kredensial

| Kategori | Nama | Fungsi | Lokasi yang disetujui |
|---|---|---|---|
| Signing | `SIMEULUE_STORE_PASSWORD` | Password keystore | Secret manager / repository secret |
| Signing | `SIMEULUE_KEY_PASSWORD` | Password kunci privat | Secret manager / repository secret |
| Signing | `SIMEULUE_KEY_ALIAS` | Alias kunci rilis | Secret manager / repository secret |
| Signing | `SIMEULUE_KEYSTORE_FILE` | Path keystore lokal saat build | Environment variable proses build |
| Signing | `SIMEULUE_KEYSTORE_BASE64` | Keystore untuk CI | Repository/org secret |
| Firebase | `FIREBASE_TOKEN` | Autentikasi CLI App Distribution | Repository/org secret |
| Firebase | `FIREBASE_PROJECT` | Project ID Firebase | Repository/org secret |
| Firebase | `FIREBASE_APP_ID` | App ID Android Firebase | Repository/org secret |
| Play Store | Service account JSON | Upload Konsol Play | Secret manager, hanya setelah izin terpisah |
| Runtime | Supabase URL + anon key | Konfigurasi aplikasi | `--dart-define` dari file gitignored; bukan secret mutlak |

PIN pengguna adalah data lokal berbentuk hash bergaram, bukan kredensial server, dan tidak masuk inventaris secret build.

## 27.3 Aturan penanganan

1. **Nilai secret tidak pernah dikirim melalui chat**, dicatat di dokumentasi, di-commit, atau dicetak ke log.
2. CI mendekode keystore dari `SIMEULUE_KEYSTORE_BASE64` ke `$RUNNER_TEMP`, membatasi izin, lalu menghapusnya setelah job.
3. Password dan token hanya disuntikkan sebagai environment variable; perintah `echo`/`print` untuk nilai tersebut dilarang.
4. Job `deploy-firebase` hanya berjalan pada `workflow_dispatch` dengan environment `firebase-internal` yang memerlukan approval.
5. Kunci verifikasi bersifat sementara dan dibuat ulang untuk kebutuhan pengujian; kunci produksi tidak dibuat atau diputar tanpa keputusan eksplisit.
6. Rotasi dilakukan hanya jika ada insiden, perubahan personel, atau perintah eksplisit. Rotasi tidak rutin.
7. Jika token atau keystore bocor: cabut token, hentikan distribusi, rotasi keystore, bangun ulang artefak, verifikasi tanda tangan, dan arsipkan artefak lama sebagai tidak berlaku.
8. Audit secret memakai `secret_audit_test.dart`, `git diff --check`, dan peninjauan log CI.

## 27.4 Prosedur kredensial disiapkan tanpa membocorkan nilai

- Untuk build lokal, pemilik menetapkan keempat environment variable signing di shell sebelum perintah `flutter build apk --release`; nilai tidak ditampilkan.
- File keystore ditempatkan di lokasi sementara yang aman dan dihapus setelah build.
- Untuk CI, pemilik mengisi repository/org secrets melalui UI/host secret manager; nilai tidak pernah ditempel ke issue, chat, atau file proyek.
- Untuk Firebase, secrets `FIREBASE_TOKEN`, `FIREBASE_PROJECT`, `FIREBASE_APP_ID` diisi sebelum `workflow_dispatch`.
- Untuk Play Store, service account dan akses Konsol disiapkan terpisah setelah persetujuan distribusi.

## 27.5 Rencana eksekusi tersisa

| Urutan | Aksi | Prasyarat |
|---|---|---|
| 1 | Perbaiki `JAVA_HOME` lokal ke JDK valid — **selesai 30 Nov 2026** | Selesai; rincian di `docs/26` §26.7 |
| 2 | Ukur NFR-02 pada perangkat fisik menengah | Perangkat tersedia |
| 3 | Kumpulkan dan verifikasi 8–12 destinasi | Sumber nyata dan tanggal verifikasi |
| 4 | Ulangi smoke F-10 di emulator bersih | Emulator tanpa aplikasi pengganggu |
| 5 | Isi placeholder akademik dan terapkan revisi pembimbing | Data dari pembimbing/mahasiswa |
| 6 | Siapkan kunci produksi di secret manager | Keputusan dan akses |
| 7 | Build produksi, verifikasi tanda tangan, simpan checksum | Gate 1–6 |
| 8 | Jalankan Firebase internal via `workflow_dispatch` | Firebase secrets |
| 9 | Play Store internal | Izin eksplisit terpisah |
| 10 | Tutup status production ready | Seluruh gate terpenuhi dan diverifikasi |

## 27.6 Verifikasi yang dipakai

- `dart format --output=none --set-exit-if-changed lib test`
- `flutter analyze`
- `flutter test --reporter compact`
- `flutter build apk --release`
- `apksigner verify -v --print-certs`
- `Get-FileHash -Algorithm SHA256`
- `python verify_proposal.py`
- `git diff --check`, `git status --short`, `git ls-remote --heads origin`
- `adb install`, `am start`, `uiautomator dump`, `logcat -d`
- Audit secret otomatis dan inspeksi log CI

Hasil verifikasi hanya boleh diklaim setelah perintah benar-benar dijalankan.

## 27.7 Status akhir saat dokumen dibuat

- `JAVA_HOME` level pengguna sudah diperbaiki ke JDK 17 valid; tidak ada kredensial yang berubah.
- Remote masih bare repository lokal; remote publik belum tersedia.
- Artefak rilis masih verifikasi dengan kunci sementara, bukan kunci produksi.
- Firebase job sudah ada di CI tetapi belum dijalankan; job kini mengambil artefak signed, bukan artefak verifikasi.
- `build-release` CI memakai keystore verifikasi ephemeral agar PR tidak gagal karena secret produksi; job `build-release-signed` ditambahkan dengan environment `production-signing`.
- Dataset, perangkat fisik, placeholder akademik, dan review pembimbing masih terbuka.
- Tidak ada password, token, atau isi keystore yang ditampilkan, disalin, atau disimpan dalam dokumen ini.
- Aplikasi tetap **belum production ready**.
