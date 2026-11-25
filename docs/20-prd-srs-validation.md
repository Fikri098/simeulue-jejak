# 20. Validasi internal PRD/SRS terhadap implementasi — 25 Nov 2026

Versi: 1.0 — validasi internal  
Lingkup: [`01-srs.md`](01-srs.md), [`09-prd.md`](09-prd.md), [`04-api.md`](04-api.md), [`10-rtm.md`](10-rtm.md), dan bukti uji [`07-testing-plan.md`](07-testing-plan.md), [`17-p0a-smoke-evidence.md`](17-p0a-smoke-evidence.md), [`18-p1-stability-evidence.md`](18-p1-stability-evidence.md), [`19-p0c-release-security.md`](19-p0c-release-security.md).

## 20.1 Tujuan dan batasan

Laporan ini memeriksa apakah dokumen persyaratan masih sesuai dengan kode dan bukti pengujian yang tersedia pada 25 Nov 2026. Ini adalah **validasi internal**, bukan persetujuan akademik. Penandatanganan final oleh pembimbing **belum dilakukan**.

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
| F-07 | Label UI peta masih berbunyi `Cache peta: unduh region demo (maks. 5.000 tile)` walaupun bounds berasal dari destinasi aktif. | `lib/features/maps/presentation/screens/peta_widgets.dart`; UI dump `p1_stability_window_peta.xml`. | Tidak diubah dalam sesi ini: menyangkut kosakata UI dan perlu keputusan tersendiri. | Terbuka |
| F-08 | NFR-02 menargetkan cold start `< 3 s`; NFR-01/TC-12 menghendaki render peta offline penuh. Keduanya belum memiliki bukti pengukuran formal. | `10-rtm.md` TC-12/TC-17; `docs/07-testing-plan.md` §7.7. | RTM dibiarkan `P`/`S1`; klaim dokumen dibatasi pada bukti yang ada. | Terbuka |
| F-09 | Lifecycle/process-death dan pemulihan state setelah konfigurasi berubah belum diuji/ditersangkan dalam SRS/PRD. | Tidak ada test case khusus; tidak ada bukti runtime kill/restore. | Dicatat sebagai pekerjaan lanjutan; tidak ditambahkan klaim baru ke SRS/PRD. | Terbuka |
| F-10 | Kebijakan privasi/konsent dan crash reporting eksternal belum ada; observabilitas saat ini lokal saja. | `lib/core/observability/app_logger.dart` (`dart:developer`, tanpa jaringan); `docs/18` §7. | Tetap di luar MVP; memerlukan keputusan pengguna sebelum diimplementasikan. | Terbuka |
| F-11 | Pertanyaan "web sensor" belum terklarifikasi: sensor GPS di APK atau dashboard web monitoring terpisah. | Diskusi pengguna; tidak ada artefak dashboard di repo. | Tidak diubah; perlu konfirmasi pengguna. | Terbuka |

## 20.4 Bukti verifikasi ulang setelah koreksi

| Pemeriksaan | Hasil |
|---|---|
| `dart format --output=none --set-exit-if-changed lib test` | 0 file berubah |
| `flutter analyze` | No issues found! |
| `flutter test --reporter compact` | **77 passed, 0 failed** |
| Build release (define dummy verifikasi) | `app-release-p0c-env-verify.apk` **71.725.565 byte** |
| `apksigner verify -v` | `Verifies`, v2 scheme `true`, 1 signer |
| Izin rilis (`aapt dump permissions`) | `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` |
| Smoke runtime P0-A/P1 (staging, `Pixel_7`) | 4 tab, TalkBack ON, `font_scale=2.0`, tanpa banner demo, 0 `E/flutter`/`FATAL EXCEPTION` |
| Git | Commit `197b207`, `b735762`, `9c9bf74`; status kerja bersih; `android/key.properties` dan `config.staging.json` ter-ignore |

Angka 77 mencakup audit secret dan uji penandatanganan yang membaca file teks repositori, sehingga koreksi dokumentasi ikut diverifikasi.

## 20.5 Kesiapan dokumen

| Dokumen | Status setelah validasi |
|---|---|
| `01-srs.md` | v0.2 — konsisten dengan implementasi; FR-10 dikoreksi; siap review pembimbing. |
| `09-prd.md` | v0.2 — BR-11, asumsi, angka build, dan status validasi dikoreksi; siap review pembimbing. |
| `04-api.md` | Kontrak error §4.3 diselaraskan dengan `SyncRetryPolicy` dan retry manual. |
| `10-rtm.md` | v0.3 — status dibedakan per cakupan; 31 test case; jejak perubahan diperbarui. |
| `07-testing-plan.md`, `README.md` | Menautkan bukti P0-A/P1/P0-C dan laporan validasi ini. |

## 20.6 Kesimpulan

Dokumen SRS/PRD/API/RTM **konsisten dengan implementasi MVP pada cakupan yang sudah diuji** dan dapat diajukan untuk review pembimbing. Validasi ini **tidak** menyatakan aplikasi production ready: cold start, render peta offline penuh, lifecycle/process-death, privasi/konsent, kosakata UI peta, dan evaluasi dataset 8–12 destinasi masih terbuka.

Tidak ada pelanggaran batasan yang disepakati: tidak ada deploy, migrasi produksi, rotasi kunci, remote/push, secret value yang dicetak, atau klaim data nyata untuk data demo.

## 20.7 Ruang tanda tangan (belum diisi)

| Peran | Nama | Tanggal | Catatan |
|---|---|---|---|
| Penyusun | Fikri | 25 Nov 2026 | Validasi internal selesai |
| Pembimbing | — | — | Menunggu review/finalisasi |
