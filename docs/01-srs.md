# 1. Software Requirement Specification — Simeulue Jejak

Versi: 0.3 — validasi internal 25–27 November 2026<br>
Tanggal awal: 18 November 2026<br>
Status: Kontrak MVP internal telah diverifikasi terhadap implementasi dan bukti uji; finalisasi akademik masih menunggu review pembimbing. Rincian: [`20-prd-srs-validation.md`](20-prd-srs-validation.md).

## 1.1 Konteks

Kabupaten Simeulue, Aceh, memiliki potensi destinasi alam dan budaya, tetapi informasi bagi pengunjung baru masih tersebar dan konektivitas tidak merata. Pengguna yang pertama kali datang perlu mengubah daftar tempat menjadi rencana perjalanan yang realistis tanpa bergantung pada internet terus-menerus.

## 1.2 Pernyataan masalah

1. Informasi destinasi belum terkurasi dalam satu sumber yang dapat dipakai di perangkat.
2. Aplikasi online-only tidak cukup untuk wilayah dengan sinyal tidak merata.
3. Wisatawan baru kesulitan memperkirakan waktu tempuh, jam buka, dan urutan kunjungan.

## 1.3 Tujuan

- Menyediakan katalog destinasi yang dapat diakses offline setelah unduhan awal.
- Memberikan rekomendasi berperingkat dengan alasan yang dapat dibaca pengguna.
- Menyusun itinerary harian yang memenuhi kendala waktu dan jarak.
- Menyediakan peta offline, posisi GPS, dan panduan waypoint.
- Menjadi objek evaluasi akademik yang terukur dan dapat direproduksi.

## 1.4 Persona

**Utama — Wisatawan baru:** orang luar Simeulue yang pertama kali berkunjung, tidak mengenal medan, menggunakan satu tangan, dan sering berada di area dengan sinyal terbatas.

**Sekunder (bukan fokus evaluasi):** warga lokal, pemandu, pengelola destinasi.

## 1.5 Ruang lingkup MVP

- 3 destinasi terverifikasi pada satu klaster percontohan (tahap proposal); target akhir 8–12 destinasi (tahap lanjutan).
- Satu persona utama, bahasa Indonesia, Android.
- Sinkronisasi konten opportunistik saat online.
- Tanpa pembayaran, pemesanan tiket, chat, login server, WebSocket, atau turn-by-turn routing.

## 1.6 Kebutuhan fungsional

| ID | Kebutuhan | Prioritas | Kriteria penerimaan ringkas |
|---|---|---|---|
| FR-01 | Onboarding preferensi (minat, durasi, tempo, moda, aksesibilitas) | Tinggi | Preferensi tersimpan per profil dan dipakai rekomendasi |
| FR-02 | Profil lokal + PIN ringan | Tinggi | Pin disimpan sebagai hash+salt; preferensi/itinerary terpisah per profil |
| FR-03 | Katalog destinasi offline | Tinggi | Menampilkan nama, koordinat, kategori, deskripsi, jam buka, biaya, kontak, status akses, sumber |
| FR-04 | Rekomendasi dapat dijelaskan | Tinggi | Setiap hasil memiliki alasan dan skor komponen |
| FR-05 | Pembuat itinerary | Tinggi | Input hari/jam/titik awal; menghasilkan jadwal; item dapat dikunci |
| FR-06 | Peta offline + GPS + waypoint | Tinggi | Tile dapat diunduh; posisi tampil; arah ke waypoint berikutnya ditampilkan |
| FR-07 | Indikator online/offline + antrean sync | Tinggi | Core flow tidak terblokir saat offline |
| FR-08 | Sinkronisasi metadata via `updated_at`/versi | Sedang | Pembaruan diterapkan dalam satu transaksi lokal |
| FR-09 | Pengaturan keterbacaan | Sedang | Ukuran teks, kontras, label TalkBack |
| FR-10 | Masukan ringan: simpan/suka/laporkan data usang | Rendah | Tersimpan lokal di Drift dengan flag `synced`; pengiriman ke server **tidak termasuk MVP** (lihat PRD BR-10 dan API §4.5) |

