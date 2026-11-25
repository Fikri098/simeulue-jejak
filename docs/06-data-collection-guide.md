# 6. Panduan Pengumpulan & Verifikasi Data Destinasi

## 6.1 Prinsip

Data adalah fondasi rekomendasi. **Jangan mengarang nama, koordinat, jam buka, atau harga.** Setiap baris harus memiliki sumber dan tanggal verifikasi. Jika tidak yakin, tulis `TBD` dan jangan masukkan ke dataset aktif.

Template: [`../data/templates`](../data/templates).

## 6.2 Alur

1. **Identifikasi** — kumpulkan kandidat destinasi dari sumber publik atau wawancara lokal.
2. **Verifikasi koordinat** — ambil dari GPS lapangan atau peta publik; catat metode.
3. **Verifikasi metadata** — jam buka, biaya, kontak, status akses, kondisi jalan.
4. **Uji edge** — catat waktu tempuh dan jarak antar pasangan destinasi untuk moda yang dipakai.
5. **Review** — tandai `verification_status = verified` hanya jika sumber dan tanggal lengkap.
6. **Import** — ubah ke JSON/CSV yang sesuai skema, lalu seed ke Drift/Supabase.

## 6.3 Field `destinations.csv`

| Kolom | Wajib | Aturan |
|---|---|---|
| `id` | Ya | UUID stabil, contoh format di template |
| `slug` | Ya | Lowercase, hyphen, unik |
| `name` | Ya | Nama resmi/nama yang dipakai warga lokal |
| `category` | Ya | `alam`, `pantai`, `budaya`, `sejarah`, `kuliner`, `lainnya` |
| `latitude` | Ya | Desimal, `-90..90` |
| `longitude` | Ya | Desimal, `-180..180` |
| `description` | Ya | 1–3 kalimat faktual, tidak promosi berlebihan |
| `opening_hours` | Tidak | JSON per hari, `null` jika tidak diketahui |
| `price_range` | Tidak | Contoh `gratis`, `Rp10.000-Rp25.000` |
| `contact` | Tidak | Nomor/akun resmi hanya jika bersedia dipublikasikan |
| `access_status` | Ya | `terbuka`, `bermusim`, `perlu_panduan`, `akses_terbatas`, `ditutup` |
| `tags` | Tidak | Dipisah `;` |
| `source_url` / `source_note` | Salah satu | Wajib untuk dataset MVP |
| `verified_by` | Ya | Nama/peran verifikator |
| `verified_at` | Ya | ISO 8601 UTC |
| `verification_method` | Ya | `gps_lapangan`, `peta_publik`, `wawancara`, `sumber_resmi` |
| `notes` | Tidak | Catatan tambahan |

## 6.4 Field `travel_edges.csv`

| Kolom | Aturan |
|---|---|
| `from_id`, `to_id` | UUID destinasi yang valid |
| `mode` | `motor`, `mobil`, `jalan_kaki`, `kapal` |
| `duration_min` | Bilangan bulat > 0 |
| `distance_km` | Desimal ≥ 0 |
| `verified_at` | ISO 8601 UTC |
| `source` | `gps_lapangan`, `estimasi_peta`, `wawancara` |
| `notes` | Kondisi jalan, musim, atau wilayah yang memengaruhi waktu |

Untuk MVP, kumpulkan minimal edge dalam satu klaster percontohan. Estimasi awal boleh memakai jarak haversine dibagi kecepatan moda, tetapi harus ditandai `estimasi_peta` dan tidak dianggap terverifikasi lapangan.

## 6.5 Kualitas data

- Gradasi kepercayaan: `verified` > `sumber_publik` > `estimasi`.
- Destinasi dengan `access_status = ditutup` tetap disimpan tetapi tidak direkomendasikan.
- Jika jam buka tidak diketahui, jangan mengisi `00:00-23:59`; gunakan `null` dan tampilkan "Jam buka belum terverifikasi".
- Catat perubahan sebagai baris baru di `verification_log.csv`, jangan menimpa riwayat.

## 6.6 Privasi & etika

- Jangan mempublikasikan nomor pribadi tanpa izin.
- Jangan mempublikasikan lokasi sensitif (misalnya situs budaya yang rentan) tanpa pertimbangan pengelola.
- Foto memerlukan izin atau sumber dengan lisensi yang jelas.
- Cantumkan atribusi sumber di halaman detail destinasi.

## 6.8 Tooling otomatis

Setelah mengisi CSV di `data/verified/` (salinan dari `data/templates/`), gunakan:

1. Validasi struktur & aturan:
   ```powershell
   python scripts/validate_dataset.py
   ```
   Cek: 3 destinasi (tahap proposal, default scope=pilot) atau 8-12 (scope=full), UUID, bbox Simeulue, kategori/access valid, sumber & tanggal verifikasi, edge per destinasi.

2. Konversi ke SQL seed:
   ```powershell
   python scripts/csv_to_seed.py
   ```
   Output: `supabase/seeds/0002_verified_seed.sql`.

3. Uji struktur via Flutter (otomatis):
   ```powershell
   flutter test test/quality/dataset_structure_test.dart
   ```

Folder `data/verified/` terpisah dari demo; jangan letakkan data demo di sana. Label "MODE DEMO" baru boleh dihapus setelah seed terverifikasi terpasang dan `FORCE_DEMO=false`.

Dataset MVP siap dipakai jika:

- 3 destinasi (tahap proposal) memiliki koordinat, kategori, deskripsi, status akses, sumber, dan tanggal verifikasi. Target akhir: 8-12 (tahap lanjutan).
- Setiap destinasi memiliki minimal satu edge ke destinasi lain dalam klaster yang sama.
- 10 skenario preferensi dapat dibuat dari metadata yang tersedia untuk evaluasi rekomendasi.
