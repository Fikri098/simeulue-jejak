# 9. Product Requirements Document (PRD) — Simeulue Jejak

Versi: 0.3 — validasi internal 25–27 November 2026<br>
Status: Siap untuk review pembimbing; validasi internal terhadap implementasi selesai, tetapi **belum** ada tanda tangan/finalisasi formal dari pembimbing. Rincian: [`20-prd-srs-validation.md`](20-prd-srs-validation.md).<br>
Hubungan dengan rencana 224 langkah: merealisasikan bagian **A (Requirement Engineering)** dan sebagian **E (Information Architecture)**.

> Catatan penamaan: rencana awal memakai nama generik **"Smart Trip"**. Produk yang dibangun memakai nama **Simeulue Jejak** sesuai keputusan yang sudah disepakati. "Smart" diartikan sebagai kemampuan komputasi (rekomendasi + itinerary + waypoint), bukan sebagai fitur tersendiri.

## 9.1 Visi

"Pengunjung pertama kali ke Simeulue dapat merencanakan dan menjalani perjalanan yang realistis tanpa bergantung pada sinyal internet yang terus-menerus."

## 9.2 Misi

1. Mengumpulkan informasi destinasi ke dalam satu katalog yang dapat dibawa di perangkat.
2. Menyediakan rekomendasi yang **dapat dijelaskan**, bukan daftar hitam tanpa alasan.
3. Mengubah hasil rekomendasi menjadi jadwal harian yang memenuhi kendala waktu, jam buka, dan jarak.
4. Menyediakan panduan peta offline, posisi GPS, dan arah ke waypoint berikutnya dengan batasan yang jujur.
5. Menjadi objek evaluasi akademik yang dapat direproduksi dengan data dan metode yang jelas.

## 9.3 Permasalahan

| Masalah | Dampak pada pengguna | Respons produk |
|---|---|---|
| Informasi destinasi tersebar | Pengguna tidak punya satu sumber yang dipercaya | Katalog dengan `source_url`/`source_note` + `verified_at` |
| Sinyal tidak merata | Aplikasi online-only gagal di lapangan | Drift/SQLite sebagai sumber baca utama |
| Sulit memperkirakan waktu | Rencana tidak realistis | Rekomendasi + planner dengan edge terverifikasi atau estimasi haversine |
| Istilah "real-time" ambigu | Scope creep | Didefinisikan ulang sebagai sinkronisasi saat online |
| Navigasi belokan otomatis mahal | Kompleksitas di luar MVP | Waypoint + bearing, tanpa turn-by-turn |

## 9.4 Target pengguna

- **Utama — Visitor/User (wisatawan baru):** pertama kali ke Simeulue, tidak mengenal medan, memakai Android, sering offline, menggunakan aplikasi dengan satu tangan.
- **Sekunder (dicatat, bukan fokus evaluasi):** warga lokal, pemandu, pengelola destinasi.
- **Admin (dari rencana 224 langkah):** **tidak termasuk MVP**. Tidak ada panel admin, tidak ada CRUD server dari aplikasi. Pengelolaan konten dilakukan melalui migrasi/seed Supabase yang terkontrol.

## 9.5 Aktor dan hak akses (MVP)

| Aktor | Hak akses | Bukti desain |
|---|---|---|
| Visitor/User | Baca katalog offline, atur preferensi lokal, buat itinerary lokal, lihat peta & GPS, kirim masukan lokal | FR-01–FR-10 di [`01-srs.md`](01-srs.md); RLS `anon SELECT` di [`../supabase/migrations/0001_initial.sql`](../supabase/migrations/0001_initial.sql) |
| Admin | **Ditunda fase 2**; tidak ada endpoint tulis untuk klien | [`04-api.md`](04-api.md) §4.5 |
| Sistem sinkronisasi | Tarik konten publik saat online, tulis ke Drift dalam satu transaksi | [`02-architecture.md`](02-architecture.md) §2.3 |

## 9.6 Product scope

### In-scope MVP

- 3 destinasi **terverifikasi** dalam satu klaster percontohan (tahap proposal); sudah tersedia dan di-seed ke Supabase staging saat validasi internal 25 Nov 2026. Target akhir: 8–12 destinasi (tahap lanjutan).
- Katalog offline, pencarian/filter, detail destinasi.
- Rekomendasi content-based + rule-based dengan penjelasan skor.
- Itinerary harian: greedy insertion + perbaikan lokal + item terkunci.
- Peta offline (`flutter_map` + FMTC), GPS (`geolocator`), waypoint + bearing.
- Profil lokal + PIN ringan (bukan autentikasi server).
- Indikator koneksi dan sinkronisasi saat online.
- Pengaturan keterbacaan; masukan ringan tersimpan lokal.

### Out-of-scope MVP

Pembayaran, pemesanan tiket, chat, notifikasi push, login server, WebSocket/realtime, rekomendasi kolaboratif, turn-by-turn routing, live traffic, web user, web admin, iOS, Play Store/App Store.

## 9.7 Fitur utama dan pendukung

