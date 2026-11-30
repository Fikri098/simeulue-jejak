# 25. F-10 — Kebijakan privasi, persetujuan lokal, dan penghapusan data — 29 Nov 2026

Status dokumen: **validasi internal**, bukan persetujuan pembimbing dan bukan klaim production ready. F-10 ditutup hanya untuk ruang lingkup yang diputuskan pengguna pada 29 Nov 2026. Smoke runtime khusus F-10 diselesaikan pada 30 Nov 2026 dengan hasil yang dijelaskan di §25.10. Aplikasi tetap **belum production ready** karena NFR-02 berstatus `P`, render offline artefak rilis/dataset nyata belum diuji, placeholder proposal belum diisi, dan review pembimbing belum dilakukan.

## 25.1 Keputusan pengguna

| Keputusan | Pilihan | Dampak implementasi |
|---|---|---|
| Lingkup | Kebijakan + consent lokal | Teks kebijakan di aplikasi dan dokumentasi, dialog persetujuan pertama kali. Tidak ada layanan pihak ketiga. |
| Isi persetujuan | Kebijakan + lokasi | Kebijakan diakui; izin lokasi tetap diminta saat tombol lokasi di peta ditekan dan dapat ditolak. Alur izin lama tidak diubah. |
| Tempat kebijakan | Halaman Profil + docs | Halaman `PrivacyPolicyScreen` dapat dibuka kapan saja dari tab Profil; dokumen ini menjadi catatan teknis. Tanpa hosting atau tautan eksternal. |
| Penghapusan data | Ya, hapus data pribadi | Tombol **Hapus data pribadi** di tab Profil menghapus/mengatur ulang data pengguna; katalog publik dan cache peta tetap. |

Crash reporting eksternal, analytics, notifikasi push, dan perubahan jaringan **tidak** ditambahkan.

## 25.2 Kondisi awal yang menjadi dasar klaim

- `ProfileRepository` menyimpan profil, preferensi, dan hash/garam PIN di Drift lokal; PIN bukan autentikasi akun.
- `ItineraryRepository` menyimpan rencana dan item rencana per profil; `feedback` tersimpan lokal dengan `synced = false`.
- `SyncService` hanya **mengunduh** `destinations`, `destination_tags`, dan `travel_edges` dari Supabase. Tidak ada unggah preferensi, rencana, PIN, atau lokasi.
- `LocationService.currentPosition()` meminta `Permission.locationWhenInUse` hanya saat dipanggil; `peta_screen.dart` memanggilnya dari tombol lokasi.
- `AppLogger` hanya menulis ke `dart:developer`, dengan ring buffer 50 entri dan redaksi URL/token/kunci (`docs/18` §7).

## 25.3 Implementasi

| Artefak | Peran |
|---|---|
| `lib/core/privacy/privacy_policy.dart` | Versi kebijakan `1.0`, ringkasan dialog, dan delapan bagian teks kebijakan. Seluruh pernyataan mengikuti kode aktual; tidak memuat kontak atau identitas rekaan. |
| `lib/core/privacy/privacy_repository.dart` | Menyimpan kunci `privacy_consent:<versi>` pada tabel `sync_metadata` yang sudah ada. Tidak ada perubahan skema atau migrasi yang menyentuh data pengguna. |
| `lib/app/privacy_provider.dart` | `PrivacyConsentNotifier` memuat status saat startup, mencatat persetujuan, dan mengekspos `isCurrentAccepted`. |
| `lib/app/app.dart` | Memuat status persetujuan saat startup; `_PrivacyConsentPrompt` menampilkan dialog sekali per sesi setelah shell tampil. PIN gate didahulukan bila PIN aktif. |
| `lib/features/profile/presentation/screens/privacy_policy_screen.dart` | Halaman kebijakan lengkap dengan `Semantics` versi dan seluruh bagian. |
| `lib/features/profile/presentation/screens/profil_screen.dart` | Kartu **Privasi**: status persetujuan, tautan halaman kebijakan, tombol setujui bila belum, dan tombol **Hapus data pribadi** dengan konfirmasi. |
| `lib/features/profile/data/repositories/profile_repository.dart` | `deletePersonalData(profileId)` menghapus preferensi, rencana/item, feedback, serta mengatur ulang nama dan PIN dalam satu transaksi. |
| `lib/app/profile_provider.dart` | `deletePersonalData()` pada notifier profil, dipakai oleh UI. |
| `test/support/privacy_overrides.dart` | Override status disetujui untuk tes lama agar dialog tidak menghalangi interaksi. `load()` sengaja dijadikan no-op pada override. |
| `test/core/privacy/privacy_consent_test.dart`, `test/features/profile/delete_personal_data_test.dart`, `test/app/privacy_consent_flow_test.dart` | FC-01–FC-05. |
| `test/quality/secret_audit_test.dart` | Audit secret tetap berjalan pada artefak bukti dengan enkode non-UTF-8 murni; pembacaan memakai `utf8.decode(allowMalformed: true)`. Pola deteksi tidak dilemahkan. |

