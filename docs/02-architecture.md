# 2. System Architecture & Technical Design

Versi: 0.1 — 18 November 2026

## 2.1 Prinsip arsitektur

- Offline-first: lokal adalah sumber kebenaran untuk pembacaan; remote hanya untuk konten publik.
- Clean Architecture sederhana: `presentation → domain → data`. `domain` murni Dart, tanpa Flutter/Drift/Supabase.
- Feature-based modularisasi agar tiap fitur dapat diuji terpisah.
- Tidak ada mikroservis, WebSocket, atau background sync agresif pada MVP.

## 2.2 Komponen

| Komponen | Tanggung jawab |
|---|---|
| Onboarding & Profile | Preferensi, profil lokal, PIN ringan |
| Catalog | Katalog destinasi dari Drift, detail, filter |
| Recommendation | Scoring content-based + penjelasan hasil |
| Itinerary | Greedy insertion + local improvement + constraint check |
| Maps | Tile offline, GPS, marker, polyline waypoint |
| Sync | Deteksi online, tarik perubahan Supabase, tulis transaksional ke Drift |
| Feedback | Catatan lokal, antrean sinkronisasi ringan |

## 2.3 Alur data

```text
[Preferensi] ──→ [Recommendation Engine] ──→ [Itinerary Planner]
                         ↑                          ↑
[Drift/SQLite] ←─ [Sync Service] ←─ [Supabase/PostgREST] (saat online)
       ↓
[Offline Map + GPS + Waypoint]
```

Aturan sinkronisasi:

1. Supabase hanya menyimpan konten publik yang sudah dipublish (`is_active = true`).
2. RLS memberi izin `SELECT` kepada `anon` hanya pada tabel publik.
3. Aplikasi menyimpan `last_synced_at` per entity di `sync_metadata`.
4. Query inkremental: `updated_at=gt.<last_synced_at>`.
5. Tulis ke Drift dalam satu transaksi; perbarui metadata hanya setelah sukses.
6. Preferensi, PIN, itinerary, dan feedback tidak dikirim ke server pada MVP.

## 2.4 Batas dependensi

```text
lib/
  main.dart
  app/            router, theme, lifecycle
  core/           config, error, connectivity, di, geo, utils
  features/
    onboarding/   presentation / domain / data
    profile/      presentation / domain / data
    catalog/      presentation / domain / data
    recommendation/
      domain/entities, domain/services   ← pure Dart
      data/, presentation/
    itinerary/    domain/services, data, presentation
    maps/         presentation, data
    sync/         domain, data
    feedback/     domain, data, presentation
  shared/         widgets, extensions
```

Larangan: `domain` tidak boleh mengimpor `package:flutter/*`, Drift, atau Supabase.

## 2.5 Model data lokal (Drift)

- `profiles(id, display_name, pin_hash, pin_salt, created_at)`
- `preferences(profile_id, interests_json, available_minutes_per_day, transport_mode, needs_accessibility, start_latitude, start_longitude, active_start_minute, active_end_minute, font_scale, updated_at)`
- `destinations(id, slug, name, description, category, latitude, longitude, opening_hours, price_range, contact, access_status, source_url, source_note, version, updated_at, is_active)`
- `destination_tags(destination_id, tag)`
- `destination_images(id, destination_id, path_or_url, caption, sort_order)`
- `travel_edges(from_id, to_id, mode, duration_min, distance_km, verified_at, source)`
- `itineraries(id, profile_id, title, start_date, day_count)`
- `itinerary_items(id, itinerary_id, destination_id, day_index, order_index, planned_start, planned_end, locked)`
- `offline_regions(id, name, bounds, zoom_min, zoom_max, size_mb, downloaded_at)`
- `sync_metadata(entity, last_synced_at, version)`
- `feedback(id, profile_id, destination_id, type, note, created_at, synced)`

Detail tipe dan constraint: [`03-database-schema.md`](03-database-schema.md).

## 2.6 Algoritma

### Rekomendasi

```text
score = 0.35·interest_match
      + 0.20·time_feasibility
      + 0.20·travel_time_fit
      + 0.15·access_status
      + 0.10·user_feedback
```

Bobot sebagai konstanta yang dapat diuji. Output memuat alasan singkat per komponen.

