# Pengembangan Aplikasi Android Offline-First Simeulue Jejak untuk Rekomendasi Destinasi dan Penyusunan Itinerary Wisata

**Tugas Akhir Berbasis Produk Teknologi Informasi**  
Program Studi Teknologi Informasi, Fakultas Sains dan Teknologi  
Universitas Islam Negeri Ar-Raniry Banda Aceh

**Diajukan oleh:** [Nama Mahasiswa] — [NIM]  
**Pembimbing I:** [Pembimbing I]  
**Pembimbing II:** [Pembimbing II]

---

## Uraian Singkat Produk

Kabupaten Simeulue memiliki potensi destinasi alam dan budaya yang belum didukung oleh satu sumber informasi yang dapat diakses andal di lapangan. Pengunjung pertama kali sering menghadapi konektivitas yang tidak merata, informasi yang tersebar, serta kesulitan memperkirakan jam buka, waktu tempuh, dan urutan kunjungan. Produk yang diusulkan bernama **Simeulue Jejak**, sebuah aplikasi Android offline-first yang mengumpulkan katalog destinasi terverifikasi ke dalam perangkat pengguna, lalu mengubahnya menjadi rekomendasi yang dapat dijelaskan dan rencana perjalanan harian yang realistis.

Pengembangan menggunakan pendekatan prototipe yang dipadukan dengan tahapan siklus hidup pengembangan perangkat lunak: identifikasi kebutuhan, analisis, perancangan arsitektur dan algoritma, implementasi, pengujian, serta evaluasi. Katalog disimpan pada SQLite melalui Drift sebagai sumber baca utama, sementara Supabase/PostgreSQL menjadi mirror konten publik yang ditarik saat koneksi tersedia. Rekomendasi memakai kombinasi content-based dan rule-based dengan bobot komponen yang transparan, sehingga setiap hasil menampilkan alasan. Penyusunan itinerary memakai greedy insertion dan perbaikan lokal dengan kendala jam buka, durasi kunjungan, maksimal stop harian, dan item terkunci. Panduan lapangan disediakan sebagai peta offline, posisi GPS, dan waypoint beserta bearing, tanpa klaim navigasi belokan-demi-belokan.

Luaran yang diharapkan adalah prototipe Android yang tetap dapat dipakai tanpa jaringan setelah unduhan awal, dokumentasi kebutuhan dan keputusan arsitektur, serta bukti pengujian yang dapat direproduksi. Pada tahap proposal ini, ruang lingkup data dibatasi pada tiga destinasi terverifikasi dalam satu klaster percontohan; target pengembangan lanjutan adalah delapan hingga dua belas destinasi. Evaluasi akademik direncanakan menggunakan skenario preferensi, perbandingan baseline, penilaian pengguna, dan pengujian funkcional. Status dokumen persyaratan saat ini adalah hasil validasi internal yang siap ditinjau pembimbing, bukan persetujuan final.

**Kata kunci:** aplikasi offline-first; rekomendasi dapat dijelaskan; itinerary; peta offline; Simeulue.

---

## DAFTAR LAMPIRAN

Lampiran 1 – Form observasi dan verifikasi destinasi

Lampiran 2 – Ringkasan bukti pengujian internal

---

## BAB I. PENDAHULUAN

Bab ini menjelaskan motivasi pengembangan produk, permasalahan yang ingin dipecahkan, batasan pengembangan, tujuan yang ingin dicapai, manfaat yang diharapkan, dan sistematika penulisan proposal. Uraian pada bab ini berangkat dari kondisi lapangan yang diamati pada pengembangan prototipe awal, kemudian diterjemahkan ke dalam kebutuhan produk teknologi informasi yang dapat diuji.

### 1.1 Latar Belakang

Kabupaten Simeulue, Aceh, memiliki potensi destinasi alam dan budaya yang tersebar di beberapa kecamatan. Bagi pengunjung yang pertama kali datang, informasi mengenai lokasi, jam buka, biaya, status akses, dan kondisi perjalanan umumnya diperoleh dari beberapa sumber yang terpisah. Informasi tersebut belum tentu memiliki sumber dan tanggal verifikasi yang jelas, sehingga pengunjung perlu melakukan pengecekan ulang di lapangan. Ketika informasi tidak tersedia dalam satu wadah yang dapat dipercaya, proses perencanaan perjalanan menjadi tidak efisien dan keputusan kunjungan lebih banyak bergantung pada perkiraan.

Permasalahan menjadi lebih nyata karena konektivitas di wilayah kepulauan tidak merata. Pendekatan aplikasi yang sepenuhnya bergantung pada jaringan dapat menghentikan alur kerja pengguna ketika sinyal melemah. Padahal, kebutuhan utama wisatawan baru justru muncul di lokasi yang mungkin memiliki koneksi terbatas: ketika ia perlu melihat kembali daftar destinasi, membaca catatan sumber, menyusun ulang urutan kunjungan, atau mengetahui arah ke titik berikutnya. Dengan demikian, ketersediaan data lokal bukan sekadar fitur tambahan, melainkan prasyarat agar produk tetap berguna pada konteks penggunaannya.

Selain keterbatasan informasi dan jaringan, wisatawan baru menghadapi kesulitan menilai kelayakan rencana. Daftar tempat yang menarik belum otomatis dapat dikunjungi dalam satu hari. Pengunjung perlu memperkirakan waktu tempuh antarlokasi, mencocokkan jam buka dengan jadwal kunjungan, membatasi jumlah stop agar tidak kelelahan, dan menjaga satu destinasi yang memang ingin dikunjungi lebih awal. Penyusunan ini biasanya dilakukan secara manual dan tidak memiliki jejak alasan yang dapat diperiksa kembali.

Berbagai teknik pengembangan dapat dipakai untuk menjawab kebutuhan tersebut. Pendekatan pengembangan perangkat lunak konvensional menekankan tahapan rekayasa kebutuhan, perancangan, implementasi, pengujian, dan pemeliharaan yang terdokumentasi (Sommerville, 2016). Model prototipe memberi ruang untuk menyusun versi awal produk, memperoleh masukan, lalu memperbaikinya secara berulang (Pressman & Maxim, 2020). Pada produk ini, kombinasi keduanya dipilih: tahapan siklus hidup pengembangan perangkat lunak menjaga runutnya pekerjaan, sedangkan iterasi prototipe memungkinkan keputusan teknologi dan algoritma dievaluasi terhadap bukti yang tersedia.

Pemilihan teknologi juga mengikuti kebutuhan offline-first. Kerangka kerja Flutter memungkinkan antarmuka Android dibangun dari satu basis kode dengan widget dan mekanisme render yang terdokumentasi secara resmi (Google, n.d.-a). Penyimpanan lokal memakai SQLite melalui Drift agar data katalog, preferensi, itinerary, dan masukan pengguna dapat dikelola dalam transaksi yang aman (Binder, n.d.). Konten publik disalin dari Supabase menggunakan REST yang dihasilkan secara otomatis dan dibatasi oleh kebijakan row-level security, sehingga klien hanya membaca data yang memang dipublikasikan (Supabase, n.d.). Manajemen state dan injeksi dependensi memakai Riverpod agar logika dapat diuji tanpa bergantung pada widget (Riverpod, n.d.).

Untuk menghasilkan rekomendasi, produk ini tidak menggunakan data historis pengguna yang belum tersedia. Pendekatan content-based dan rule-based dipilih karena dapat bekerja pada tahap awal: setiap destinasi dinilai dari kesesuaian minat, kelayakan waktu, estimasi tempuh, status akses, dan masukan pengguna yang tersimpan lokal. Bobot tiap komponen dibuat eksplisit dan setiap hasil disertai alasan. Pendekatan ini berbeda dari daftar rekomendasi tanpa penjelasan karena pengguna dapat memeriksa mengapa suatu destinasi muncul lebih awal. Hasil rekomendasi kemudian diterjemahkan menjadi jadwal harian dengan algoritma greedy insertion dan perbaikan lokal, dengan kendala jam buka, durasi kunjungan, batas stop harian, serta item yang dikunci pengguna.

