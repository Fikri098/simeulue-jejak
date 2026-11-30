# 15. Pemetaan Rencana 224 Langkah → Status Implementasi

Versi: 0.1 — 18 November 2026<br>
Tujuan: menyelaraskan rencana kerja generik **"Smart Trip"** (224 item) dengan scope yang disepakati untuk **Simeulue Jejak**, tanpa klaim status tanpa bukti.<br>
Status akan diperbarui setelah Fase 2 (implementasi Android) dan Fase 3 (pengujian).

## 15.1 Keputusan rekonsiliasi

- Nama produk: **Simeulue Jejak** (bukan "Smart Trip").
- Target: **Android-first APK**; iOS ditunda.
- Backend: Supabase konten publik dengan RLS `anon SELECT`; **tanpa login server, tanpa panel admin**.
- Web user/web admin: ditunda fase 2.
- Item yang ditunda tetap dicatat, bukan dihapus.

## 15.2 Legenda status

| Kode | Status | Arti |
|---|---|---|
| `P` | Parsial | Sebagian artefak ada, belum lengkap |
| `S1` | Belum diimplementasikan | Tidak ada kode/artefak yang sesuai |
| `S2` | Sudah diimplementasikan | Artefak/kode ada, belum diuji |
| `S3` | Sudah diuji | Perintah dijalankan dan dicatat |
| `S4` | Lulus | Assertion/build lulus dengan bukti |
| `S5` | Sudah di-deploy | Dirilis ke target |
| `D` | Ditunda | Di luar MVP fase 1; masuk roadmap fase 2 |

Bukti Fase 3–7 (24 Nov 2026): `flutter --version` → Flutter 3.50.0/Dart 3.14.0; `dart format --output=none --set-exit-if-changed lib test` → 0 file berubah; `flutter analyze` → No issues found!; `flutter test` → **52 passed, 0 failed** (49 sebelumnya + 3 tes migrasi Drift); `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk` **71.725.477 byte**; `apksigner verify -v --print-certs` → v2 scheme true, 1 signer, SHA-256 `364969eb...`, CN=rahmadfikri. Fail-fast signing dan override ObjectBox repo-side diuji. Smoke final lulus di emulator-5556 (`Pixel_10_Pro_XL`, Android release 17) dengan TalkBack ON + `font_scale=2.0`: 4 tab terdeteksi, 0 error logcat aplikasi, screenshot `docs/evidence/fase7_final_*.png`.

Bukti terbaru: format 0 file berubah dan analyze No issues found! (dijalankan ulang 26 Nov); **80 passed, 0 failed** pada 26 Nov setelah perbaikan F-07 (77 pada 25 Nov, P0-A/P1/P0-C); build define dummy **71.725.565 byte** dengan v2/1 signer dan smoke staging `Pixel_7` 4 tab, TalkBack ON + `font_scale=2.0`, tanpa banner demo, 0 `E/flutter`/`FATAL EXCEPTION` (bukti 25 Nov, tidak diulang setelah F-07); password keystore plaintext dihapus dan CI memakai repository secret. Validasi internal PRD/SRS selesai dan diperbarui untuk F-07; lihat [`20-prd-srs-validation.md`](20-prd-srs-validation.md). Angka 52 di bawah adalah catatan historis Fase 7.

