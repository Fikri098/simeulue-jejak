# 10. Requirements Traceability Matrix (RTM) & Daftar Test Case

Versi: 0.6 — validasi internal 25 November 2026, pembaruan F-07 26 November, F-08 26–27 November, F-09 27 November, verifikasi ulang F-09 29 November, dan F-10 29 November 2026<br>
Status: Matriks diselaraskan dengan implementasi P0-A/P1/P0-C dan bukti uji 25 Nov 2026, koreksi label peta F-07, bukti F-08 yang terbatas, analisis dan verifikasi pasca-patch F-09, serta kebijakan privasi/konsent F-10. Kolom "Kode" dan "Test" mencerminkan artefak yang ada; cakupan yang belum lengkap tetap `P`/`S1`. Finalisasi akademik menunggu review pembimbing; rincian di [`20-prd-srs-validation.md`](20-prd-srs-validation.md).

Merealisasikan langkah **A.15** (RTM) dan **L.180** (daftar test case) dari rencana 224 langkah.

## 10.1 Cara baca status

| Kode | Arti |
|---|---|
| `P` | Parsial — sebagian artefak ada, belum lengkap |
| `S1` | Belum diimplementasikan |
| `S2` | Sudah diimplementasikan |
| `S3` | Sudah diuji |
| `S4` | Lulus pengujian |
| `D` | Ditunda ke fase 2 / di luar MVP |

Status terbaru: verifikasi ulang F-09 pada 29 Nov memakai `scripts/verify_f09.ps1`: `dart format --output=none --set-exit-if-changed lib test` lulus (0 file berubah), `flutter analyze` No issues found!, `flutter test --reporter compact` lulus (**83 passed, 0 failed**; 80 pada 26 Nov, 77 pada 25 Nov), `git diff --check` exit 0, dan `flutter build apk --debug` lulus (190.324.616 byte). Setelah F-10, verifikasi terakhir 29 Nov menjadi **88 passed, 0 failed** dengan `flutter build apk --debug` 230.812.236 byte. `flutter test test/features/maps/map_cache_label_test.dart --reporter compact` lulus (**3 passed**, F-07, 26 Nov). `flutter build apk --release` lulus (**71.725.565 byte**, define dummy verifikasi, 25 Nov) dan `apksigner verify -v` lulus (v2 `true`, 1 signer, 25 Nov); keduanya tidak diulang setelah F-07 maupun F-09. Bukti F-08 (26–27 Nov): cold start artefak rilis 25 Nov diukur 10x (9/10 < 3000 ms, median 1738 ms, outlier 4411 ms; status `P`); render offline build debug `MODE DEMO` tanpa jaringan; rincian di [`22-f08-performance-offline-evidence.md`](22-f08-performance-offline-evidence.md). Verifikasi F-09 (27–29 Nov): baseline `am kill` mengubah PID 10008 → 10393 dan tab `Peta` kembali ke `Jelajah`; pasca-patch PID 2824 → 4832 dengan tab `Peta` tetap terpilih, TC-34/TC-35 `S4`, TC-33 `P`; rincian di [`23-f09-lifecycle-state-restoration.md`](23-f09-lifecycle-state-restoration.md) §23.9 dan [`evidence/f09_runtime_postfix.txt`](evidence/f09_runtime_postfix.txt). Verifikasi F-10 (29 Nov): kebijakan versi `1.0`, catatan consent lokal `privacy_consent:<versi>`, TC-36–TC-40 `S4`, dan penghapusan data pribadi; rincian di [`25-f10-privacy-consent.md`](25-f10-privacy-consent.md). Sertifikat tidak diputar, sehingga SHA-256 `364969eb...`/CN=rahmadfikri dari Fase 7 tetap berlaku. Smoke runtime 25 Nov 2026 lulus di `Pixel_7` / `emulator-5554` (Android 17) dengan TalkBack ON dan `font_scale=2.0`; bukti [`17-p0a-smoke-evidence.md`](17-p0a-smoke-evidence.md), [`18-p1-stability-evidence.md`](18-p1-stability-evidence.md), dan [`19-p0c-release-security.md`](19-p0c-release-security.md).

