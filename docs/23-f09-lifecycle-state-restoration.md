# 23. Analisis F-09 — Lifecycle, process death, dan restorasi state

Status dokumen: analisis internal + baseline runtime + patch yang **telah diverifikasi ulang pada 29 Nov 2026**; F-09 ditutup untuk ruang lingkup yang disepakati. Baseline 27 Nov **bukan bukti perbaikan** dan bukan persetujuan pembimbing. Pekerjaan ini meninjau kode, merumuskan perilaku yang diharapkan, menyiapkan test case, merekam perilaku sebelum perbaikan, menerapkan draf [`24-f09-patch-draft.md`](24-f09-patch-draft.md) sesuai permintaan eksplisit, lalu menjalankan verifikasi statik, build debug, dan uji runtime pasca-patch. Aplikasi tetap **belum production ready**.

## 23.1 Dua skenario yang dibedakan

| Skenario | Penyebab | Perilaku Android saat ini |
|---|---|---|
| Perubahan konfigurasi | Rotasi, locale, `fontScale`, `density`, `uiMode` | `AndroidManifest.xml:16` mencantumkan `configChanges` untuk semua kasus tersebut, sehingga Activity umumnya **tidak direkreasi**; widget Flutter tetap hidup. |
| Process death | Sistem menghentikan proses di background, atau Activity benar-benar dihancurkan | Sebelum patch, Flutter rebuild dari nilai awal sehingga state di memori hilang. Setelah patch, indeks tab dipulihkan dengan `RestorableInt`; PIN/sesi sengaja tetap terkunci, sedangkan draft, filter, dan kamera tidak dipulihkan. |

`AndroidManifest.xml:13` memakai `launchMode="singleTop"`; `MainActivity.kt` hanya `class MainActivity : FlutterActivity()` tanpa `onSaveInstanceState`. Tidak ada `android:saveEnabled`, `persistableMode`, `shared_preferences`, atau `flutter_secure_storage` di proyek.

## 23.2 Inventaris state

### Sudah bertahan di Drift / filesystem

| State | Lokasi | Catatan |
|---|---|---|
| Profil, PIN (`pinHash` + salt HMAC-SHA256), preferensi | `lib/core/database/app_database.dart:13-17`, `lib/features/profile/data/profile_repository.dart:69-164` | Dimuat ulang saat startup di `lib/app/app.dart:39-44`. PIN tidak disimpan plaintext. |
| Katalog + watermark sinkron + status demo | `catalog_repository.dart:61-139`, `sync_service.dart:167-194` | Dimuat ulang di `app.dart:44`. |
| Feedback lokal (`synced=false`) | `catalog_repository.dart:141-159` | Tersimpan, tidak dikirim ke server pada MVP. |
| Rencana yang **sudah disimpan** | `itinerary_repository.dart:43-85` | `loadLatest` tersedia di `:87-129` dan kini dipanggil dari tombol UI **Muat rencana tersimpan**; tidak ada autosave. |
| Tile peta offline | `map_cache_service.dart:29-73` | Bukti F-08: cache `fmtc` 276K tetap ada setelah restart emulator. |

### Hanya di memori (hilang setelah process death)

| State | Lokasi | Dampak |
|---|---|---|
| Tab navigasi terpilih | `lib/app/app.dart:22,129-140` | Sebelum patch kembali ke `Jelajah` (`_index = 0`); setelah patch dipulihkan oleh `_RestorableShell`. |
| Sesi unlock PIN | `lib/app/core_providers.dart:37-47`, `app.dart:48-50,125-126` | PIN diminta ulang — **ini perilaku keamanan yang diharapkan**, bukan cacat. |
| Destinasi pinned | `profile_provider.dart:112-130` | Rencana kehilangan item yang dipinkan. |
| Posisi/kamera peta, zoom, destinasi terpilih, bearing | `peta_screen.dart:32-44,102-104,131-133` | Kembali ke destinasi pertama, zoom 13; pan/zoom pengguna hilang. |
| Pencarian, kategori, mode rekomendasi, scroll, set “tersimpan” | `jelajah_screen.dart:29-36,62-91,149-190` | Filter dan posisi scroll kembali awal. |
| Draft rencana + parameter (hari, jam, max stop) | `rencana_screen.dart:24-31,111-181,272-302` | Draft belum disimpan hilang; rencana tersimpan hanya dimuat lewat tombol eksplisit. |
| Status/error sinkron, backoff, pesan profil | `catalog_provider.dart:29-50,89-91,164-189`; `profil_screen.dart:45,403-412` | Banner gagal/SyncMessage hilang; auto-sync baru dimulai. |
| Form PIN dan error | `pin_gate_screen.dart:17-19` | Input yang belum dikirim hilang (dapat diterima). |