| Kelas | Fitur | ID | Prioritas |
|---|---|---|---|
| Utama | Katalog destinasi offline | FR-03 | Tinggi |
| Utama | Rekomendasi dapat dijelaskan | FR-04 | Tinggi |
| Utama | Pembuat itinerary | FR-05 | Tinggi |
| Utama | Peta offline + GPS + waypoint | FR-06 | Tinggi |
| Pendukung | Onboarding preferensi | FR-01 | Tinggi |
| Pendukung | Profil + PIN lokal | FR-02 | Tinggi |
| Pendukung | Status koneksi & sync | FR-07 | Tinggi |
| Pendukung | Delta sync `updated_at` | FR-08 | Sedang |
| Pendukung | Keterbacaan & aksesibilitas | FR-09 | Sedang |
| Pendukung | Simpan/laporkan data usang | FR-10 | Rendah |

## 9.8 Aturan bisnis (Business Rules)

| ID | Aturan | Sumber |
|---|---|---|
| BR-01 | Destinasi masuk rekomendasi hanya jika koordinat valid dan status bukan `ditutup`. | `Destination.isRecommendable` |
| BR-02 | Jam buka kosong **tidak** berarti buka 24 jam; ditampilkan sebagai "belum terverifikasi". | `OpeningHours.isKnown` |
| BR-03 | Bobot rekomendasi: minat .35, waktu .20, tempuh .20, akses .15, masukan .10. | `RecommendationWeights` |
| BR-04 | Tanpa preferensi minat, skor minat = 0.5 (netral), bukan 0. | `RecommendationEngine._interestScore` |
| BR-05 | Edge perjalanan terverifikasi mengalahkan estimasi haversine. | `TravelGraph.estimateMinutes` |
| BR-06 | Estimasi haversine dibatasi minimal 5 menit bila tidak ada edge. | `TravelGraph.estimateMinutes` |
| BR-07 | Item terkunci ditempatkan lebih dulu dan tidak dioptimasi urutannya. | `ItineraryPlanner` |
| BR-08 | Jadwal yang melewati jam aktif atau gagal slot jam buka tidak dijadwalkan. | `OpeningHours.earliestSlot` |
| BR-09 | PIN disimpan sebagai hash + salt; tidak ada plaintext dan tidak ada pemulihan di MVP. | ADR-005 |
| BR-10 | Preferensi, PIN, itinerary, dan feedback **tidak dikirim** ke server. | [`02-architecture.md`](02-architecture.md) §2.3 |
| BR-11 | Sinkronisasi hanya GET idempotent; maksimal 4 percobaan otomatis dengan backoff 30/60/120/240 dtk (tanpa jitter). Retry manual `force: true` mengulang segera dan mereset penghitung. | [`04-api.md`](04-api.md) §4.3; `lib/core/sync/sync_retry_policy.dart` |
| BR-12 | Semua data demo harus berlabel "sintetis" dan tidak boleh diklaim sebagai destinasi nyata. | Keputusan integritas data |

## 9.9 User stories

| ID | Story | Kriterium ringkas |
|---|---|---|
| US-01 | Sebagai wisatawan baru, saya ingin melihat daftar destinasi tanpa internet sehingga saya tetap bisa merencanakan di lapangan. | Katalog terbaca dari Drift saat offline. |
| US-02 | Sebagai wisatawan, saya ingin memilih minat dan durasi agar hasil rekomendasi sesuai waktu saya. | Preferensi tersimpan dan dipakai scoring. |
| US-03 | Sebagai wisatawan, saya ingin tahu **mengapa** suatu tempat direkomendasikan. | Tiap hasil memuat ≥ 1 alasan dan skor komponen. |
| US-04 | Sebagai wisatawan, saya ingin jadwal harian otomatis agar tidak menebak urutan kunjungan. | Planner menghasilkan stop dengan jam mulai/selesai. |
| US-05 | Sebagai wisatawan, saya ingin mengunci satu destinasi agar tetap muncul di hari pertama. | Item `locked` tidak ikut dioptimasi. |
| US-06 | Sebagai wisatawan, saya ingin melihat posisi saya dan arah ke waypoint berikutnya. | GPS + bearing ditampilkan; tanpa klaim turn-by-turn. |
| US-07 | Sebagai pengguna yang berbagi perangkat, saya ingin PIN ringan agar preferensi saya tidak langsung terlihat. | PIN tersimpan sebagai hash + salt. |
| US-08 | Sebagai pengguna, saya ingin tahu apakah data saya sudah mutakhir. | Badge sinkronisasi + "terakhir diperbarui". |
| US-09 | Sebagai pengguna, saya ingin melaporkan data usang secara lokal. | Feedback tersimpan di Drift, tidak langsung dikirim. |

## 9.10 Acceptance criteria (ringkas, dapat diuji)

