# 12. Data Dictionary & ERD — Simeulue Jejak

Versi: 0.1 — 18 November 2026  
Sumber kebenaran: [`../lib/core/database/app_database.dart`](../lib/core/database/app_database.dart) dan [`../supabase/migrations/0001_initial.sql`](../supabase/migrations/0001_initial.sql).  
Merealisasikan langkah **C (Database Design)**, terutama item 29–41, sekaligus melengkapi [`03-database-schema.md`](03-database-schema.md).

## 12.1 Pemetaan entitas rencana ke schema aktual

| Entitas dalam rencana 224 langkah | Padanan di proyek ini | Keterangan |
|---|---|---|
| `Users` | `profiles` | Profil **lokal** per perangkat; bukan akun server |
| `Roles` | Tidak ada tabel | Otorisasi memakai RLS `anon SELECT`; Admin ditunda fase 2 |
| `Regions` | `offline_regions` | Region unduhan tile, bukan wilayah administrasi destinasi |
| `Categories` | Kolom `destinations.category` | Tidak dipisah menjadi tabel pada MVP (kardinalitas rendah) |
| `Destinations` | `destinations` | Cermin lokal dari tabel publik Supabase |
| `Destination Images` | `destination_images` | `path_or_url` dapat berisi path lokal atau URL |
| `Destination Facilities` | `destination_tags` | Fasilitas/aksesibilitas direpresentasikan sebagai tag |
| `Favorites` | `UserPreferences.savedDestinationIds` (domain) | **Belum** dipersistenkan ke tabel; saat ini hanya di memori/domain |
| `Trips` | `itineraries` | Rencana perjalanan milik profil |
| `Trip Items` | `itinerary_items` | Stop terjadwal per hari |
| — | `travel_edges` | Tambahan proyek: edge perjalanan terverifikasi |
| — | `preferences` | Tambahan proyek: preferensi rekomendasi per profil |
| — | `sync_metadata` | Tambahan proyek: penanda delta sync |
| — | `feedback` | Tambahan proyek: laporan usang/simpan lokal |

## 12.2 ERD

```mermaid
erDiagram
    PROFILES ||--o| PREFERENCES : memiliki
    PROFILES ||--o{ ITINERARIES : memiliki
    PROFILES ||--o{ FEEDBACK : memberi
    DESTINATIONS ||--o{ DESTINATION_TAGS : "ditandai"
    DESTINATIONS ||--o{ DESTINATION_IMAGES : "memiliki gambar"
    DESTINATIONS ||--o{ TRAVEL_EDGES : "from_id"
    DESTINATIONS ||--o{ TRAVEL_EDGES : "to_id"
    DESTINATIONS ||--o{ ITINERARY_ITEMS : "dijadwalkan"
    DESTINATIONS ||--o{ FEEDBACK : "dilaporkan"
    ITINERARIES ||--o{ ITINERARY_ITEMS : "berisi"

    PROFILES {
        text id PK
        text display_name
        text pin_hash "nullable"
        text pin_salt "nullable"
        datetime created_at
    }
    PREFERENCES {
        text profile_id PK_FK
        text interests_json "default []"
        int available_minutes_per_day "default 480"
        text transport_mode "default motor"
        bool needs_accessibility "default false"
        real start_latitude "default 0"
        real start_longitude "default 0"
        int active_start_minute "default 480"
        int active_end_minute "default 1020"
        real font_scale "default 1"
        datetime updated_at
    }
    DESTINATIONS {
        text id PK
        text slug
        text name
        text description "default ''"
        text category
        real latitude
        real longitude
        text opening_hours_json "nullable"
        text price_range "nullable"
        text contact "nullable"
        text access_status "default terbuka"
        text source_url "nullable"
        text source_note "nullable"
        datetime verified_at "nullable"
        int typical_visit_minutes "default 60"
        int version "default 1"
        bool is_active "default true"
        datetime updated_at
    }
    TRAVEL_EDGES {
        text from_id PK_FK
        text to_id PK_FK
        text mode PK
        int duration_min
        real distance_km
        datetime verified_at "nullable"
        text source "nullable"
        text notes "nullable"
    }
    ITINERARIES {
        text id PK
        text profile_id FK
        text title
        datetime start_date "nullable"
        int day_count "default 1"
        datetime created_at
    }
    ITINERARY_ITEMS {
        text id PK
        text itinerary_id FK
        text destination_id FK
        int day_index
        int order_index
        int planned_start "nullable"
        int planned_end "nullable"
        bool locked "default false"
    }
    OFFLINE_REGIONS {
        text id PK
        text name
        text bounds_json
        int zoom_min
        int zoom_max
        int estimated_size_mb "default 0"
        bool is_active "default true"
        datetime downloaded_at "nullable"
    }
    SYNC_METADATA {
        text entity PK
        datetime last_synced_at
        int version "default 1"
    }
    FEEDBACK {
        text id PK
        text profile_id FK
        text destination_id FK
        text type
        text note "nullable"
        datetime created_at
        bool synced "default false"
    }
```