Sebelum patch tidak ada `restoreState`, `RestorableProperty`, `PageStorage`, atau `AutomaticKeepAlive` di seluruh proyek. Setelah patch, `_RestorableShell` memakai `restoreState`/`registerForRestoration` **hanya untuk indeks tab**; `sessionProvider`, PIN, draft, filter, dan kamera sengaja tidak masuk restoration bucket.

## 23.3 Perilaku yang diharapkan

| State | Setelah perubahan konfigurasi | Setelah process death | Alasan |
|---|---|---|---|
| Profil, preferensi, katalog, cache tile | Tetap | Tetap, dimuat ulang | Sudah ada di Drift/filesystem |
| Sesi PIN | Tetap jika proses hidup | **Terkunci** | Jangan memulihkan sesi sensitif dari bundle |
| Tab navigasi | Tetap | **Tetap (target baru)** | Ekspektasi pengguna: kembali ke halaman terakhir |
| Rencana tersimpan | Tetap | Dapat dimuat ulang lewat tombol eksplisit | `loadLatest` dipakai UI; tidak ada autosave |
| Draft yang belum disimpan | Tetap selama widget hidup | Boleh hilang | Tidak ada autosave yang disepakati; harus dinyatakan jujur di UI |
| Filter/camera peta | Tetap selama widget hidup | Boleh hilang (dokumentasikan) | Bukan data; restorasi penuh menambah kompleksitas |
| Status sync sementara | Tetap selama proses hidup | Boleh hilang | Status akan dihitung ulang oleh auto-sync |

## 23.4 Rancangan perbaikan minimal (diterapkan 27 Nov, diverifikasi 29 Nov 2026)

1. **Tab navigasi** — aktifkan restorasi Flutter:
   - `MaterialApp(..., restorationScopeId: 'simeulue-jejak')` di `app.dart:169-175`. SDK terpasang memakai `restorationScopeId`, bukan `restorationId`.
   - `RestorationMixin` tidak ditempatkan di `_SimeulueJejakAppState` karena widget itu berada di atas `RootRestorationScope` yang dibuat `MaterialApp`. Perbaikan memakai `_RestorableShell` sebagai `home` yang mencampur `RestorationMixin<_RestorableShell>`, memiliki `restorationId => 'nav_shell'`, `final RestorableInt _tabIndex = RestorableInt(0);`, serta `restoreState` yang memanggil `registerForRestoration(_tabIndex, 'index')`. `_index` dihapus.
   - `NavigationBar.selectedIndex` dan `IndexedStack.index` membaca `_tabIndex.value`.
   - Jangan pernah menyimpan `sessionProvider`/PIN ke bundle.
2. **Rencana tersimpan** — tambahkan jalur UI memakai `ItineraryRepository.loadLatest()` (`itinerary_repository.dart:87-129`) agar rencana lama tidak “hilang” secara perseptual.
3. **Dokumentasi produk** — nyatakan bahwa draft belum disimpan, filter, dan pan/zoom peta tidak dipertahankan setelah proses mati; simpan tombol “Simpan rencana” sebagai satu-satunya titik persisten.
4. **Tidak direkomendasikan** untuk sesi ini: menambah `shared_preferences`/`flutter_secure_storage`, menulis PIN/session ke `SavedInstanceState`, atau autosave draft tanpa keputusan produk.

## 23.5 Test case

TC-32–TC-35 memiliki bukti runtime pasca-patch dari emulator pada 29 Nov 2026; baseline 27 Nov tetap disimpan sebagai perbandingan. Status berikut memakai hasil pasca-patch, bukan hasil baseline.

| ID | Nama | Pra-syarat | Langkah | Hasil diharapkan | Status |
|---|---|---|---|---|---|
| TC-32 | Tab dipulihkan setelah process death | Build debug `MODE DEMO`, aplikasi aktif di tab `Peta` | `input keyevent HOME` → `adb shell am kill com.simeuluejejak.simeulue_jejak` → `am start -n .../.MainActivity` → `uiautomator dump` | `Peta\nTab 3 of 4` tetap terpilih; tanpa error Flutter | `S4` pasca-patch — PID 2824 → kosong → 4832; `Peta` tetap `selected="true"`; `E/flutter`=0. Baseline `S3` gagal (`Peta` → `Jelajah`). |
| TC-33 | State bertahan saat perubahan konfigurasi | Aplikasi di tab `Rencana`, rencana tersusun | Ubah orientasi ke landscape lalu `uiautomator dump` | Tab dan rencana tampil; parameter draft yang belum disimpan boleh hilang | `P` — tab `Rencana` dan `HARI 1 / 20 min tempuh` tetap tampil pada 2400x1080; draft sengaja tidak dipulihkan. |
| TC-34 | PIN tidak dipulihkan | Profil memiliki PIN, sesi unlock, tab `Profil` | `am kill` → peluncuran ulang | `PinGateScreen` tampil; field PIN kosong; tidak ada PIN plaintext di logcat/bundle | `S4` pasca-patch — PID 6815; `Masukkan PIN`, field kosong, tombol `Buka`; tidak ada `1234` di dump. |
| TC-35 | Rencana tersimpan dapat dimuat | Satu rencana tersimpan di Drift | Buka `Rencana` → tekan **Muat rencana tersimpan** | Rencana terakhir tampil; baris tersimpan tidak berubah | `S4` pasca-patch — PID 5715; judul rencana dan 4 stop tampil; DB tetap `itineraries=1`, `itinerary_items=4`. |