Panduan lapangan dirancang secara jujur. Peta offline, posisi GPS, dan waypoint ditampilkan untuk membantu pengguna mengenali arah, tetapi aplikasi tidak menyatakan kemampuan navigasi belokan-demi-belokan. Hal ini sejalan dengan prinsip perancangan antarmuka yang mengutamakan umpan balik yang jelas dan aksesibilitas, termasuk dukungan label pembaca layar dan teks yang dapat diperbesar (Google, n.d.-b; Google, n.d.-c). Izin lokasi dan penandatanganan aplikasi rilis juga mengikuti ketentuan resmi platform Android (Android Developers, n.d.-a; Android Developers, n.d.-b).

Berdasarkan uraian tersebut, produk **Simeulue Jejak** dikembangkan sebagai aplikasi Android offline-first yang menyatukan katalog destinasi terverifikasi, rekomendasi yang dapat dijelaskan, penyusunan itinerary otomatis, dan panduan peta/GPS dalam satu alur kerja. Tujuan pengembangan produk ini dirumuskan lebih lanjut pada subbab 1.4, sedangkan batasan cakupannya dinyatakan pada subbab 1.3 agar klaim produk tetap sesuai dengan bukti yang tersedia.

### 1.2 Rumusan Masalah

Berdasarkan latar belakang tersebut, permasalahan pengembangan produk dirumuskan dalam bentuk pertanyaan berikut.

1. Bagaimana merancang katalog destinasi yang tetap dapat diakses dari perangkat pengguna tanpa koneksi jaringan setelah unduhan awal, sekaligus menjaga jejak sumber dan tanggal verifikasi setiap data?
2. Bagaimana menerapkan metode rekomendasi berbasis konten dan aturan yang menghasilkan peringkat destinasi beserta alasan yang dapat dibaca pengguna?
3. Bagaimana merancang algoritma penyusunan itinerary harian yang memenuhi kendala jam buka, durasi kunjungan, jumlah stop maksimal, dan destinasi yang dikunci pengguna?
4. Bagaimana mengintegrasikan peta offline, posisi GPS, dan waypoint sebagai panduan lapangan yang menyampaikan keterbatasan kemampuan navigasi secara jujur?
5. Bagaimana merancang mekanisme sinkronisasi konten publik yang aman, tidak menulis data pribadi ke server, dan tidak memblokir alur kerja pengguna saat jaringan tidak tersedia?
6. Bagaimana merancang prosedur evaluasi yang dapat direproduksi untuk menilai kualitas rekomendasi, validitas itinerary, dan kebergunaan produk bagi wisatawan baru?

Pertanyaan keenam penting karena keberhasilan produk tidak hanya ditentukan oleh tersedianya fitur, tetapi juga oleh kemampuan peneliti untuk menunjukkan bahwa metode yang digunakan dapat diuji dan dibandingkan. Tanpa prosedur evaluasi yang jelas, perubahan bobot atau algoritma tidak dapat dinilai secara konsisten pada pengembangan berikutnya.

### 1.3 Ruang Lingkup

Ruang lingkup pengembangan dibatasi agar produk dapat diselesaikan dan dievaluasi secara realistis.

1. **Objek produk.** Aplikasi Android untuk wisatawan baru yang pertama kali mengunjungi Kabupaten Simeulue. Satu persona utama dipakai dalam desain dan evaluasi, yaitu wisatawan yang tidak mengenal medan, memakai perangkat Android, dan sering berada di area dengan koneksi terbatas.
2. **Data.** Tahap proposal memakai tiga destinasi terverifikasi dalam satu klaster percontohan. Setiap entri wajib memiliki sumber atau catatan sumber, metode verifikasi, dan tanggal verifikasi. Target lanjutan adalah delapan hingga dua belas destinasi. Data sintetis untuk pengujian diberi label "MODE DEMO — bukan data nyata" dan tidak diklaim sebagai destinasi nyata.
3. **Fitur inti.** Katalog offline, pencarian dan filter, detail destinasi, rekomendasi berperingkat dengan alasan, penyusun itinerary harian, peta offline dengan GPS dan waypoint, profil lokal dengan PIN ringan, indikator koneksi dan status sinkronisasi, pengaturan keterbacaan, serta masukan yang tersimpan lokal.
4. **Arsitektur data.** Drift/SQLite menjadi sumber baca utama di perangkat. Supabase/PostgreSQL menjadi mirror konten publik yang ditarik melalui permintaan baca saat koneksi tersedia. Preferensi, PIN, itinerary, dan masukan tidak dikirim ke server pada cakupan ini.
5. **Batasan teknis.** Sinkronisasi bersifat opportunistik berdasarkan penanda waktu pembaruan, bukan aliran data waktu nyata. Navigasi dibatasi pada waypoint, jarak, dan bearing. Tidak ada layanan peta berbayar yang memerlukan kunci API dalam aplikasi.
6. **Di luar cakupan.** Pembayaran, pemesanan tiket, chat, notifikasi push, autentikasi server, rekomendasi kolaboratif, pemantauan rombongan, lalu lintas langsung, panel administrasi dari aplikasi, iOS, web, dan pengunggahan ke toko aplikasi.

Validasi internal terhadap dokumen persyaratan dan implementasi telah dilakukan, namun finalisasi akademik masih memerlukan peninjauan pembimbing. Oleh karena itu, proposal ini tidak menyatakan bahwa produk telah memperoleh persetujuan final atau siap digunakan secara produksi.

### 1.4 Tujuan Pengembangan Produk TI

Tujuan pengembangan produk dirumuskan untuk menjawab pertanyaan pada subbab 1.2.

1. Membangun katalog destinasi yang tersimpan lokal dan dapat dibaca tanpa jaringan, dengan menampilkan sumber, metode verifikasi, dan tanggal verifikasi pada tampilan detail.
2. Menerapkan metode rekomendasi content-based dan rule-based dengan bobot komponen yang eksplisit serta menghasilkan minimal satu alasan pada setiap hasil.
3. Menerapkan algoritma penyusunan itinerary harian berbasis greedy insertion dan perbaikan lokal yang memenuhi kendala jam operasional, durasi, batas stop, dan item terkunci.
4. Mengintegrasikan peta offline, posisi GPS, dan waypoint dengan penampilan jarak dan bearing, tanpa menyajikan klaim turn-by-turn.
5. Menerapkan sinkronisasi konten publik berbasis penanda pembaruan dengan penanganan kegagalan yang aman, backoff terbatas, dan retry manual, serta menjaga data pribadi tetap di perangkat.
6. Menyusun prosedur evaluasi yang terdiri dari skenario preferensi, baseline perbandingan, pengujian validitas jadwal, serta penilaian kebergunaan pengguna dengan instrumen yang dapat direproduksi.

### 1.5 Manfaat Pengembangan Produk TI

Manfaat pengembangan produk ini dibedakan menjadi empat kelompok.

**Bagi wisatawan baru.** Produk membantu pengguna membawa satu sumber informasi destinasi di perangkat, memahami alasan di balik rekomendasi, memperoleh perkiraan jadwal kunjungan yang tidak melewati jam aktif, dan mengetahui arah menuju titik berikutnya meskipun koneksi tidak stabil. Pengguna juga dapat memperbesar teks dan memakai pembaca layar karena aspek keterbacaan menjadi bagian dari persyaratan produk.