### Itinerary

- Greedy insertion berdasarkan skor tertinggi yang masih layak.
- Local improvement: swap/insert untuk menurunkan total waktu tempuh.
- Kendala: jam buka, durasi kunjungan, maksimal kunjungan/hari, jeda istirahat, titik awal/akhir, item terkunci.
- Baseline evaluasi: urutan terdekat-first dan urutan acak deterministik.

### Panduan offline

- Region tile diunduh saat online.
- Posisi dari `geolocator`.
- Rute berupa polyline waypoint terverifikasi.
- Aplikasi menampilkan jarak dan bearing ke waypoint berikutnya.
- Tidak ada klaim turn-by-turn atau live traffic.

## 2.7 Keputusan teknologi (terverifikasi 18 Nov 2026)

| Kebutuhan | Pilihan | Versi | Alasan |
|---|---|---|---|
| Framework | Flutter | 3.50.0 stable / Dart 3.14.0 | Satu codebase untuk Android + iOS kelak |
| State/DI | flutter_riverpod | 3.5.0 | Testable, tidak bergantung BuildContext untuk logic |
| DB lokal | drift | 2.35.4 | SQLite type-safe + migrasi + transaksi |
| Peta | flutter_map | 8.3.2 | OSM, tanpa API key berbayar |
| Cache tile | flutter_map_tile_caching | 10.1.1 | Unduh region offline; GPL-3.0 |
| Lokasi | geolocator | 14.1.2 | GPS lintas platform |
| Izin | permission_handler | 13.0.2 | Penanganan izin konsisten |
| Jaringan | connectivity_plus | 7.3.1 (pin) | Deteksi konektivitas; 7.3.2 bentrok dengan `geolocator_linux` (dbus ^0.8.0 vs ^0.7.3), tetapi konfliknya hanya pada target Linux—build Android tidak terpengaruh |
| Backend | supabase_flutter | 2.18.3 | Postgres + REST + RLS |

Sumber verifikasi: Flutter release manifest, pub.dev API metadata, dokumentasi Supabase.

## 2.8 ADR ringkas

### ADR-001 — Offline-first sebagai fondasi
- Konteks: sinyal tidak merata di Simeulue.
- Keputusan: Drift sebagai sumber baca utama; Supabase hanya untuk konten publik.
- Konsekuensi: sinkronisasi eventual consistency; konflik dihindari karena aplikasi tidak menulis konten publik.

### ADR-002 — Content-based + rule-based
- Konteks: tidak ada data historis pengguna.
- Keputusan: collaborative filtering ditolak karena cold start.
- Konsekuensi: kualitas rekomendasi bergantung pada kualitas metadata dan bobot yang diuji.

### ADR-003 — Sinkronisasi saat online, bukan real-time
- Konteks: istilah real-time tidak terdefinisi; biaya WebSocket tidak sepadan.
- Keputusan: `updated_at` delta sync saat online + app resume.
- Konsekuensi: data lapangan bisa tertunda; ditampilkan sebagai "terakhir diperbarui".

### ADR-004 — Waypoint, bukan turn-by-turn
- Konteks: routing offline penuh membutuhkan engine dan data jaringan jalan.
- Keputusan: waypoint terverifikasi + bearing.
- Konsekuensi: navigasi transparan dan jujur, tetapi tidak memberi instruksi belokan otomatis.

### ADR-005 — PIN lokal bukan autentikasi
- Konteks: berbagi perangkat.
- Keputusan: hash+salt per profil untuk proteksi antarmuka.
- Konsekuensi: tidak boleh dipasarkan sebagai keamanan akun; tidak ada pemulihan PIN di MVP.

## 2.9 Dokumen terkait

- PRD, aturan bisnis, user story, dan Information Architecture: [`09-prd.md`](09-prd.md)
- RTM dan daftar test case: [`10-rtm.md`](10-rtm.md)
- Diagram Use Case/Activity/Sequence/Flowchart: [`11-system-analysis.md`](11-system-analysis.md)
- Data dictionary & ERD: [`12-data-dictionary.md`](12-data-dictionary.md)
- Pemetaan status 224 langkah: [`15-roadmap-mapping.md`](15-roadmap-mapping.md)
