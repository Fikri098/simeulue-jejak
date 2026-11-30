# 20. Validasi internal PRD/SRS terhadap implementasi — 25 Nov 2026 (diperbarui 26–29 Nov 2026)

Versi: 1.5 — validasi internal; pembaruan F-07 pada 26 Nov, F-08 pada 26–27 Nov, F-09 pada 27 Nov, verifikasi ulang F-09 pada 29 Nov, dan F-10 pada 29 Nov 2026<br>
Lingkup: [`01-srs.md`](01-srs.md), [`09-prd.md`](09-prd.md), [`04-api.md`](04-api.md), [`10-rtm.md`](10-rtm.md), dan bukti uji [`07-testing-plan.md`](07-testing-plan.md), [`17-p0a-smoke-evidence.md`](17-p0a-smoke-evidence.md), [`18-p1-stability-evidence.md`](18-p1-stability-evidence.md), [`19-p0c-release-security.md`](19-p0c-release-security.md).

## 20.1 Tujuan dan batasan

Laporan ini memeriksa apakah dokumen persyaratan masih sesuai dengan kode dan bukti pengujian yang tersedia pada 25 Nov 2026. Pembaruan F-07 (26 Nov), F-08 (26–27 Nov), F-09 (27 Nov serta verifikasi ulang 29 Nov), dan F-10 (29 Nov) dicatat terpisah di §20.8–§20.11; bukti smoke runtime 25 Nov tidak dijalankan ulang. Ini adalah **validasi internal**, bukan persetujuan akademik. Penandatanganan final oleh pembimbing **belum dilakukan**.

Tidak ada deploy produksi, migrasi produksi, rotasi kunci, unggah toko, atau perubahan nilai `config.staging.json` dalam sesi ini. Nilai konfigurasi lokal tidak pernah ditampilkan atau ditulis ke dokumentasi.

## 20.2 Metode

1. Membaca SRS, PRD, kontrak API, dan RTM secara lengkap.
2. Mencocokkan setiap klaim dengan artefak kode (`lib/`, `android/`, `.github/`), test case, dan catatan bukti uji.
3. Mengoreksi dokumen yang kontradiktif atau usang; mencatat temuan yang **tidak** dapat diselesaikan tanpa keputusan/uji tambahan sebagai pekerjaan terbuka.
4. Menjalankan ulang verifikasi statik dan test suite setelah koreksi dokumen (audit secret membaca file teks repo, sehingga perubahan dokumen ikut teruji).

## 20.3 Temuan dan tindakan

