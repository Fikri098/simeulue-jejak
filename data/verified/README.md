# Dataset Terverifikasi Simeulue Jejak

Folder ini berisi dataset yang sudah diverifikasi lapangan. **Jangan** letakkan data demo di sini.

## Struktur

| File | Keterangan |
|---|---|
| `destinations.csv` | 3 destinasi terverifikasi tahap proposal (salin dari `data/templates/destinations.csv`); target akhir 8-12 (tahap lanjutan) |
| `travel_edges.csv` | Edge antar destinasi dalam klaster pilot |
| `verification_log.csv` | Riwayat perubahan (baris baru, jangan timpa) |

## Alur

1. Salin template dari `data/templates/` ke folder ini.
2. Isi dengan data lapangan (sumber, koordinat GPS, tanggal verifikasi).
3. Jalankan validasi:
   ```powershell
   python scripts/validate_dataset.py
   ```
4. Jika lulus, konversi ke SQL seed:
   ```powershell
   python scripts/csv_to_seed.py
   ```
   Output: `supabase/seeds/0002_verified_seed.sql`
5. Seed ke Supabase staging, lalu matikan mode demo (`FORCE_DEMO=false`).

## Aturan

- **Jangan mengarang** nama, koordinat, jam buka, atau harga.
- Setiap baris wajib punya `source_url` atau `source_note`, `verified_by`, `verified_at`, `verification_method`.
- Koordinat harus dalam bbox Simeulue: lat 2.1–2.9° LU, lon 95.0–96.5° BT (positif, bukan negatif).
- `opening_hours` kosong → tulis `null` (UI menampilkan "Jam buka belum terverifikasi").
- Label "MODE DEMO" baru boleh dihapus setelah data ini diverifikasi dan terpasang.

## Status

- [ ] 3 destinasi diverifikasi (tahap proposal); target akhir 8-12 (tahap lanjutan)
- [ ] Setiap destinasi memiliki minimal 1 edge
- [ ] 10 skenario preferensi dapat dibuat
- [ ] Seed SQL dihasilkan dan diuji
- [ ] Mode demo dimatikan
