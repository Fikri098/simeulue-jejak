# 11. System Analysis & Modeling — Simeulue Jejak

Versi: 0.1 — 18 November 2026  
Status: Draft. Diagram dibuat dengan Mermaid agar dapat direview sebagai teks dan dirender di GitHub/GitLab.  
Merealisasikan langkah **B (System Analysis & Modeling)** dari rencana 224 langkah, terutama item 17–28.

## 11.1 Aktor dan hak akses

| Aktor | Definisi | Hak pada MVP | Hak yang ditunda |
|---|---|---|---|
| Visitor/User | Wisatawan baru, memakai aplikasi Android | Baca katalog & peta; tulis preferensi, itinerary, PIN, feedback ke **perangkat** | Login server, sinkronisasi preferensi |
| Sinkronisasi (sistem internal) | Proses saat aplikasi online | GET konten publik; tulis ke Drift transaksional | Push/tulis ke server |
| Admin | Pengelola konten | **Tidak ada di MVP** | CRUD destinasi, kategori, region, user, role (fase 2) |

Kontrol akses server: RLS `anon SELECT` pada tabel publik; tanpa kebijakan tulis. Lihat [`03-database-schema.md`](03-database-schema.md) §3.2 dan migrasi Supabase.

## 11.2 Proses bisnis utama

1. Pengguna membuka aplikasi → katalog dibaca dari Drift.
2. Jika online, sinkronisasi menarik delta konten → transaksi lokal → badge "mutakhir".
3. Pengguna mengatur preferensi → engine meranking destinasi → alasan ditampilkan.
4. Pengguna memilih hasil → planner menyusun jadwal → item dapat dikunci → jadwal disimpan lokal.
5. Di lapangan, pengguna membuka peta offline → GPS menentukan posisi → bearing ke waypoint berikutnya.
6. Pengguna dapat menyimpan destinasi atau melaporkan data usang → tersimpan lokal.

## 11.3 Use Case (emulasi flowchart Mermaid)

```mermaid
flowchart LR
    U((Visitor/User))
    S((Sinkronisasi))
    UC1[Lihat katalog offline]
    UC2[Atur preferensi]
    UC3[Lihat rekomendasi + alasan]
    UC4[Buat itinerary]
    UC5[Kunci item itinerary]
    UC6[Gunakan peta offline + GPS]
    UC7[Laporkan data usang]
    UC8[Sinkronkan konten saat online]

    U --- UC1
    U --- UC2
    U --- UC3
    U --- UC4
    U --- UC5
    U --- UC6
    U --- UC7
    S --- UC8
    UC2 --> UC3
    UC3 --> UC4
    UC4 --> UC5
    UC1 --> UC6
```

### Use case description ringkas

| ID | Nama | Aktor | Alur utama | Alternatif / gagal |
|---|---|---|---|---|
| UC-01 | Lihat katalog | User | Buka Jelajah → baca Drift → tampilkan daftar | DB kosong → EmptyState + ajakan sync |
| UC-02 | Atur preferensi | User | Pilih minat, durasi, moda, jam aktif → simpan | Jam aktif tidak valid → tolak + pesan |
| UC-03 | Rekomendasi | User | Jalankan `rank()` → tampilkan skor + alasan | Tanpa preferensi → skor minat netral 0.5 |
| UC-04 | Buat itinerary | User | Input hari/titik awal → `build()` → timeline | Violasi ditampilkan, jadwal tetap dikembalikan |
| UC-05 | Kunci item | User | Pilih stop → toggle locked | Item locked tidak ikut dioptimasi |
| UC-06 | Peta & GPS | User | Unduh region saat online → buka peta → posisi + bearing | Izin ditolak → tampilkan koordinat manual |
| UC-07 | Laporkan usang | User | Buka detail → laporkan → simpan lokal | Offline → tetap tersimpan, `synced=false` |
| UC-08 | Sinkronisasi | Sistem | Cek koneksi → GET delta → transaksi → update metadata | 401/403/5xx → badge gagal, aplikasi tetap offline |

## 11.4 Activity diagram — Rekomendasi hingga itinerary