| ID | Temuan | Bukti | Tindakan | Status |
|---|---|---|---|---|
| F-01 | SRS FR-10 menyatakan feedback "ikut tersinkron saat tersedia", bertentangan dengan PRD BR-10 dan API §4.5 yang menyatakan tidak ada endpoint tulis. | `01-srs.md` FR-10 vs `09-prd.md` BR-10, `04-api.md` §4.5, `lib/features/catalog` (tabel `feedback` lokal). | FR-10 diubah menjadi "tersimpan lokal di Drift dengan flag `synced`; pengiriman ke server tidak termasuk MVP". | Terkoreksi |
| F-02 | BR-11 dan API §4.3 menyebut retry maksimal 3 kali + jitter, sedangkan implementasi memakai 4 percobaan dengan jeda 30/60/120/240 dtk tanpa jitter dan retry manual `force: true`. | `lib/core/sync/sync_retry_policy.dart` (`maxAttempts = 4`, `baseDelay = 30s`, `maxDelay = 4m`), `lib/app/catalog_provider.dart` (timer + `force`), `test/core/sync/sync_retry_policy_test.dart`. | BR-11 dan API §4.3 diperbarui; aturan retry manual dicantumkan. | Terkoreksi |
| F-03 | Angka build dan test usang: PRD §9.12 dan RTM masih mencantumkan 71.725.477 byte / 52 passed; README sempat mencantumkan 66/73 passed. | `docs/07-testing-plan.md` §7.5–7.9, `docs/18`, `docs/19`, hasil `flutter test`. | Seluruh angka diselaraskan ke **77 passed, 0 failed** dan **71.725.565 byte** (define dummy verifikasi); penjelasan artefak staging ditambahkan. | Terkoreksi |
| F-04 | RTM masih menandai FR-06/FR-07 `S2`, NFR-03 `S1`, dan test case lama `S1` padahal UI/runtime sudah lulus. | `docs/17`, `docs/18`, `offline_region_bounds_test.dart`, `effects_test.dart`, `catalog_sync_state_test.dart`. | RTM v0.3: status dibedakan menjadi cakupan yang lulus dan cakupan yang masih terbuka; TC-27–TC-31 ditambahkan. | Terkoreksi |
| F-05 | PRD §9.6/§9.12 menyatakan dataset 3 destinasi "belum tersedia", padahal sudah di-seed dan terbaca di aplikasi. | Smoke P0-A/P1: `Pulau Pinang 2.628, 96.155`, status `Online · Sinkron 21/11 07:00`. | Pernyataan diubah menjadi "sudah tersedia di staging"; target 8–12 destinasi tetap dicatat sebagai tahap lanjutan. | Terkoreksi |
| F-06 | Status dokumen masih "draft/belum divalidasi". | Header `01-srs.md` dan `09-prd.md`, §9.13. | Status diubah menjadi "validasi internal selesai, siap untuk review pembimbing"; **bukan** klaim persetujuan final. | Terkoreksi |
| F-07 | Label UI peta masih berbunyi `Cache peta: unduh region demo (maks. 5.000 tile)` walaupun bounds berasal dari destinasi aktif. | `lib/features/maps/presentation/screens/peta_widgets.dart`; UI dump `p1_stability_window_peta.xml` (bukti historis). | Label dipusatkan di `MapCacheLabel.download(destinations)` dan mengikuti jumlah destinasi aktif serta batas `MapCacheService.maxTiles`; diuji di `map_cache_label_test.dart`. | Terkoreksi (26 Nov, §20.8) |
| F-08 | NFR-02 menargetkan cold start `< 3 s`; NFR-01/TC-12 menghendaki render peta offline penuh. Keduanya belum memiliki bukti pengukuran formal. | `10-rtm.md` TC-12/TC-17; `docs/07-testing-plan.md` §7.7; `docs/22-f08-performance-offline-evidence.md`. | Cold start rilis diukur 10x: 9/10 < 3000 ms, median 1738 ms, satu outlier 4411 ms; render peta tanpa jaringan terbukti pada build debug `MODE DEMO`. Dataset nyata/perangkat fisik tetap dibatasi. | Sebagian terverifikasi (26–27 Nov, §20.9) |
| F-09 | Lifecycle/process-death dan pemulihan state setelah konfigurasi berubah belum diuji/ditersangkan dalam SRS/PRD. | `lib/app/app.dart`, `lib/features/itinerary/presentation/screens/rencana_screen.dart`, `lib/features/itinerary/data/repositories/itinerary_repository.dart`, `AndroidManifest.xml:16`; analisis, baseline, patch, dan verifikasi di [`23-f09-lifecycle-state-restoration.md`](23-f09-lifecycle-state-restoration.md) §23.9. | Inventaris state, rancangan minimum, TC-32–TC-35, baseline runtime, patch, dan verifikasi ulang selesai. TC-32 baseline gagal (`Peta` → `Jelajah`); pasca-patch tab tetap terpilih. Analyzer/test/build lulus 29 Nov. | Ditutup untuk ruang lingkup yang disepakati (29 Nov, §20.10); TC-33 `P` |
| F-10 | Kebijakan privasi/konsent lokal diterapkan 29 Nov; crash reporting eksternal tidak ditambahkan dan observabilitas tetap lokal. | `lib/core/privacy/*`, `lib/app/privacy_provider.dart`, `lib/app/app.dart`, `lib/features/profile/presentation/screens/privacy_policy_screen.dart`, `profil_screen.dart`, `profile_repository.dart`; `docs/25`. | Sesuai keputusan pengguna: kebijakan + consent lokal, lokasi tetap on-demand, halaman Profil + docs, dan tombol hapus data pribadi. | Selesai untuk ruang lingkup disepakati (`S4` internal) |

