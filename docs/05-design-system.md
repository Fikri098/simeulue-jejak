# 5. Design Language — Simeulue Jejak

## 5.1 Karakter

Peta lapangan modern bernuansa pesisir Aceh: informatif, hangat, dan tidak korporat. Antarmuka dirancang untuk digunakan sambil berdiri, dengan satu tangan, pada layar kecil dan sinyal lemah.

Keputusan anti-generik:

- Tidak memakai dashboard kartu statistik sebagai layar utama.
- Tidak memakai gradient ungu-biru default.
- Tidak memakai ilustrasi AI dekoratif tanpa fungsi.
- Fokus pada peta, daftar yang dapat dipindai cepat, dan status yang jujur (offline/sinkron).

## 5.2 Palet

| Peran | Hex | Penggunaan |
|---|---|---|
| Laut dalam | `#102A3B` | Header, teks utama pada permukaan terang |
| Pasir | `#E9D8B4` | Permukaan hangat, latar kartu destinasi |
| Terakota (dekoratif) | `#E76F51` | Splash/highlight saja; bukan teks, ikon, atau status |
| Terakota teks/aksi | `#A83B20` | Latar tombol utama, teks/ikon aksen, border status, penanda rute |
| Hijau pesisir (dekoratif) | `#2A9D8F` | Aksen non-teks |
| Hijau pesisir teks | `#17695F` | Status online/sukses, teks dan ikon konfirmasi |
| Teks | `#1B1B1B` | Teks tubuh |
| Permukaan | `#FBF7EF` | Latar utama |

Kontras minimum 4.5:1 untuk teks tubuh dan 3:1 untuk elemen UI besar. Token aksen diturunkan dari warna identitas agar tetap lolos: `#A83B20` = 6.34:1 vs putih, 5.93:1 vs `#FBF7EF`, 4.51:1 vs `#E9D8B4`; `#17695F` = 6.10:1 vs `#FBF7EF`, 5.27:1 vs `#CDEEE8`. Rasio ini diverifikasi otomatis oleh `test/design/contrast_test.dart`.

## 5.3 Tipografi

- Antarmuka: `PlusJakartaSans` — sudah dibundling di `assets/fonts/` dan didaftarkan di `pubspec.yaml`; dipakai sebagai `fontFamily` utama `ThemeData`.
- Aksen editorial/nama destinasi: `Fraunces` — sudah dibundling dan aktif lewat `pubspec.yaml` (regular, italic, 600, 700).
- Data teknis/label monospaced: `IBMPlexMono` — sudah dibundling dan aktif lewat `pubspec.yaml` (400/500/600).
- Skala: 12/14/16/18/24/32 sp. Teks tubuh minimal 16 sp; opsi besar menaikkan ke 18–20 sp.

## 5.4 Navigasi & ergonomi

- Bottom navigation 4 tab: **Jelajah, Rencana, Peta, Profil**.
- Target sentuh minimal 56 dp untuk aksi utama, 48 dp untuk aksi sekunder.
- Area penting berada di thumb zone (bagian bawah layar).
- Tidak ada gestur tersembunyi sebagai satu-satunya cara melakukan aksi.
- Dukung orientasi potret sebagai utama; lanskap tidak dipaksakan pada MVP.

## 5.5 Komponen inti

| Komponen | Fungsi | State wajib |
|---|---|---|
| `DestinationCard` | Ringkasan destinasi + alasan rekomendasi |.loading, error gambar, offline badge |
| `ReasonChip` | Menampilkan alasan skor | Ringkas, maksimal 2 baris |
| `ItineraryTimeline` | Jadwal harian dengan drag reorder | Normal, locked, dragging, empty |
| `TileDownloadPanel` | Unduh/hapus region peta | Idle, downloading, done, error, insufficient storage |
| `SyncBadge` | Status koneksi & sinkronisasi | Online, offline, syncing, failed, up-to-date |
| `ProfileSwitcher` | Ganti profil lokal | Normal, PIN required, locked |
| `EmptyState` | Panduan saat data kosong | Tanpa destinasi, tanpa itinerary, tanpa peta |

## 5.6 Micro-interaction bermakna

- Progres unduh tile dengan ukuran nyata (MB), bukan spinner tanpa informasi.
- Perubahan status sync muncul sebagai badge, bukan toast berulang.
- Item itinerary yang dikunci menampilkan ikon gembok dan tidak bisa di-drag.
- Transisi 150–250 ms untuk aksi UI; tidak ada animasi dekoratif yang memperlambat.
- Parallax scrolling diizinkan HANYA pada elemen non-kritis (header/status), faktor ≤ 0.20, scroll-linked (bukan duration-based), dan wajib mati saat `MediaQuery.disableAnimations` atau `textScaler > 1.3`.
- Bayangan/elevasi diizinkan HANYA pada permukaan transient (panel kontrol, bottom sheet, FAB, sticky header); kartu daftar tetap garis 1 px.
- Glassmorphism diizinkan HANYA pada panel fungsional (kontrol peta, header sticky) dengan scrim solid di belakangnya agar kontras teks ≥ 4.5:1; bukan latar kartu daftar.

## 5.7 Aksesibilitas

- Semua ikon interaktif memiliki `Semantics(label: ...)`.
- Teks tidak hanya dibedakan oleh warna; status memakai ikon + teks.
- Form input memiliki label dan pesan error yang dapat dibaca TalkBack.
- Hindari teks italics pada body copy panjang.
- Uji dengan TalkBack dan ukuran teks sistem maksimum.

## 5.8 Daftar pemeriksaan desain

1. Apakah layar utama bukan dashboard generik?
2. Apakah setiap warna memiliki peran?
3. Apakah target sentuh ≥ 48 dp?
4. Apakah status offline/error terlihat tanpa membaca log?
5. Apakah teks tetap terbaca pada kontras tinggi?
6. Apakah tidak ada aksi yang hanya bisa lewat gestur tersembunyi?
7. Apakah komponen state lengkap (loading/empty/error/success)?

## 5.9 Aturan anti-generik (anti-AI look)

Pola berikut tetap dilarang. Jika muncul di PR review, wajib ditolak.

- Gradient ungu-biru, blob, neon, emoji, ikon kilau, bento simetris, foto stok/AI dekoratif.
- Blur/glass sebagai latar kartu daftar, form, atau konten panjang.
- Elevasi/bayangan pada kartu daftar dan item timeline.
- Semua warna lewat AppColors/ColorScheme, tidak ada Color(0xFF...) di widget.
- Status selalu teks + ikon, bukan warna saja.
- Tidak ada aksi yang hanya bisa lewat gestur tersembunyi.
- Semua teks angka teknis memakai IBMPlexMono.
- Radius by peran: 4/6/10/14/20; garis 1 px untuk permukaan permanen.
- Elevasi by peran via `AppElevation`: `none` (kartu/daftar), `low` (sticky), `medium` (panel kontrol), `high` (sheet/FAB).
- Glass by peran via `AppGlass`: hanya panel kontrol peta dan header sticky, dengan scrim solid + kontras ≥ 4.5:1.
- Empty state: ilustrasi line-art + satu CTA.
- Spinner: progress linear + angka MB nyata.
- Ikon interaktif wajib Semantics(label).

### Token tipografi teknis
- Nama destinasi / headline: Fraunces
- UI / body: Plus Jakarta Sans
- Koordinat, jam, jarak, timestamp: IBMPlexMono