## 25.4 Alur persetujuan

1. Startup memuat profil, preferensi, status persetujuan, lalu katalog. Kegagalan startup tetap menampilkan pesan aman dan tombol **Coba lagi** (`docs/21` TC-22); dialog privasi tidak muncul di layar error.
2. Jika profil memiliki PIN dan sesi terkunci, `PinGateScreen` tampil lebih dulu. Dialog privasi baru muncul setelah shell terbuka.
3. Dialog menampilkan ringkasan, tombol **Baca kebijakan lengkap**, **Nanti**, dan **Setuju**. `barrierDismissible: false` mencegah penutupan tidak sengaja; **Nanti** tetap tersedia.
4. **Setuju** mencatat versi `1.0` beserta waktu dan menutup dialog. **Nanti** tidak menulis catatan; pengguna dapat membaca dan menyetujui dari tab Profil.
5. Permintaan muncul sekali per sesi aplikasi. Setelah persetujuan tersimpan, peluncuran ulang tidak menampilkan dialog lagi. Perubahan versi kebijakan akan meminta persetujuan ulang.

Izin lokasi tidak menjadi bagian dari dialog. Permintaan izin tetap berada di `LocationService.currentPosition()` dan terjadi hanya saat pengguna menekan tombol lokasi pada tab Peta.

## 25.5 Isi kebijakan (ringkasan)

Kebijakan versi `1.0` memuat delapan bagian: lingkup prototipe tanpa akun; data lokal (nama tampilan, preferensi, destinasi tersimpan, rencana, laporan usang, metadata, dan hash PIN bergaram); pengiriman data (hanya unduhan katalog publik, tanpa unggah data pribadi/analytics/crash reporting pihak ketiga); lokasi sesuai permintaan dan dapat dicabut; log perangkat yang disamarkan dan tidak dikirim; penyimpanan serta tombol hapus; persetujuan versi; dan kanal pertanyaan tanpa kontak rekaan. Teks lengkap ada di `privacy_policy.dart` dan dapat dibaca di aplikasi.

## 25.6 Penghapusan data pribadi

| Dihapus / diatur ulang | Dipertahankan |
|---|---|
| Baris `preferences` profil (provider memuat ulang nilai awal) | `destinations`, `destination_tags`, `travel_edges` |
| `itineraries` dan `itinerary_items` | `offline_regions` dan cache peta `fmtc` |
| `feedback` | Catatan `privacy_consent:<versi>` |
| `display_name` → `Pengunjung` | Profil lokal tetap ada agar identitas tidak dibuat ulang |
| `pin_hash` dan `pin_salt` → `null`; sesi dikunci | Metadata sinkronisasi katalog |

Penghapusan memakai konfirmasi eksplisit dengan tombol **Batal** dan **Hapus**. Kegagalan transaksi ditampilkan sebagai pesan aman dan dicatat oleh `AppLogger`; data tidak dihapus sebagian karena seluruh operasi berada dalam satu transaksi Drift.

## 25.7 Test case

| ID | Nama | Hasil |
|---|---|---|
| TC-36 / FC-01 | Persetujuan tersimpan dan terbaca ulang | `S4` |
| TC-37 / FC-02 | Kunci persetujuan memakai versi kebijakan | `S4` |
| TC-38 / FC-03 | Hapus data pribadi mempertahankan konten publik dan persetujuan | `S4` |
| TC-39 / FC-04 | Dialog pertama kali: **Nanti** tidak menyimpan, **Setuju** persist | `S4` |
| TC-40 / FC-05 | Halaman kebijakan menampilkan seluruh bagian | `S4` |