```mermaid
flowchart TD
    A[Mulai] --> B[Preferensi tersedia?]
    B -- Tidak --> C[Set default netral]
    B -- Ya --> D[Baca katalog dari Drift]
    C --> D
    D --> E[Filter destinasi layak]
    E --> F[Hitung 5 komponen skor]
    F --> G[Urutkan + susun alasan]
    G --> H[Tampilkan rekomendasi]
    H --> I{Pilih destinasi?}
    I -- Tidak --> Z[Selesai]
    I -- Ya --> J[Set pinned / kandidat]
    J --> K[ItineraryPlanner.build]
    K --> L{Ada violation?}
    L -- Ya --> M[Tampilkan peringatan]
    L -- Tidak --> N[Tampilkan timeline]
    M --> N
    N --> O[Simpan lokal]
    O --> Z
```

## 11.5 Sequence diagram — Sinkronisasi saat online

```mermaid
sequenceDiagram
    participant U as User
    participant A as App
    participant C as Connectivity
    participant S as Supabase/PostgREST
    participant D as Drift

    U->>A: Buka aplikasi / resume
    A->>C: cek koneksi
    C-->>A: online
    A->>D: baca sync_metadata.last_synced_at
    D-->>A: timestamp
    A->>S: GET destinations?updated_at=gt.timestamp
    S-->>A: 200 + JSON (atau 4xx/5xx)
    alt sukses
        A->>D: replaceCatalog (transaksi)
        D-->>A: commit
        A->>U: badge "mutakhir"
    else gagal
        A->>U: badge "sync gagal", tetap pakai data lokal
    end
```

## 11.6 System flowchart — Sumber data & batas dependensi

```mermaid
flowchart TD
    UI[Presentation<br/>Jelajah / Rencana / Peta / Profil] --> DOM[Domain murni Dart<br/>recommendation, itinerary, geo]
    UI --> REPO[Repository]
    REPO --> DB[(Drift/SQLite<br/>source of truth)]
    REPO --> SYNC[Sync Service]
    SYNC -->|online, GET saja| API[(Supabase PostgREST<br/>RLS anon SELECT)]
    DOM --> GEO[geo + opening hours]
    UI --> MAP[flutter_map + FMTC + GPS]
    MAP --> TILE[(Tile cache offline)]
    style DOM fill:#E9D8B4,stroke:#102A3B
    style DB fill:#2A9D8F,color:#fff
```

## 11.7 Business process flow — Status data

```mermaid
flowchart LR
    RAW[Data mentah<br/>template CSV] --> VER[Verifikasi sumber<br/>+ tanggal]
    VER --> SEED[Migrasi/seed Supabase]
    SEED --> PUBLISH[is_active = true]
    PUBLISH --> SYNC[Delta sync saat online]
    SYNC --> LOCAL[Drift lokal]
    LOCAL --> USE[Katalog + rekomendasi + itinerary]
    DEMO[Data demo sintetis<br/>berlabel] -.->|hanya untuk UI test| LOCAL
```

## 11.8 Kondisi normal, alternatif, kegagalan

| Proses | Normal | Alternatif | Kegagalan |
|---|---|---|---|
| Sinkronisasi | Online, 200, transaksi commit | Data lokal dipakai sementara | 401/403/5xx/timeout → badge gagal, tidak ada retry tak terbatas |
| Rekomendasi | Preferensi lengkap | Preferensi kosong → skor netral | Katalog kosong → EmptyState |
| Itinerary | Semua stop muat di jam aktif | Violasi ditampilkan sebagai peringatan | Jam aktif invalid → planner mencatat violation |
| Peta | Tile terunduh, izin GPS diberikan | Koordinat manual / waypoint tanpa GPS | Izin ditolak → pesan, tidak ada pelacakan diam-diam |
| PIN | PIN benar | Profil tanpa PIN → langsung masuk | PIN salah → akses ditolak; tidak ada pemulihan di MVP |
| Form | Input valid | — | Validasi gagal → pesan inline, data tidak disimpan |

## 11.9 Validasi terhadap PRD/SRS

| Diagram | Requirement terkait | Status validasi |
|---|---|---|
| Use Case | FR-01–FR-10 | Konsisten dengan §1.6 SRS; Admin sengaja tidak dimasukkan |
| Activity | FR-04, FR-05 | Sesuai BR-03/05/07/08 |
| Sequence | FR-07, FR-08 | Sesuai ADR-003 dan `04-api.md` |
| Flowchart | NFR-01, NFR-05 | Batas dependensi domain dipatuhi kode saat ini |
| Business process | BR-01, BR-12 | Dataset nyata dan demo sintetis dibedakan |

Validasi formal bersama pembimbing **belum dilakukan** (lihat `09-prd.md` §9.13).