**Bagi pengelola dan verifikator data.** Alur pengumpulan data yang disertai sumber, metode, dan tanggal verifikasi memberi cara kerja yang lebih teratur saat memperbarui informasi destinasi. Masukan pengguna yang tersimpan lokal dapat menjadi bahan pertimbangan untuk peninjauan berikutnya, walaupun pada cakupan ini belum dikirim otomatis ke server.

**Bagi program studi dan proses akademik.** Produk menyediakan objek pengembangan yang dapat didokumentasikan melalui spesifikasi kebutuhan, keputusan arsitektur, matriks penelusuran kebutuhan, dan bukti pengujian. Prosedur evaluasi yang disusun dapat dipakai sebagai dasar penulisan laporan tugas akhir dan pengembangan lanjutan.

**Bagi pengembang berikutnya.** Pemisahan logika domain dari kerangka kerja antarmuka, penggunaan injeksi dependensi, serta pencatatan keputusan teknis memudahkan penelusuran perubahan. Batasan yang belum terselesaikan dicatat secara terbuka sehingga tidak dianggap sebagai hasil akhir yang sudah sempurna.

### 1.6 Sistematika Penulisan

Proposal ini disusun dalam lima bab yang saling menghubungkan satu sama lain. Bab I Pendahuluan menguraikan latar belakang pengembangan, rumusan masalah dalam bentuk pertanyaan, ruang lingkup dan batasan produk, tujuan yang hendak dicapai, manfaat yang diharapkan, serta sistematika penulisan. Bab II Tinjauan Pustaka menjelaskan teori dan dokumentasi teknis yang melandasi pengembangan, meliputi siklus hidup pengembangan perangkat lunak, rekayasa kebutuhan, arsitektur offline-first, teknologi Flutter dan Dart, penyimpanan Drift, sinkronisasi Supabase, manajemen state, algoritma rekomendasi dan itinerary, peta offline, serta perancangan antarmuka dan pengujian. Bab III Metode Pengembangan Produk TI memaparkan pendekatan pengembangan, tahapan pelaksanaan beserta luarannya, instrumen observasi dan verifikasi data, alat yang digunakan, waktu dan lokasi, populasi serta sampel, teknik pengumpulan data, analisis dan evaluasi, strategi pengujian, serta aspek etika dan privasi. Bab IV Jadwal Kegiatan akan menyajikan alokasi waktu pelaksanaan setiap tahapan dalam bentuk matriks. Bab V Kelebihan dan Kekurangan Produk akan menguraikan keunggulan rancangan dan keterbatasan yang masih terbuka sebagai bahan penyempurnaan. Bagian akhir proposal memuat daftar pustaka yang hanya berisi sumber yang dikutip langsung dalam naskah.

---

## BAB II. TINJAUAN PUSTAKA

Tinjauan pustaka pada tugas akhir berbasis produk teknologi informasi tidak ditujukan untuk memetakan celah antarpenelitian, melainkan untuk menjelaskan cara kerja teori, metode, dan teknologi yang dipakai dalam pengembangan. Oleh karena itu, rujukan utama pada bab ini adalah buku teks rekayasa perangkat lunak dan dokumentasi resmi penyedia teknologi. Artikel hasil penelitian hanya digunakan apabila diperlukan untuk melihat perkembangan metode, bukan sebagai pengganti dokumentasi produk.

### 2.1 Pengembangan Produk Teknologi Informasi

Produk teknologi informasi yang dikembangkan dalam tugas akhir ini berupa aplikasi Android, yaitu perangkat lunak yang dijalankan pada perangkat seluler dan dikemas sebagai berkas APK. Rekayasa perangkat lunak dipahami sebagai penerapan pendekatan sistematis, terdisiplin, dan terukur dalam pengembangan perangkat lunak, yang mencakup spesifikasi, perancangan, konstruksi, pengujian, dan pemeliharaan (Sommerville, 2016). Pressman dan Maxim (2020) menekankan bahwa kualitas perangkat lunak tidak hanya ditentukan oleh hasil akhir, tetapi juga oleh proses yang digunakan untuk menghasilkan artifacts, termasuk kebutuhan yang jelas, desain yang dapat ditelusuri, dan pengujian yang dapat dievaluasi.

Dalam konteks produk ini, artifact yang dihasilkan tidak hanya berupa kode sumber dan APK, tetapi juga dokumentasi kebutuhan, keputusan arsitektur, skema data, kontrak integrasi, matriks penelusuran kebutuhan, serta bukti pengujian. dengan demikian, pengembangan diperlakukan sebagai proses yang dapat diaudit kembali, bukan sekadar pembuatan fitur.

### 2.2 Siklus Hidup Pengembangan dan Model Prototipe

Siklus hidup pengembangan sistem perangkat lunak, atau *Software Development Life Cycle* (SDLC), menyediakan kerangka kerja umum yang terdiri dari identifikasi masalah, analisis kebutuhan, perancangan, implementasi, pengujian, penyebaran, dan pemeliharaan (Sommerville, 2016). Model air terjun menekankan keterurutan tahap, sedangkan model prototipe menekankan pembentukan versi awal produk untuk memperoleh umpan balik dan memperbaiki keputusan secara berulang (Pressman & Maxim, 2020).

Produk ini memakai gabungan keduanya. Tahapan SDLC dipakai sebagai struktur dokumentasi agar setiap kegiatan memiliki masukan dan keluaran yang jelas. Iterasi prototipe dipakai pada saat keputusan teknis perlu diuji, misalnya pemilihan penyimpanan lokal, strategi sinkronisasi, dan algoritma rekomendasi. Setiap iterasi menghasilkan bukti berupa pengujian otomatis, hasil analisis statik, atau catatan pengujian runtime, sehingga perubahan tidak hanya berupa perkiraan subjektif.

### 2.3 Rekayasa Kebutuhan dan Penelusuran Kebutuhan

Rekayasa kebutuhan mencakup penggalian, analisis, spesifikasi, dan validasi kebutuhan pengguna serta kebutuhan sistem (Sommerville, 2016). Kebutuhan fungsional menyatakan apa yang harus dilakukan sistem, sedangkan kebutuhan nonfungsional menyatakan batasan kualitas seperti kinerja, keamanan, dan keterpeliharaan. Pada produk ini, kebutuhan fungsional diberi kode FR-01 hingga FR-10, sedangkan kebutuhan nonfungsional diberi kode NFR-01 hingga NFR-07.

Matriks penelusuran kebutuhan dipakai untuk menghubungkan setiap kebutuhan dengan artefak perancangan, kode, dan kasus uji. Praktik ini membantu penulis memeriksa apakah setiap janji dalam spesifikasi memiliki bukti Implementasi dan pengujian. Kebutuhan yang belum memiliki bukti tidak dihapus, tetapi ditandai sebagai pekerjaan terbuka agar klaim dokumen tidak melebihi hasil yang dapat ditunjukkan.

### 2.4 Arsitektur Offline-First

Arsitektur offline-first menempatkan data lokal sebagai sumber baca utama. Aplikasi dapat menampilkan katalog, menghitung rekomendasi, menyusun itinerary, dan membaca peta yang telah diunduh tanpa menunggu respons jaringan. Sinkronisasi diperlakukan sebagai proses latar belakang yang memperbarui salinan lokal ketika koneksi tersedia, bukan sebagai prasyarat untuk membuka fitur utama.

Pada produk ini, basis data lokal Drift/SQLite menjadi sumber baca utama. Supabase/PostgreSQL menyimpan salinan konten publik dan dapat diakses melalui REST. Klien hanya melakukan pembacaan terhadap konten publik, sehingga konflik tulis antarperangkat tidak muncul pada cakupan ini. Preferensi, PIN, itinerary, dan masukan pengguna tetap berada di perangkat. Pemisahan ini menyederhanakan model konsistensi dan mendukung prinsip bahwa data pribadi tidak dikirim tanpa keperluan.

### 2.5 Flutter dan Dart