## 1.7 Kebutuhan nonfungsional

| ID | Kebutuhan | Target terukur |
|---|---|---|
| NFR-01 | Offline-first | Browse, rekomendasi, itinerary, peta, GPS tetap berfungsi tanpa jaringan setelah unduhan awal |
| NFR-02 | Performa | Cold start < 3 s pada perangkat Android menengah; komputasi ≤ 50 destinasi < 500 ms |
| NFR-03 | Penyimpanan | Ukuran cache peta dibatasi dan dapat dihapus; data lokal transaksional |
| NFR-04 | Keamanan | Tanpa secret di source; kunci publik dibatasi RLS; PIN tidak plaintext |
| NFR-05 | Maintainability | Domain logic murni Dart, diuji tanpa emulator; DI + repository pattern |
| NFR-06 | Akademik | Metode dan evaluasi dapat didokumentasikan serta direproduksi |

## 1.8 Asumsi

- Dataset awal dikumpulkan lewat wawancara/survei atau sumber publik terverifikasi.
- Tidak ada metode SDLC wajib dari dosen; prototype/MDLC digunakan dengan dokumentasi ADR.
- Rilis awal Android.

## 1.9 Risiko & mitigasi

| Risiko | Dampak | Mitigasi |
|---|---|---|
| Belum ada data terverifikasi | Rekomendasi tidak bisa dievaluasi | Template + minimal dataset terverifikasi sebelum fitur inti |
| FMTC GPL-3.0 | Kewajiban lisensi source code | Dicatat eksplisit; evaluasi alternatif jika tidak diterima |
| "Real-time" ambigu | Scope creep | Didefinisikan ulang sebagai sinkronisasi saat online |
| Routing offline penuh | Kompleksitas tinggi | Waypoint terverifikasi + jarak/bearing |
| PIN dianggap autentikasi | Ekspektasi keamanan berlebih | Dokumentasikan sebagai proteksi antarmuka, bukan login |

## 1.10 Out of scope

Pembayaran, tiket, chat, notifikasi push, pelacakan lokasi rombongan, autentikasi server, rekomendasi kolaboratif, dan navigasi belokan-demi-belokan.

## 1.11 Hasil validasi internal (25–29 Nov 2026)

| Kelompok | Hasil |
|---|---|
| FR-01–FR-05, FR-09, FR-10 | Terimplementasi dan lulus tes otomatis; rincian di [`10-rtm.md`](10-rtm.md) dan [`20-prd-srs-validation.md`](20-prd-srs-validation.md). |
| FR-06, FR-07, FR-08 | Terimplementasi; sync runtime dan UI terverifikasi. Render offline build debug `MODE DEMO` dan `TotalTime` cold start artefak rilis 25 Nov tercatat di [`22-f08-performance-offline-evidence.md`](22-f08-performance-offline-evidence.md); cakupan rilis/dataset nyata masih terbuka. |
| NFR-01, NFR-02 | Target tertulis tetap berlaku; cold start rilis 9/10 percobaan < 3 s (median 1738 ms, outlier 4411 ms ⇒ `P`); render offline dataset nyata dan perangkat fisik menengah belum berbukti. |
| NFR-03–NFR-06 | Cache dibatasi 5.000 tile dan dapat direset; domain murni/audit secret/evaluasi terdocument. |
| Lifecycle/process death | Belum menjadi requirement eksplisit. Analisis, baseline runtime, patch, dan verifikasi TC-32–TC-35 tercatat di [`23-f09-lifecycle-state-restoration.md`](23-f09-lifecycle-state-restoration.md) §23.9. Baseline menunjukkan tab tidak dipulihkan; pasca-patch 29 Nov tab dipulihkan (`S4`), rencana tersimpan dimuat (`S4`), PIN tetap terkunci (`S4`), dan TC-33 tetap `P` karena draft tidak dipulihkan. |
| Koreksi dokumen | FR-10 diselaraskan dengan BR-10 (feedback tidak dikirim ke server pada MVP). |

Status dokumen **siap untuk review pembimbing**, bukan klaim persetujuan final dari pembimbing.
