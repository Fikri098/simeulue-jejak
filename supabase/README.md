# Supabase Setup

## 1. Buat project

Buat project Supabase baru. Jangan memakai project produksi untuk pengembangan.

## 2. Jalankan migrasi

Jalankan `migrations/0001_initial.sql` melalui SQL Editor pada project staging, lalu verifikasi:

```sql
select tablename, policyname, cmd, roles
from pg_policies
where schemaname = 'public'
order by tablename, policyname;
```

Pastikan hanya ada kebijakan `SELECT` untuk `anon`/`authenticated`.

## 3. Konfigurasi klien

Buat file lokal (tidak masuk Git), lalu jalankan Flutter dengan `--dart-define-from-file`:

```json
{
  "SUPABASE_URL": "https://<project>.supabase.co",
  "SUPABASE_ANON_KEY": "<anon-key>"
}
```

```powershell
flutter run --dart-define-from-file=config.json
```

Jangan pernah memasukkan `service_role` key ke aplikasi atau repository.

## 4. Seed data

- Data terverifikasi 3 destinasi Simeulue (klaster percontohan, tahap proposal) harus dimasukkan setelah validasi sumber; target akhir 8-12 destinasi (tahap lanjutan).
- Untuk pengujian staging, gunakan `seeds/0001_demo_seed.sql`.
- Seed demo tetap ditandai `MODE DEMO` dan tidak boleh dianggap data nyata.

## 5. Uji RLS

Dengan kunci `anon`, coba:

- `GET /rest/v1/destinations?is_active=eq.true` → berhasil.
- `POST /rest/v1/destinations` → ditolak.
- Baris dengan `is_active=false` → tidak tampil.