## 15.3 A. Requirement Engineering (1–16)

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 1 | Visi & misi produk | `P` | `09-prd.md` §9.1–9.2; belum divalidasi pembimbing |
| 2 | Tujuan & permasalahan | `S2` | `01-srs.md` §1.2–1.3 |
| 3 | Target pengguna | `S2` | `01-srs.md` §1.4; `09-prd.md` §9.4 |
| 4 | Aktor Visitor/User/Admin | `P` | Visitor/User ada; Admin sengaja ditunda (`09-prd.md` §9.5) |
| 5 | Ruang lingkup produk | `S2` | `01-srs.md` §1.5; `09-prd.md` §9.6 |
| 6 | Fitur utama & pendukung | `S2` | `01-srs.md` §1.6; `09-prd.md` §9.7 |
| 7 | Batasan MVP | `S2` | `01-srs.md` §1.5, §1.10 |
| 8 | PRD | `S2` | `09-prd.md` (draft) |
| 9 | SRS | `S2` | `01-srs.md` |
| 10 | Functional Requirements | `S2` | `01-srs.md` §1.6 (FR-01–FR-10) |
| 11 | Non-Functional Requirements | `S2` | `01-srs.md` §1.7 (NFR-01–NFR-06) |
| 12 | Business Rules | `S2` | `09-prd.md` §9.8 (BR-01–BR-12) |
| 13 | User Stories | `S2` | `09-prd.md` §9.9 (US-01–US-09) |
| 14 | Acceptance Criteria | `S2` | `09-prd.md` §9.10 (AC-01–AC-10) |
| 15 | Requirements Traceability Matrix | `S3` | `10-rtm.md` diperbarui (0.2) setelah implementasi Android |
| 16 | Validasi & finalisasi PRD/SRS | `S1` | Menunggu review pembimbing |

## 15.4 B. System Analysis & Modeling (17–28)

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 17 | Identifikasi seluruh aktor | `P` | `11-system-analysis.md` §11.1; Admin ditunda |
| 18 | Kebutuhan & hak akses aktor | `P` | `11-system-analysis.md` §11.1; RLS di migrasi Supabase |
| 19 | Proses bisnis sistem | `S2` | `11-system-analysis.md` §11.2 |
| 20 | Use Case Diagram | `S2` | `11-system-analysis.md` §11.3 (Mermaid) |
| 21 | Use Case Description | `S2` | `11-system-analysis.md` §11.3 |
| 22 | Activity Diagram | `S2` | `11-system-analysis.md` §11.4 |
| 23 | Sequence Diagram | `S2` | `11-system-analysis.md` §11.5 |
| 24 | System Flowchart | `S2` | `11-system-analysis.md` §11.6 |
| 25 | Business Process Flow | `S2` | `11-system-analysis.md` §11.7 |
| 26 | Pemetaan hubungan antarfitur | `S2` | `02-architecture.md` §2.2; `11-system-analysis.md` §11.6 |
| 27 | Kondisi normal/alternatif/gagal | `S2` | `11-system-analysis.md` §11.8 |
| 28 | Validasi diagram vs PRD/SRS | `S1` | Matrix konsistensi ada di §11.9; review formal belum |

## 15.5 C. Database Design (29–41)

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 29 | Identifikasi entitas | `S2` | `12-data-dictionary.md` §12.1–12.2 |
| 30 | Atribut tiap entitas | `S2` | `12-data-dictionary.md` §12.3–12.4 |
| 31 | Primary Key & Foreign Key | `S2` | `app_database.dart`; `0001_initial.sql` |
| 32 | Relasi antarentitas | `S2` | `12-data-dictionary.md` §12.2 (ERD) |
| 33 | ERD | `S2` | `12-data-dictionary.md` §12.2 |
| 34 | Normalisasi | `S2` | `12-data-dictionary.md` §12.5 |
| 35 | Tipe data atribut | `S2` | `12-data-dictionary.md` §12.3–12.4 |
| 36 | Constraint & validasi | `P` | `12-data-dictionary.md` §12.6; CHECK DB belum semua |
| 37 | Database Schema | `S2` | `03-database-schema.md`; `app_database.dart`; migrasi |
| 38 | Data Dictionary | `S2` | `12-data-dictionary.md` |
| 39 | Strategi indexing | `S2` | `12-data-dictionary.md` §12.7; `@TableIndex.sql` |
| 40 | Strategi backup & recovery | `S1` | `12-data-dictionary.md` §12.8 menyatakan belum ada |
| 41 | Validasi rancangan database | `S4` | build_runner bersih; migrasi + seed diuji lokal & staging `tqflnvxthnfgtbaqkwmt` |