## 12.3 Kamus data — lokal (Drift/SQLite)

Tipe: `TEXT`, `INTEGER`, `REAL`, `DATETIME`. Semua `DATETIME` disimpan UTC. `PK` = primary key, `FK` = foreign key.

### `profiles`

| Kolom | Tipe | Null | Default | Keterangan |
|---|---|---|---|---|
| `id` | TEXT | Tidak | — | PK, UUID lokal |
| `display_name` | TEXT | Tidak | — | Nama tampilan profil |
| `pin_hash` | TEXT | Ya | `null` | Hash PIN; `null` berarti PIN belum diset |
| `pin_salt` | TEXT | Ya | `null` | Salt acak per profil |
| `created_at` | DATETIME | Tidak | — | Waktu pembuatan UTC |

### `preferences`

| Kolom | Tipe | Null | Default | Keterangan |
|---|---|---|---|---|
| `profile_id` | TEXT | Tidak | — | PK + FK → `profiles.id`, `ON DELETE CASCADE` |
| `interests_json` | TEXT | Tidak | `'[]'` | Array string minat; dinormalisasi di domain |
| `available_minutes_per_day` | INTEGER | Tidak | `480` | Durasi efektif per hari |
| `transport_mode` | TEXT | Tidak | `'motor'` | `motor`, `mobil`, `jalanKaki`, `kapal` |
| `needs_accessibility` | INTEGER(bool) | Tidak | `false` | Kebutuhan data aksesibilitas |
| `start_latitude` | REAL | Tidak | `0.0` | Titik awal; `0,0` berarti belum diisi pengguna |
| `start_longitude` | REAL | Tidak | `0.0` | Titik awal |
| `active_start_minute` | INTEGER | Tidak | `480` | Menit sejak tengah malam (08:00) |
| `active_end_minute` | INTEGER | Tidak | `1020` | Menit sejak tengah malam (17:00) |
| `font_scale` | REAL | Tidak | `1.0` | Pengganda ukuran teks |
| `updated_at` | DATETIME | Tidak | — | Waktu perubahan terakhir |

### `destinations`

| Kolom | Tipe | Null | Default | Keterangan |
|---|---|---|---|---|
| `id` | TEXT | Tidak | — | PK, UUID publik |
| `slug` | TEXT | Tidak | — | Identifikator ramah URL |
| `name` | TEXT | Tidak | — | Nama destinasi |
| `description` | TEXT | Tidak | `''` | Deskripsi singkat |
| `category` | TEXT | Tidak | — | Kategori untuk filter & scoring |
| `latitude` | REAL | Tidak | — | Derajat, rentang `[-90, 90]` |
| `longitude` | REAL | Tidak | — | Derajat, rentang `[-180, 180]` |
| `opening_hours_json` | TEXT | Ya | `null` | JSON per weekday; `null` = belum terverifikasi |
| `price_range` | TEXT | Ya | `null` | Rentang biaya, bukan harga tiket transaksional |
| `contact` | TEXT | Ya | `null` | Kontak publik |
| `access_status` | TEXT | Tidak | `'terbuka'` | Enum status akses |
| `source_url` | TEXT | Ya | `null` | Sumber data; wajib salah satu dengan `source_note` |
| `source_note` | TEXT | Ya | `null` | Catatan sumber bila tanpa URL |
| `verified_at` | DATETIME | Ya | `null` | Tanggal verifikasi lapangan |
| `typical_visit_minutes` | INTEGER | Tidak | `60` | Durasi kunjungan tipikal |
| `version` | INTEGER | Tidak | `1` | Versi konten |
| `is_active` | INTEGER(bool) | Tidak | `true` | Konten aktif/published |
| `updated_at` | DATETIME | Tidak | — | Penanda delta sync |