## 20.4 Bukti verifikasi ulang setelah koreksi

| Pemeriksaan | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | 0 file berubah (dijalankan ulang 29 Nov; sebelumnya 26 Nov) |
| `flutter analyze` | No issues found! (dijalankan ulang 29 Nov; sebelumnya 26 Nov) |
| `flutter test --reporter compact` | **88 passed, 0 failed** pada 29 Nov (83 pada verifikasi F-09, 80 pada 26 Nov, 77 pada 25 Nov) |
| `git diff --check` / `flutter build apk --debug` | exit 0 / √ Built `app-debug.apk` 190.324.616 byte (29 Nov) |
| `flutter test test/features/maps/map_cache_label_test.dart --reporter compact` | **3 passed, 0 failed** (26 Nov, F-07) |
| Build release (define dummy verifikasi) | `app-release-p0c-env-verify.apk` **71.725.565 byte** (bukti 25 Nov, tidak dibangun ulang setelah F-07) |
| `apksigner verify -v` | `Verifies`, v2 scheme `true`, 1 signer (bukti 25 Nov) |
| Izin rilis (`aapt dump permissions`) | `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` (bukti 25 Nov) |
| Smoke runtime P0-A/P1 (staging, `Pixel_7`) | 4 tab, TalkBack ON, `font_scale=2.0`, tanpa banner demo, 0 `E/flutter`/`FATAL EXCEPTION` (bukti 25 Nov, tidak diulang setelah F-07) |
| Git | Commit `197b207`, `b735762`, `9c9bf74` (25 Nov); pada 26 Nov terdapat perubahan F-07/F-08 dan perbaikan Gradle yang belum dikomit; `android/key.properties` dan `config.staging.json` tetap ter-ignore |
| `flutter build apk --debug` | Lulus setelah `canSignRelease` diperbaiki; build debug tidak lagi meminta env signing hanya karena penanda `env:` di `android/key.properties` (26 Nov) |
| Cold start artefak rilis 25 Nov | 10 percobaan: 9/10 < 3000 ms, median 1738 ms, outlier 4411 ms; `Fully drawn` sesi B sama dengan `TotalTime`; `TimeToTab` sesi A mengandung overhead polling (§22.3) |
| Render offline build debug `MODE DEMO` | `airplane_mode_on=1`, `Active default network: none`, cache `fmtc` 276K, 0 `E/flutter`/`FATAL`, UI dump memuat waypoint + label F-07 + banner demo (§22.4) |
| Analisis + baseline + patch + verifikasi F-09 | Inventaris state, rancangan minimum, TC-32–TC-35, dan patch di `docs/23` §23.9; baseline `am kill` menunjukkan tab kembali ke `Jelajah`; verifikasi 29 Nov: TC-32/34/35 `S4`, TC-33 `P`, 0 `E/flutter`/`FATAL EXCEPTION` (§20.10) |

Angka 83 mencakup audit secret dan uji penandatanganan yang membaca file teks repositori, sehingga koreksi dokumentasi ikut diverifikasi. Angka 80 adalah hasil 26 Nov sebelum test F-09 ditambahkan; 77 adalah hasil sesi 25 Nov sebelum tiga tes F-07 ditambahkan. Upaya menjalankan ulang perintah pada 27–28 Nov gagal karena `dart.exe` diblokir kebijakan Application Control, tetapi kebijakan sudah tidak memblokir pada 29 Nov dan verifikasi penuh berhasil (`exit 0`). Hasil lama tetap menjadi catatan historis, bukan hasil baru.

## 20.5 Kesiapan dokumen

| Dokumen | Status setelah validasi |
|---|---|
| `01-srs.md` | v0.2 — konsisten dengan implementasi; FR-10 dikoreksi; siap review pembimbing. |
| `09-prd.md` | v0.2 — BR-11, asumsi, angka build, dan status validasi dikoreksi; siap review pembimbing. |
| `04-api.md` | Kontrak error §4.3 diselaraskan dengan `SyncRetryPolicy` dan retry manual. |
| `10-rtm.md` | v0.5 — status dibedakan per cakupan; 35 test case (TC-32/34/35 `S4`, TC-33 `P`); jejak perubahan diperbarui hingga 29 Nov. |
| `07-testing-plan.md`, `README.md` | Menautkan bukti P0-A/P1/P0-C dan laporan validasi ini. |