## 15.6 D. System Architecture (42–58)

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 42 | Pendekatan arsitektur | `S2` | `02-architecture.md` §2.1 |
| 43 | Teknologi frontend web | `D` | Tidak ada web di MVP |
| 44 | Teknologi mobile | `S2` | Flutter 3.50.0 / Dart 3.14.0 |
| 45 | Teknologi backend | `S2` | Supabase (managed) |
| 46 | DBMS | `S2` | PostgreSQL (server) + SQLite (lokal) |
| 47 | ORM | `S2` | Drift 2.35.4 |
| 48 | API Architecture | `S2` | PostgREST, `04-api.md` |
| 49 | Authentication & Authorization | `P` | PIN lokal + RLS; login server ditunda |
| 50 | Struktur modul backend | `D` | Backend managed; tanpa modul kustom |
| 51 | Integrasi layanan peta | `S2` | `flutter_map` + FMTC + `geolocator` terpasang |
| 52 | Penyimpanan gambar | `P` | Kolom `path_or_url`; Storage belum dipakai |
| 53 | Struktur repository | `S2` | `02-architecture.md` §2.4 |
| 54 | Struktur folder aplikasi | `S2` | `02-architecture.md` §2.4; direktori ada |
| 55 | Development Environment | `S2` | Flutter 3.50.0/Dart 3.14.0, JDK 17, Android SDK terpasang; adb devices kosong (perangkat belum) |
| 56 | System Architecture Diagram | `S2` | `02-architecture.md` §2.3; `11-system-analysis.md` §11.6 |
| 57 | Technology Stack Document | `S2` | `02-architecture.md` §2.7; `connectivity_plus` sudah dipin ke 7.3.1 di `pubspec.yaml` |
| 58 | Finalisasi arsitektur | `P` | Dokumen masih versi 0.1 |

## 15.7 E. UI/UX Design (59–75)

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 59 | Kebutuhan tampilan per aktor | `P` | `05-design-system.md` + persona; hanya Visitor |
| 60 | Information Architecture | `S2` | `09-prd.md` §9.11 |
| 61 | Sitemap Web User | `D` | Web ditunda |
| 62 | Sitemap Web Admin | `D` | Admin ditunda |
| 63 | Sitemap Mobile | `S2` | `09-prd.md` §9.11; `05-design-system.md` §5.4 |
| 64 | User Flow | `S2` | `11-system-analysis.md` §11.4 |
| 65 | Wireframe Web User | `D` | Web ditunda |
| 66 | Wireframe Web Admin | `D` | Admin ditunda |
| 67 | Wireframe Mobile | `S2` | `05-design-system.md` §5.5 + `09-prd.md` §9.11 |
| 68 | Design System | `S2` | `05-design-system.md` |
| 69 | Warna, tipografi, ikon, komponen | `S4` | Palet & komponen ada; `PlusJakartaSans`, `Fraunces`, `IBMPlexMono` dibundling & aktif di `pubspec.yaml` (`05-design-system.md` §5.3) |
| 70 | High-Fidelity Web User | `D` | Web ditunda |
| 71 | High-Fidelity Web Admin | `D` | Admin ditunda |
| 72 | High-Fidelity Mobile | `S4` | Screenshot runtime final 4 tab: `docs/evidence/fase7_final_*.png` |
| 73 | Interactive Prototype | `S1` | Belum dibuat |
| 74 | Evaluasi & validasi desain | `S1` | Rencana ada di `08-evaluation-plan.md`, belum dijalankan |
| 75 | Finalisasi UI/UX | `S1` | Menunggu hasil evaluasi |

## 15.8 F. API Engineering (76–89)

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 76 | Kebutuhan komunikasi antarplatform | `P` | Hanya mobile ↔ Supabase |
| 77 | API Architecture | `S2` | `04-api.md` |
| 78 | Struktur endpoint | `S2` | `04-api.md` §4.2 |
| 79 | HTTP Methods | `S2` | GET saja (`04-api.md`) |
| 80 | Request & Response Format | `S2` | `04-api.md` §4.2 |
| 81 | HTTP Status Codes | `S2` | `04-api.md` §4.3 |
| 82 | Mekanisme autentikasi | `P` | `anon` key; tidak ada login pengguna |
| 83 | Mekanisme otorisasi | `S2` | RLS `anon SELECT` |
| 84 | Pagination, Filtering, Sorting | `S2` | `04-api.md` §4.2 (`limit`, `eq`, `gt`, `order`) |
| 85 | Error Handling | `S2` | `04-api.md` §4.3 |
| 86 | API Versioning | `S2` | `04-api.md` §4.4 (`select` eksplisit) |
| 87 | API Specification | `S2` | `04-api.md` |
| 88 | Swagger/OpenAPI | `D` | Sengaja tidak dipakai; PostgREST without custom server |
| 89 | Pengujian API awal | `S1` | Menunggu project Supabase staging |