Catatan 24 Nov 2026 (Fase 3–7): angka 52 passed/0 failed adalah hasil `flutter test` akhir Fase 7. Angka tersebut sudah digantikan oleh 66 (P0-A), 73 (P1), 77 (P0-C), **80** (26 Nov, setelah tiga tes F-07), lalu **83** (29 Nov, setelah F-09), lalu **88** (29 Nov, setelah F-10). Build/signing/runtime rilis tetap artefak 25 Nov dan tidak diulang setelah F-07; build debug diulang pada 29 Nov untuk F-09 dan F-10. Status `S4` hanya untuk cakupan yang benar-benar dijalankan. Setelah F-08, render offline build debug `MODE DEMO` masuk `S4`; cold start rilis berstatus `P` (9/10 < 3 s, ada outlier); render offline dataset nyata tetap `S1`. Setelah verifikasi F-09 dan F-10, daftar test case berjumlah 40: TC-32 `S4`, TC-33 `P`, TC-34 `S4`, TC-35 `S4`, TC-36–TC-40 `S4`; TC-33 tetap parsial karena draft parameter tidak dipulihkan. Angka 88 passed (29 Nov) adalah hasil otomatis sah terakhir.

## 10.2 Pemetaan requirement → artefak → pengujian

| ID | Requirement | SRS | PRD/Desain | Kode (saat ini) | Test case | Status |
|---|---|---|---|---|---|---|
| FR-01 | Onboarding preferensi | §1.6 | `09-prd` §9.9 US-02 | `user_preferences.dart` (domain + UI Profil) | TC-02 | `S4` (preferences_persist_test) |
| FR-02 | Profil lokal + PIN | §1.6 | `09-prd` BR-09, AC-07 | `app_database.dart` (`profiles`, `onUpgrade` eksplisit); `pin_hasher.dart` (HMAC-SHA256 iterated) | TC-07, TC-08, TC-25 | `S4` (pin_hasher_test; migration_test) |
| FR-03 | Katalog destinasi offline | §1.6 | `09-prd` §9.11 | `destination.dart`; tabel Drift; `catalog_repository.dart`; `demo_catalog.dart` (MODE DEMO); `sync_service.dart` | TC-01, TC-03 | `S4` (destination_detail_test; 3 destinasi terverifikasi di-seed ke Supabase staging; auto-sync runtime S4 — bukti status "Sinkron 23/11 18:15" dan "Sinkron 21/11 07:00" + kartu "Pulau Pinang" dengan sumber) |
| FR-04 | Rekomendasi dapat dijelaskan | §1.6 | `09-prd` BR-03/04, AC-02/03 | `recommendation_engine.dart` + UI Jelajah | TC-04, TC-05, TC-06 | `S4` (recommendation_engine_test) |
| FR-05 | Pembuat itinerary | §1.6 | `09-prd` BR-05/07/08, AC-04/05 | `itinerary_planner.dart`, `travel_graph.dart` + UI Rencana | TC-09, TC-10, TC-11 | `S4` (itinerary_planner_test, travel_graph_test) |
| FR-06 | Peta offline + GPS + waypoint | §1.6 | `05-design-system` §5.5; `09-prd` AC-06 | `peta_screen.dart` (marker, GPS, bearing, tile panel); `offline_region_bounds.dart` (bounds dari destinasi); `map_cache_label.dart` (label unduhan, F-07) | TC-12, TC-30 | `S4` UI/runtime (offline_region_bounds_test, map_cache_label_test + tab Peta di smoke P0-A/P1); `S4` render offline build debug `MODE DEMO` (TC-12, F-08); `S1` render offline rilis/dataset nyata |
| FR-07 | Indikator online/offline + retry | §1.6 | `04-api` §4.3 | `sync_badge.dart` (5 state); `connectivity`; `SyncRetryPolicy`; `SafeErrorView` | TC-13, TC-23, TC-27 | `S4` state/widget (TC-23/27) + runtime status "Online · Sinkron 21/11 07:00"; `P` uji mode pesawat penuh (TC-13) |
| FR-08 | Delta sync `updated_at` | §1.6 | `02-architecture` §2.3; `04-api` §4.2 | `replaceCatalog` di DB; `sync_service.dart`; auto-sync di `app.dart`/`providers.dart` | TC-14, TC-24 | `S4` (atomic + pagination + retry; runtime end-to-end dengan 3 destinasi nyata) |
| FR-09 | Keterbacaan & aksesibilitas | §1.6 | `05-design-system` §5.7 | Kolom `font_scale`; `app.dart` textScaler gabungan; Semantics + 48 dp; `EffectsScope` | TC-15, TC-21 | `S4` (text_scale_test, semantics_test, contrast_test, effects_test; runtime TalkBack/font 2.0 24–25 Nov 2026) |
| FR-10 | Masukan ringan (lokal saja) | §1.6 (dikoreksi) | `09-prd` US-09, BR-10 | Tabel `feedback`; UI lapor usang di kartu; tidak ada endpoint kirim | TC-16 | `S4` (feedback_test; `synced=false`, tidak dikirim ke server pada MVP) |
| NFR-01 | Offline-first | §1.7 | ADR-001 | Drift + repository | TC-13, TC-17 | `P` (state offline diuji; `S4` render offline build debug `MODE DEMO` F-08; alur Rekomendasi/Rencana offline penuh dan dataset nyata `S1`) |
| NFR-02 | Performa < 500 ms / 50 data; cold start < 3 s | §1.7 | `08-evaluation-plan` | Domain siap; benchmark | TC-17, TC-18 | `P` (TC-18 `S4`; cold start rilis 10x: 9/10 < 3 s, median 1738 ms, outlier 4411 ms; perangkat fisik belum diuji) |
| NFR-03 | Cache peta terbatas 5.000 tile & dapat dihapus | §1.7 | `05-design-system` §5.5 | `map_cache_service.dart` (`maxTiles = 5000` + reset); `offline_region_bounds.dart`; `map_cache_label.dart` | TC-12, TC-30 | `S4` batas/reset & bounds (offline_region_bounds_test, map_cache_label_test + runtime tombol `Unduh`/`Reset`); `S4` cache 276K dipakai saat offline pada build debug (F-08); `S1` rilis/dataset nyata |
| NFR-04 | Tanpa secret, PIN non-plaintext | §1.7 | BR-09, `04-api` §4.1 | `.env.example`, `config.staging.json.example` (placeholder); `.gitignore`; `pin_hasher.dart`; guard rilis + env signing; CI secret | TC-07, TC-19, TC-26, TC-29 | `S4` (pin_hasher, secret_audit, release_signing_env; password keystore plaintext dihapus; build env terverifikasi) |
| NFR-05 | Domain murni Dart, DI | §1.7 | `02-architecture` §2.4/2.5 | Domain tanpa Flutter; DI Riverpod | TC-20 | `S4` (domain_purity_test) |
| NFR-06 | Evaluasi reproducible | §1.7 | `08-evaluation-plan` | Template + dokumen + benchmark | TC-18, TC-31 | `P` (benchmark lulus; evaluasi akademik penuh menunggu 8–12 destinasi) |
| NFR-07 | Efek visual (parallax, hover, glass, elevasi) | §1.7 | `05-design-system` §5.6/§5.9 | `app_tokens.dart`, `core/widgets/{effects_scope,interactive_surface,glass_panel,parallax_offset}.dart` | TC-21 | `S4` (effects_test + runtime 24–25 Nov 2026, TalkBack ON/font 2.0) |
| F-10 (tambahan) | Kebijakan privasi, consent lokal, dan hapus data pribadi | — (di luar SRS awal) | `docs/25` (keputusan pengguna 29 Nov) | `privacy_policy.dart`, `privacy_repository.dart`, `privacy_provider.dart`, `app.dart`, `privacy_policy_screen.dart`, `profil_screen.dart`, `profile_repository.dart` | TC-36–TC-40 | `S4` internal; tanpa layanan eksternal atau perubahan jaringan |