Flutter adalah kerangka kerja antarmuka dari Google yang menggunakan bahasa Dart dan menyediakan widget untuk membangun aplikasi lintas platform dari satu basis kode (Google, n.d.-a). Pendekatan berbasis widget memungkinkan keadaan antarmuka dinyatakan sebagai fungsi dari data, sehingga perubahan status koneksi, hasil rekomendasi, atau jadwal itinerary dapat dirender ulang secara konsisten. Dart menyediakan sistem tipe statis dan dukungan pengujian yang memungkinkan logika domain diuji tanpa perangkat emulator.

Pemilihan Flutter didasarkan pada ketersediaan dokumentasi resmi, dukungan komponen Material untuk Android, serta kemampuan menguji widget dan logika secara terpisah. Versi yang digunakan dalam pengembangan tercatat pada dokumentasi teknis proyek agar hasil pengujian dapat dikaitkan dengan lingkungan yang spesifik.

### 2.6 Drift dan SQLite untuk Penyimpanan Lokal

Drift adalah pustaka pemetaan objek-relasional untuk Dart dan Flutter yang bekerja di atas SQLite serta menyediakan pengetikan statis, migrasi, dan transaksi (Binder, n.d.). SQLite dipilih karena tersedia pada perangkat Android dan tidak memerlukan server terpisah. Drift dipakai untuk menyimpan katalog destinasi, metadata sinkronisasi, profil pengguna, preferensi, itinerary, dan masukan lokal.

Transaksi menjadi penting ketika konten hasil sinkronisasi menggantikan katalog lama. Penggantian dilakukan dalam satu transaksi agar pembacaan aplikasi tidak pernah melihat kondisi setengah diperbarui. Strategi migrasi juga dinyatakan eksplisit: perubahan skema dicatat dengan nomor versi dan langkah naik atau turun yang ditentukan, sehingga pembaruan aplikasi tidak merusak data lokal pengguna.

### 2.7 Supabase, PostgREST, dan Row-Level Security

Supabase menyediakan basis data PostgreSQL beserta REST API yang dihasilkan secara otomatis melalui PostgREST. Dokumentasi resminya menjelaskan penggunaan kunci publik untuk akses yang diizinkan dan penerapan kebijakan row-level security untuk membatasi baris mana yang dapat dibaca atau ditulis (Supabase, n.d.). Pada produk ini, klien Android menggunakan kunci publik yang dibatasi kebijakan tersebut untuk membaca konten destinasi yang dipublikasikan.

Sinkronisasi memakai penanda waktu pembaruan sehingga hanya baris yang berubah yang ditarik. Permintaan bersifat idempoten dan dibatasi jumlah percobaannya. Ketika permintaan gagal, antarmuka menampilkan status yang aman dan katalog lokal tetap dipakai. Kredensial lingkungan staging tidak disimpan di repositori dan tidak pernah ditampilkan dalam dokumentasi.

### 2.8 Riverpod untuk State dan Injeksi Dependensi

Riverpod adalah pustaka manajemen state dan injeksi dependensi untuk Flutter yang memisahkan penyedia nilai dari pohon widget (Riverpod, n.d.). Dengan pendekatan ini, logika seperti mesin rekomendasi, status sinkronisasi, dan pembacaan basis data dapat diuji secara langsung melalui penyedia yang disuntikkan, tanpa memompa seluruh antarmuka.

Pada produk ini, Riverpod dipakai untuk menyediakan konfigurasi aplikasi, basis data, repositori, katalog destinasi, dan status sinkronisasi. Ketika pengujian memerlukan keadaan gagal, penyedia dapat diganti dengan implementasi uji. Hal ini mendukung kebutuhan nonfungsional tentang keterpeliharaan dan memungkinkan pengujian skenario kegagalan yang sulit direproduksi di perangkat nyata.

### 2.9 Rekomendasi Berbasis Konten dan Aturan

Rekomendasi berbasis konten menilai kesesuaian item dengan preferensi pengguna berdasarkan atribut item, sedangkan pendekatan berbasis aturan memakai ketentuan eksplisit untuk memfilter atau menyesuaikan hasil. Kombinasi keduanya sesuai untuk kondisi tanpa data historis pengguna, karena tidak memerlukan preferensi pengguna lain sebagai masukan.

Pada produk ini, skor rekomendasi dinyatakan sebagai penjumlahan terbobot dari lima komponen: kesesuaian minat sebesar 0,35; kelayakan waktu sebesar 0,20; kesesuaian waktu tempuh sebesar 0,20; status akses sebesar 0,15; dan masukan pengguna sebesar 0,10. Destinasi dengan koordinat tidak valid atau berstatus ditutup tidak masuk peringkat. Apabila pengguna belum memilih minat, skor minat ditetapkan netral, bukan nol, agar hasil tidak secara tidak adil menyingkirkan semua destinasi. Setiap komponen memiliki nilai yang dapat dibaca dan diterjemahkan menjadi alasan singkat, sehingga pengguna dapat memahami peringkat yang ditampilkan.

### 2.10 Penyusunan Itinerary dan Estimasi Waktu Tempuh

Penyusun itinerary mengubah kandidat destinasi menjadi jadwal harian. Algoritma greedy insertion memilih kandidat dengan skor tertinggi yang masih layak pada slot waktu yang tersedia, kemudian melakukan perbaikan lokal dengan pertukaran atau penyisipan ulang untuk menurunkan total waktu tempuh. Kendala yang dipertimbangkan meliputi jam buka, durasi kunjungan, jumlah maksimal kunjungan per hari, jeda istirahat, titik awal dan akhir, serta destinasi yang dikunci pengguna.

Estimasi waktu tempuh mengutamakan data edge perjalanan yang terverifikasi. Apabila tidak tersedia, estimasi dihitung dari jarak great-circle menggunakan rumus haversine dibagi kecepatan moda, dengan batas minimum agar estimasi tidak menjadi tidak masuk akal. Baseline evaluasi memakai urutan terdekat-first dan urutan acak deterministik, sehingga perbaikan yang dihasilkan algoritma dapat dibandingkan secara objektif.

### 2.11 Peta Offline, Global Positioning System, dan Waypoint

Peta pada produk ini memakai pustaka peta berbasis ubin yang dapat menampilkan data dari OpenStreetMap. Unduhan region dan pengelolaan cache ubin memakai pustaka pendukung yang terdokumentasi secara terbuka (flutter_map contributors, n.d.; Flutter Map Tile Caching contributors, n.d.). Akses kepada lokasi perangkat memerlukan izin yang diminta saat runtime sesuai praktik Android (Android Developers, n.d.-a).

Produk menyajikan posisi pengguna marker waypoint, jarak, dan bearing ke titik berikutnya. Pendekatan ini dipilih karena penyediaan navigasi belokan-demi-belokan memerlukan data jaringan jalan dan mesin perutean yang tidak termasuk cakupan. Dengan demikian, antarmuka menyatakan keterbatasan kemampuan secara terbuka, bukan menampilkan instruksi yang tidak dapat dijamin keakuratannya.

### 2.12 Perancangan Antarmuka dan Aksesibilitas

Sistem Desain Material 3 menjadi rujukan untuk komponen, hierarki visual, dan pola interaksi Android (Google, n.d.-b). Pedoman aksesibilitas Flutter menekankan penggunaan label semantics, dukungan pembaca layar, dan pengujian dengan ukuran teks sistem (Google, n.d.-c). Pada produk ini, warna memiliki peran fungsional dan tetap memenuhi rasio kontras yang ditetapkan; status tidak hanya dibedakan oleh warna, tetapi juga oleh teks dan ikon.