Metode `am kill` dipilih daripada `force-stop` karena `force-stop` menghilangkan status aktivitas yang tersimpan dan tidak merepresentasikan process death akibat tekanan memori. `uiautomator dump` dipakai seperti bukti F-08; atribut `selected="true"` pada label Semantics NavigationBar menjadi sumber kebenaran yang dapat diaudit. Widget test memakai `tester.restartAndRestore()`; `RestorationTester` tidak tersedia di SDK terpasang. Finder `IndexedStack` memakai predicate `children.length == 4` karena `InputDecorator` juga memiliki `IndexedStack` internal.

## 23.6 Bukti baseline runtime — 27 Nov 2026

Perangkat `emulator-5554` / `Pixel_7` / Android 17 memakai `app-debug.apk` berlabel `MODE DEMO — bukan data nyata`. Rincian perintah, PID, dan potongan UI dump ada di [`evidence/f09_lifecycle_baseline.txt`](evidence/f09_lifecycle_baseline.txt).

| Pemeriksaan | Hasil |
|---|---|
| TC-32 sebelum `am kill` | `Peta\nTab 3 of 4` ber-`selected="true"`; PID 10008 |
| TC-32 sesudah `am kill` dan peluncuran ulang | PID menjadi 10393; `Jelajah\nTab 1 of 4` ber-`selected="true"`, `Peta` `selected="false"` |
| Logcat peluncuran ulang | `E/flutter` = 0; `FATAL EXCEPTION` = 0 |
| TC-33 rotasi ke landscape | `Rencana\nTab 2 of 4` tetap `selected="true"`; bounds NavigationBar `[600,849]-[1800,1017]` |
| Orientasi sistem | Dikembalikan ke `user_rotation=0`, `accelerometer_rotation=1` setelah uji |

File bukti: [`evidence/f09_tc32_before.xml`](evidence/f09_tc32_before.xml), [`evidence/f09_tc32_after.xml`](evidence/f09_tc32_after.xml), [`evidence/f09_tc33_rotated.xml`](evidence/f09_tc33_rotated.xml).

**Interpretasi historis.** Process death benar-benar terjadi (PID berubah), dan tab kembali ke indeks 0. Ini mengonfirmasi kelemahan yang ditemukan secara statis pada `_index` di `lib/app/app.dart`. Perubahan orientasi tidak merekreasi UI sehingga tab tidak hilang, sesuai `configChanges`; namun parameter draft Rencana belum dimanipulasi dalam uji ini, sehingga TC-33 baru bersifat parsial. Status akhir mengikuti §23.9.

## 23.7 Batasan eksekusi saat baseline (27–28 Nov 2026)

Berikut adalah catatan historis anteseden verifikasi. Keadaan ini **telah berubah pada 29 Nov 2026** setelah `dart.exe` diizinkan; lihat §23.9 untuk status akhir.

- `dart.exe` masih diblokir oleh Application Control/Device Guard pada 27–28 Nov; `git.exe` dapat dijalankan.
- `flutter test`, `flutter analyze`, dan `dart format` **tidak dapat dijalankan** pada periode tersebut.
- `git diff --check` berhasil dijalankan dengan `exit 0` setelah perbaikan dua hard break Markdown.
- Patch dan file test sudah diterapkan, tetapi suite terverifikasi (80 passed, 26 Nov) belum diperbarui pada saat itu.
- Baseline runtime hanya mencakup TC-32 dan sebagian TC-33; TC-34/TC-35 masih spesifikasi.
- Aplikasi di-`force-stop` pada akhir sesi baseline dan orientasi sistem dikembalikan; tidak ada build, deploy, atau commit.

## 23.8 Kesimpulan

