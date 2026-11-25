# 8. Rencana Evaluasi Akademik

## 8.1 Tujuan

Evaluasi harus menjawab dua pertanyaan:

1. Apakah rekomendasi lebih relevan daripada baseline sederhana?
2. Apakah wisatawan baru dapat menyelesaikan tujuan utama dengan mudah?

## 8.2 Evaluasi rekomendasi

- Dataset: 3 destinasi terverifikasi pada satu klaster (tahap proposal); target akhir 8-12 destinasi (tahap lanjutan).
- Skenario: 10 profil preferensi sintetis yang dibuat dari metadata nyata (misalnya "alam + 2 jam + motor", "budaya + aksesibel").
- Baseline:
  - B1: urutan terdekat dari titik awal.
  - B2: urutan acak deterministik dengan seed tetap.
- Metrik:
  - `precision@1`/`precision@2` terhadap daftar relevan yang disusun manual oleh 1–2 verifikator lokal (top-3 menjadi trivial pada klaster 3 destinasi; gunakan top-1/top-2).
  - `MRR` untuk posisi pertama yang relevan.
  - `reason_coverage`: persentase hasil yang menampilkan alasan valid.
- Prosedur: jalankan engine dengan bobot tetap, catat hasil, bandingkan dengan baseline.
- Validitas: verifikator tidak melihat skor engine saat menyusun daftar relevan.

## 8.3 Evaluasi itinerary

- 10 skenario dengan jam aktif dan titik awal berbeda.
- Validitas jadwal: tidak ada bentrok jam buka, tidak ada durasi negatif, semua locked item tetap ada.
- Efisiensi: total waktu tempuh dibanding baseline nearest-first.
- Stabilitas: hasil deterministik untuk input yang sama.

## 8.4 Evaluasi navigasi offline

- Unduh region peta di wifi, lalu aktifkan mode pesawat.
- Tugas: menemukan 3 waypoint dan menjelaskan arah berikutnya.
- Metrik: task completion, waktu tempuh simulasi, jumlah kegagalan GPS/tile.
- Catatan: tidak mengukur akurasi belokan karena aplikasi tidak menyediakan turn-by-turn.

## 8.5 Evaluasi usability

- Partisipan: 5–8 wisatawan pemula, rentang usia beragam.
- Instrumen: SUS (10 item) + 3–5 task completion.
- Tugas contoh:
  1. Pilih preferensi, dapatkan rekomendasi beserta alasannya, lalu pilih satu yang paling cocok (top-1/top-2 dari 3 destinasi klaster percontohan).
  2. Buat itinerary 1 hari dan kunci satu destinasi.
  3. Unduh peta offline lalu lihat posisi GPS.
  4. Ganti profil dengan PIN.
- Metrik: SUS score, task success rate, waktu per tugas, error count.
- Etika: informed consent, data anonim, tidak menyimpan identitas pribadi.

## 8.6 Pelaporan

Laporan tugas akhir harus memuat:

- Versi aplikasi dan commit/tanggal build yang diuji.
- Dataset yang dipakai beserta sumber dan tanggal verifikasi.
- Tabel hasil perbandingan baseline.
- Tabel SUS per partisipan dan rata-rata.
- Kegagalan dan batasan yang ditemukan.
- Bukti pengujian (log, screenshot, video) sesuai kebutuhan dosen.

## 8.7 Status

Belum dievaluasi. Menunggu dataset terverifikasi dan build yang dapat dijalankan.
