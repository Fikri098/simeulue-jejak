# 3. Database Schema

Dokumen ini mendefinisikan skema lokal (Drift) dan skema publik Supabase. Keduanya harus tetap selaras; migrasi lokal dan migrasi server dibuat terpisah.

## 3.1 Prinsip

- ID publik memakai UUID agar tidak mudah ditebak dan stabil lintas perangkat.
- Timestamp UTC (`timestamptz` di Postgres, `DateTime` UTC di Dart).
- Foreign key eksplisit dengan `onDelete` yang disengaja.
- Tidak ada JSON sebagai pengganti relasi yang jelas, kecuali `opening_hours` dan flags yang memang bersifat fleksibel.
- `updated_at` dipakai untuk delta sync; `version` untuk mendeteksi perubahan yang terjadi antara dua sinkronisasi.

## 3.2 Tabel Supabase (publik)

Lihat file migrasi: [`../supabase/migrations/0001_initial.sql`](../supabase/migrations/0001_initial.sql).

Ringkasan:

| Tabel | Primary key | Catatan |
|---|---|---|
| `destinations` | `id uuid` | `slug unique`, `is_active`, `updated_at`, `version` |
| `destination_tags` | `(destination_id, tag)` | Many-to-many tag |
| `destination_images` | `id uuid` | Urutan via `sort_order` |
| `travel_edges` | `(from_id, to_id, mode)` | Durasi & jarak terverifikasi |
| `offline_regions` | `id uuid` | Metadata region tile |

RLS: `anon` dan `authenticated` hanya `SELECT` pada baris `is_active = true`. Tidak ada kebijakan `INSERT/UPDATE/DELETE` untuk klien.

## 3.3 Tabel lokal Drift

| Tabel | Kolom penting | Keterangan |
|---|---|---|
| `profiles` | `id`, `display_name`, `pin_hash`, `pin_salt`, `created_at` | PIN sebagai hash+salt |
| `preferences` | `profile_id`, `interests_json`, `available_minutes_per_day`, `transport_mode`, `needs_accessibility`, `start_latitude`, `start_longitude`, `active_start_minute`, `active_end_minute`, `font_scale`, `updated_at` | Satu baris per profil |
| `destinations` | mirror tabel publik + `last_synced_at` | Sumber baca katalog |
| `destination_tags` | `destination_id`, `tag` | Relasi tag |
| `destination_images` | `id`, `destination_id`, `path_or_url`, `caption`, `sort_order` | Path lokal atau URL |
| `travel_edges` | `from_id`, `to_id`, `mode`, `duration_min`, `distance_km`, `verified_at`, `source` | Dipakai itinerary |
| `itineraries` | `id`, `profile_id`, `title`, `start_date`, `day_count` | Rencana per profil |
| `itinerary_items` | `id`, `itinerary_id`, `destination_id`, `day_index`, `order_index`, `planned_start`, `planned_end`, `locked` | Item terjadwal |
| `offline_regions` | `id`, `name`, `bounds`, `zoom_min`, `zoom_max`, `size_mb`, `downloaded_at` | Status unduhan tile |
| `sync_metadata` | `entity`, `last_synced_at`, `version` | Penanda delta sync |
| `feedback` | `id`, `profile_id`, `destination_id`, `type`, `note`, `created_at`, `synced` | Antrean lokal |

## 3.4 Indeks

Indeks dibuat hanya untuk pola query yang nyata:

- `destinations(is_active, updated_at)` — delta sync.
- `destinations(category) WHERE is_active = 1` — filter katalog (didefinisikan via `@TableIndex.sql`).
- `travel_edges(from_id, to_id, mode)` — sudah merupakan primary key.
- `itinerary_items(itinerary_id, day_index, order_index)` — urutan jadwal.
- `feedback(synced, created_at)` — antrean sinkronisasi.

## 3.5 Migrasi

- Setiap perubahan skema harus berupa migrasi berurutan dan deterministik.
- Migrasi destruktif (drop column/table, ubah tipe, nullable → not null) ditinjau terpisah.
- Migrasi lokal diuji dengan database SQLite sementara; migrasi Supabase diuji pada project staging sebelum produksi.

## 3.6 Integritas & validasi

- Koordinat: latitude `[-90, 90]`, longitude `[-180, 180]`.
- `duration_min > 0`, `distance_km >= 0`.
- `opening_hours` berupa objek JSON per hari; parser domain harus menangani `null` dan format tidak lengkap.
- Status akses hanya nilai yang didefinisikan: `terbuka`, `bermusim`, `perlu_panduan`, `akses_terbatas`, `ditutup`.
- Setiap destinasi wajib memiliki `source_url` atau `source_note` dan `verified_at` untuk masuk dataset MVP.

Kamus data lengkap, tipe per kolom, ERD, dan status constraint ada di [`12-data-dictionary.md`](12-data-dictionary.md).