Kode sebelum perbaikan tangguh untuk perubahan konfigurasi berkat `configChanges`, tetapi process death mengembalikan tab ke `Jelajah`. Setelah patch diverifikasi pada 29 Nov 2026: TC-32 `S4`, TC-34 `S4`, TC-35 `S4`, dan TC-33 tetap `P` karena draft parameter sengaja tidak dipulihkan. F-09 ditutup untuk ruang lingkup yang disepakati: indeks tab dipulihkan, rencana tersimpan dapat dimuat ulang lewat tombol eksplisit, dan PIN tetap terkunci setelah proses mati. Aplikasi tetap **belum production ready** karena F-08 rilis/dataset nyata dan NFR-02 `P`, placeholder proposal, serta review pembimbing masih terbuka; F-10 ditutup untuk ruang lingkup yang disepakati pada 29 Nov (`docs/25`). Draf patch lengkap dan kriteria penerimaannya ada di [`24-f09-patch-draft.md`](24-f09-patch-draft.md).

## 23.9 Verifikasi pasca-perbaikan — 29 Nov 2026

| Item | Hasil yang diamati |
|---|---|
| `scripts/verify_f09.ps1` | **Lulus penuh, exit 0**: prasyarat Dart/Flutter, `dart format` (0 file berubah), `flutter analyze` (No issues found!), `flutter test --reporter compact` (**83 passed, 0 failed**), `git diff --check` (exit 0), dan `flutter build apk --debug` (√ Built). |
| Versi alat | Dart SDK 3.14.0; Flutter 3.50.0 channel stable. Kebijakan Device Guard/Smart App Control sudah tidak memblokir `dart.exe`. |
| APK debug | `build/app/outputs/flutter-apk/app-debug.apk`, 190.324.616 byte, 29 Nov 2026 05:29; berlabel `MODE DEMO — bukan data nyata`. |
| Test otomatis baru | `test/app/state_restoration_test.dart` (TC-32/TC-34 dengan `restartAndRestore`) dan `test/features/itinerary/load_latest_test.dart` (TC-35 repository level) ikut lolos dalam 83 test. TC-32 memakai predicate `IndexedStack` dengan 4 children agar tidak tertukar dengan `InputDecorator`. |
| TC-32 runtime | PID 2824 → kosong setelah `am kill` → 4832. Node `Peta\nTab 3 of 4` tetap `selected="true"` sebelum dan sesudah; `E/flutter`=0, `FATAL EXCEPTION`=0 ⇒ `S4`. |
| TC-33 runtime | Rotasi landscape 2400x1080: `Rencana\nTab 2 of 4` tetap `selected="true"` dan `HARI 1 / 20 min tempuh` tetap tampil; `E/flutter`=0, `FATAL EXCEPTION`=0. Orientasi dikembalikan `user_rotation=0`, `accelerometer_rotation=1` ⇒ `P`. |
| TC-35 runtime | Simpan rencana → `am kill` → PID 5715 → tombol **Muat rencana tersimpan** menampilkan `Rencana tersimpan ditampilkan: Rencana 2026-11-29 05:35:10.243347` + 4 stop demo. DB setelah dimuat: `itineraries=1`, `itinerary_items=4` (tanpa duplikat); estimasi tempuh sengaja belum dihitung ulang ⇒ `S4`. |
| TC-34 runtime | PIN 4 digit demo diset lewat UI → `am kill` → PID 6815 → `Masukkan PIN`, field kosong, tombol `Buka`; tidak ada `1234` di UI dump. `E/flutter`=0, `FATAL EXCEPTION`=0 ⇒ `S4`. PIN dihapus lagi lewat UI dan aplikasi di-`force-stop` pada akhir sesi. |
| Catatan logcat | Satu kemunculan `1234` di logcat berasal dari echo perintah `adb shell input text 1234`, bukan dari log aplikasi. |
| Batasan yang tetap | Draft parameter, filter, dan pan/zoom peta tidak dipulihkan; tidak ada autosave. Restorasi hanya indeks tab dan PIN sengaja dikunci ulang. Tidak ada deploy, build rilis baru, rotasi kunci, unggah Play Store, remote/push, atau commit. |

Ringkasan dan file bukti: [`evidence/f09_runtime_postfix.txt`](evidence/f09_runtime_postfix.txt), [`evidence/f09_verify_final.txt`](evidence/f09_verify_final.txt), [`evidence/f09_tc32_before_fixed.xml`](evidence/f09_tc32_before_fixed.xml), [`evidence/f09_tc32_after_fixed.xml`](evidence/f09_tc32_after_fixed.xml), [`evidence/f09_tc33_rotated_fixed.xml`](evidence/f09_tc33_rotated_fixed.xml), [`evidence/f09_tc35_loaded4.xml`](evidence/f09_tc35_loaded4.xml), dan [`evidence/f09_tc34_after.xml`](evidence/f09_tc34_after.xml).
