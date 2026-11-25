# 10. Requirements Traceability Matrix (RTM) & Daftar Test Case

Versi: 0.2 — 19 November 2026  
Status: Matriks diperbarui setelah Fase 2 (implementasi Android) dan uji aksesibilitas. Kolom "Kode" dan "Test" mencerminkan artefak yang ada; item yang belum diuji tetap S1.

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

Status terbaru: `dart format --output=none --set-exit-if-changed lib test` lulus (0 file berubah), `flutter analyze` lulus tanpa issue, `flutter test` lulus (**52 passed, 0 failed**), `flutter build apk --release` lulus (**71.725.477 byte**), dan `apksigner verify -v --print-certs` lulus (v2, 1 signer, SHA-256 `364969eb...`, CN=rahmadfikri). Status `S4` hanya untuk cakupan yang benar-benar dijalankan; uji runtime final 24 Nov 2026 juga lulus di emulator-5556 (`Pixel_10_Pro_XL`) dengan TalkBack ON dan font scale 2.0.

Catatan 24 Nov 2026 (Fase 3–7): angka 52 passed/0 failed adalah hasil `flutter test` final setelah perbaikan Fase 1–2, fail-fast signing, migrasi Material UI, lint ketat, dan 3 tes migrasi Drift. Build/signing/runtime **sudah diulang** dengan artefak final dan lulus; lihat `docs/07-testing-plan.md` §7.9 dan `docs/16-staging-release-checklist.md`.

## 10.2 Pemetaan requirement → artefak → pengujian