## 15.9 G. Development Environment & Setup (90–100)

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 90 | Repository GitHub | `S1` | Workspace saat ini bukan repo Git |
| 91 | Monorepo | `D` | Satu aplikasi Flutter; web ditunda |
| 92 | Environment development | `S4` | Flutter 3.50.0/Dart 3.14.0, Android SDK terdeteksi; smoke final memakai emulator-5556 (`Pixel_10_Pro_XL`) |
| 93 | Konfigurasi environment variables | `S2` | `.env.example`; `--dart-define-from-file` |
| 94 | Database development | `S4` | Drift/SQLite source of truth + Supabase staging aktif |
| 95 | Database migration | `S4` | Supabase `0001_initial.sql`; Drift `onUpgrade` eksplisit + `test/core/database/migration_test.dart` (3 tes) |
| 96 | Dependency & package | `S2` | `pubspec.yaml`; `pub get` sukses |
| 97 | Linting & formatting | `S4` | `analysis_options.yaml` dengan lint ketat tanpa ignore global; `dart format ... --set-exit-if-changed` 0 file berubah; `flutter analyze` No issues found! |
| 98 | Version control | `S1` | Belum ada Git |
| 99 | Branching & commit convention | `S1` | Belum ditetapkan |
| 100 | Dokumentasi instalasi | `S3` | `README.md` diperbarui dengan status implementasi & bukti pengujian |

## 15.10 H. Backend Development (101–120)

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 101 | Struktur proyek backend | `D` | Supabase managed |
| 102 | Koneksi database | `S4` | Drift diinisialisasi via provider; Supabase REST/RLS tersambung saat online |
| 103 | Konfigurasi ORM | `S2` | Drift annotation + kode generate bersih |
| 104 | Migration & seeding | `S4` | `0001_initial.sql` + `0002_verified_seed.sql` diterapkan lokal & staging; migrasi lokal Drift diuji terpisah (TC-25) |
| 105 | Authentication Module | `D` | Tanpa login server |
| 106 | Authorization Module | `D` | RLS bukan modul aplikasi |
| 107 | User Management Module | `D` | Profil lokal, bukan user server |
| 108 | Role Management Module | `D` | Admin ditunda |
| 109 | Region Management Module | `P` | `offline_regions` ada; CRUD admin ditunda |
| 110 | Category Management Module | `P` | Kolom `category`; CRUD ditunda |
| 111 | Destination Management Module | `P` | Schema + RLS; CRUD admin ditunda |
| 112 | Destination Image Management | `P` | Tabel ada; upload belum |
| 113 | Search & Filter Module | `S4` | `JelajahScreen`: pencarian teks + chip kategori + mode rekomendasi |
| 114 | Favorite Module | `S4` | `DestinationCard.onSave` + `savedDestinationIds` di preferensi lokal |
| 115 | Trip Management Module | `S4` | `RencanaScreen` + `ItineraryPlanner` + tabel `itineraries` |
| 116 | Trip Items Module | `S4` | `_PlanResult`/timeline + tabel `itinerary_items` |
| 117 | Validasi & error handling | `P` | Validasi domain ada sebagian |
| 118 | API sesuai spesifikasi | `S4` | `sync_service.dart` delta sync + auto-sync (runtime end-to-end S4, bukti: "Sinkron 23/11 18:15" + 3 destinasi nyata) |
| 119 | Unit testing backend | `S1` | Belum ada test |
| 120 | Integrasi & pengujian backend | `S1` | Belum ada kredensial |

## 15.11 I. Web Development (121–146)

