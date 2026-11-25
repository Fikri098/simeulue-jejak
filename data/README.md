# Data Collection Package

Folder ini berisi template untuk mengumpulkan data yang akan dipakai aplikasi.

## Aturan penting

- Semua nilai `TBD` dan teks dalam `[...]` adalah **placeholder**. Tidak ada destinasi nyata yang dikarang di sini.
- Jangan memasukkan baris placeholder ke dataset produksi.
- Koordinat harus diverifikasi (GPS lapangan atau peta publik yang dapat dikutip).
- Setiap destinasi wajib memiliki sumber/`source_note`, `verified_by`, dan `verified_at`.
- Untuk `travel_edges`, bedakan `estimasi_peta` dari `gps_lapangan` atau `wawancara`.

## Urutan kerja

1. Isi `templates/destinations.csv` untuk 3 destinasi pada satu klaster (tahap proposal); target akhir 8-12 destinasi (tahap lanjutan).
2. Isi `templates/destination_tags.csv` untuk tag pendukung rekomendasi.
3. Isi `templates/travel_edges.csv` minimal satu edge per destinasi.
4. Catat setiap perubahan di `templates/verification_log.csv`.
5. Siapkan 10 skenario di `templates/evaluation_scenarios.csv` untuk evaluasi rekomendasi.
6. Setelah diverifikasi, konversi ke JSON sesuai skema aplikasi (lihat `docs/03-database-schema.md`).

## Validasi minimal

- `latitude` antara -90 dan 90, `longitude` antara -180 dan 180.
- `duration_min` > 0, `distance_km` ≥ 0.
- `category` dan `access_status` memakai nilai yang terdaftar di `docs/06-data-collection-guide.md`.
- `opening_hours` memakai JSON per hari atau `null` bila belum diketahui.