Indeks: `destinations(is_active, updated_at)`; `destinations(category) WHERE is_active = 1`.

### `destination_tags`

| Kolom | Tipe | Null | Keterangan |
|---|---|---|---|
| `destination_id` | TEXT | Tidak | PK + FK → `destinations.id`, cascade |
| `tag` | TEXT | Tidak | PK, tag/fasilitas/aksesibilitas |

### `destination_images`

| Kolom | Tipe | Null | Default | Keterangan |
|---|---|---|---|---|
| `id` | TEXT | Tidak | — | PK, UUID |
| `destination_id` | TEXT | Tidak | — | FK → `destinations.id`, cascade |
| `path_or_url` | TEXT | Tidak | — | Path lokal atau URL gambar |
| `caption` | TEXT | Ya | `null` | Keterangan gambar |
| `sort_order` | INTEGER | Tidak | `0` | Urutan tampil |

### `travel_edges`

| Kolom | Tipe | Null | Keterangan |
|---|---|---|---|
| `from_id` | TEXT | Tidak | PK + FK → `destinations.id`, cascade; alias relasi `outgoingEdges` |
| `to_id` | TEXT | Tidak | PK + FK → `destinations.id`, cascade; alias relasi `incomingEdges` |
| `mode` | TEXT | Tidak | PK, moda transportasi |
| `duration_min` | INTEGER | Tidak | Durasi terverifikasi, harus > 0 |
| `distance_km` | REAL | Tidak | Jarak, harus ≥ 0 |
| `verified_at` | DATETIME | Ya | Tanggal verifikasi |
| `source` | TEXT | Ya | Sumber pengukuran |
| `notes` | TEXT | Ya | Catatan tambahan |

### `itineraries`

| Kolom | Tipe | Null | Default | Keterangan |
|---|---|---|---|---|
| `id` | TEXT | Tidak | — | PK, UUID lokal |
| `profile_id` | TEXT | Tidak | — | FK → `profiles.id`, cascade |
| `title` | TEXT | Tidak | — | Judul rencana |
| `start_date` | DATETIME | Ya | `null` | Tanggal mulai |
| `day_count` | INTEGER | Tidak | `1` | Jumlah hari |
| `created_at` | DATETIME | Tidak | — | Waktu pembuatan |

### `itinerary_items`

| Kolom | Tipe | Null | Default | Keterangan |
|---|---|---|---|---|
| `id` | TEXT | Tidak | — | PK, UUID lokal |
| `itinerary_id` | TEXT | Tidak | — | FK → `itineraries.id`, cascade |
| `destination_id` | TEXT | Tidak | — | FK → `destinations.id`, cascade |
| `day_index` | INTEGER | Tidak | — | Indeks hari mulai dari 0 |
| `order_index` | INTEGER | Tidak | — | Urutan dalam hari |
| `planned_start` | INTEGER | Ya | `null` | Menit mulai |
| `planned_end` | INTEGER | Ya | `null` | Menit selesai |
| `locked` | INTEGER(bool) | Tidak | `false` | Item terkunci pengguna |

Indeks: `itinerary_items(itinerary_id, day_index, order_index)`.

### `offline_regions`

| Kolom | Tipe | Null | Default | Keterangan |
|---|---|---|---|---|
| `id` | TEXT | Tidak | — | PK, UUID |
| `name` | TEXT | Tidak | — | Nama region |
| `bounds_json` | TEXT | Tidak | — | BBox dalam JSON |
| `zoom_min` | INTEGER | Tidak | — | Zoom minimum |
| `zoom_max` | INTEGER | Tidak | — | Zoom maksimum |
| `estimated_size_mb` | INTEGER | Tidak | `0` | Estimasi ukuran unduhan |
| `is_active` | INTEGER(bool) | Tidak | `true` | Region tersedia |
| `downloaded_at` | DATETIME | Ya | `null` | Waktu unduhan terakhir |

### `sync_metadata`

| Kolom | Tipe | Null | Default | Keterangan |
|---|---|---|---|---|
| `entity` | TEXT | Tidak | — | PK, nama entity (`destinations`, dll.) |
| `last_synced_at` | DATETIME | Tidak | epoch `1970-01-01` nilai awal | Penanda delta |
| `version` | INTEGER | Tidak | `1` | Versi metadata |

### `feedback`