Semua item pada seksi ini berstatus `D` (ditunda fase 2): tidak ada proyek web user maupun web admin dalam MVP Android-first. Ini mencakup 121 struktur proyek web, 122 design system web, 123 landing page, 124 registrasi, 125 login, 126 home, 127 destination listing, 128 destination detail, 129 search/filter, 130 favorite, 131 trip planner, 132 trip detail, 133 profile, 134 integrasi API, 135 responsive design, 136 admin login, 137 dashboard, 138 destination management, 139 add/edit destination, 140 category management, 141 region management, 142 image management, 143 user management, 144 role management, 145 status publikasi, dan 146 integrasi dashboard.

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 121–146 | Seluruh pengembangan Web User & Web Admin | `D` | Sesuai keputusan scope; lihat `09-prd.md` §9.6 |

## 15.12 J. Mobile Development (147–167)

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 147 | Membuat proyek Flutter | `S2` | Scaffold Android di `C:\fikri\project\apk` |
| 148 | Struktur folder aplikasi | `S2` | `02-architecture.md` §2.4; direktori `lib/features/*` ada |
| 149 | Design System mobile | `S4` | `05-design-system.md`; `core/theme/app_theme.dart` + token aktif, diuji golden/efek |
| 150 | Splash Screen | `S1` | Belum ada |
| 151 | Onboarding | `S1` | Domain preferensi ada; UI belum |
| 152 | Registrasi | `D` | Tidak ada login server |
| 153 | Login | `D` | PIN lokal bukan login; tidak ada registrasi |
| 154 | Home | `S4` | `JelajahScreen` sebagai tab utama + status band |
| 155 | Destination Explorer | `S4` | `DestinationCard`, kategori, mode rekomendasi |
| 156 | Destination Detail | `S4` | `destination_detail_screen.dart` + uji widget |
| 157 | Search & Filter | `S4` | Pencarian teks + chip kategori di Jelajah |
| 158 | Favorite | `S4` | `onSave` kartu + preferensi lokal |
| 159 | Trip Planner | `S4` | `RencanaScreen` + `ItineraryPlanner` (greedy + local improvement) |
| 160 | Trip Detail | `S4` | `_PlanResult`/timeline per hari dengan jam & alasan |
| 161 | Profile | `S4` | `ProfilScreen` + `pin_hasher.dart` + PIN gate |
| 162 | Integrasi dengan API | `S4` | `sync_service.dart` + auto-sync (runtime end-to-end S4, bukti: "Sinkron 23/11 18:15" + 3 destinasi nyata) |
| 163 | Manajemen autentikasi | `S4` | PIN lokal (HMAC-SHA256 iteratif) + RLS; bukan login server |
| 164 | Penanganan koneksi & error | `S4` | `sync_badge.dart` (5 state) + startup retry/strip offline; diuji di `test/app` |
| 165 | Navigasi aplikasi | `S4` | Shell 4 tab di `app.dart`; smoke runtime final 4 tab lulus |
| 166 | Uji kompatibilitas Android | `S3` | Smoke release APK di emulator-5556 (Pixel_10_Pro_XL, Android release 17); perangkat fisik belum |
| 167 | Uji kompatibilitas iOS | `D` | iOS menyusul |

## 15.13 K. Integration (168–178)

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 168 | Web User ↔ Backend | `D` | Web ditunda |
| 169 | Web Admin ↔ Backend | `D` | Admin ditunda |
| 170 | Mobile ↔ Backend | `S4` | `sync_service.dart` + auto-sync (runtime end-to-end S4, bukti: "Sinkron 23/11 18:15" + 3 destinasi nyata) |
| 171 | Satu database lintas platform | `D` | Hanya mobile pada fase 1 |
| 172 | Autentikasi lintas platform | `D` | Tanpa login server |
| 173 | Konsistensi data destinasi | `S4` | `replaceCatalog` transaksional (TC-14 S4); sync Service + auto-sync runtime S4 (bukti: "Sinkron 23/11 18:15") |
| 174 | Pengelolaan data dari Web Admin | `D` | Admin ditunda |
| 175 | Perubahan tampil di Web & Mobile | `D` | Web ditunda |
| 176 | Fitur Favorite | `S4` | `DestinationCard.onSave` + preferensi lokal (lihat juga 114/158) |
| 177 | Proses Trip Planner | `S4` | `RencanaScreen` + `ItineraryPlanner` (lihat juga 115/159) |
| 178 | Perbaikan kesalahan integrasi | `S4` | Startup degradasi offline, retry, status sync, pagination, dan fail-fast signing diperbaiki & diuji |