## 10.3 Daftar test case

| ID | Nama | Pra-syarat | Langkah | Hasil diharapkan | Status eksekusi |
|---|---|---|---|---|---|
| TC-01 | Kartu destinasi merender sumber & verifikasi | Row Drift demo | Buka Jelajah | Nama, kategori, sumber, tanggal tampil | S4 (widget/golden + semantics) |
| TC-02 | Preferensi tersimpan per profil | Profil aktif | Ubah minat & durasi, restart | Nilai sama setelah restart | S4 (preferences_persist_test) |
| TC-03 | Jam buka kosong ditandai | Destinasi `openingHours` kosong | Buka detail | Label "belum terverifikasi", bukan "buka 24 jam" | S4 (destination_detail_test) |
| TC-04 | Ranking sesuai bobot | 3+ destinasi, preferensi tetap | Jalankan `rank()` | Urutan deterministik, skor 0..1 | S4 (recommendation_engine_test) |
| TC-05 | Alasan selalu ada | Hasil ranking | Periksa `reasons` | ≥ 1 alasan per hasil | S4 (recommendation_engine_test) |
| TC-06 | Destinasi tidak layak tersaring | Satu data `ditutup`, satu tanpa koordinat | Jalankan `rank()` | Keduanya tidak muncul | S4 (recommendation_engine_test) |
| TC-07 | PIN bukan plaintext | PIN "1234" | Set PIN, baca DB | Tidak ada "1234"; `pin_hash` & `pin_salt` terisi | S4 (pin_hasher_test) |
| TC-08 | Salt unik | Dua profil PIN sama | Set PIN keduanya | Hash berbeda | S4 (pin_hasher_test) |
| TC-09 | Jadwal tidak melewati jam aktif | Request 1 hari | `build()` | Semua `endMinute <= activeEndMinute` | S4 (itinerary_planner_test) |
| TC-10 | Item terkunci dipertahankan | 1 pinned + 3 kandidat | `build()` | Pinned tetap di hari 0, posisi awal | S4 (itinerary_planner_test) |
| TC-11 | Edge terverifikasi dipakai | Edge 12 menit + edge jarak jauh | `estimateMinutes()` | Mengembalikan 12 | S4 (travel_graph_test) |
| TC-12 | Peta renderOffline | Tile terunduh, wifi mati | Buka Peta | Peta + marker tampil tanpa jaringan | S4 pada build debug `MODE DEMO` F-08 (`airplane_mode_on=1`, `Active default network: none`, cache 276K, waypoint + marker + 0 error); S1 rilis/dataset nyata |
| TC-13 | Offline tidak memblokir alur | Mode pesawat | Jelajah → Rekomendasi → Rencana | Semua tetap dapat dipakai | P (state gagal S4 via TC-22/23; uji mode pesawat penuh S1) |
| TC-14 | Transaksi sync atomic | Parser gagal di tengah | `replaceCatalog()` | Metadata sync tidak berubah | S4 (sync_atomic_test) |
| TC-15 | Ukuran teks besar | Preferensi fontScale 1.3 | Buka Jelajah | Teks tubuh ≥ 18 sp | S3 (text_scale_test: no overflow; runtime font 2.0 S4 di TC-21) |
| TC-16 | Feedback lokal | Destinasi dibuka | Laporkan usang | Row `feedback` bertambah, `synced = false`, tidak dikirim | S4 (feedback_test) |
| TC-17 | Cold start < 3 s | Perangkat menengah | Launch aplikasi | Terukur < 3 s | P: 10x `TotalTime`/`Fully drawn` artefak rilis 25 Nov, 9/10 < 3000 ms (median 1738 ms), outlier 4411 ms; perangkat fisik menengah S1 (F-08) |
| TC-18 | Benchmark 50 destinasi | Dataset sintetis 50 | `rank()` + `build()` | < 500 ms | S4 (benchmark_test) |
| TC-19 | Audit secret & keystore | Seluruh repo teks, kecuali direktori build/state lokal yang diverifikasi di `.gitignore` | Cari URL proyek nyata, publishable/secret key, JWT, penugasan `service_role`, dan password keystore plaintext | Tidak ditemukan; placeholder/penanda `env:` diterima | S4 (secret_audit_test + release_signing_env_test) |
| TC-20 | Domain murni Dart | `lib/features/*/domain` | `flutter analyze` + grep import | Tidak ada import Flutter/Drift/Supabase | S4 (domain_purity_test) |
| TC-21 | Guard efek visual & 4 tab | Widget test + `Pixel_7` | Pump `GlassPanel`/`ParallaxOffset` dengan `disableAnimations` dan `textScaler=2.0`; install release APK, TalkBack ON + font scale 2.0, buka 4 tab | Blur tidak dipakai, `Transform` tidak dibuat, label Semantics tetap ada; 4 tab terpilih; 0 error logcat | S4 (effects_test + runtime 24–25 Nov 2026) |
| TC-22 | Startup gagal tidak macet | Drift memory DB, notifier katalog gagal sekali | Pump `SimeulueJejakApp`, lalu tekan **Coba lagi** | Muncul pesan "Gagal memuat aplikasi" + tombol retry, tanpa spinner permanen; retry menampilkan navigasi | S4 (startup_failure_test) |
| TC-23 | Kegagalan sync terlihat & aman | Online dengan `SyncResult` gagal | Jalankan `syncIfOnline()` | `syncStatus=failure`, pesan aman tampil, katalog lokal tetap terisi, exception mentah tidak muncul | S4 (catalog_sync_state_test) |
| TC-24 | Pagination watermark sync | 250 baris sintetis (200 + 50) | Jalankan `SyncService.sync()` dengan fetcher suntikan | 2 halaman terbaca, 250 entri tersimpan, watermark = `updated_at` terbesar server | S4 (sync_pagination_test) |
| TC-25 | Migrasi Drift aman | DB memory dengan preferensi/itinerary/feedback terisi | Panggil `migration.onUpgrade` untuk 0→1, 1→1, 2→1, dan 1→2 | Metadata idempoten; no-op 1→1; downgrade & upgrade tanpa langkah eksplisit ditolak; data lokal tetap utuh | S4 (migration_test, 3 tes) |
| TC-26 | Fail-fast signing release | Kredensial signing env/file tidak tersedia | Jalankan task release, lalu `flutter build apk --debug` | Release gagal lebih awal dengan pesan eksplisit; debug tetap sukses | S3 (guard negatif Fase 3 S4; pesan diperkuat P0-C, belum diulang negatif) |
| TC-27 | Retry/backoff sinkronisasi | `SyncRetryPolicy` atau notifier dengan failure count | Periksa `shouldRetry`/`delayFor`; gagal → `syncIfOnline(force: true)` | 4 percobaan; jeda 30/60/120/240 dtk; force mengulang segera & mereset | S4 (sync_retry_policy_test 2 tes + catalog_sync_state_test) |
| TC-28 | Logger lokal menyamarkan data sensitif | Pesan memuat URL, JWT, `sb_publishable_`, `password=` | Panggil `AppLogger.redact`/`error` | Semua pola tersamarkan; exception memakai `runtimeType`; ≤ 50 entri | S4 (app_logger_test, 4 tes) |
| TC-29 | Signing release via environment variable | Password disuntikkan dari secret manager (nilai tidak dicetak) | `flutter build apk --release`; `apksigner verify -v` | Build lulus, v2 `true`, 1 signer; CI memakai repository secret tanpa deploy | S4 (release_signing_env_test 4 tes + build `app-release-p0c-env-verify.apk` 71.725.565 byte) |
| TC-30 | Guard rilis & bounds peta | Define dummy/staging | Jalankan `release_config_test`, `android_manifest_test`, `offline_region_bounds_test`, `map_cache_label_test`; `aapt dump permissions` | `FORCE_DEMO=true`/tanpa Supabase ditolak; 3 izin ada; bounds dari destinasi aktif, bukan 0°; label unduhan tanpa kata “demo” | S4 |
| TC-31 | Konsistensi dokumen persyaratan | SRS/PRD/RTM/API tersedia | Bandingkan klaim dengan kode & bukti uji | Tidak ada kontradiksi BR-10/FR-10, BR-11/API §4.3, angka build/test, atau status usang | S4 internal; review pembimbing `S1` |
| TC-32 | Tab dipulihkan setelah process death | Build debug `MODE DEMO`, aplikasi aktif di tab `Peta` | `input keyevent HOME` → `adb shell am kill com.simeuluejejak.simeulue_jejak` → `am start -n .../.MainActivity` → `uiautomator dump` | `Peta\nTab 3 of 4` tetap terpilih; tanpa `E/flutter` | `S4` pasca-patch — PID 2824 → kosong → 4832; `Peta` tetap `selected="true"`; `E/flutter`=0. Baseline `S3` gagal (`Peta` → `Jelajah`) |
| TC-33 | State bertahan saat perubahan konfigurasi | Aplikasi di tab `Rencana`, rencana tersusun | Ubah orientasi ke landscape lalu `uiautomator dump` | Tab dan rencana tampil; parameter draft yang belum disimpan boleh hilang | `P` — `Rencana` dan `HARI 1 / 20 min tempuh` tetap tampil pada 2400x1080; draft sengaja tidak dipulihkan |
| TC-34 | PIN tidak dipulihkan | Profil memiliki PIN, sesi unlock, tab `Profil` | `am kill` → peluncuran ulang | `PinGateScreen` tampil; field PIN kosong; tidak ada PIN plaintext di logcat/bundle | `S4` pasca-patch — PID 6815; `Masukkan PIN`, field kosong, tombol `Buka`; tidak ada `1234` di dump |
| TC-35 | Rencana tersimpan dapat dimuat | Satu rencana tersimpan di Drift | Buka `Rencana` → tekan **Muat rencana tersimpan** | Rencana terakhir tampil; baris tersimpan tidak berubah | `S4` pasca-patch — PID 5715; judul rencana dan 4 stop tampil; DB tetap `itineraries=1`, `itinerary_items=4` |
| TC-36 | Persetujuan tersimpan dan terbaca ulang | DB Drift memory, belum ada catatan consent | Panggil `PrivacyRepository.hasAccepted`, `accept`, lalu baca ulang dan `clear` | Versi aktif terbaca; versi lain tidak ikut; `clear` menghapus catatan | S4 (privacy_consent_test) |
| TC-37 | Kunci persetujuan memakai versi kebijakan | DB Drift memory | Simpan persetujuan untuk `1.0` dan `2.0` | Keduanya tersimpan terpisah; kunci `privacy_consent:<versi>` | S4 (privacy_consent_test) |
| TC-38 | Hapus data pribadi mempertahankan konten publik | DB berisi preferensi, rencana, feedback, katalog, region, dan consent | Panggil `deletePersonalData(profileId)` | Preferensi/rencana/feedback hilang, nama `Pengunjung`, PIN `null`, katalog/region/consent tetap | S4 (delete_personal_data_test) |
| TC-39 | Dialog pertama kali: **Nanti** vs **Setuju** | DB tanpa catatan consent | Pump `SimeulueJejakApp`, tekan **Nanti**, restart, lalu tekan **Setuju** | **Nanti** tidak menulis; dialog muncul ulang; **Setuju** persist di DB | S4 (privacy_consent_flow_test) |
| TC-40 | Halaman kebijakan menampilkan seluruh bagian | `PrivacyPolicyScreen` tersedia | Pump halaman, lalu scroll tiap bagian | Versi `1.0` dan delapan heading tampil | S4 (privacy_consent_flow_test) |