Karakter antarmuka dirancang sebagai peta lapangan yang informatif, bukan dasbor statistik generik. Efek visual dibatasi pada panel fungsional dan dimatikan ketika pengguna mengaktifkan pengaturan pengurangan animasi atau memperbesar teks melebihi batas tertentu. Hal ini menjaga keterbacaan dan kinerja pada perangkat dengan koneksi dan sumber daya terbatas.

### 2.13 Pengujian, Keamanan Rilis, dan Observabilitas Lokal

Pengujian perangkat lunak mencakup pengujian unit, integrasi, antarmuka, dan penerimaan yang bertujuan menemukan cacat serta memberikan keyakinan bahwa sistem memenuhi kebutuhan (Sommerville, 2016). Pada produk ini, pengujian otomatis dijalankan melalui kerangka pengujian Flutter, dilengkapi analisis statik, pemeriksaan format, dan audit kode untuk memastikan tidak ada secret yang tertanam di repositori.

Penandatanganan APK rilis mengikuti mekanisme resmi Android, dengan kredensial yang disuntikkan melalui variabel lingkungan atau secret repository dan tidak dicetak pada log (Android Developers, n.d.-b). Observabilitas dibatasi pada logger lokal yang menyimpan ringkasan kejadian dalam memori dan menyamarkan pola sensitif sebelum ditulis ke log perangkat. Tidak ada layanan pelaporan kerusakan eksternal pada cakupan ini. Kebijakan privasi versi 1.0 disusun untuk menggambarkan praktik tersebut, dan persetujuan pengguna dicatat per versi pada penyimpanan lokal; tidak ada pengumpulan data di luar perangkat yang memerlukan izin tambahan.

### 2.14 Ringkasan Posisi Tinjauan Pustaka

Rujukan-rujukan di atas membentuk dasar pengembangan yang koheren. Rekayasa kebutuhan dan SDLC memberi struktur proses; Flutter, Dart, Drift, Supabase, dan Riverpod memberi fondasi teknis; algoritma rekomendasi dan itinerary memberi kemampuan komputasi; peta offline serta aksesibilitas memastikan produk dapat dipakai pada konteks lapangan; dan praktik pengujian serta keamanan rilis memberi cara untuk menilai hasil secara objektif. Bab III menjelaskan bagaimana teori dan teknologi tersebut diterapkan dalam tahapan pengembangan yang runut.

---

## BAB III. METODE PENGEMBANGAN PRODUK

Bab ini menjelaskan cara pengembangan produk dilakukan, mulai dari pendekatan dan tahapan kerja, instrumen pengumpulan data, alat yang dipakai, waktu dan lokasi, penentuan sampel data, teknik pengumpulan dan analisis, strategi pengujian, hingga aspek etika. Uraian disusun runut agar pembaca dapat menelusuri keputusan yang diambil dan membedakan hasil yang sudah memiliki bukti dari pekerjaan yang masih terbuka.

### 3.1 Jenis dan Pendekatan Pengembangan

Pengembangan ini termasuk tugas akhir berbasis produk teknologi informasi. Luaran utama berupa prototipe aplikasi Android yang dapat dijalankan, sedangkan luaran pendukung berupa dokumentasi kebutuhan, rancangan arsitektur, algoritma, pengujian, dan prosedur evaluasi. Pendekatan yang dipakai adalah prototipe iteratif yang berada di dalam kerangka SDLC. Tahapan SDLC dipakai untuk menjaga keterurutan pekerjaan, sedangkan iterasi prototipe dipakai ketika keputusan teknis perlu diuji terhadap bukti sebelum ditetapkan.

Pemilihan pendekatan ini didasarkan pada dua pertimbangan. Pertama, produk melibatkan beberapa teknologi yang saling terhubung, sehingga perubahan pada satu bagian dapat memengaruhi bagian lain; dokumentasi tahapan membantu melacak dampak tersebut. Kedua, kualitas rekomendasi dan itinerary sangat bergantung pada metadata destinasi, sehingga algoritma perlu diuji dengan data yang tersedia dan disesuaikan apabila hasilnya tidak sesuai kendala.

### 3.2 Tahapan Pengembangan Produk TI

Tahapan pengembangan terdiri dari delapan kegiatan yang saling berurutan dan dapat kembali ke tahap sebelumnya ketika temuan pengujian memerlukan perbaikan. Ringkasan masukan dan keluaran setiap tahapan ditampilkan pada Tabel 3.1.

**Tabel 3.1 Tahapan pengembangan produk TI dan luarannya**

| Tahap | Kegiatan utama | Metode | Luaran |
|---|---|---|---|
| 1 | Identifikasi masalah dan observasi awal | Observasi lapangan dan studi dokumentasi proyek | Daftar masalah, persona pengguna, catatan kondisi jaringan |
| 2 | Analisis dan spesifikasi kebutuhan | Rekayasa kebutuhan, use case, FR/NFR | SRS, PRD, kriteria penerimaan |
| 3 | Perancangan arsitektur dan data | ADR, diagram alur data, pemodelan skema | Arsitektur offline-first, skema Drift, kontrak REST |
| 4 | Perancangan algoritma dan antarmuka | Perumusan skor, simulasi kendala, desain widget | Spesifikasi bobot, algoritma itinerary, design system |
| 5 | Implementasi | Flutter, Dart, Drift, Supabase, Riverpod | Kode sumber, modul fitur, APK prototipe |
| 6 | Pengujian otomatis dan statik | Unit, widget, golden, analyze, format, audit secret | Laporan hasil pengujian dan perbaikan cacat |
| 7 | Sinkronisasi dan pengujian runtime | REST staging, build signed, smoke emulator | Bukti sinkronisasi, log aman, screenshot dan UI dump |
| 8 | Evaluasi dan perbaikan lanjutan | Skenario preferensi, baseline, penilaian pengguna | Rencana evaluasi, daftar pekerjaan terbuka |

#### 3.2.1 Identifikasi Masalah dan Observasi Awal

Kegiatan awal dilakukan dengan mengamati kondisi yang dihadapi wisatawan baru, yaitu keterbatasan sumber informasi terpadu, ketidakmerataan sinyal, dan kesulitan memperkirakan waktu kunjungan. Pengamatan ini dituangkan dalam persona pengguna utama serta catatan batasan lingkungan, seperti penggunaan perangkat Android dengan satu tangan dan kebutuhan membaca data saat koneksi tidak stabil. Masalah yang teridentifikasi kemudian dikelompokkan menjadi masalah informasi, konektivitas, perencanaan, dan kejujuran navigasi.

#### 3.2.2 Analisis dan Spesifikasi Kebutuhan

Analisis kebutuhan menghasilkan daftar aktor dan hak akses, user story, kebutuhan fungsional FR-01 hingga FR-10, dan kebutuhan nonfungsional NFR-01 hingga NFR-07. Setiap kebutuhan disertai kriteria penerimaan yang dapat diuji. Spesifikasi dituangkan dalam dokumen SRS dan PRD, lalu diperiksa kembali terhadap kode dan bukti pengujian. Pemeriksaan ini menghasilkan koreksi terhadap beberapa pernyataan, antara lain batasan pengiriman masukan pengguna dan jumlah percobaan sinkronisasi.

#### 3.2.3 Perancangan Arsitektur dan Data

Perancangan arsitektur menetapkan Drift/SQLite sebagai sumber baca utama dan Supabase sebagai mirror konten publik. Keputusan ini dicatat beserta konsekuensinya, termasuk konsistensi eventual dan larangan menulis konten publik dari klien. Skema data dirancang untuk destinasi, edge perjalanan, profil, preferensi, itinerary, masukan, dan metadata sinkronisasi. Kontrak integrasi ditetapkan sebagai permintaan baca dengan penanda waktu pembaruan, bukan aliran data waktu nyata.

#### 3.2.4 Perancangan Algoritma dan Antarmuka

