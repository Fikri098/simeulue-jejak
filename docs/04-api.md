# 4. API Documentation — Supabase PostgREST

MVP tidak memiliki API server kustom. Klien memakai endpoint PostgREST yang dihasilkan Supabase.

## 4.1 Konfigurasi

- `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dibaca dari `--dart-define-from-file`.
- Kunci `anon` bersifat publik tetapi dibatasi RLS. Tidak ada `service_role` di aplikasi.
- Semua request melalui HTTPS.

## 4.2 Endpoint publik

### GET `/rest/v1/destinations`

Mengambil destinasi aktif yang berubah setelah sinkronisasi terakhir.

Query params:

| Param | Contoh | Keterangan |
|---|---|---|
| `select` | `id,name,category,latitude,longitude,updated_at,version` | Field yang diambil |
| `is_active` | `eq.true` | Hanya konten terpublish |
| `updated_at` | `gt.2026-11-18T00:00:00Z` | Delta sync |
| `order` | `updated_at.asc` | Urutan deterministik |
| `limit` | `200` | Pagination wajib |

Contoh:

```text
GET {SUPABASE_URL}/rest/v1/destinations
    ?select=*
    &is_active=eq.true
    &updated_at=gt.2026-11-18T00:00:00Z
    &order=updated_at.asc
    &limit=200
apikey: {SUPABASE_ANON_KEY}
Authorization: Bearer {SUPABASE_ANON_KEY}
```

Respons: array JSON. Klien menulis ke Drift dalam satu transaksi.

### GET `/rest/v1/destination_tags`

Filter: `destination_id=eq.<uuid>`.

### GET `/rest/v1/destination_images`

Filter: `destination_id=eq.<uuid>`, urutan `sort_order.asc`.

### GET `/rest/v1/travel_edges`

Filter: `from_id=eq.<uuid>` atau `to_id=eq.<uuid>`.

### GET `/rest/v1/offline_regions`

Filter: `is_active=eq.true`.

## 4.3 Kontrak error

| Kode | Penyebab | Perlakuan klien |
|---|---|---|
| 400 | Query/parameter tidak valid | Catat log, jangan ulangi tanpa perbaikan |
| 401/403 | Kunci tidak valid/RLS menolak | Tampilkan status sync gagal; aplikasi tetap offline |
| 429 | Rate limit | Backoff eksponensial tanpa jitter; maksimal 4 percobaan otomatis (jeda 30/60/120/240 dtk) |
| 5xx | Gangguan server | Retry terbatas, lalu status gagal aman; pengguna dapat memakai `syncIfOnline(force: true)` |
| Timeout | Jaringan | Retry terbatas; core flow tetap memakai data lokal |

Aturan retry: idempotent GET hanya; tidak ada retry tak terbatas; tidak ada retry otomatis saat `connectivity_plus` melaporkan offline atau saat timer retry masih tertunda. Tombol “Coba lagi” memakai `force: true`, yang membatalkan timer, mengulang segera, dan mereset penghitung. Implementasi: `lib/core/sync/sync_retry_policy.dart` dan `lib/app/catalog_provider.dart`. Validasi: [`20-prd-srs-validation.md`](20-prd-srs-validation.md).

## 4.4 Versi & kompatibilitas

Endpoint PostgREST tidak diberi prefix versi pada MVP. Kompatibilitas dijaga lewat (`select`) eksplisit: klien hanya meminta field yang dikenalinya, sehingga penambahan kolom server tidak merusak klien lama.

## 4.5 Batasan

- Tidak ada endpoint tulis dari aplikasi pada MVP.
- Tidak ada upload feedback ke server sampai skema tabel feedback publik dan RLS-nya dirancang.
- Tidak ada WebSocket/Realtime subscription.
- Tidak ada endpoint autentikasi pengguna.