## 20.6 Kesimpulan

Dokumen SRS/PRD/API/RTM **konsisten dengan implementasi MVP pada cakupan yang sudah diuji** dan dapat diajukan untuk review pembimbing. Validasi ini **tidak** menyatakan aplikasi production ready: konsistensi UI-ready rilis pada perangkat fisik menengah, render offline dengan dataset nyata, evaluasi dataset 8–12 destinasi, dan bukti runtime khusus F-10 masih terbuka. Cold start dan render offline fungsional memiliki bukti terbatas (§20.8–§20.9); F-09 memiliki analisis, baseline runtime yang menunjukkan tab tidak dipulihkan, dan patch yang sudah diverifikasi ulang pada 29 Nov (§20.10). F-10 (§20.11) menyelesaikan kebijakan privasi/konsent lokal sesuai ruang lingkup yang disepakati; crash reporting eksternal tidak ditambahkan. Kosakata UI peta (F-07) telah dikoreksi dan label baru terlihat pada UI dump F-08.

Tidak ada pelanggaran batasan yang disepakati: tidak ada deploy, migrasi produksi, rotasi kunci, remote/push, secret value yang dicetak, atau klaim data nyata untuk data demo.

## 20.7 Ruang tanda tangan (belum diisi)

| Peran | Nama | Tanggal | Catatan |
|---|---|---|---|
| Penyusun | Fikri | 25 Nov 2026 | Validasi internal selesai |
| Penyusun | Fikri | 26 Nov 2026 | F-07 dikoreksi; verifikasi statik dan unit test ulang |
| Penyusun | Fikri | 27 Nov 2026 | F-08: cold start diukur ulang (10x) dengan `Fully drawn`; render offline build debug dicatat; batasan produksi dipertahankan |
| Pembimbing | — | — | Menunggu review/finalisasi |

## 20.8 Pembaruan F-07 — 26 Nov 2026

**Akar masalah:** teks label di `peta_widgets.dart` ditulis tetap sebagai `Cache peta: unduh region demo (maks. 5.000 tile)`, padahal region unduhan sudah dihitung `OfflineRegionBounds.fromDestinations()` dari destinasi aktif. Kata “demo” bukan berasal dari data, melainkan dari string hardcoded.

**Perubahan:**

| File | Perubahan |
|---|---|
| `lib/features/maps/presentation/map_cache_label.dart` | Helper baru `MapCacheLabel.download(destinations)`; menghitung destinasi dengan lokasi valid, memakai `MapCacheService.maxTiles`, dan memformat angka dengan `NumberFormat.decimalPattern('id')`. |
| `lib/features/maps/presentation/screens/peta_widgets.dart` | Label tombol memakai helper, bukan string tetap. |
| `lib/features/maps/presentation/screens/peta_screen.dart` | Mengimpor helper baru. |
| `lib/core/services/map_cache_service.dart` | `maxTiles = 5000` diekspos sebagai konstanta agar batas label dan batas store tidak terpisah. |
| `test/features/maps/map_cache_label_test.dart` | 3 tes: jumlah destinasi aktif, filter lokasi invalid, dan kondisi tanpa lokasi valid. |

Contoh hasil: `Cache peta: unduh region 2 destinasi aktif (maks. 5.000 tile)`. Bila tidak ada destinasi dengan lokasi valid, label menjadi `Cache peta: tidak ada destinasi dengan lokasi valid`.

**Verifikasi:** `dart format --output=none --set-exit-if-changed lib test` → 0 file berubah; `flutter analyze` → No issues found!; `flutter test test/features/maps/map_cache_label_test.dart --reporter compact` → 3 passed; `flutter test --reporter compact` → 80 passed, 0 failed.