Perancangan algoritma menetapkan bobot rekomendasi, aturan penyaringan destinasi, dan prosedur penyusunan itinerary. Bobot dipilih sebagai konstanta yang dapat diuji dan diubah pada iterasi berikutnya. Antarmuka dirancang dengan empat tab utama, yaitu Jelajah, Rencana, Peta, dan Profil. Rekomendasi ditempatkan sebagai mode di dalam Jelajah agar tidak menambah tab kelima. Pedoman warna, tipografi, target sentuh, dan kontrak efek visual ditetapkan sebelum implementasi untuk menjaga konsistensi.

#### 3.2.5 Implementasi

Implementasi dilakukan secara bertahap sesuai modul. Domain rekomendasi dan itinerary ditulis sebagai kode Dart murni agar dapat diuji tanpa Flutter. Lapisan data memakai Drift dan repositori, lapisan aplikasi memakai Riverpod, dan lapisan presentasi memakai widget Flutter. Konfigurasi lingkungan dibaca dari berkas yang tidak disimpan di repositori. Penandatanganan rilis memakai variabel lingkungan, sehingga kredensial tidak tertanam pada kode sumber.

#### 3.2.6 Pengujian Otomatis dan Statik

Pengujian otomatis mencakup pengujian unit logika rekomendasi, itinerary, hashing PIN, retry sinkronisasi, paginasi, transaksi basis data, audit secret, penyimpanan persetujuan, dan penghapusan data pribadi. Pengujian widget mencakup tampilan detail destinasi, status sinkronisasi, kontrol efek visual, penanganan kegagalan startup, serta alur dialog dan halaman kebijakan privasi. Analisis statik dan pemeriksaan format dijalankan sebelum setiap build. Hasil verifikasi terakhir menunjukkan pemeriksaan format tanpa perubahan, analisis statik tanpa temuan, dan 88 pengujian lulus tanpa kegagalan.

#### 3.2.7 Sinkronisasi dan Pengujian Runtime

Sinkronisasi diuji dengan data publik pada lingkungan staging yang terpisah dari repositori. Klien membaca konten melalui REST dan menyimpannya ke Drift dalam satu transaksi. Kegagalan jaringan ditampilkan sebagai status yang aman dan tidak menghentikan alur kerja. Pengujian runtime dilakukan pada emulator Android dengan TalkBack aktif dan ukuran teks sistem dua kali nilai standar. Empat tab dapat dibuka, dan log perangkat tidak menunjukkan kesalahan Flutter atau hentian paksa.

#### 3.2.8 Evaluasi dan Perbaikan Lanjutan

Evaluasi akademik direncanakan dengan membandingkan hasil rekomendasi terhadap dua baseline, memeriksa validitas jadwal itinerary, dan mengumpulkan penilaian kebergunaan pengguna. Hasil evaluasi akan dipakai untuk menentukan apakah bobot dan kendala perlu disesuaikan. Pekerjaan yang belum memiliki bukti formal, seperti pengukuran waktu mulai aplikasi dan pengujian render peta tanpa jaringan secara penuh, dicatat sebagai pekerjaan terbuka, bukan dinyatakan selesai.

### 3.3 Observasi, Instrumen Survei, dan Wawancara

Observasi dan pengumpulan data lapangan mengikuti pedoman yang menekankan bahwa setiap baris data destinasi harus memiliki sumber, metode, dan tanggal verifikasi (pedoman internal proyek). Instrumen yang dipakai terdiri dari tiga bagian.

1. **Form observasi destinasi.** Berisi nama, kategori, koordinat, deskripsi faktual, jam buka, kisaran biaya, kontak yang bersedia dipublikasikan, status akses, tag, sumber, metode verifikasi, dan tanggal verifikasi.
2. **Form pengukuran edge perjalanan.** Berisi pasangan destinasi, moda transportasi, durasi, jarak, sumber estimasi, dan catatan kondisi jalan. Estimasi peta diberi penanda berbeda dari pengukuran lapangan.
3. **Pedoman wawancara singkat.** Berisi pertanyaan terbuka tentang kondisi akses, jam buka yang berlaku, dan hal yang perlu diketahui pengunjung pertama kali. Wawancara dilakukan kepada verifikator lokal atau pengelola yang relevan, dengan pencatatan nama atau peran sebagai sumber.

Instrumen tersebut ditinjau oleh verifikator lokal sebelum dipakai secara penuh. Peninjauan mencakup kesesuaian field dengan kebutuhan algoritma, kejelasan pertanyaan, dan kelengkapan informasi sumber. Data yang tidak memiliki sumber dan tanggal verifikasi tidak dimasukkan ke dataset aktif.

### 3.4 Alat Pengembangan Produk TI

Alat pengembangan dipilih berdasarkan fungsinya, bukan sekadar spesifikasi perangkat keras. Ringkasan alat dan perannya ditampilkan pada Tabel 3.2.

**Tabel 3.2 Alat pengembangan dan perannya**

| Alat | Peran dalam pengembangan |
|---|---|
| Komputer dengan sistem operasi yang mendukung Flutter SDK, Android SDK, dan Java Development Kit | Menjalankan editor, emulator, kompilasi, dan pengujian otomatis |
| Flutter 3.50.0 dan Dart 3.14.0 | Membangun antarmuka Android dan logika aplikasi |
| Android Studio dan Android SDK | Menyediakan emulator, alat pengemasan APK, dan utilitas verifikasi tanda tangan |
| Editor kode dengan dukungan Dart | Menulis dan meninjau kode sumber |
| Drift dan SQLite | Mengelola basis data lokal dan transaksi |
| Supabase dan PostgreSQL | Menyimpan mirror konten publik dan menerapkan kebijakan akses |
| Riverpod | Menyediakan state dan injeksi dependensi |
| Git lokal | Mengelola versi kode dan jejak perubahan tanpa remote |
| Python dan pustaka pembuat dokumen | Menyusun naskah proposal dan menghasilkan berkas DOCX serta PDF |
| Word processor | Memperbarui daftar isi dan mengekspor PDF |

Spesifikasi perangkat keras tidak dinyatakan sebagai syarat mutlak. Yang diperlukan adalah lingkungan yang cukup untuk menjalankan perangkat lunak tersebut dan emulator Android dengan dukungan aksesibilitas.

### 3.5 Waktu dan Lokasi Pengembangan

Pengembangan prototipe dan validasi internal dilaksanakan pada rentang 18 sampai 25 November 2026. Kegiatan meliputi penyusunan kebutuhan, perancangan, implementasi, pengujian, perbaikan temuan, dan verifikasi rilis akhir. Lokasi kerja berupa direktori proyek Simeulue Jejak di lingkungan komputer mahasiswa, dengan kegiatan akademik yang terkait di lingkungan Program Studi Teknologi Informasi, Fakultas Sains dan Teknologi, UIN Ar-Raniry Banda Aceh. Pengujian lapangan terbatas pada data yang telah memiliki sumber dan verifikasi; tidak ada kunjungan yang menghasilkan koordinat atau nama destinasi baru tanpa pencatatan sumber.

### 3.6 Populasi dan Sampel

Populasi data dalam pengembangan ini adalah destinasi wisata di Kabupaten Simeulue yang dapat diverifikasi keberadaan dan informasinya. Sampel pada tahap proposal dibatasi pada tiga destinasi dalam satu klaster percontohan yang telah memiliki koordinat, kategori, deskripsi, status akses, sumber, dan tanggal verifikasi. Sampel ini tidak dimaksudkan untuk generalisasi statistik, melainkan untuk menguji alur produk dan prosedur evaluasi yang dapat direproduksi.

Selain sampel destinasi, digunakan sepuluh skenario preferensi sintetis yang disusun dari metadata nyata, lima sampai delapan calon partisipan untuk penilaian kebergunaan, serta satu atau dua verifikator lokal untuk menyusun daftar relevan pada evaluasi rekomendasi. Identitas partisipan tidak disimpan bersama data penilaian.