**Jumlah test case: 40** (TC-01–TC-31 sudah tercatat; TC-32–TC-35 ditambahkan dari analisis F-09 pada 27 Nov 2026 dan diverifikasi ulang pada 29 Nov 2026; TC-36–TC-40 ditambahkan dari F-10 pada 29 Nov 2026). Baseline runtime TC-32/TC-33 memakai `adb`/`uiautomator`; test otomatis F-09/F-10 ikut dijalankan pada 29 Nov sehingga jumlah tes otomatis menjadi **88 passed, 0 failed** (83 setelah verifikasi F-09, 80 pada 26 Nov).

## 10.4 Jejak perubahan

| Tanggal | Perubahan | Status |
|---|---|---|
| 2026-11-18 | Matriks dibuat dari SRS + kode domain yang ada | `S2` dokumen |
| 2026-11-19 | Diperbarui setelah implementasi Android + uji aksesibilitas (31 passed) | `S3` dokumen |
| 2026-11-19 | Diperbarui: 38 passed, 0 failed; TC-02/03/14/16/18/19/20 naik ke S4 | `S3` dokumen |
| 2026-11-24 | Revisi kontrak efek visual; 43 passed, 0 failed; NFR-07/TC-21 ditambahkan; runtime TalkBack/font 2.0 + release signed lulus | `S4` |
| 2026-11-24 | Fase 1–2: audit secret seluruh repo + placeholder, startup/retry, status sync, pagination watermark; 49 passed, 0 failed; TC-19 diperbaiki cakupannya, TC-22/23/24 ditambahkan | `S4` untuk tes yang dijalankan ulang |
| 2026-11-24 | Fase 3–7: fail-fast signing, ObjectBox override repo-side, Material UI migration, lint ketat, migrasi Drift + 3 tes, koreksi font; 52 passed; release 71.725.477 byte; TC-25/26 ditambahkan | `S4` |
| 2026-11-25 | Koreksi kontras → 58 passed; P0-A (izin rilis, guard config, bounds peta) → 66 passed, build 71.709.181 byte; smoke staging `Pixel_7` lulus; TC-30 ditambahkan | `S4` |
| 2026-11-25 | P1 stabilitas: sanitasi error, retry/backoff, logger lokal → 73 passed; build 71.725.565 byte; smoke staging lulus; TC-27/28 ditambahkan | `S4` |
| 2026-11-25 | P0-C: password keystore plaintext dihapus, signing via env/repository secret, CI dasar, Git lokal; 77 passed; TC-29 ditambahkan | `S4` |
| 2026-11-25 | Validasi internal PRD/SRS: koreksi FR-10/BR-10, BR-11/API §4.3, angka build/test, status RTM; TC-31 ditambahkan | `S4` internal; review pembimbing menunggu |
| 2026-11-26 | F-07: label unduhan peta dipusatkan di `MapCacheLabel.download`, batas tile dari `MapCacheService.maxTiles`; `map_cache_label_test` 3 tes; format/analyze ulang; **80 passed** | `S4` unit test; label baru kemudian tampil pada UI dump F-08 |
| 2026-11-26/27 | F-08: perbaikan `canSignRelease` agar debug build tidak meminta env signing; `flutter build apk --debug` lulus; cold start artefak rilis diukur 10x (9/10 < 3 s, outlier 4411 ms); render offline build debug `MODE DEMO` terverifikasi tanpa jaringan; bukti `docs/22` dan `docs/evidence/f08_*` | `S4` terbatas untuk offline demo; cold start `P`; dataset nyata `S1` |
| 2026-11-27 | F-09: inventaris state, rancangan minimum, TC-32–TC-35, baseline runtime, lalu patch `RestorableShell` + `loadLatest` dan test baru | `S3` baseline gagal, TC-33 `P`, TC-34/35 `S1`; `git diff --check` lulus, analyzer/test/build saat itu terblokir Device Guard |
| 2026-11-29 | F-09: verifikasi ulang patch, build debug, dan runtime TC-32–TC-35 | `verify_f09.ps1` exit 0; **83 passed, 0 failed**; TC-32/34/35 `S4`, TC-33 `P`; rincian di `evidence/f09_runtime_postfix.txt` |
| 2026-11-29 | F-10: kebijakan privasi versi `1.0`, consent lokal, dan hapus data pribadi | TC-36–TC-40 `S4`; **88 passed, 0 failed**; `flutter build apk --debug` 230.812.236 byte; rincian di `25-f10-privacy-consent.md` | `S4` internal; ruang lingkup disepakati |