TC-32–TC-35 tetap memakai override persetujuan agar dialog F-10 tidak mengubah hasil lifecycle; statusnya tidak direvisi.

## 25.8 Verifikasi

| Pemeriksaan | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | exit 0, 0 file berubah |
| `flutter analyze` | No issues found! |
| `flutter test --reporter compact` | **88 passed, 0 failed** (83 sebelum F-10; lima tes baru) |
| `git diff --check` | exit 0; hanya peringatan konversi LF→CRLF pada file yang sudah ada |
| `flutter build apk --debug` | Lulus; `build/app/outputs/flutter-apk/app-debug.apk` **230.812.236 byte** (29 Nov 2026, 06:26), tanpa env signing. Gradle memberi peringatan KGP pada plugin `objectbox_flutter_libs`, bukan kegagalan build. |

Tidak ada build rilis baru, deploy, migrasi produksi, rotasi kunci, unggah Play Store, perubahan jaringan, atau commit dalam sesi ini. Nilai `config.staging.json` tidak ditampilkan, disalin, atau ditulis ke dokumentasi.

## 25.9 Status dan pekerjaan terbuka

F-10 dinyatakan **selesai untuk ruang lingkup yang disepakati**: kebijakan privasi dapat dibaca di aplikasi, persetujuan lokal dicatat per versi, izin lokasi tetap diminta sesuai permintaan, dan data pribadi dapat dihapus oleh pengguna. Crash reporting eksternal sengaja tidak ditambahkan.

Aplikasi tetap **belum production ready**. Pekerjaan terbuka yang tidak berubah: bukti rilis produksi, dataset nyata dan perangkat fisik menengah untuk NFR-02 (`P`), pengisian placeholder akademik/seminar, review pembimbing, remote Git publik, dan keputusan distribusi. Validasi ini bukan persetujuan akademik.

## 25.10 Smoke runtime lanjutan — 30 Nov 2026

| Item | Hasil |
|---|---|
| Target | `emulator-5554`, APK release verifikasi lokal (`docs/26`) |
| **Nanti** | Dialog muncul lagi setelah force-stop ketika persetujuan belum disimpan; **Nanti** tidak mencatat persetujuan |
| **Setuju** | Setelah disetujui, dialog tidak muncul lagi pada peluncuran ulang; tab `Jelajah`, `Rencana`, `Peta`, `Profil` terdeteksi |
| Profil | Teks "Kebijakan privasi versi 1.0 telah disetujui.", tombol **Lihat kebijakan privasi**, dan tombol **Hapus data pribadi** terdeteksi |
| Kebijakan | Halaman kebijakan dapat dibuka dari Profil; bagian isi kebijakan terdeteksi |
| Hapus data | Dialog konfirmasi "Hapus data pribadi?" dengan **Batal**/**Hapus** terdeteksi dan tombol **Hapus** ditekan |
| Log | `logcat -d -t 300`: 0 `FATAL EXCEPTION` dan 0 `E/flutter` |
| State pasca-hapus | Setelah **Hapus** dan peluncuran ulang, dialog tidak muncul dan teks "Kebijakan privasi versi 1.0 telah disetujui." tetap terdeteksi (`consent_retained=True`, `dialog_absent=True`) |
| Penanganan gangguan | `com.codelab.simulator` dihentikan sebelum setiap peluncuran dan aplikasi dibuka dengan `am start -n .../MainActivity`; bagian Privasi digulir dua kali agar tombol terlihat |
| Keterbatasan | Artefak yang diuji adalah RC verifikasi dengan konfigurasi dummy, bukan build produksi; perangkat fisik menengah belum tersedia. FC-03 kini didukung baik oleh unit/widget test `S4` maupun smoke runtime ini. |
| Bukti | `docs/evidence/f10_runtime_smoke_clean.txt` (menggantikan `f10_runtime_smoke.txt` sebagai catatan historis) |

Smoke ini melengkapi verifikasi statik/otomatis sebelumnya, tetapi tidak mengubah status F-10 menjadi produksi.