### 3.7 Teknik Pengumpulan Data

Data dikumpulkan dengan empat teknik. **Studi dokumentasi** dipakai untuk mengumpulkan informasi dari sumber publik dan catatan proyek yang memiliki sumber jelas. **Observasi lapangan** dipakai untuk memverifikasi koordinat dan kondisi akses apabila memungkinkan. **Wawancara singkat** dipakai untuk melengkapi jam buka, biaya, dan pengetahuan lokal yang tidak tersedia di sumber tertulis. **Pengujian sistem** dipakai untuk mengumpulkan data kinerja, status sinkronisasi, hasil rekomendasi, validitas jadwal, dan perilaku antarmuka.

Alur pengumpulan data dimulai dari identifikasi kandidat, verifikasi koordinat, verifikasi metadata, pencatatan edge perjalanan, peninjauan kelengkapan sumber, lalu impor ke skema data. Urutan ini ditampilkan pada Gambar 3.1.

**Gambar 3.1 Alur pengumpulan dan verifikasi data destinasi**

![Alur pengumpulan dan verifikasi data destinasi](figure/data_flow.png)

Data yang sudah terkumpul disimpan terpisah dari data demo. Data yang masih bersifat demo tetap memakai label "MODE DEMO — bukan data nyata"; label hanya dihapus setelah data terverifikasi terpasang dan konfigurasi aplikasi tidak memaksa mode demo. Setiap perubahan pada data dicatat sebagai entri baru pada log verifikasi, bukan dengan menimpa riwayat yang lama.

### 3.8 Analisis dan Evaluasi Data

Analisis data dibagi menjadi tiga bagian.

**Rekomendasi.** Sepuluh skenario preferensi dijalankan pada mesin rekomendasi dengan bobot tetap. Hasil dibandingkan dengan dua baseline, yaitu urutan terdekat dari titik awal dan urutan acak deterministik dengan seed tetap. Metrik yang dipakai adalah precision pada satu dan dua hasil teratas, mean reciprocal rank untuk posisi pertama yang relevan, dan cakupan alasan. Daftar relevan disusun manual oleh verifikator tanpa melihat skor mesin.

**Itinerary.** Sepuluh skenario dengan jam aktif dan titik awal berbeda diuji. Validitas dinilai dari ketiadaan bentrok jam buka, durasi nonnegatif, tidak terlewatinya jam aktif, dan tetap hadirnya item terkunci. Efisiensi dibandingkan dengan baseline terdekat-first, sedangkan stabilitas dilihat dari determinisme hasil untuk input yang sama.

**Kebergunaan.** Penilaian memakai SUS (System Usability Scale) sepuluh item dan tiga sampai lima tugas penyelesaian, yaitu memilih preferensi dan memahami alasan rekomendasi, menyusun itinerary satu hari dengan satu item terkunci, mengunduh region peta dan melihat posisi, serta mengganti profil dengan PIN. Data dianalisis secara deskriptif dengan menyajikan skor per partisipan dan rata-rata. Tidak ada klaim inferensial yang melampaui jumlah sampel yang tersedia.

### 3.9 Strategi Pengujian dan Validasi Produk

Strategi pengujian menggabungkan pengujian otomatis, pengujian statik, dan pengujian runtime. Pengujian otomatis mencakup logika domain, basis data, sinkronisasi, observabilitas lokal, kontras warna, efek visual, dan struktur data. Pengujian statik mencakup format kode, analisis tanpa temuan, serta audit bahwa tidak ada URL proyek nyata, kunci, token, atau password yang tertanam di repositori teks. Pengujian runtime mencakup pemasangan APK tersigned, pembukaan empat tab dengan TalkBack dan ukuran teks besar, serta pemeriksaan log perangkat yang telah disanitasi.

Hasil yang tercatat hingga validasi akhir adalah 88 pengujian lulus tanpa kegagalan, analisis statik tanpa temuan, format tanpa perubahan, APK rilis terverifikasi dengan skema v2 dan satu penandatangan, serta smoke runtime tanpa kesalahan Flutter atau hentian paksa. Matriks penelusuran kebutuhan memetakan kebutuhan ke artefak dan kasus uji, termasuk kasus privasi/konsent yang ditambahkan pada tahap perbaikan, sehingga cakupan yang belum diuji dapat dibedakan secara jelas dari cakupan yang sudah lulus.

Batasan pengujian tetap dinyatakan. Pengukuran waktu mulai aplikasi dan render peta tanpa jaringan baru memiliki bukti terbatas pada artefak dan konfigurasi tertentu, sedangkan pemulihan setelah proses aplikasi dimatikan sistem serta alur privasi/konsent telah diuji secara internal. Validasi formal dengan dataset nyata, perangkat fisik menengah, dan partisipan belum dilakukan. Keterbatasan ini menjadi masukan bagi tahap evaluasi dan penyusunan Bab V.

### 3.10 Etika, Privasi, dan Batasan Penelitian

Pengumpulan data destinasi tidak mempublikasikan nomor pribadi tanpa izin, lokasi sensitif tanpa pertimbangan pengelola, atau foto tanpa sumber dan lisensi yang jelas. Setiap sumber dicantumkan pada detail destinasi. Partisipan penilaian kebergunaan diberi penjelasan singkat tentang tujuan pengumpulan, diberi pilihan untuk tidak mengikuti, dan datanya dianonimkan.

Data pribadi seperti preferensi dan PIN tetap lokal; PIN adalah hash bergaram dan hanya mengunci antarmuka, bukan autentikasi akun. Logger menyamarkan pola sensitif dan tidak mengirim log. Kebijakan versi 1.0, persetujuan per versi, dan tombol hapus data pribadi tersedia; izin lokasi tetap on-demand dan dapat ditolak. Nilai konfigurasi lingkungan tidak ditampilkan, tidak disalin ke dokumentasi, dan tidak dicetak pada log.

### 3.11 Luaran Tahap Ini dan Pekerjaan Lanjutan

Luaran yang telah dihasilkan pada tahap ini adalah prototipe Android yang dapat dijalankan, dokumentasi kebutuhan dan arsitektur, skema data, spesifikasi algoritma, matriks penelusuran kebutuhan, serta bukti pengujian internal. Dokumen persyaratan berstatus siap untuk ditinjau pembimbing, bukan disetujui secara final.

Perapihan kosakata peta, pengukuran cold start, uji offline build debug, pemulihan proses, serta kebijakan privasi/konsent telah dilakukan. Pekerjaan lanjutan yang tercatat adalah bukti kinerja dan offline dengan artefak rilis serta dataset nyata, smoke runtime F-10, perluasan dataset menjadi delapan sampai dua belas destinasi, dan evaluasi dengan partisipan. Pekerjaan ini sengaja dibiarkan terbuka agar laporan akhir tidak memuat klaim tanpa bukti.

---

## BAB IV. JADWAL KEGIATAN

Bab ini menyajikan rencana waktu pengembangan produk dalam bentuk matriks. Waktu dinyatakan dalam pekan pada Oktober 2026, dengan tanggal kalender yang diambil dari bulan tersebut, agar jadwal dapat disesuaikan dengan kalender akademik dan ketersediaan pembimbing. Beberapa kegiatan sengaja direncanakan berjalan paralel karena luaran suatu kegiatan dapat langsung menjadi masukan bagi kegiatan berikutnya.

### 4.1 Asumsi dan Ruang Lingkup Waktu

Rencana mencakup lima pekan pada Oktober 2026, yaitu 1–7, 8–14, 15–21, 22–28, dan 29–31 Oktober. Studi literatur dan perumusan masalah berlangsung pada pekan pertama, diikuti oleh analisis kebutuhan dan rancangan arsitektur. Pengumpulan data destinasi dan implementasi modul inti berjalan bersamaan pada pekan kedua dan ketiga. Pengujian, perbaikan, serta penyusunan laporan dilakukan pada pekan keempat dan kelima. Seluruh uraian ini adalah rencana, bukan catatan realisasi; dengan demikian tidak ada klaim bahwa kegiatan telah selesai sesuai jadwal.