| Kolom | Tipe | Null | Default | Keterangan |
|---|---|---|---|---|
| `id` | TEXT | Tidak | — | PK, UUID lokal |
| `profile_id` | TEXT | Tidak | — | FK → `profiles.id`, cascade |
| `destination_id` | TEXT | Tidak | — | FK → `destinations.id`, cascade |
| `type` | TEXT | Tidak | — | Jenis masukan |
| `note` | TEXT | Ya | `null` | Catatan pengguna |
| `created_at` | DATETIME | Tidak | — | Waktu dibuat |
| `synced` | INTEGER(bool) | Tidak | `false` | Status antrean lokal |

Indeks: `feedback(synced, created_at)`.

## 12.4 Kamus data — publik (Supabase)

| Tabel | Kolom utama | Keterangan |
|---|---|---|
| `destinations` | `id uuid PK`, `slug unique`, `name`, `category`, `latitude`, `longitude`, `opening_hours jsonb`, `price_range`, `contact`, `access_status`, `source_url`, `source_note`, `verified_at`, `typical_visit_minutes`, `version`, `is_active`, `updated_at`, `created_at` | Sumber konten publik; RLS `anon SELECT` |
| `destination_tags` | `destination_id uuid FK`, `tag`, PK `(destination_id, tag)` | Tag/fasilitas |
| `destination_images` | `id uuid PK`, `destination_id FK`, `path_or_url`, `caption`, `sort_order` | Gambar |
| `travel_edges` | `(from_id, to_id, mode) PK`, `duration_min`, `distance_km`, `verified_at`, `source`, `notes` | Edge terverifikasi |
| `offline_regions` | `id uuid PK`, `name`, `bounds jsonb`, `zoom_min`, `zoom_max`, `estimated_size_mb`, `is_active` | Metadata region |

Detail lengkap dan kebijakan RLS: [`../supabase/migrations/0001_initial.sql`](../supabase/migrations/0001_initial.sql).

## 12.5 Normalisasi

- **1NF:** tidak ada grup berulang; tag dan edge berada di tabel terpisah.
- **2NF/3NF:** atribut destinasi bergantung penuh pada `destinations.id`; kategori sengaja tidak dinormalisasi ke tabel terpisah karena hanya dipakai sebagai label/filter (kardinalitas rendah, tanpa atribut tambahan).
- **Pengecualian disengaja:** `interests_json`, `opening_hours_json`, dan `bounds_json` disimpan sebagai JSON karena struktural fleksibel dan tidak di-query relasional di MVP.

## 12.6 Constraint & validasi

| Aturan | Diterapkan di | Status kode |
|---|---|---|
| Koordinat valid | `LatLng.isValid` (domain) | Sudah |
| `duration_min > 0`, `distance_km >= 0` | Domain/contract; DB belum CHECK | Parsial |
| Enum status akses & moda | Enum Dart; DB menyimpan TEXT | Parsial |
| Sumber + `verified_at` wajib untuk dataset MVP | Proses verifikasi + template CSV | Parsial (proses, bukan constraint DB) |
| FK cascade | Drift `references(... onDelete: cascade)` | Sudah |
| Jam aktif valid | `UserPreferences.hasValidWindow` | Sudah |

## 12.7 Strategi indexing

Indek dipilih berdasarkan pola query nyata, bukan dibuat semua:

| Indeks | Alasan |
|---|---|
| `destinations(is_active, updated_at)` | Delta sync + filter konten aktif |
| `destinations(category) WHERE is_active = 1` | Filter katalog |
| `itinerary_items(itinerary_id, day_index, order_index)` | Urutan timeline |
| `feedback(synced, created_at)` | Antrean sinkronisasi |
| PK `travel_edges(from_id, to_id, mode)` | Lookup edge langsung |

`destination_tags(destination_id, tag)` dan PK lain sudah melayani lookup tanpa indeks tambahan.

## 12.8 Backup & recovery

**Belum diimplementasikan/terdokumentasi secara operasional.** Yang tersedia saat ini:

- Supabase dikelola penyedia; prosedur backup produksi harus diverifikasi di dashboard project (belum ada kredensial).
- Data lokal pengguna berada di SQLite perangkat; belum ada ekspor/impor.
- `replaceCatalog` bersifat transaksional sehingga kegagalan sync tidak meninggalkan katalog setengah tertulis.

Rencana fase berikutnya: dokumentasikan frekuensi backup Supabase, retensi, dan prosedur restore ke staging sebelum klaim produksi.