**Batasan:** smoke runtime dan screenshot UI **tidak dijalankan ulang** sebagai bagian dari F-07. File `docs/evidence/*.xml` dan screenshot lama tetap dipertahankan sebagai catatan historis. Bukti runtime label baru kemudian diperoleh secara tidak langsung dari uji F-08 (`f08_offline_window_peta.xml`), yang menampilkan `Cache peta: unduh region 10 destinasi aktif (maks. 5.000 tile)`. Tidak ada build rilis ulang, deploy, atau perubahan `config.staging.json`.

## 20.9 Pembaruan F-08 — 26–27 Nov 2026

| Cakupan | Hasil | Status |
|---|---|---|
| Cold start artefak rilis 25 Nov | Sesi A (gfxstream): 2436/1104/1278/1087/1129 ms. Sesi B (swiftshader): `TotalTime` = `Fully drawn` = 2059/2998/4411/2788/1417 ms. Gabungan 10x: median 1738 ms, 9/10 < 3000 ms, outlier 4411 ms. | `P` — tidak konsisten |
| UI-ready rilis | `Fully drawn` sesi B terukur (1417–4411 ms); perangkat fisik menengah belum diuji | `P` |
| Render peta tanpa jaringan | Build debug `MODE DEMO`, `airplane_mode_on=1`, `Active default network: none`, `ping` gagal; waypoint, marker, panel cache, dan banner demo tampil; cache `fmtc` 276K; 0 `E/flutter`/`FATAL EXCEPTION` | `S4` untuk build debug demo |
| Render offline dataset nyata / rilis | Tidak diuji; env signing tidak tersedia untuk build rilis baru | `S1` |

Laporan lengkap, data mentah, dan daftar file bukti ada di [`22-f08-performance-offline-evidence.md`](22-f08-performance-offline-evidence.md). Selain itu, `android/app/build.gradle.kts` diperbaiki agar `canSignRelease` tidak bernilai benar hanya karena `android/key.properties` memakai penanda `env:`; `flutter build apk --debug` kini lulus tanpa kredensial signing.

F-08 dinyatakan **sebagian terverifikasi**: klaim performa dibatasi pada hasil pengukuran yang tidak konsisten (1 outlier > 3 s), dan klaim offline dibatasi pada build debug berdata sintetis. Aplikasi tetap **belum production ready**.

## 20.10 Pembaruan F-09 — 27 Nov 2026, diverifikasi 29 Nov 2026

| Cakupan | Hasil | Status |
|---|---|---|
| Perubahan konfigurasi | `AndroidManifest.xml:16` mencantumkan `configChanges` untuk orientasi, ukuran, locale, densitas, dan `uiMode`. Rotasi landscape 2400x1080 mempertahankan tab `Rencana` dan `HARI 1 / 20 min tempuh`; parameter draft sengaja tidak dipulihkan. | `P` — tab dan rencana tampil, draft tidak dipulihkan |
| Process death | Baseline `am kill` mengubah PID 10008 → 10393 dan tab kembali dari `Peta` ke `Jelajah`. Pasca-patch PID 2824 → kosong → 4832 dan `Peta` tetap `selected="true"`; `E/flutter`/`FATAL` = 0. | `S4` pasca-patch (baseline `S3` gagal) |
| Data persisten | Profil/PIN hash, preferensi, katalog, feedback, dan tile peta sudah tersimpan. `ItineraryRepository.loadLatest()` dipakai lewat tombol **Muat rencana tersimpan**; setelah process death tombol menampilkan judul rencana dan 4 stop, dengan DB tetap `itineraries=1`, `itinerary_items=4`. | `S4` untuk rencana tersimpan; tidak ada autosave |
| Keamanan PIN | PIN 4 digit demo diset lewat UI; setelah `am kill` PID 6815 menampilkan `Masukkan PIN`, field kosong, dan tombol `Buka`; tidak ada PIN plaintext di UI dump. Satu kemunculan `1234` di logcat berasal dari echo `adb shell input text 1234`. | `S4` — sesi sengaja dikunci ulang |
| Rancangan minimum | `restorationScopeId` pada `MaterialApp`, `RestorableShell` dengan `RestorationMixin`/`RestorableInt` untuk indeks tab, serta tombol `loadLatest()` di UI Rencana. Rincian di [`24-f09-patch-draft.md`](24-f09-patch-draft.md); implementasi di [`23-f09-lifecycle-state-restoration.md`](23-f09-lifecycle-state-restoration.md) §23.9. | Diterapkan 27 Nov, diverifikasi 29 Nov |
| TC-32–TC-35 | TC-32 `S4`, TC-33 `P`, TC-34 `S4`, TC-35 `S4`. Test otomatis baru untuk TC-32/34/35 ikut lolos; jumlah test case RTM saat itu **35** dan hasil tes otomatis **83 passed, 0 failed** pada 29 Nov (sebelum F-10; 80 pada 26 Nov). | F-09 ditutup untuk ruang lingkup yang disepakati |