### 4.2 Matriks Kegiatan

**Tabel 4.1 Matriks rencana kegiatan pengembangan produk**

| Kegiatan | 1–7 Okt | 8–14 Okt | 15–21 Okt | 22–28 Okt | 29–31 Okt | Luaran |
|---|---|---|---|---|---|---|
| Studi literatur & rumusan | x |  |  |  |  | Literatur & rumusan masalah |
| Analisis kebutuhan & arsitektur | x | x |  |  |  | SRS, PRD, ADR |
| Pengumpulan & verifikasi data |  | x | x |  |  | Data terverifikasi |
| Implementasi modul inti |  | x | x | x |  | Prototipe Android |
| Pengujian & perbaikan |  |  | x | x |  | Bukti uji |
| Evaluasi & laporan |  |  |  | x | x | Laporan akhir |

Tanda x pada matriks menunjukkan pekan saat kegiatan direncanakan berlangsung. Baris yang memuat lebih dari satu tanda x menunjukkan kegiatan yang berlangsung lebih dari satu pekan atau berjalan paralel dengan kegiatan lain.

### 4.3 Ketergantungan dan Penyesuaian

Analisis kebutuhan menjadi prasyarat rancangan arsitektur, sedangkan rancangan data menjadi prasyarat pengumpulan destinasi dan implementasi penyimpanan lokal. Pengujian tidak menunggu seluruh modul selesai; setiap modul diuji setelah selesai agar perbaikan dapat dilakukan bertahap. Penyusunan laporan memakai bukti uji yang dihasilkan sepanjang kegiatan, sehingga tidak menumpuk di akhir jadwal. Apabila suatu kegiatan mundur, penyesuaian dilakukan dengan menggeser kegiatan yang bukan prasyarat, bukan dengan mengurangi cakupan pengujian.

---

## BAB V. KELEBIHAN DAN KEKURANGAN PRODUK

Bab ini merangkum hasil dan batasan produk berdasarkan bukti internal pengujian, tanpa perbandingan dengan produk komersial yang belum diuji.

### 5.1 Kelebihan Produk

**Katalog dapat dibuka tanpa jaringan.** Basis data lokal menjadi sumber utama, sehingga destinasi, preferensi, dan itinerary tetap tersedia saat koneksi terputus. Sinkronisasi tidak menimpa data lokal sebelum transaksi berhasil.

**Alasan rekomendasi dapat ditelusuri.** Mesin rekomendasi memakai bobot eksplisit dan menyertakan alasan pada setiap hasil.

**Itinerary memperhatikan jam aktif.** Penyusun jadwal memeriksa jam buka, durasi, dan item terkunci serta mempertahankan pilihan pengguna.

**Peta dan aksesibilitas menjadi bagian produk.** Region peta diundang ke cache ubin; kontrol utama memiliki label pembaca layar dan diuji pada teks besar serta ambang kontras.

**Kredensial tidak tertanam di repositori.** Penandatanganan rilis membaca kredensial dari variabel lingkungan dan diaudit otomatis.

### 5.2 Kekurangan dan Batasan

**Data belum terverifikasi.** Entri pengujian adalah data demo berlabel "MODE DEMO — bukan data nyata"; nama, koordinat, dan jam bukanya belum layak dipakai sebagai informasi perjalanan.

**Bukti kinerja dan offline masih terbatas.** Cold start memiliki satu outlier di atas tiga detik; render offline dibuktikan pada build debug `MODE DEMO`. Pemulihan proses dan privasi/konsent baru diuji internal, belum pada dataset nyata dan perangkat fisik menengah.

**Privasi dan persetujuan telah diterapkan secara lokal.** Kebijakan versi 1.0, persetujuan per versi, dan hapus data pribadi tersedia tanpa layanan eksternal. PIN tetap mengunci antarmuka, bukan autentikasi akun; smoke runtime khusus belum dilakukan.

**Evaluasi masih terbatas.** Dataset nyata yang direncanakan berjumlah delapan sampai dua belas destinasi, dan penilaian kebergunaan dengan partisipan belum dilaksanakan.

**Produk belum siap produksi.** Kredensial rilis tidak tersedia di repositori, konfigurasi lingkungan tidak dibagikan, dan belum ada unggahan ke toko aplikasi.

### 5.3 Arah Penyempurnaan

Verifikasi destinasi menjadi prasyarat sebelum data demo dihapus. Bukti internal kinerja, offline, pemulihan proses, dan privasi telah dikumpulkan; validasi lanjutan memakai artefak rilis, dataset nyata, perangkat fisik menengah, dan partisipan sebelum evaluasi akademik.

---

## DAFTAR PUSTAKA

Android Developers. (n.d.-a). *Request location permissions*. https://developer.android.com/training/location/permissions

Android Developers. (n.d.-b). *Configure app signing*. https://developer.android.com/studio/publish/app-signing

Binder, S. (n.d.). *Drift documentation*. https://drift.simonbinder.eu

Flutter Map Tile Caching contributors. (n.d.). *Documentation*. https://fmtc.dev

flutter_map contributors. (n.d.). *flutter_map documentation*. https://docs.fleaflet.dev

Google. (n.d.-a). *Flutter documentation*. https://docs.flutter.dev

Google. (n.d.-b). *Material Design 3*. https://m3.material.io

Google. (n.d.-c). *Accessibility in Flutter*. https://docs.flutter.dev/accessibility-and-localization/accessibility

Pressman, R. S., & Maxim, B. R. (2020). *Software engineering: A practitioner's approach* (9th ed.). McGraw-Hill.

Riverpod. (n.d.). *Riverpod documentation*. https://riverpod.dev

Sommerville, I. (2016). *Software engineering* (10th ed.). Pearson.

Supabase. (n.d.). *Supabase documentation: PostgREST and row level security*. https://supabase.com/docs

---

## LAMPIRAN

### Lampiran 1 – Form observasi dan verifikasi destinasi

Form berikut dipakai sebagai templat pencatatan lapangan. Isian dalam tanda kurung siku harus diganti dengan data lapangan; tanggal verifikasi pada contoh ini adalah 15 Oktober 2026.

**Tabel L1.1 Kolom form observasi destinasi**

| Kolom | Isian |
|---|---|
| Nama destinasi | [Nama destinasi] |
| Kategori | [Kategori] |
| Koordinat | [Latitude, Longitude] |
| Deskripsi faktual | [Deskripsi singkat] |
| Jam buka | [Jam buka atau kosongkan bila belum terverifikasi] |
| Kisaran biaya | [Kisaran biaya] |
| Status akses | [Status akses] |
| Sumber | [Sumber atau catatan lapangan] |
| Metode verifikasi | [Metode verifikasi] |
| Tanggal verifikasi | 15 Oktober 2026 |

### Lampiran 2 – Ringkasan bukti pengujian internal

Ringkasan ini merangkum bukti yang telah tercatat pada dokumentasi pengujian. Perintah dijalankan pada lingkungan pengembangan lokal.

**Tabel L2.1 Ringkasan bukti pengujian internal**

| Pemeriksaan | Perintah | Hasil |
|---|---|---|
| Format kode | `dart format --output=none --set-exit-if-changed lib test` | 88 berkas, 0 perubahan |
| Analisis statik | `flutter analyze` | Tanpa temuan |
| Pengujian otomatis | `flutter test --reporter compact` | 88 lulus, 0 gagal |
| Tanda tangan APK | `apksigner verify -v` | Terverifikasi, skema v2, 1 penandatangan |