## 15.14 L. Testing & QA (179–196)

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 179 | Software Test Plan | `S2` | `07-testing-plan.md` |
| 180 | Test Case | `S4` untuk TC-01–TC-31 pada cakupan yang diuji; TC-32 `S4`, TC-33 `P`, TC-34 `S4`, TC-35 `S4`, TC-36–TC-40 `S4` | `10-rtm.md` §10.3 berisi **TC-01–TC-40**; TC-32 baseline gagal (tab kembali ke `Jelajah`), tetapi verifikasi 29 Nov menunjukkan tab `Peta` tetap terpilih; TC-33 tetap parsial karena draft tidak dipulihkan; TC-36–TC-40 dari F-10 |
| 181 | Unit Testing | `S4` | `flutter test` → **88 passed, 0 failed** pada 29 Nov setelah F-10 (83 pada verifikasi F-09, 80 pada 26 Nov, 77 pada 25 Nov; 52 pada Fase 7) |
| 182 | Integration Testing | `S4` | Auto-sync Supabase → Drift → UI terverifikasi di emulator-5554 (23 Nov 2026) |
| 183 | API Testing | `S4` | REST/RLS staging: anon GET 200, anon POST 401 `42501` |
| 184 | System Testing | `S4` | 4 tab dirender tanpa crash; build release + signature lulus |
| 185 | Functional Testing | `S4` | Rekomendasi, itinerary, PIN, peta, sinkronisasi diuji otomatis |
| 186 | UI/UX Testing | `S4` | Golden, Semantics, text scale, `effects_test.dart`; runtime efek pasca-integrasi 24 Nov 2026 lulus (TalkBack ON, font 2.0) |
| 187 | Responsive Testing | `D` | Fokus potret Android; web ditunda |
| 188 | Compatibility Testing | `S3` | Emulator `Pixel_10_Pro_XL` Android release 17 tersedia & dipakai smoke final; perangkat fisik belum diuji |
| 189 | Security Testing | `S4` | `secret_audit_test.dart`; `release_signing_env_test.dart`; RLS write ditolak; env signing terverifikasi; password keystore plaintext dihapus; fail-fast signing diuji |
| 190 | Performance Testing | `P` | Benchmark 50 destinasi lulus; cold start rilis 10x: 9/10 < 3 s, median 1738 ms, outlier 4411 ms (F-08); perangkat fisik menengah belum terukur |
| 191 | Database Testing | `S4` | Drift source of truth, seed Supabase, sync end-to-end; `migration_test.dart` 3 tes lulus |
| 192 | User Acceptance Testing | `S1` | Rencana di `08-evaluation-plan.md`; menunggu catatan revisi pembimbing |
| 193 | Bug Tracking | `P` | Template di `07-testing-plan.md` §7.6; F-07/F-08 ditutup/terbatas, F-09 dan F-10 ditutup untuk ruang lingkup yang disepakati pada 29 Nov (TC-33 tetap `P`; F-10 belum di-smoke runtime khusus) |
| 194 | Bug Fixing | `S4` | Perbaikan sync/seed, aksesibilitas, golden, guard efek, F-07 (label unduhan peta), F-09 (restorasi tab + rencana tersimpan), dan F-10 (privasi/consent + hapus data pribadi) terverifikasi |
| 195 | Regression Testing | `S4` | **88 passed, 0 failed** pada 29 Nov setelah F-10 (83 setelah F-09); 80 pada 26 Nov setelah P0-A/P1/P0-C, validasi dokumen, dan F-07; 77 pada 25 Nov; 52 pada Fase 7 |
| 196 | Final quality validation | `P` | Otomatis, runtime 4 tab, release build & signature lulus; validasi internal PRD/SRS selesai (`20-prd-srs-validation.md`), F-08 sebagian terverifikasi, F-09 dan F-10 terverifikasi internal, review pembimbing menyusul |