Verifikasi ulang 29 Nov memakai `scripts/verify_f09.ps1`: `dart format` 0 file berubah, `flutter analyze` No issues found!, `flutter test --reporter compact` **83 passed, 0 failed**, `git diff --check` exit 0, dan `flutter build apk --debug` berhasil (190.324.616 byte). Runtime memakai `adb`/`uiautomator` pada build debug `MODE DEMO` dan debug APK baru, bukan artefak baseline. Tidak ada build rilis baru, deploy, rotasi kunci, unggah toko, remote/push, atau commit. Ringkasan bukti ada di `docs/evidence/f09_runtime_postfix.txt` dan `docs/evidence/f09_verify_final.txt`. Aplikasi tetap **belum production ready** karena F-08, NFR-02, bukti rilis/dataset nyata, dan review pembimbing masih terbuka; F-10 telah ditutup untuk ruang lingkup yang disepakati (§20.11).

## 20.11 Pembaruan F-10 — 29 Nov 2026

| Cakupan | Hasil | Status |
|---|---|---|
| Keputusan pengguna | Lingkup "Kebijakan + consent lokal"; isi "Kebijakan + lokasi"; tempat "Halaman Profil + docs"; hapus data "Ya, hapus data pribadi". | Sesuai permintaan |
| Kebijakan | Versi `1.0`, delapan bagian, teks mengikuti kode aktual; tanpa kontak atau identitas rekaan. Dapat dibaca dari dialog dan tab Profil. | `S4` internal |
| Persetujuan | Dialog pertama kali dengan **Nanti**/**Setuju**; catatan `privacy_consent:<versi>` di `sync_metadata`; **Nanti** tidak menyimpan; perubahan versi meminta persetujuan ulang. Tanpa perubahan skema atau migrasi. | `S4` (TC-36/37/39) |
| Lokasi | Izin `locationWhenInUse` tetap diminta oleh `LocationService.currentPosition()` saat tombol lokasi ditekan dan dapat ditolak. Tidak ada perubahan jaringan. | `S4` — alur lama dipertahankan |
| Hapus data | `deletePersonalData()` dalam transaksi Drift: preferensi, rencana/item, feedback, nama, dan PIN; katalog, region, cache peta, dan consent dipertahankan; sesi dikunci. | `S4` (TC-38) |
| Verifikasi | `dart format` 0 file berubah; `flutter analyze` No issues found!; `flutter test` **88 passed, 0 failed**; `git diff --check` exit 0; `flutter build apk --debug` lulus (230.812.236 byte, 29 Nov). | `S4` internal |
| Batasan | Smoke runtime khusus F-10 selesai 30 Nov 2026 di `emulator-5554`: **Nanti** tidak persisten, **Setuju** persisten, halaman kebijakan terbuka, dialog hapus muncul, dan consent tetap tersimpan setelah penghapusan (`docs/evidence/f10_runtime_smoke_clean.txt`). Build rilis verifikasi dan deploy lokal sudah dilakukan, tetapi build produksi, remote publik, dan review pembimbing belum. Crash reporting eksternal, analytics, push, dan perubahan jaringan tidak ditambahkan. | Terbuka untuk evaluasi lanjutan |

Laporan teknis lengkap ada di [`25-f10-privacy-consent.md`](25-f10-privacy-consent.md). F-10 ditutup hanya untuk ruang lingkup yang disepakati dan tidak mengubah status produksi aplikasi.
