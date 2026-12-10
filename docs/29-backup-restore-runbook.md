# 29. Runbook Backup/Restore Staging (Draf) — 11 Des 2026

Status: **draf prosedur internal**, belum diuji pada staging nyata, bukan bukti PR-9. Jangan jalankan terhadap data produksi tanpa izin eksplisit.

## Tujuan
Memastikan data staging Supabase (schema + data katalog terverifikasi) dapat dicadangkan dan dipulihkan dengan langkah yang dapat diaudit.

## Prasyarat (harus ada sebelum uji)
- Akses pemilik ke project Supabase staging (bukan produksi).
- `SUPABASE_PROJECT_REF` staging diketahui pemilik.
- Kredensial DB/service disimpan di secret manager lokal/host (jangan di repo/chat/log).
- `supabase` CLI atau akses dashboard SQL/backup yang sah.
- Ruang penyimpanan lokal terenkripsi untuk dump.

## Cakupan data
- Tabel: `destinations`, `destination_tags`, `travel_edges`, dan tabel pendukung katalog yang dipakai aplikasi.
- Bukan cakupan: secret, kunci signing, token, data perangkat pengguna.

## Prosedur backup (usulan)
1. Catat waktu mulai, operator, project ref staging, dan alasan backup.
2. Pastikan tidak ada migrasi berjalan.
3. Ekspor schema + data (pilih salah satu yang tersedia di lingkungan pemilik):
   - CLI: `supabase db dump --db-url "$env:SUPABASE_DB_URL_STAGING" -f backup_staging_YYYYMMDD_HHMM.sql` (nilai env dari secret manager; jangan echo).
   - Dashboard: gunakan fitur backup/export resmi Supabase.
4. Hitung checksum: `Get-FileHash backup_staging_YYYYMMDD_HHMM.sql -Algorithm SHA256`.
5. Simpan file + checksum di lokasi akses-terbatas; catat path/penyimpanan (tanpa isi secret).
6. Verifikasi file tidak kosong dan berisi tabel yang diharapkan (cek header SQL secara lokal).

## Prosedur restore (uji di staging kosong/clone)
1. **Jangan** restore ke produksi.
2. Siapkan database staging uji/clone kosong.
3. Restore: `psql "$env:SUPABASE_DB_URL_STAGING_TEST" -f backup_staging_YYYYMMDD_HHMM.sql` (atau mekanisme restore resmi Supabase).
4. Verifikasi:
   - jumlah baris `destinations`, `destination_tags`, `travel_edges` sama dengan sumber;
   - `python scripts/validate_dataset.py` lulus pada data hasil ekspor/CSV terkait;
   - aplikasi (mode non-demo, staging) dapat membaca katalog.
5. Catat waktu selesai, hasil, dan kendala.

## Bukti yang harus disimpan
- Tanggal/waktu backup dan restore.
- Operator.
- Project ref staging (bukan credential).
- Nama file backup + SHA-256.
- Hasil verifikasi jumlah baris / query ringkas.
- Screenshot/log sanitasi (tanpa secret).

## Keamanan
- Nilai `SUPABASE_DB_URL_*`, service role key, password DB tidak boleh ditulis ke repo, docs publik, atau chat.
- File dump dapat berisi data operasional; simpan terenkripsi dan batasi akses.
- Hapus dump sementara setelah verifikasi jika kebijakan meminta.

## Status
- Prosedur: terdokumentasi (draf ini).
- Uji restore: **belum dilakukan** (butuh akses staging + kredensial pemilik).
- Gate G-10 tetap terbuka sampai uji restore berhasil dan buktinya tercatat.