## 15.15 M. Deployment & Release (197–212)

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 197 | Production environment | `D` | Infra fase 2 |
| 198 | Server backend | `S4` | Supabase staging `tqflnvxthnfgtbaqkwmt` aktif; RLS anon SELECT terverifikasi |
| 199 | Production database | `D` | Belum |
| 200 | Domain & SSL | `D` | Tidak ada web di MVP |
| 201 | Konfigurasi env produksi | `D` | Baru `.env.example` |
| 202 | Database migration produksi | `D` | Belum |
| 203 | Deployment backend | `D` | Belum |
| 204 | Deployment web | `D` | Web ditunda |
| 205 | Uji web produksi | `D` | Web ditunda |
| 206 | Android Release build | `S4` | `flutter build apk --release` lulus; artefak dummy verifikasi 71.725.565 byte, signed release, v2/1 signer; 71.725.477 byte adalah artefak Fase 7 |
| 207 | Google Play Console | `D` | Distribusi APK lokal, bukan toko |
| 208 | Unggah ke Play Store | `D` | Ditunda |
| 209 | Apple Developer / App Store Connect | `D` | iOS ditunda |
| 210 | Unggah ke App Store | `D` | iOS ditunda |
| 211 | Production smoke testing | `S1` | Staging & release APK smoke lulus; produksi belum di-deploy (tidak ada deploy tanpa persetujuan) |
| 212 | Final release | `P` | Release APK signed + smoke final 4 tab lulus; validasi internal PRD/SRS selesai, menunggu catatan revisi pembimbing; store submission tidak dilakukan |

## 15.16 N. Maintenance & Continuous Improvement (213–224)

| No | Item | Status | Bukti / keterangan |
|---:|---|---|---|
| 213 | Monitoring server | `D` | Belum relevan fase 1 |
| 214 | Monitoring database | `D` | Belum relevan |
| 215 | Monitoring API | `D` | Belum relevan |
| 216 | Monitoring aplikasi | `D` | Belum relevan |
| 217 | Backup database berkala | `D` | Lihat `12-data-dictionary.md` §12.8 |
| 218 | Pemeliharaan keamanan | `D` | Akan mengikuti fase perawatan |
| 219 | Memperbarui informasi destinasi | `P` | Template + desain delta sync ada; proses lapangan belum |
| 220 | Evaluasi pengalaman pengguna | `D` | Rencana ada di `08-evaluation-plan.md` |
| 221 | Perbaikan bug | `D` | Belum ada siklus perbaikan |
| 222 | Optimasi performa | `D` | Target ada di NFR-02; belum diukur |
| 223 | Fitur baru | `D` | Fase 2 |
| 224 | Roadmap versi berikutnya | `S2` | Dokumen ini + `08-evaluation-plan.md` |

## 15.17 Ringkasan

- Artefak dokumentasi A–F sebagian besar berstatus `S2` (sudah diimplementasikan sebagai dokumen, belum divalidasi formal).
- Implementasi Android mencakup domain, database Drift, UI 4 tab, service sync, peta/GPS, privasi/consent lokal, dan mekanisme rilis; sebagian besar item berada di `S4` dengan bukti pengujian. F-09 dan F-10 ditutup untuk ruang lingkup yang disepakati, tetapi NFR-02 dan bukti dataset nyata tetap `P`/`S1`.
- Status `S5` tidak dipakai karena tidak ada deploy produksi atau store submission tanpa persetujuan eksplisit.
- Item web/admin/iOS/store sengaja `D` dan tidak dihapus dari roadmap.
- Verifikasi cakupan numerik 18 November 2026: `Unique=224`, `Missing=none`. Jumlah baris tabel 199 karena item 121–146 sengaja dirangkum dalam satu baris.

Pembaruan tabel ini dilakukan setelah Fase 3–7 dan dipanjut untuk F-07–F-10 dengan menyalin hasil perintah dari `07-testing-plan.md` §7.5–§7.9.