| AC-ID | Terkait | Kriteria |
|---|---|---|
| AC-01 | FR-03 | Menampilkan nama, kategori, koordinat, jam buka, status akses, dan sumber; jam buka kosong diberi label "belum terverifikasi". |
| AC-02 | FR-04 | Untuk setiap hasil, `reasons` tidak kosong dan `components` memuat 5 kunci sesuai bobot. |
| AC-03 | FR-04 | Destinasi dengan `location == null` atau `ditutup` tidak muncul. |
| AC-04 | FR-05 | `ItineraryPlan.violations` kosong untuk input yang layak; stopped time tidak melewati `activeEndMinute`. |
| AC-05 | FR-05 | Item `locked` tetap berada di posisi semula setelah optimasi. |
| AC-06 | FR-06 | Saat tileAlreadyDownloaded, peta tetap render tanpa jaringan; bearing dihitung dari koordinat GPS. |
| AC-07 | FR-02 | PIN tidak tersimpan plaintext; dua salt berbeda menghasilkan hash berbeda untuk PIN sama. |
| AC-08 | FR-07 | Mematikan jaringan tidak memblokir Jelajah, Rekomendasi, Rencana, atau Peta. |
| AC-09 | FR-08 | `replaceCatalog` berjalan dalam satu transaksi; kegagalan parser tidak mengubah metadata sync. |
| AC-10 | BR-12 | Dataset demo menampilkan label "MODE DEMO" di layar katalog. |

## 9.11 Information Architecture (mobile)

```text
Simeulue Jejak
├── Jelajah (default)
│   ├── Mode: Semua | Rekomendasi
│   ├── Pencarian + filter kategori/status akses
│   ├── Detail destinasi
│   │   ├── Info sumber & tanggal verifikasi
│   │   ├── Peta + GPS + waypoint
│   │   └── Aksi: simpan / laporkan usang / tambah ke rencana
│   └── Banner status: MODE DEMO (jika data sintetis)
├── Rencana
│   ├── Form: hari, jam aktif, titik awal, moda, maksimal stop/hari
│   ├── Hasil: timeline per hari + total tempuh + violasi
│   └── Aksi: kunci item, buat ulang
├── Peta
│   ├── Peta offline + posisi GPS
│   ├── Panel unduh/hapus region
│   └── Daftar waypoint
└── Profil
    ├── Ganti profil + PIN
    ├── Preferensi & keterbacaan
    ├── Status sinkronisasi
    └── Atribusi lisensi (FMTC GPL-3.0) & sumber data
```

Catatan: navigasi 4 tab mengikuti [`05-design-system.md`](05-design-system.md) §5.4. Rekomendasi merupakan **mode di dalam Jelajah**, bukan tab kelima, agar tidak bertentangan dengan design system yang sudah disetujui.

## 9.12 Ketergantungan dan asumsi

- Dataset terverifikasi 3 destinasi (klaster percontohan) sudah di-seed ke Supabase staging dan terbaca di aplikasi ⇒ evaluasi rekomendasi secara akademik dapat dilakukan pada klaster percontohan; evaluasi penuh memerlukan 8–12 destinasi (tahap lanjutan).
- Kredensial Supabase tersedia di lingkungan staging gitignored ⇒ sinkronisasi sudah diuji end-to-end; nilai konfigurasi tidak pernah ditulis ke repo/dokumentasi. Kredensial produksi tidak disimpan di repo.
- Android SDK terdeteksi ⇒ build release APK terverifikasi (**71.725.565 byte**, define dummy, v2/1 signer). JAVA_HOME yang dipakai untuk `apksigner` adalah JBR Android Studio, bukan path lama yang tidak valid. Penandatanganan kini memakai environment variable/repository secret; lihat [`19-p0c-release-security.md`](19-p0c-release-security.md).
- Template pengumpulan data: [`../data/templates`](../data/templates); panduan: [`06-data-collection-guide.md`](06-data-collection-guide.md).
- Cold start artefak rilis 25 Nov terukur 10x (9/10 < 3 s, median 1738 ms, outlier 4411 ms ⇒ `P`) dan render tile offline terverifikasi pada build debug `MODE DEMO` tanpa jaringan ⇒ klaim NFR-01/NFR-02 tetap dibatasi: konsistensi `< 3 s`, perangkat fisik menengah, dan dataset nyata belum terpenuhi; lihat [`22-f08-performance-offline-evidence.md`](22-f08-performance-offline-evidence.md) dan [`20-prd-srs-validation.md`](20-prd-srs-validation.md).

## 9.13 Validasi

Validasi internal terhadap implementasi dan bukti uji selesai pada 25 Nov 2026 dan diperbarui untuk F-07/F-08 pada 26 Nov, F-09 pada 27 Nov, serta verifikasi ulang F-09 pada 29 Nov 2026; hasilnya tercatat di [`20-prd-srs-validation.md`](20-prd-srs-validation.md). Temuan koreksi: FR-10/BR-10 (feedback tidak dikirim), BR-11/API §4.3 (4 percobaan, tanpa jitter), angka build/test terbaru, status RTM, kosakata peta (F-07), bukti performa/offline terbatas (F-08), dan analisis + baseline + patch + verifikasi lifecycle/process-death (F-09 ditutup untuk ruang lingkup yang disepakati; TC-33 tetap `P`). Validasi **formal bersama pembimbing belum dilakukan**; dokumen ini berstatus "siap untuk review", bukan "final disetujui". Setelah review, tandatangani status final di sini dan di [`01-srs.md`](01-srs.md).