| ID | Requirement | SRS | PRD/Desain | Kode (saat ini) | Test case | Status |
|---|---|---|---|---|---|---|
| FR-01 | Onboarding preferensi | §1.6 | `09-prd` §9.9 US-02 | `user_preferences.dart` (domain + UI Profil) | TC-02 | `S4` (preferences_persist_test) |
| FR-02 | Profil lokal + PIN | §1.6 | `09-prd` BR-09, AC-07 | `app_database.dart` (`profiles`, `onUpgrade` eksplisit); `pin_hasher.dart` (HMAC-SHA256 iterated) | TC-07, TC-08, TC-25 | `S4` (pin_hasher_test; migration_test) |
| FR-03 | Katalog destinasi offline | §1.6 | `09-prd` §9.11 | `destination.dart`; tabel Drift; `catalog_repository.dart`; `demo_catalog.dart` (MODE DEMO); `sync_service.dart` | TC-01, TC-03 | `S4` (destination_detail_test); data terverifikasi 3 destinasi seeded di Supabase lokal; auto-sync runtime S4 (bukti: label "Online — Sinkron 23/11 18:15" + kartu "Pulau Pinang" dengan deskripsi nyata & URL sumber) |
| FR-04 | Rekomendasi dapat dijelaskan | §1.6 | `09-prd` BR-03/04, AC-02/03 | `recommendation_engine.dart` + UI Jelajah | TC-04, TC-05, TC-06 | `S4` (recommendation_engine_test) |
| FR-05 | Pembuat itinerary | §1.6 | `09-prd` BR-05/07/08, AC-04/05 | `itinerary_planner.dart`, `travel_graph.dart` + UI Rencana | TC-09, TC-10, TC-11 | `S4` (itinerary_planner_test, travel_graph_test) |
| FR-06 | Peta offline + GPS + waypoint | §1.6 | `05-design-system` §5.5; `09-prd` AC-06 | Dependensi terpasang; `peta_screen.dart` (marker, GPS, bearing, tile panel) | TC-12 | `S2` UI; uji perangkat S1 |
| FR-07 | Indikator online/offline | §1.6 | `04-api` §4.3 | `sync_badge.dart` (5 state) + `connectivity` | TC-13 | `S2` UI; uji perangkat S1 |
| FR-08 | Delta sync `updated_at` | §1.6 | `02-architecture` §2.3; `04-api` §4.2 | `replaceCatalog` di DB; `sync_service.dart`; auto-sync di `app.dart`/`providers.dart` | TC-14 | `S4` (atomic S4 + sync_service + auto-sync; runtime end-to-end S4, bukti: "Sinkron 23/11 18:15" + 3 destinasi nyata termuat) |
| FR-09 | Keterbacaan & aksesibilitas | §1.6 | `05-design-system` §5.7 | Kolom `font_scale`; `app.dart` textScaler gabungan; Semantics + 48 dp; `EffectsScope` mematikan blur/parallax | TC-15 | `S4` (text_scale_test, semantics_test, effects_test; TalkBack device 23 Nov + 24 Nov 2026 S4) |
| FR-10 | Masukan ringan | §1.6 | `09-prd` US-09 | Tabel `feedback`; UI lapor usang di kartu | TC-16 | `S4` (feedback_test) |
| NFR-01 | Offline-first | §1.7 | ADR-001 | Drift + repository | TC-17 | `P` (cold start S1) |
| NFR-02 | Performa < 500 ms / 50 data | §1.7 | `08-evaluation-plan` | Domain siap; benchmark | TC-18 | `S4` (benchmark_test) |
| NFR-03 | Cache peta terbatas | §1.7 | `05-design-system` §5.5 | FMTC terpasang; panel belum | TC-12 | `S1` |
| NFR-04 | Tanpa secret, PIN non-plaintext | §1.7 | BR-09, `04-api` §4.1 | `.env.example`, `config.staging.json.example` (placeholder); `.gitignore`; `pin_hasher.dart`; guard release `android/app/build.gradle.kts` | TC-07, TC-19, TC-26 | `S4` (pin_hasher_test; secret_audit_test; fail-fast signing tanpa fallback debug) |
| NFR-05 | Domain murni Dart, DI | §1.7 | `02-architecture` §2.4/2.5 | Domain tanpa Flutter; DI Riverpod | TC-20 | `S4` (domain_purity_test) |
| NFR-06 | Evaluasi reproducible | §1.7 | `08-evaluation-plan` | Template + dokumen ada | TC-18 | `P` |
| NFR-07 | Efek visual (parallax, hover, glass, elevasi) | §1.7 | `05-design-system` §5.6/§5.9 | `app_tokens.dart`, `core/widgets/{effects_scope,interactive_surface,glass_panel,parallax_offset}.dart` | TC-21 | `S4` (effects_test + runtime device 24 Nov 2026, TalkBack ON/font 2.0) |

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
| TC-12 | Peta renderOffline | Tile terunduh, wifi mati | Buka Peta | Peta + marker tampil | S1 (perangkat) |
| TC-13 | Offline tidak memblokir alur | Mode pesawat | Jelajah → Rekomendasi → Rencana | Semua tetap dapat dipakai | S1 (perangkat) |
| TC-14 | Transaksi sync atomic | Parser gagal di tengah | `replaceCatalog()` | Metadata sync tidak berubah | S4 (sync_atomic_test) |
| TC-15 | Ukuran teks besar | Preferensi fontScale 1.3 | Buka Jelajah | Teks tubuh ≥ 18 sp | S3 (text_scale_test: no overflow) |
| TC-16 | Feedback lokal | Destinasi dibuka | Laporkan usang | Row `feedback` bertambah, `synced = false` | S4 (feedback_test) |
| TC-17 | Cold start < 3 s | Perangkat menengah | Launch aplikasi | Terukur < 3 s | S1 (perangkat) |
| TC-18 | Benchmark 50 destinasi | Dataset sintetis 50 | `rank()` + `build()` | < 500 ms | S4 (benchmark_test) |
| TC-19 | Audit secret | Seluruh repo teks, kecuali direktori build/state lokal yang diverifikasi di `.gitignore` | Cari URL proyek nyata, publishable/secret key, JWT, penugasan `service_role` | Tidak ditemukan; placeholder diterima; uji negatif pola lulus | S4 (secret_audit_test: 2 tes) |
| TC-20 | Domain murni Dart | `lib/features/*/domain` | `flutter analyze` + grep import | Tidak ada import Flutter/Drift/Supabase | S4 (domain_purity_test) |
| TC-21 | Guard efek visual | Widget test + emulator-5554 | Pump `GlassPanel`/`ParallaxOffset` dengan `disableAnimations` dan `textScaler=2.0`; install release APK, aktifkan TalkBack + font scale 2.0, buka 4 tab | Blur tidak dipakai, `Transform` tidak dibuat, label Semantics tetap ada; 4 tab terpilih sesuai target, 0 error logcat | S4 (effects_test + runtime 24 Nov 2026) |
| TC-22 | Startup gagal tidak macet | Drift memory DB, notifier katalog gagal sekali | Pump `SimeulueJejakApp`, lalu tekan **Coba lagi** | Muncul pesan "Gagal memuat aplikasi" + tombol retry, tanpa spinner permanen; retry menampilkan navigasi | S4 (startup_failure_test) |
| TC-23 | Kegagalan sync terlihat | Online dengan `SyncResult` gagal | Jalankan `syncIfOnline()` | `syncStatus=failure`, `syncMessage` tampil, katalog lokal tetap terisi | S4 (catalog_sync_state_test) |
| TC-24 | Pagination watermark sync | 250 baris sintetis (200 + 50) | Jalankan `SyncService.sync()` dengan fetcher suntikan | 2 halaman terbaca, 250 entri tersimpan, watermark = `updated_at` terbesar server | S4 (sync_pagination_test) |
| TC-25 | Migrasi Drift aman | DB memory dengan preferensi/itinerary/feedback terisi | Panggil `migration.onUpgrade` untuk 0→1, 1→1, 2→1, dan 1→2 | Metadata idempoten; no-op 1→1; downgrade & upgrade tanpa langkah eksplisit ditolak; data lokal tetap utuh | S4 (migration_test, 3 tes) |
| TC-26 | Fail-fast signing release | `android/key.properties` sementara dipindahkan | Jalankan `flutter build apk --release`, lalu `flutter build apk --debug` | Release gagal dengan pesan "Build release membutuhkan android/key.properties"; debug tetap sukses; key dikembalikan | S4 (log guard Fase 3) |

## 10.4 Jejak perubahan

| Tanggal | Perubahan | Status |
|---|---|---|
| 2026-11-18 | Matriks dibuat dari SRS + kode domain yang ada | `S2` dokumen |
| 2026-11-19 | Diperbarui setelah implementasi Android + uji aksesibilitas (31 passed) | `S3` dokumen |
| 2026-11-19 | Diperbarui: 38 passed, 0 failed; TC-02/03/14/16/18/19/20 naik ke S4 | `S3` dokumen |
| 2026-11-24 | Revisi kontrak efek visual; 43 passed, 0 failed; NFR-07/TC-21 ditambahkan; runtime TalkBack/font 2.0 + release signed lulus | `S4` |
| 2026-11-24 | Fase 1–2: audit secret seluruh repo + placeholder, startup/retry, status sync, pagination watermark; 49 passed, 0 failed; TC-19 diperbaiki cakupannya, TC-22/23/24 ditambahkan | `S4` untuk tes yang dijalankan ulang; build/signing/runtime kemudian diulang di Fase 7 |
| 2026-11-24 | Fase 3–7: fail-fast signing, ObjectBox override repo-side, Material UI migration, lint ketat, migrasi Drift + 3 tes, koreksi font, verifikasi final 52 passed + release 71.725.477 byte + apksigner + smoke 4 tab; TC-25/26 ditambahkan | `S4` |