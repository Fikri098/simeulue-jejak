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

Untuk mempertajam latar belakang, permasalahan dapat dikelompokkan ke dalam empat lapisan yang saling terkait. Lapisan pertama adalah **ketersediaan informasi**: một destinasi mungkin memiliki nama, koordinat, jam buka, dan kisaran biaya, tetapi informasi tersebut tersebar pada beberapa sumber dan tidak selalu disertai tanggal pembaruan. Tanpa jejak sumber, pengguna tidak dapat membedakan antara data yang baru diverifikasi dan data yang diwariskan dari catatan lama. Lapisan kedua adalah **akses informasi**: ketika jaringan tidak stabil, aplikasi yang menaruh seluruh data di server kehilangan fungsi utamanya tepat pada saat pengguna berada di lapangan. Lapisan ketiga adalah **kualitas keputusan**: daftar destinasi yang lengkap belum membantu apabila pengguna tidak mengetahui urutan kunjungan yang realistis, alasan di balik urutan tersebut, atau batasan yang dipakai saat menyusunnya. Lapisan keempat adalah **kepercayaan terhadap panduan**: aplikasi tidak boleh menyajikan instruksi navigasi yang tidak dapat dijamin, karena kesalahan arah di lapangan lebih berbahaya daripada ketiadaan instruksi.

Keempat lapisan tersebut menunjukkan bahwa masalah utama bukan sekadar "belum ada aplikasi", melainkan belum terpadunya empat hal dalam satu alur kerja yang dapat diuji: data yang dapat ditelusuri sumbernya, penyimpanan lokal yang tetap bisa dibaca, penalaran yang dapat dijelaskan, dan penyampaian keterbatasan yang jujur. Pendekatan ini menentukan apa yang diukur dalam evaluasi. Keberhasilan tidak dinyatakan hanya dari banyaknya fitur, tetapi dari kemampuan produk menunjukkan bahwa setiap fitur memiliki masukan, keluaran, dan kriteria keberhasilan yang jelas.

Pemilihan pengguna utama juga merupakan keputusan metodologis. Wisatawan pertama kali dipilih karena ia tidak memiliki pengetahuan lokal yang memadai, sehingga kebutuhan akan sumber tepercaya dan penjelasan lebih tajam dibandingkan pengunjung berulang. Pengguna ini diasumsikan membawa perangkat Android yang mendukung pemasangan APK, memiliki koneksi yang tidak menentu selama perjalanan, dan perlu mengoperasikan aplikasi dengan satu tangan sambil memeriksa lingkungan sekitar. Asumsi ini tidak dijadikan data empiris; ia berfungsi sebagai batas desain yang dapat diuji pada tahap penilaian kebergunaan. Apabila asumsi tidak sesuai dengan partisipan, hasil evaluasi dicatat sebagai masukan perbaikan, bukan diabaikan.

Pihak lain yang terdampak adalah verifikator data dan pengembang lanjutan. Verifikator memerlukan format pencatatan yang konsisten agar setiap perubahan dapat ditelusuri. Pengembang lanjutan memerlukan dokumentasi keputusan, bukan hanya kode sumber, agar perubahan pada bobot rekomendasi atau kendala itinerary tidak menghilangkan alasan teknisnya. Kebutuhan kedua kelompok ini menjelaskan mengapa proposal ini menyertakan matriks penelusuran kebutuhan dan catatan keputusan arsitektur sebagai luaran, bukan sekadar lampiran administratif.

Perbandingan dengan pola aplikasi yang sepenuhnya daring memperlihatkan konsekuensi yang jelas. Aplikasi daring mengandalkan permintaan jaringan untuk menampilkan katalog; ketika permintaan gagal, pengguna kehilangan akses. Aplikasi dengan data statis di perangkat mengatasi masalah jaringan, tetapi tidak memiliki mekanisme pembaruan dan jejak sumber yang rapi. Arsitektur offline-first yang dipakai di sini berada di antara keduanya: salinan lokal menjadi sumber baca utama, sedangkan pembaruan publik ditarik ketika koneksi tersedia. Konsekuensinya adalah konsistensi bersifat eventual, sehingga antarmuka perlu menampilkan status pembaruan dengan bahasa yang tidak menyesatkan pengguna.

Hal serupa berlaku untuk rekomendasi. Pendekatan kolaboratif memerlukan data historis pengguna lain yang belum tersedia pada tahap awal. Pendekatan berbasis konten dan aturan tidak memerlukan data tersebut, tetapi menuntut definisi atribut yang transparan. Oleh karena itu, bobot komponen ditetapkan sebagai konstanta yang dapat diuji, bukan sebagai hasil pembelajaran mesin yang tidak dapat dijelaskan. Setiap perubahan bobot harus dicatat dan diuji kembali terhadap skenario yang sama, sehingga perbandingan tetap adil.

Penyusunan itinerary juga perlu dibedakan dari sekadar pengurutan. Pengurutan berdasarkan jarak terdekat mengabaikan jam buka dan preferensi pengguna yang terkunci. Algoritma yang dipakai memperlakukan jadwal sebagai himpunan slot waktu yang harus memenuhi kendala, bukan sebagai daftar yang diurutkan sekali. Perbaikan lokal kemudian dipakai untuk mengurangi total tempuh tanpa melanggar kendala yang telah ditetapkan. Penjelasan ini penting agar evaluasi tidak hanya menilai "ada atau tidaknya" jadwal, tetapi juga validitas dan stabilitasnya.

Terakhir, aspek privasi menjadi bagian dari latar belakang karena aplikasi menyimpan preferensi dan data profil di perangkat. Kebijakan privasi dan persetujuan lokal dirancang untuk menggambarkan praktik yang benar-benar terjadi, bukan untuk memenuhi formalitas. Pengguna diberi pilihan untuk menunda persetujuan, diberi akses membaca kebijakan dari profil, dan diberi tombol untuk menghapus data pribadi. Izin lokasi tetap diminta hanya ketika fitur peta digunakan. Dengan demikian, pernyataan privasi selaras dengan perilaku aplikasi, yang merupakan prasyarat kepercayaan pengguna.

Uraian di atas menjadi dasar pertanyaan pada subbab 1.2. Setiap pertanyaan dirumuskan sedemikian rupa sehingga dapat dijawab oleh satu atau beberapa kegiatan pada Bab III dan memiliki keluaran yang dapat diperiksa pada Bab V. Pertanyaan yang tidak dapat dijawab dengan bukti yang tersedia sengaja tidak dimasukkan, agar proposal tidak menjanjikan hasil yang melampaui ruang lingkup pengembangan.

### 1.2 Rumusan Masalah

Berdasarkan latar belakang tersebut, permasalahan pengembangan produk dirumuskan dalam bentuk pertanyaan berikut.

1. Bagaimana merancang katalog destinasi yang tetap dapat diakses dari perangkat pengguna tanpa koneksi jaringan setelah unduhan awal, sekaligus menjaga jejak sumber dan tanggal verifikasi setiap data?
2. Bagaimana menerapkan metode rekomendasi berbasis konten dan aturan yang menghasilkan peringkat destinasi beserta alasan yang dapat dibaca pengguna?
3. Bagaimana merancang algoritma penyusunan itinerary harian yang memenuhi kendala jam buka, durasi kunjungan, jumlah stop maksimal, dan destinasi yang dikunci pengguna?
4. Bagaimana mengintegrasikan peta offline, posisi GPS, dan waypoint sebagai panduan lapangan yang menyampaikan keterbatasan kemampuan navigasi secara jujur?
5. Bagaimana merancang mekanisme sinkronisasi konten publik yang aman, tidak menulis data pribadi ke server, dan tidak memblokir alur kerja pengguna saat jaringan tidak tersedia?
6. Bagaimana merancang prosedur evaluasi yang dapat direproduksi untuk menilai kualitas rekomendasi, validitas itinerary, dan kebergunaan produk bagi wisatawan baru?

Pertanyaan keenam penting karena keberhasilan produk tidak hanya ditentukan oleh tersedianya fitur, tetapi juga oleh kemampuan peneliti untuk menunjukkan bahwa metode yang digunakan dapat diuji dan dibandingkan. Tanpa prosedur evaluasi yang jelas, perubahan bobot atau algoritma tidak dapat dinilai secara konsisten pada pengembangan berikutnya.

Keterkaitan antara keenam pertanyaan, tujuan, data, metode, dan keluaran dirangkum pada Tabel 1.1. Tabel ini bukan ringkasan hasil, melainkan rancangan penelusuran yang dipakai untuk memeriksa apakah setiap pertanyaan memiliki jawaban yang dapat dibuktikan. Apabila salah satu kolom kosong, pertanyaan tersebut belum siap dijadikan dasar pengembangan dan perlu dipersempit.

**Tabel 1.1 Pemetaan rumusan masalah, tujuan, data, metode, dan keluaran**

| Pertanyaan | Tujuan | Data yang dibutuhkan | Metode pada Bab III | Keluaran yang diharapkan |
|---|---|---|---|---|
| Q1. Katalog offline dengan jejak sumber | FR-01, katalog lokal | Metadata destinasi, sumber, metode, tanggal verifikasi | Studi dokumentasi, observasi, impor transaksional | Basis data lokal yang dapat dibaca tanpa jaringan |
| Q2. Rekomendasi beralasan | FR-04, skor eksplisit | Atribut destinasi, preferensi, masukan lokal | Perumusan bobot, pengujian skenario | Peringkat beserta alasan yang dapat dibaca |
| Q3. Itinerary berkendala | FR-05, jadwal valid | Jam aktif, durasi, edge, item terkunci | Greedy insertion dan perbaikan lokal | Jadwal harian yang memenuhi kendala |
| Q4. Panduan lapangan jujur | FR-06, peta dan GPS | Ubin peta unduhan, koordinat, jarak, bearing | Unduhan region, uji izin lokasi | Tampilan peta dan waypoint tanpa klaim belokan-demi-belokan |
| Q5. Sinkronisasi aman | FR-09, NFR keamanan | Konten publik, penanda pembaruan, status jaringan | REST baca, transaksi, backoff terbatas | Salinan lokal yang diperbarui tanpa menulis data pribadi |
| Q6. Evaluasi terukur | Prosedur evaluasi | Skenario preferensi, baseline, penilaian pengguna | Analisis deskriptif dan perbandingan | Protokol evaluasi yang dapat direproduksi |

Tabel 1.1 memperlihatkan bahwa tidak ada pertanyaan yang berdiri sendiri. Q2 dan Q3 misalnya bergantung pada kualitas metadata yang disiapkan untuk Q1; apabila jam aktif atau koordinat tidak memiliki sumber, algoritma tidak dapat menghasilkan jadwal yang valid. Demikian pula Q4 bergantung pada Q1 karena waypoint tidak dapat ditampilkan tanpa koordinat yang tercatat. Ketergantungan ini menjadi alasan mengapa tahap verifikasi data ditempatkan sebelum perancangan algoritma pada Tabel 3.2.

Beberapa pertanyaan sengaja dirumuskan dengan kata "bagaimana", bukan "apakah". Hal ini menegaskan bahwa luaran yang dicari adalah prosedur dan rancangan, bukan kesimpulan statistik. Misalnya, pertanyaan tentang rekomendasi tidak menanyakan apakah algoritma lebih baik dari metode lain secara umum, melainkan bagaimana metode dirancang dan bagaimana hasilnya dibandingkan pada skenario yang ditetapkan. Dengan demikian, klaim yang dihasilkan tetap terbatas pada konteks pengujian dan tidak digeneralisasi tanpa dasar.

Tingkat keterukuran setiap pertanyaan juga berbeda. Q1 dapat diukur dari keberhasilan membaca katalog saat jaringan dimatikan dan dari kelengkapan field sumber. Q2 diukur dari konsistensi alasan terhadap bobot yang ditetapkan, bukan dari subjektivitas pembaca. Q3 diukur dari pemenuhan kendala. Q4 diukur dari tampilan dan perilaku izin. Q5 diukur dari status sinkronisasi dan ketiadaan penulisan data pribadi. Q6 diukur dari tersedianya protokol, instrumen, dan kriteria yang dipakai secara konsisten. Perbedaan ini dicatat agar evaluator tidak memaksakan satu metrik untuk semua pertanyaan.

### 1.3 Ruang Lingkup

Ruang lingkup pengembangan dibatasi agar produk dapat diselesaikan dan dievaluasi secara realistis.

1. **Objek produk.** Aplikasi Android untuk wisatawan baru yang pertama kali mengunjungi Kabupaten Simeulue. Satu persona utama dipakai dalam desain dan evaluasi, yaitu wisatawan yang tidak mengenal medan, memakai perangkat Android, dan sering berada di area dengan koneksi terbatas.
2. **Data.** Tahap proposal memakai tiga destinasi terverifikasi dalam satu klaster percontohan. Setiap entri wajib memiliki sumber atau catatan sumber, metode verifikasi, dan tanggal verifikasi. Target lanjutan adalah delapan hingga dua belas destinasi. Data sintetis untuk pengujian diberi label "MODE DEMO — bukan data nyata" dan tidak diklaim sebagai destinasi nyata.
3. **Fitur inti.** Katalog offline, pencarian dan filter, detail destinasi, rekomendasi berperingkat dengan alasan, penyusun itinerary harian, peta offline dengan GPS dan waypoint, profil lokal dengan PIN ringan, indikator koneksi dan status sinkronisasi, pengaturan keterbacaan, serta masukan yang tersimpan lokal.
4. **Arsitektur data.** Drift/SQLite menjadi sumber baca utama di perangkat. Supabase/PostgreSQL menjadi mirror konten publik yang ditarik melalui permintaan baca saat koneksi tersedia. Preferensi, PIN, itinerary, dan masukan tidak dikirim ke server pada cakupan ini.
5. **Batasan teknis.** Sinkronisasi bersifat opportunistik berdasarkan penanda waktu pembaruan, bukan aliran data waktu nyata. Navigasi dibatasi pada waypoint, jarak, dan bearing. Tidak ada layanan peta berbayar yang memerlukan kunci API dalam aplikasi.
6. **Di luar cakupan.** Pembayaran, pemesanan tiket, chat, notifikasi push, autentikasi server, rekomendasi kolaboratif, pemantauan rombongan, lalu lintas langsung, panel administrasi dari aplikasi, iOS, web, dan pengunggahan ke toko aplikasi.

Validasi internal terhadap dokumen persyaratan dan implementasi telah dilakukan, namun finalisasi akademik masih memerlukan peninjauan pembimbing. Oleh karena itu, proposal ini tidak menyatakan bahwa produk telah memperoleh persetujuan final atau siap digunakan secara produksi.

Perincian cakupan dan batasan ditampilkan pada Tabel 1.2. Tabel ini dipakai untuk menghindari perluasan cakupan yang tidak disadari selama pengembangan. Setiap kali fitur baru diusulkan, fitur tersebut diperiksa terhadap kolom "Di luar cakupan"; apabila masuk ke dalam kolom tersebut, keputusan harus dicatat sebagai perubahan lingkup dan konsekuensinya pada jadwal serta pengujian harus dinyatakan.

**Tabel 1.2 Cakupan dan batasan produk**

| Aspek | Termasuk cakupan | Di luar cakupan |
|---|---|---|
| Pengguna | Wisatawan baru dengan perangkat Android | Pengguna iOS, pengelola rombongan, admin server |
| Data | Katalog percontohan bersumber; data demo berlabel | Data destinasi tanpa sumber, data pribadi publik |
| Penyimpanan | Drift/SQLite di perangkat, mirror publik di server | Penulisan preferensi atau PIN ke server |
| Rekomendasi | Content-based dan rule-based dengan alasan | Rekomendasi kolaboratif, pembelajaran dari data historis |
| Perencanaan | Itinerary harian dengan kendala | Pemesanan, pembayaran, tiket |
| Peta | Ubin offline, GPS, waypoint, jarak, bearing | Navigasi belokan-demi-belokan, lalu lintas langsung |
| Sinkronisasi | Baca konten publik, penanda pembaruan, retry | Aliran data waktu nyata, notifikasi push |
| Privasi | Kebijakan lokal, persetujuan per versi, hapus data | Analitik eksternal, pelaporan kerusakan eksternal |
| Distribusi | APK prototipe untuk pengujian internal | Unggahan toko aplikasi, deployment produksi |

Batasan pada Tabel 1.2 bukan berarti fitur di luar cakupan tidak berguna, melainkan bahwa fitur tersebut memerlukan keputusan, sumber daya, atau izin yang belum termasuk dalam proposal ini. Misalnya, navigasi belokan-demi-belokan memerlukan data jaringan jalan dan mesin perutean; menyajikannya tanpa data tersebut akan menghasilkan instruksi yang tidak dapat dipertanggungjawabkan. Demikian pula unggahan ke toko aplikasi memerlukan keputusan akademik dan kredensial rilis yang tidak disimpan di repositori.

Selain batasan, terdapat beberapa asumsi yang mendasari rancangan. Asumsi tidak diperlakukan sebagai fakta, melainkan sebagai kondisi yang harus diverifikasi selama evaluasi. Ringkasan asumsi dan ketergantungannya ditampilkan pada Tabel 1.3.

**Tabel 1.3 Asumsi pengembangan dan ketergantungannya**

| Asumsi | Alasan pemakaian dalam rancangan | Konsekuensi bila tidak terpenuhi | Cara memeriksa |
|---|---|---|---|
| Pengguna dapat memasang APK Android | Produk diuji sebagai prototipe, bukan melalui toko | Luaran tidak dapat dijalankan pada perangkat uji | Verifikasi pemasangan pada emulator/perangkat uji |
| Koneksi tersedia pada titik tertentu selama pengembangan | Diperlukan untuk mengisi mirror publik awal | Data lokal hanya berisi entri berbasis demo berlabel | Catat status sumber pada setiap entri |
| Metadata destinasi dapat diverifikasi | Rekomendasi dan jadwal bergantung pada atribut | Skor dan jadwal tidak dapat diuji secara adil | Form observasi dan log verifikasi |
| Partisipan penilaian tersedia | Diperlukan untuk penilaian kebergunaan | Evaluasi dibatasi pada uji fungsional dan skenario | Catat jumlah dan kriteria partisipan tanpa identitas |
| Pembimbing meninjau dokumen | Finalisasi akademik memerlukan persetujuan | Proposal tetap berstatus internal | Catat tanggal dan masukan tinjauan |

Tabel 1.3 menunjukkan bahwa sebagian asumsi bersifat teknis dan sebagian lagi bersifat akademik. Asumsi teknis dapat diperiksa dengan perintah atau pengujian, sedangkan asumsi akademik bergantung pada jadwal dan ketersediaan pihak terkait. Pemisahan ini membantu menjaga agar proposal tidak mencampurkan bukti otomatis dengan persetujuan manusia.

Ruang lingkup juga menetapkan apa yang tidak boleh diklaim. Produk tidak menyatakan bahwa semua destinasi di Kabupaten Simeulue telah terdaftar, karena sampel tahap proposal dibatasi pada satu klaster percontohan. Produk tidak menyatakan bahwa waktu tempuh hasil estimasi sama dengan kondisi lapangan, karena estimasi dapat berasal dari edge terverifikasi atau perhitungan jarak. Produk tidak menyatakan bahwa PIN merupakan autentikasi akun, karena PIN hanya mengunci antarmuka lokal. Pernyataan-pernyataan ini sengaja ditegaskan di awal agar pembaca tidak menafsirkan fitur prototipe sebagai layanan produksi.

Dengan batasan tersebut, luaran proposal dapat dinilai secara proporsional. Keberhasilan tahap ini berarti rancangan dan prototipe memiliki jejak kebutuhan, jejak data, jejak keputusan, dan jejak pengujian yang dapat ditelusuri. Keberhasilan tersebut belum mencakup generalisasi ke seluruh wilayah, validasi lapangan skala penuh, atau persetujuan akademik. Pembedaan ini akan dipakai kembali pada Bab V saat merangkum kelebihan dan kekurangan produk.

### 1.4 Tujuan Pengembangan Produk TI

Tujuan pengembangan produk dirumuskan untuk menjawab pertanyaan pada subbab 1.2.

1. Membangun katalog destinasi yang tersimpan lokal dan dapat dibaca tanpa jaringan, dengan menampilkan sumber, metode verifikasi, dan tanggal verifikasi pada tampilan detail.
2. Menerapkan metode rekomendasi content-based dan rule-based dengan bobot komponen yang eksplisit serta menghasilkan minimal satu alasan pada setiap hasil.
3. Menerapkan algoritma penyusunan itinerary harian berbasis greedy insertion dan perbaikan lokal yang memenuhi kendala jam operasional, durasi, batas stop, dan item terkunci.
4. Mengintegrasikan peta offline, posisi GPS, dan waypoint dengan penampilan jarak dan bearing, tanpa menyajikan klaim turn-by-turn.
5. Menerapkan sinkronisasi konten publik berbasis penanda pembaruan dengan penanganan kegagalan yang aman, backoff terbatas, dan retry manual, serta menjaga data pribadi tetap di perangkat.
6. Menyusun prosedur evaluasi yang terdiri dari skenario preferensi, baseline perbandingan, pengujian validitas jadwal, serta penilaian kebergunaan pengguna dengan instrumen yang dapat direproduksi.

Agar tujuan tidak bersifat deklaratif, setiap tujuan dilengkapi dengan indikator yang dapat diamati. Indikator pada Tabel 1.4 disusun dari keluaran yang memang dihasilkan oleh tahap pengembangan. Angka atau ambang batas yang belum ditetapkan dinyatakan sebagai "direncanakan", bukan sebagai hasil yang sudah dicapai.

**Tabel 1.4 Indikator pencapaian tujuan pengembangan**

| Tujuan | Indikator | Sumber bukti | Status saat proposal |
|---|---|---|---|
| Katalog lokal | Katalog terbaca saat jaringan tidak tersedia; setiap entri memiliki sumber dan tanggal | Basis data lokal, UI dump, form verifikasi | Teruji pada konfigurasi terbatas |
| Rekomendasi beralasan | Setiap hasil memiliki minimal satu alasan yang sesuai dengan bobot | Logika domain, widget test | Teruji internal |
| Itinerary valid | Jadwal tidak melanggar jam aktif, durasi, batas stop, dan item terkunci | Unit test, skenario evaluasi | Teruji internal |
| Panduan lapangan | Peta dan waypoint tampil; izin lokasi diminta saat fitur digunakan | UI dump, alur izin Android | Teruji internal |
| Sinkronisasi aman | Pembaruan publik masuk ke transaksi; data pribadi tidak dikirim | REST staging, basis data, audit secret | Teruji pada lingkungan staging |
| Prosedur evaluasi | Skenario, baseline, instrumen, dan kriteria terdokumentasi | Bab III, matriks penelusuran | Dirancang; evaluasi partisipan belum dilakukan |

Tabel 1.4 memperlihatkan bahwa sebagian indikator sudah memiliki bukti internal, sedangkan sebagian lainnya baru merupakan rancangan. Penulisan status ini penting karena proposal sering keliru menyajikan rencana seolah-olah hasil sudah diperoleh. Dengan menyatakan status secara eksplisit, pembimbing dapat memprioritaskan bagian yang perlu diperkuat sebelum evaluasi akhir.

Hubungan antara tujuan dan indikator juga menghindari tumpang tindih. Misalnya, indikator "katalog terbaca tanpa jaringan" berbeda dengan indikator "setiap entri memiliki sumber". Keduanya sama-sama penting, tetapi diuji dengan cara berbeda: yang pertama dengan memutus jaringan, yang kedua dengan memeriksa kelengkapan field. Pemisahan ini membuat perbaikan dapat ditargetkan. Apabila katalog gagal dibaca, masalah ada pada penyimpanan atau inisialisasi; apabila sumber kosong, masalah ada pada alur verifikasi data.

Tujuan kelima dan keenam memiliki sifat lintas tahap. Sinkronisasi tidak hanya menyangkut pengiriman permintaan, tetapi juga perilaku saat gagal, sehingga indikatornya mencakup transaksi dan audit. Prosedur evaluasi tidak hanya menyangkut pengumpulan penilaian, tetapi juga kemampuan pihak lain mengulang prosedur, sehingga indikatornya mencakup dokumentasi skenario dan baseline. Hal ini sejalan dengan prinsip bahwa produk teknologi informasi tidak dinilai dari fitur semata, melainkan dari proses yang dapat diaudit kembali (Sommerville, 2016; Pressman & Maxim, 2020).

### 1.5 Manfaat Pengembangan Produk TI

Manfaat pengembangan produk ini dibedakan menjadi empat kelompok.

**Bagi wisatawan baru.** Produk membantu pengguna membawa satu sumber informasi destinasi di perangkat, memahami alasan di balik rekomendasi, memperoleh perkiraan jadwal kunjungan yang tidak melewati jam aktif, dan mengetahui arah menuju titik berikutnya meskipun koneksi tidak stabil. Pengguna juga dapat memperbesar teks dan memakai pembaca layar karena aspek keterbacaan menjadi bagian dari persyaratan produk.

**Bagi pengelola dan verifikator data.** Alur pengumpulan data yang disertai sumber, metode, dan tanggal verifikasi memberi cara kerja yang lebih teratur saat memperbarui informasi destinasi. Masukan pengguna yang tersimpan lokal dapat menjadi bahan pertimbangan untuk peninjauan berikutnya, walaupun pada cakupan ini belum dikirim otomatis ke server.

**Bagi program studi dan proses akademik.** Produk menyediakan objek pengembangan yang dapat didokumentasikan melalui spesifikasi kebutuhan, keputusan arsitektur, matriks penelusuran kebutuhan, dan bukti pengujian. Prosedur evaluasi yang disusun dapat dipakai sebagai dasar penulisan laporan tugas akhir dan pengembangan lanjutan.

**Bagi pengembang berikutnya.** Pemisahan logika domain dari kerangka kerja antarmuka, penggunaan injeksi dependensi, serta pencatatan keputusan teknis memudahkan penelusuran perubahan. Batasan yang belum terselesaikan dicatat secara terbuka sehingga tidak dianggap sebagai hasil akhir yang sudah sempurna.

Manfaat bagi wisatawan baru dapat dibaca lebih lanjut dalam tiga skenario penggunaan. Pertama, saat pengguna berada di lokasi dengan koneksi lemah, katalog lokal tetap menampilkan destinasi dan catatan sumber sehingga ia tidak perlu menunggu jaringan untuk mengambil keputusan dasar. Kedua, saat pengguna ragu antara dua destinasi, alasan rekomendasi memberi penjelasan yang dapat diperiksa, misalnya kesesuaian minat atau kelayakan waktu, sehingga keputusan tidak terasa sebagai hasil mesin yang opaque. Ketiga, saat pengguna menyusun jadwal, kendala jam aktif dan item terkunci dicegah dari pelanggaran sejak awal, mengurangi kebutuhan revisi manual di lapangan. Ketiga skenario ini merupakan rancangan penggunaan, bukan catatan bahwa seluruh skenario telah diuji dengan partisipan.

Manfaat bagi verifikator data terletak pada konsistensi format. Ketika kolom sumber, metode, dan tanggal menjadi bagian wajib, verifikator memiliki pegangan yang sama untuk setiap entri. Perubahan pada data tidak ditimpa tanpa jejak, melainkan dicatat sebagai pembaruan yang dapat ditelusuri. Hal ini mengurangi risiko informasi lama terbawa ke dalam katalog tanpa diketahui. Masukan pengguna yang tersimpan lokal juga dapat menjadi daftar pertanyaan için peninjauan berikutnya, misalnya ketika beberapa pengguna melaporkan jam buka yang tidak sesuai; laporan tersebut tetap berada di perangkat sampai ada keputusan pengelolaan data.

Manfaat akademik tidak berhenti pada produk. Spesifikasi kebutuhan, keputusan arsitektur, dan matriks penelusuran kebutuhan menyediakan objek yang dapat dibahas dalam seminar dan laporan akhir. Prosedur evaluasi yang disusun memberi cara untuk membedakan antara perbaikan yang benar-benar diukur dan perbaikan yang hanya dirasakan. Dengan demikian, kontribusi tugas akhir tidak dinyatakan sebagai penemuan metode baru, melainkan sebagai penerapan terpadu yang didokumentasikan secara memadai pada konteks percontohan.

Manfaat bagi pengembang lanjutan berkaitan dengan biaya perubahan. Ketika bobot rekomendasi dipisahkan dari antarmuka, perubahan pada satu komponen tidak memaksa perubahan pada seluruh aplikasi. Ketika skema data memiliki migrasi yang dicatat, pembaruan aplikasi tidak merusak data lokal. Ketika batasan ditulis secara terbuka, pengembang berikutnya tidak mengira bahwa fitur yang belum ada sudah disetujui. Manfaat ini bersifat jangka menengah dan tidak dapat diukur dalam satu kali pengujian, tetapi dapat dinilai dari kelengkapan dokumentasi yang dihasilkan.

Terakhir, manfaat bagi proses pengembangan itu sendiri adalah adanya batas yang jelas. Proposal yang membatasi ruang lingkup memungkinkan pengujian selesai dalam jadwal yang tersedia. Tanpa batas, setiap temuan baru dapat menambah fitur dan menggeser evaluasi akademik. Oleh karena itu, manfaat ini bukan sekadar efisiensi, melainkan syarat agar produk dapat dinilai secara adil sesuai dengan janji yang dibuat di awal.

### 1.6 Sistematika Penulisan

Proposal ini disusun dalam lima bab yang saling menghubungkan satu sama lain. Bab I Pendahuluan menguraikan latar belakang pengembangan, rumusan masalah dalam bentuk pertanyaan, ruang lingkup dan batasan produk, tujuan yang hendak dicapai, manfaat yang diharapkan, sistematika penulisan, serta definisi operasional. Bab II Tinjauan Pustaka menjelaskan teori dan dokumentasi teknis yang melandasi pengembangan, meliputi siklus hidup pengembangan perangkat lunak, rekayasa kebutuhan, arsitektur offline-first, teknologi Flutter dan Dart, penyimpanan Drift, sinkronisasi Supabase, manajemen state, algoritma rekomendasi dan itinerary, peta offline, serta perancangan antarmuka dan pengujian. Bab III Metode Pengembangan Produk TI memaparkan pendekatan pengembangan, tahapan pelaksanaan beserta luarannya, instrumen observasi dan verifikasi data, alat yang digunakan, waktu dan lokasi, populasi serta sampel, teknik pengumpulan data, analisis dan evaluasi, strategi pengujian, serta aspek etika dan privasi. Bab IV Jadwal Kegiatan akan menyajikan alokasi waktu pelaksanaan setiap tahapan dalam bentuk matriks, ketergantungan antarkegiatan, dan penyesuaian apabila terjadi keterlambatan. Bab V Kelebihan dan Kekurangan Produk akan menguraikan keunggulan rancangan, keterbatasan yang masih terbuka, serta arah penyempurnaan yang dapat dilakukan setelah tinjauan pembimbing. Bagian akhir proposal memuat daftar pustaka yang hanya berisi sumber yang dikutip langsung dalam naskah, disusun mengikuti pola APA, serta lampiran berupa form observasi dan ringkasan bukti pengujian internal.

Sistematika tersebut dapat dibaca sebagai rantai yang runut. Bab I menetapkan mengapa produk perlu dikembangkan dan apa batasannya. Bab II menjelaskan dengan landasan apa keputusan teknis diambil. Bab III menerjemahkan landasan itu menjadi prosedur yang dapat diulang. Bab IV mengatur kapan prosedur dilaksanakan. Bab V menilai apa yang sudah dan belum dapat diklaim setelah prosedur dijalankan. Pembaca yang ingin memeriksa konsistensi dapat memulai dari Tabel 1.1, kemudian membandingkannya dengan matriks penelusuran kebutuhan pada Bab III dan tabel bukti pengujian pada lampiran.

### 1.7 Definisi Operasional

Istilah teknis yang digunakan dalam proposal perlu dibatasi agar tidak menimbulkan tafsiran yang berbeda. Definisi pada Tabel 1.5 mengikuti penggunaan istilah pada naskah dan kode prototipe, bukan dimaksudkan sebagai definisi umum bidang.

**Tabel 1.5 Definisi operasional istilah utama**

| Istilah | Definisi yang dipakai dalam proposal |
|---|---|
| Offline-first | Pendekatan yang menjadikan basis data lokal sebagai sumber baca utama; jaringan hanya dipakai untuk pembaruan konten publik |
| Destinasi terverifikasi | Entri katalog yang memiliki sumber, metode verifikasi, dan tanggal verifikasi yang tercatat |
| Data demo | Entri sintetis untuk pengujian yang diberi label "MODE DEMO — bukan data nyata" |
| Rekomendasi beralasan | Peringkat destinasi yang disertai penjelasan singkat yang dapat ditelusuri ke komponen bobot |
| Itinerary valid | Jadwal yang tidak melanggar jam aktif, durasi, batas stop harian, dan item terkunci |
| Waypoint | Titik koordinat yang ditampilkan pada peta sebagai petunjuk arah umum, bukan instruksi belokan |
| Sinkronisasi opportunistik | Pembaruan konten publik yang dijalankan ketika koneksi tersedia, bukan aliran data waktu nyata |
| Persetujuan lokal | Catatan penerimaan kebijakan privasi yang disimpan pada perangkat dan dikaitkan dengan versi kebijakan |
| Data pribadi | Preferensi, profil, PIN, itinerary, dan masukan pengguna yang tidak dikirim ke server |
| Validasi internal | Pemeriksaan oleh pengembang berdasarkan bukti otomatis dan dokumentasi; bukan persetujuan pembimbing |

Beberapa istilah sengaja didefinisikan lebih sempit daripada pengertian umumnya. Misalnya, "data pribadi" dalam proposal ini tidak mencakup konten publik destinasi, karena konten tersebut memang dipublikasikan dan tidak dikaitkan dengan individu. "Sinkronisasi opportunistik" tidak mencakup penulisan balik dari klien, karena cakupan integrasi hanya membaca konten publik. "Validasi internal" tidak sama dengan evaluasi akademik, karena tidak melibatkan partisipan dan tinjauan pembimbing. Pembatasan ini mencegah pembaca menyamakan artefak prototipe dengan layanan yang sudah berjalan.

Definisi juga membantu pembacaan tabel dan algoritma. Ketika naskah menyebut "destinasi aktif", yang dimaksud adalah destinasi dengan koordinat valid dan status tidak ditutup. Ketika menyebut "item terkunci", yang dimaksud adalah destinasi yang ditandai pengguna untuk tetap berada dalam jadwal. Ketika menyebut "alasan", yang dimaksud adalah teks hasil penerjemahan skor, bukan opini penulis. Keseragaman ini penting karena perubahan kecil pada definisi dapat mengubah hasil pengujian.

---

## BAB II. TINJAUAN PUSTAKA

Tinjauan pustaka pada tugas akhir berbasis produk teknologi informasi tidak ditujukan untuk memetakan celah antarpenelitian, melainkan untuk menjelaskan cara kerja teori, metode, dan teknologi yang dipakai dalam pengembangan. Oleh karena itu, rujukan utama pada bab ini adalah buku teks rekayasa perangkat lunak dan dokumentasi resmi penyedia teknologi. Artikel hasil penelitian hanya digunakan apabila diperlukan untuk melihat perkembangan metode, bukan sebagai pengganti dokumentasi produk.

Kriteria pemilihan sumber ditetapkan secara sederhana tetapi ketat. Sumber yang dikutip harus dapat diakses publik, menjelaskan perilaku teknologi yang memang dipakai dalam prototipe, dan tidak mengandung klaim yang tidak dapat diperiksa. Dokumentasi resmi dipakai untuk menjelaskan API dan batasan pustaka; buku teks dipakai untuk menjelaskan konsep rekayasa perangkat lunak. Sumber yang hanya berupa blog, ulasan tidak bertanda tangan, atau catatan tanpa tanggal tidak dipakai sebagai landasan. Dengan kriteria ini, tinjauan pustaka tidak berubah menjadi daftar kutipan panjang, melainkan menjadi penjelasan yang dapat diverifikasi kembali oleh pembaca.

Bab ini disusun secara tematik. Setiap subbab menjawab satu keputusan pengembangan: mengapa proses dibagi tahap, bagaimana kebutuhan dilacak, mengapa data lokal menjadi sumber utama, bagaimana teknologi dipilih, bagaimana penalaran dan jadwal dihitung, bagaimana peta dan aksesibilitas dijamin, serta bagaimana hasil dinilai. Di akhir bab, semua keputusan tersebut dirangkum dalam matriks yang menghubungkan landasan dengan implementasi. Pembaca yang mencari detail prosedur akan menemukannya pada Bab III; bab ini membatasi diri pada penjelasan konsep dan alasan pemakaian.

### 2.1 Pengembangan Produk Teknologi Informasi

Produk teknologi informasi yang dikembangkan dalam tugas akhir ini berupa aplikasi Android, yaitu perangkat lunak yang dijalankan pada perangkat seluler dan dikemas sebagai berkas APK. Rekayasa perangkat lunak dipahami sebagai penerapan pendekatan sistematis, terdisiplin, dan terukur dalam pengembangan perangkat lunak, yang mencakup spesifikasi, perancangan, konstruksi, pengujian, dan pemeliharaan (Sommerville, 2016). Pressman dan Maxim (2020) menekankan bahwa kualitas perangkat lunak tidak hanya ditentukan oleh hasil akhir, tetapi juga oleh proses yang digunakan untuk menghasilkan artifacts, termasuk kebutuhan yang jelas, desain yang dapat ditelusuri, dan pengujian yang dapat dievaluasi.

Dalam konteks produk ini, artifact yang dihasilkan tidak hanya berupa kode sumber dan APK, tetapi juga dokumentasi kebutuhan, keputusan arsitektur, skema data, kontrak integrasi, matriks penelusuran kebutuhan, serta bukti pengujian. Dengan demikian, pengembangan diperlakukan sebagai proses yang dapat diaudit kembali, bukan sekadar pembuatan fitur.

Artifact dapat dibedakan menjadi tiga kelompok. Kelompok pertama adalah artifact eksekusi, berupa kode sumber, konfigurasi, dan APK yang dapat dijalankan. Kelompok kedua adalah artifact rancangan, berupa spesifikasi kebutuhan, diagram alur, skema basis data, dan definisi algoritma. Kelompok ketiga adalah artifact bukti, berupa hasil pengujian otomatis, catatan runtime, log yang telah disanitasi, dan matriks penelusuran. Ketiganya saling menguatkan: kode tanpa rancangan sulit dijelaskan, rancangan tanpa bukti hanya berupa janji, dan bukti tanpa kaitan dengan kebutuhan tidak menunjukkan cakupan.

Perbedaan antara tugas akhir berbasis produk dan penelitian eksperimen juga perlu ditegaskan. Penelitian eksperimen biasanya merumuskan hipotesis statistik dan menguji sampel untuk menghasilkan kesimpulan umum. Tugas akhir berbasis produk menghasilkan sistem beserta penjelasan rancangan dan bukti bahwa sistem berfungsi pada cakupan yang ditetapkan. Hal ini tidak berarti produk tidak memiliki pertanyaan evaluatif; pertanyaan tersebut tetap ada, tetapi dijawab dengan prosedur yang proporsional, misalnya perbandingan terhadap baseline dan penilaian deskriptif, bukan dengan klaim inferensial yang melampaui sampel.

Kualitas perangkat lunak dalam kerangka ini dipahami sebagai gabungan dari beberapa atribut. Keterpeliharaan tercermin dari pemisahan lapisan dan kemampuan mengganti penyedia saat pengujian. Keandalan tercermin dari transaksi basis data dan penanganan kegagalan jaringan. Kebergunaan tercermin dari keterbacaan alasan dan dukungan aksesibilitas. Keamanan tercermin dari penyimpanan PIN sebagai hash, pengelolaan kredensial melalui variabel lingkungan, dan tidak adanya data pribadi yang dikirim ke server. Atribut-atribut ini tidak diukur dengan satu angka tunggal, melainkan dibuktikan dengan artefak yang sesuai.

Pemilihan atribut tersebut bukan daftar serbaguna. Setiap atribut dipilih karena memiliki risiko konkret pada konteks Simeulue. Keterpeliharaan penting karena algoritma rekomendasi direncanakan berkembang setelah dataset diperluas. Keandalan penting karena jaringan tidak merata. Kebergunaan penting karena pengguna pertama kali tidak mengenal medan. Keamanan penting karena aplikasi menyimpan preferensi dan PIN pada perangkat. Dengan mengaitkan atribut kepada risiko, tinjauan pustaka tidak berhenti pada pengertian umum.

### 2.2 Siklus Hidup Pengembangan dan Model Prototipe

Siklus hidup pengembangan sistem perangkat lunak, atau *Software Development Life Cycle* (SDLC), menyediakan kerangka kerja umum yang terdiri dari identifikasi masalah, analisis kebutuhan, perancangan, implementasi, pengujian, penyebaran, dan pemeliharaan (Sommerville, 2016). Model air terjun menekankan keterurutan tahap, sedangkan model prototipe menekankan pembentukan versi awal produk untuk memperoleh umpan balik dan memperbaiki keputusan secara berulang (Pressman & Maxim, 2020).

Produk ini memakai gabungan keduanya. Tahapan SDLC dipakai sebagai struktur dokumentasi agar setiap kegiatan memiliki masukan dan keluaran yang jelas. Iterasi prototipe dipakai pada saat keputusan teknis perlu diuji, misalnya pemilihan penyimpanan lokal, strategi sinkronisasi, dan algoritma rekomendasi. Setiap iterasi menghasilkan bukti berupa pengujian otomatis, hasil analisis statik, atau catatan pengujian runtime, sehingga perubahan tidak hanya berupa perkiraan subjektif.

Perbandingan beberapa model pengembangan ditampilkan pada Tabel 2.1. Tabel ini tidak dimaksudkan untuk menentukan satu model sebagai yang terbaik secara umum, melainkan untuk memperlihatkan mengapa kombinasi SDLC dan prototipe sesuai dengan produk ini. Model air terjun memberi keterurutan, tetapi kurang memberi ruang bagi perubahan teknis yang ditemukan saat implementasi. Prototipe memberi ruang iterasi, tetapi tanpa dokumentasi tahap dapat menghasilkan perubahan yang tidak jejaknya. Model spiral menekankan analisis risiko, yang pada produk ini memang dilakukan, tetapi cakupan waktunya lebih luas daripada yang diperlukan untuk proposal.

**Tabel 2.1 Perbandingan model pengembangan yang relevan**

| Model | Kekuatan utama | Keterbatasan pada konteks ini | Posisi dalam produk |
|---|---|---|---|
| Air terjun | Masukan dan keluaran tiap tahap jelas | Sulit menampung perubahan algoritma setelah uji | Dipakai sebagai struktur dokumentasi |
| Prototipe | Umpan balik cepat terhadap keputusan teknis | Berisiko menghasilkan perubahan tanpa jejak bila tidak dicatat | Dipakai sebagai mekanisme iterasi |
| Spiral | Analisis risiko eksplisit | Lebih luas dari jadwal proposal | Sebagian diadaptasi pada pencatatan risiko |
| Gabungan SDLC–prototipe | Keterurutan dan iterasi sekaligus | Membutuhkan disiplin pencatatan | Dipilih untuk pengembangan ini |

Konsekuensi dari pilihan ini adalah perlunya aturan kapan iterasi dihentikan. Iterasi tidak berlangsung tanpa batas; ia berhenti ketika kriteria penerimaan pada spesifikasi terpenuhi dan bukti uji tersedia. Apabila kriteria belum terpenuhi, perubahan dicatat sebagai temuan, bukan sebagai alasan untuk menambah fitur baru. Aturan ini mencegah prototipe berkembang menjadi produk yang tidak pernah selesai dievaluasi.

Dokumentasi tahap juga berfungsi sebagai pengendali keterlacakan. Setiap iterasi mencatat masukan, keputusan, dan keluaran, sehingga apabila pembimbing meminta penjelasan mengenai perubahan bobot atau strategi sinkronisasi, penulis dapat menunjukkan artefak yang terkait. Hal ini sejalan dengan penekanan Pressman dan Maxim (2020) bahwa kualitas terbentuk dari proses yang terdisiplin, bukan dari kebetulan pada hasil akhir.

### 2.3 Rekayasa Kebutuhan dan Penelusuran Kebutuhan

Rekayasa kebutuhan mencakup penggalian, analisis, spesifikasi, dan validasi kebutuhan pengguna serta kebutuhan sistem (Sommerville, 2016). Kebutuhan fungsional menyatakan apa yang harus dilakukan sistem, sedangkan kebutuhan nonfungsional menyatakan batasan kualitas seperti kinerja, keamanan, dan keterpeliharaan. Pada produk ini, kebutuhan fungsional diberi kode FR-01 hingga FR-10, sedangkan kebutuhan nonfungsional diberi kode NFR-01 hingga NFR-07.

Matriks penelusuran kebutuhan dipakai untuk menghubungkan setiap kebutuhan dengan artefak perancangan, kode, dan kasus uji. Praktik ini membantu penulis memeriksa apakah setiap janji dalam spesifikasi memiliki bukti implementasi dan pengujian. Kebutuhan yang belum memiliki bukti tidak dihapus, tetapi ditandai sebagai pekerjaan terbuka agar klaim dokumen tidak melebihi hasil yang dapat ditunjukkan.

Daftar kebutuhan fungsional dan kriteria penerimaannya dirangkum pada Tabel 2.2. Kriteria pada tabel ini ditulis ringkas agar dapat diperiksa, bukan untuk menggantikan spesifikasi lengkap pada dokumentasi proyek. Perlu dicatat bahwa FR-10 hanya menyimpan masukan di perangkat; pengiriman masukan ke server tidak termasuk cakupan. Pernyataan ini konsisten dengan keputusan bahwa data pribadi tidak dikirim tanpa keperluan.

**Tabel 2.2 Kebutuhan fungsional dan kriteria penerimaan ringkas**

| ID | Kebutuhan | Kriteria penerimaan ringkas |
|---|---|---|
| FR-01 | Onboarding preferensi | Preferensi tersimpan per profil dan dipakai oleh mesin rekomendasi |
| FR-02 | Profil lokal dan PIN ringan | PIN disimpan sebagai hash bergaram; bukan autentikasi akun |
| FR-03 | Katalog destinasi offline | Detail menampilkan nama, koordinat, kategori, deskripsi, jam buka, biaya, kontak, status akses, dan sumber |
| FR-04 | Rekomendasi dapat dijelaskan | Setiap hasil memiliki skor komponen dan minimal satu alasan |
| FR-05 | Pembuat itinerary | Input hari, jam, dan titik awal menghasilkan jadwal dengan item terkunci |
| FR-06 | Peta offline, GPS, dan waypoint | Ubin dapat diunduh; posisi tampil; arah ke waypoint berikutnya ditampilkan |
| FR-07 | Indikator koneksi dan antrean sinkronisasi | Alur utama tidak terblokir saat jaringan tidak tersedia |
| FR-08 | Sinkronisasi berbasis penanda pembaruan | Pembaruan diterapkan dalam satu transaksi lokal |
| FR-09 | Pengaturan keterbacaan | Ukuran teks, kontras, dan label pembaca layar tersedia |
| FR-10 | Masukan ringan | Simpan/suka/laporkan data usang tersimpan lokal dengan penanda status |

Kebutuhan nonfungsional tidak dijumlahkan dalam tabel tersendiri karena sebagian bersifat kuantitatif dan sebagian bersifat deskriptif. NFR-01 menuntut fitur inti tetap berfungsi tanpa jaringan. NFR-02 menetapkan target waktu mulai dan batas komputasi, yang pada tahap proposal baru memiliki bukti terbatas. NFR-03 membatasi ukuran cache peta dan menuntut transaksi lokal. NFR-04 melarang kredensial tertanam dan PIN plaintext. NFR-05 menuntut logika domain murni yang dapat diuji tanpa emulator. NFR-06 menuntut metode dan evaluasi dapat didokumentasikan. NFR-07 mengatur perilaku efek visual agar tidak mengorbankan keterbacaan.

Penulisan kriteria penerimaan memiliki dua manfaat. Pertama, kriteria memberi batas ketika pengembang tergoda menambahkan perilaku yang tidak diminta. Kedua, kriteria memberi dasar bagi kasus uji; apabila sebuah kebutuhan tidak dapat diturunkan menjadi kasus uji, kriteria tersebut belum cukup spesifik. Prinsip ini dipakai pada Bab III ketika setiap FR dipetakan ke pengujian atau ke daftar pekerjaan terbuka.

Penelusuran kebutuhan juga mencatat perubahan status. Sebagian kebutuhan awal mengalami penajaman setelah validasi internal, misalnya batasan pengiriman masukan pada FR-10 dan jumlah percobaan sinkronisasi. Perubahan tidak dihapus dari riwayat, melainkan dicatat sebagai koreksi. Hal ini penting karena pembimbing dapat melihat bahwa spesifikasi berubah karena alasan, bukan karena kelalaian pencatatan.

### 2.4 Arsitektur Offline-First

Arsitektur offline-first menempatkan data lokal sebagai sumber baca utama. Aplikasi dapat menampilkan katalog, menghitung rekomendasi, menyusun itinerary, dan membaca peta yang telah diunduh tanpa menunggu respons jaringan. Sinkronisasi diperlakukan sebagai proses latar belakang yang memperbarui salinan lokal ketika koneksi tersedia, bukan sebagai prasyarat untuk membuka fitur utama.

Pada produk ini, basis data lokal Drift/SQLite menjadi sumber baca utama. Supabase/PostgreSQL menyimpan salinan konten publik dan dapat diakses melalui REST. Klien hanya melakukan pembacaan terhadap konten publik, sehingga konflik tulis antarperangkat tidak muncul pada cakupan ini. Preferensi, PIN, itinerary, dan masukan pengguna tetap berada di perangkat. Pemisahan ini menyederhanakan model konsistensi dan mendukung prinsip bahwa data pribadi tidak dikirim tanpa keperluan.

Perbandingan tiga strategi pemanfaatan jaringan ditampilkan pada Tabel 2.3. Perbandingan ini menjelaskan mengapa offline-first dipilih, bukan sekadar menambahkan cache pada aplikasi daring. Perbedaan utama terletak pada mana yang menjadi sumber kebenaran saat aplikasi dibuka: pada strategi daring, sumber kebenaran ada di server; pada strategi offline-first, sumber kebenaran untuk pembacaan ada di perangkat.

**Tabel 2.3 Perbandingan strategi pemanfaatan jaringan**

| Strategi | Sumber baca utama | Perilaku saat jaringan putus | Konsekuensi pada produk ini |
|---|---|---|---|
| Sepenuhnya daring | Server | Fitur utama berhenti | Tidak memenuhi kebutuhan lapangan |
| Daring dengan cache tambahan | Server, cache sebagai cadangan | Sebagian data tampil, status tidak jelas | Berisiko menyesatkan pengguna tentang kesegaran data |
| Offline-first | Basis data lokal | Fitur utama tetap berfungsi | Dipilih; pembaruan publik diperlakukan sebagai proses latar |

Konsekuensi desain dari pemilihan offline-first meliputi tiga hal. Pertama, aplikasi harus memiliki kondisi awal yang jelas sebelum sinkronisasi pertama. Pada prototipe, kondisi awal dapat berupa katalog demo berlabel "MODE DEMO — bukan data nyata" atau katalog yang sudah diisi dari sumber terverifikasi. Kedua, antarmuka perlu menampilkan status pembaruan agar pengguna tidak mengira data lokal selalu mutakhir. Ketiga, pembaruan harus diterapkan secara transaksional agar pembacaan tidak pernah melihat katalog setengah diperbarui.

Konsistensi eventual berarti salinan lokal dan salinan server dapat berbeda untuk sementara waktu. Perbedaan ini bukan cacat, melainkan konsekuensi yang disadari. Yang perlu dicegah adalah perbedaan yang tidak disampaikan kepada pengguna. Oleh karena itu, status sinkronisasi menjadi bagian dari kebutuhan fungsional FR-07, bukan sekadar indikator teknis. Indikator tersebut menyampaikan apakah pembaruan berhasil, gagal, atau belum pernah dijalankan, dengan bahasa yang tidak menjanjikan kesegaran absolut.

Pemisahan data juga menyederhanakan analisis keamanan. Karena klien hanya membaca konten publik, tidak ada jalur penulisan dari perangkat ke tabel publik. Konflik antarperangkat tidak perlu diselesaikan dengan strategi last-write-wins atau operasional transform. Data pribadi tidak pernah menjadi bagian dari permintaan baca konten. Dengan demikian, kebijakan privasi dapat menyatakan praktik yang memang sesuai dengan arsitektur, bukan janji yang hanya ditulis di dokumen.

### 2.5 Flutter dan Dart

Flutter adalah kerangka kerja antarmuka dari Google yang menggunakan bahasa Dart dan menyediakan widget untuk membangun aplikasi lintas platform dari satu basis kode (Google, n.d.-a). Pendekatan berbasis widget memungkinkan keadaan antarmuka dinyatakan sebagai fungsi dari data, sehingga perubahan status koneksi, hasil rekomendasi, atau jadwal itinerary dapat dirender ulang secara konsisten. Dart menyediakan sistem tipe statis dan dukungan pengujian yang memungkinkan logika domain diuji tanpa perangkat emulator.

Pemilihan Flutter didasarkan pada ketersediaan dokumentasi resmi, dukungan komponen Material untuk Android, serta kemampuan menguji widget dan logika secara terpisah. Versi yang digunakan dalam pengembangan tercatat pada dokumentasi teknis proyek agar hasil pengujian dapat dikaitkan dengan lingkungan yang spesifik.

Pemisahan antara logika dan antarmuka menjadi alasan teknis yang lebih penting daripada kemampuan lintas platform. Mesin rekomendasi dan penyusun itinerary ditulis sebagai kode Dart yang tidak mengimpor widget Flutter. Dengan demikian, keduanya dapat diuji secara cepat tanpa memompa tampilan, dan perubahan pada antarmuka tidak mengubah hasil komputasi. Lapisan aplikasi yang memakai Riverpod bertindak sebagai jembatan antara logika domain dan widget, sehingga penyedia dapat diganti saat pengujian memerlukan kondisi gagal.

Pendekatan berbasis widget juga memengaruhi cara status ditampilkan. Status koneksi, hasil rekomendasi, jadwal, dan izin lokasi dinyatakan sebagai data yang dirender, bukan sebagai efek samping yang tersembunyi. Ketika data berubah, widget membangun ulang tampilan dari keadaan yang baru. Hal ini memudahkan penalaran karena satu keadaan aplikasi dapat direproduksi dalam pengujian widget. Namun, keuntungan ini memiliki konsekuensi: widget yang terlalu besar menjadi sulit diuji, sehingga komponen dipecah sesuai tanggung jawabnya.

Dart sebagai bahasa dengan tipe statis membantu mendeteksi kesalahan sebelum aplikasi dijalankan. Analisis statik yang dijalankan pada setiap tahap bukan pengganti pengujian, tetapi pelengkap yang menangkap ketidaksesuaian tipe dan referensi yang tidak terpakai. Kombinasi analisis statik, pengujian unit, dan pengujian widget memberi tiga lapis pemeriksaan dengan biaya yang berbeda; analisis paling murah, pengujian unit menengah, dan pengujian runtime paling mahal. Urutan ini dipakai agar cacat sederhana ditemukan sebelum pengujian yang lebih berat.

Keterbatasan Flutter juga perlu dinyatakan. Fitur yang bergantung pada kemampuan asli perangkat, seperti izin lokasi dan penyimpanan berkas, memerlukan plugin dan pengujian pada emulator atau perangkat. Dokumentasi resmi menjadi rujukan untuk memastikan perilaku izin sesuai dengan versi Android yang dipakai. Dengan demikian, pemilihan Flutter tidak dijadikan alasan untuk mengabaikan pengujian runtime; justru pengujian runtime menjadi pelengkap yang wajib.

### 2.6 Drift dan SQLite untuk Penyimpanan Lokal

Drift adalah pustaka pemetaan objek-relasional untuk Dart dan Flutter yang bekerja di atas SQLite serta menyediakan pengetikan statis, migrasi, dan transaksi (Binder, n.d.). SQLite dipilih karena tersedia pada perangkat Android dan tidak memerlukan server terpisah. Drift dipakai untuk menyimpan katalog destinasi, metadata sinkronisasi, profil pengguna, preferensi, itinerary, dan masukan lokal.

Transaksi menjadi penting ketika konten hasil sinkronisasi menggantikan katalog lama. Penggantian dilakukan dalam satu transaksi agar pembacaan aplikasi tidak pernah melihat kondisi setengah diperbarui. Strategi migrasi juga dinyatakan eksplisit: perubahan skema dicatat dengan nomor versi dan langkah naik atau turun yang ditentukan, sehingga pembaruan aplikasi tidak merusak data lokal pengguna.

Ringkasan kelompok data yang disimpan ditampilkan pada Tabel 2.4. Tabel ini tidak memuat nilai konfigurasi, kredensial, atau koordinat destinasi nyata; yang ditampilkan hanya peran setiap kelompok dalam arsitektur. Pemisahan kelompok membantu menjelaskan mengapa penghapusan data pribadi tidak menghapus katalog publik: keduanya berada dalam domain yang berbeda.

**Tabel 2.4 Kelompok data lokal dan perannya**

| Kelompok data | Isi utama | Peran dalam produk | Perlakuan saat hapus data pribadi |
|---|---|---|---|
| Katalog destinasi | Nama, kategori, atribut, sumber, verifikasi | Sumber baca untuk rekomendasi dan detail | Dipertahankan sebagai konten publik |
| Edge perjalanan | Pasangan destinasi, moda, estimasi, sumber | Input estimasi waktu tempuh | Dipertahankan |
| Profil dan preferensi | Nama tampilan, minat, durasi, tempo, moda | Personalisasi lokal | Dihapus atau dikembalikan ke nilai awal |
| Itinerary dan item | Jadwal harian dan destinasi terkunci | Luaran penyusun jadwal | Dihapus |
| Masukan pengguna | Simpan, suka, lapor data usang | Bahan peninjauan lanjutan | Dihapus |
| Metadata sinkronisasi | Penanda pembaruan, status, catatan consent | Pengelolaan pembaruan dan persetujuan | Consent dipertahankan; status disesuaikan |

Tabel 2.4 memperlihatkan bahwa katalog dan edge diperlakukan sebagai konten publik, sedangkan profil, preferensi, itinerary, dan masukan merupakan data pribadi. Catatan consent tetap dipertahankan karena merupakan bukti bahwa pengguna pernah menyetujui kebijakan pada versi tertentu. Menghapus catatan tersebut justru dapat menghilangkan jejak persetujuan, sehingga tombol hapus data pribadi tidak menyentuhnya.

Migrasi skema perlu dibedakan dari pembaruan konten. Migrasi mengubah struktur tabel, sedangkan pembaruan konten mengubah baris dalam struktur yang sudah ada. Pada produk ini, perubahan F-10 menyimpan catatan persetujuan pada tabel metadata yang telah tersedia, sehingga tidak memerlukan migrasi baru. Keputusan ini mengurangi risiko pada data pengguna dan menjadi contoh bahwa penambahan fitur tidak selalu harus disertai perubahan skema.

Pemilihan SQLite juga membawa batasan. Basis data berjalan pada satu perangkat dan tidak menyediakan sinkronisasi bawaan antarperangkat. Pada cakupan ini, batasan tersebut justru sesuai karena produk tidak menjanjikan pertukaran data antarperangkat. Apabila cakupan diperluas, batasan ini harus ditinjau kembali dan dicatat sebagai keputusan arsitektur baru, bukan dianggap sebagai kekurangan yang tersembunyi.

### 2.7 Supabase, PostgREST, dan Row-Level Security

Supabase menyediakan basis data PostgreSQL beserta REST API yang dihasilkan secara otomatis melalui PostgREST. Dokumentasi resminya menjelaskan penggunaan kunci publik untuk akses yang diizinkan dan penerapan kebijakan row-level security untuk membatasi baris mana yang dapat dibaca atau ditulis (Supabase, n.d.). Pada produk ini, klien Android menggunakan kunci publik yang dibatasi kebijakan tersebut untuk membaca konten destinasi yang dipublikasikan.

Sinkronisasi memakai penanda waktu pembaruan sehingga hanya baris yang berubah yang ditarik. Permintaan bersifat idempoten dan dibatasi jumlah percobaannya. Ketika permintaan gagal, antarmuka menampilkan status yang aman dan katalog lokal tetap dipakai. Kredensial lingkungan staging tidak disimpan di repositori dan tidak pernah ditampilkan dalam dokumentasi.

Keadaan sinkronisasi yang ditampilkan kepada pengguna diringkas pada Tabel 2.5. Tabel ini memakai bahasa antarmuka yang aman, bukan kode kesalahan mentah. Pemilihan bahasa ini penting karena pengguna tidak memerlukan detail protokol; ia perlu mengetahui apakah data yang sedang dibaca berasal dari salinan lokal dan apakah pembaruan terakhir berhasil.

**Tabel 2.5 Keadaan sinkronisasi dan penyampaiannya**

| Keadaan internal | Penyampaian pada antarmuka | Perlakuan data lokal |
|---|---|---|
| Belum pernah diperbarui | Menampilkan katalog lokal dengan catatan sumber | Dipakai sebagaimana adanya |
| Pembaruan berlangsung | Menampilkan indikator ringan tanpa memblokir | Tetap dapat dibaca |
| Pembaruan berhasil | Menampilkan waktu pembaruan terakhir | Salinan lokal diganti dalam transaksi |
| Pembaruan gagal sementara | Menampilkan pesan aman dan tombol coba lagi | Salinan lokal tetap dipakai |
| Koneksi tidak tersedia | Menampilkan status offline | Fitur utama tetap berfungsi |

Idempotensi permintaan berarti mengulang permintaan yang sama tidak menghasilkan efek ganda. Pada produk ini, pembaruan ditentukan oleh penanda waktu, sehingga pengulangan tidak menimpa data lokal dengan nilai yang lebih lama. Kebijakan ini juga membatasi dampak retry: apabila jaringan gagal setelah server menerima permintaan, percobaan berikutnya tidak merusak keadaan lokal.

Pembatasan jumlah percobaan dan backoff dipakai untuk menghindari permintaan berulang yang membebani jaringan dan perangkat. Backoff berarti jeda antarpercobaan diperpanjang secara bertahap. Pada cakupan ini, backoff dibatasi dan tetap disertai opsi retry manual agar pengguna tidak bergantung pada mekanisme otomatis yang tidak terlihat. Retry manual juga berfungsi sebagai bukti bahwa sistem tidak menutup kegagalan secara diam-diam.

Penggunaan kunci publik dan kebijakan row-level security menempatkan batas keamanan di server. Klien tidak menyimpan kunci administratif dan tidak memiliki jalur untuk menulis data pribadi. Audit kode pada tahap pengujian memeriksa bahwa tidak ada pola kunci rahasia, token, atau URL proyek nyata yang tertanam pada berkas teks repositori. Pemeriksaan ini tidak menggantikan pengelolaan kredensial yang benar, tetapi mencegah kebocoran sederhana yang sering terjadi pada prototipe.

### 2.8 Riverpod untuk State dan Injeksi Dependensi

Riverpod adalah pustaka manajemen state dan injeksi dependensi untuk Flutter yang memisahkan penyedia nilai dari pohon widget (Riverpod, n.d.). Dengan pendekatan ini, logika seperti mesin rekomendasi, status sinkronisasi, dan pembacaan basis data dapat diuji secara langsung melalui penyedia yang disuntikkan, tanpa memompa seluruh antarmuka.

Pada produk ini, Riverpod dipakai untuk menyediakan konfigurasi aplikasi, basis data, repositori, katalog destinasi, dan status sinkronisasi. Ketika pengujian memerlukan keadaan gagal, penyedia dapat diganti dengan implementasi uji. Hal ini mendukung kebutuhan nonfungsional tentang keterpeliharaan dan memungkinkan pengujian skenario kegagalan yang sulit direproduksi di perangkat nyata.

Pemisahan penyedia dari widget membawa konsekuensi pada pengujian. Widget dapat memompa penyedia tiruan yang mengembalikan daftar kosong, daftar dengan data demo, atau kondisi gagal. Dengan demikian, tampilan kegagalan dapat diuji tanpa mematikan jaringan sungguhan. Hal ini tidak berarti pengujian runtime tidak diperlukan; pengujian widget memeriksa tampilan, sedangkan pengujian runtime memeriksa interaksi dengan sistem operasi dan perangkat.

State yang disimpan pada penyedia dibedakan menjadi state turunan dan state persisten. State turunan, misalnya hasil rekomendasi, dapat dihitung ulang dari katalog dan preferensi. State persisten, misalnya profil, preferensi, dan catatan persetujuan, harus disimpan ke basis data. Pemisahan ini mencegah data penting hanya berada di memori. Pada proses yang dimatikan sistem, state turunan boleh hilang dan dihitung ulang, sedangkan state persisten harus kembali setelah aplikasi dibuka.

Restorasi antarmuka juga merupakan bagian dari pengelolaan state. Indeks tab yang dipilih dapat disimpan melalui mekanisme restorasi Flutter, tetapi draf parameter yang belum disimpan tidak dipulihkan secara otomatis. Batasan ini dinyatakan terbuka agar tidak menimbulkan kesan bahwa seluruh keadaan aplikasi selalu kembali setelah proses dimatikan. Pin yang terkunci setelah proses dimatikan juga merupakan perilaku yang disengaja, bukan cacat; hal ini menjaga perlindungan antarmuka tetap berlaku.

Terakhir, penggunaan injeksi dependensi memudahkan audit kebijakan privasi. Penyedia persetujuan dapat diganti dalam pengujian untuk memastikan dialog tidak muncul ketika pengguna sudah menyetujui, dan untuk memastikan tombol "Nanti" tidak menulis catatan. Keduanya merupakan perilaku yang diuji secara otomatis. Tanpa injeksi dependensi, pengujian tersebut harus bergantung pada basis data nyata dan menjadi lebih rapuh.

### 2.9 Rekomendasi Berbasis Konten dan Aturan

Rekomendasi berbasis konten menilai kesesuaian item dengan preferensi pengguna berdasarkan atribut item, sedangkan pendekatan berbasis aturan memakai ketentuan eksplisit untuk memfilter atau menyesuaikan hasil. Kombinasi keduanya sesuai untuk kondisi tanpa data historis pengguna, karena tidak memerlukan preferensi pengguna lain sebagai masukan.

Pada produk ini, skor rekomendasi dinyatakan sebagai penjumlahan terbobot dari lima komponen: kesesuaian minat sebesar 0,35; kelayakan waktu sebesar 0,20; kesesuaian waktu tempuh sebesar 0,20; status akses sebesar 0,15; dan masukan pengguna sebesar 0,10. Destinasi dengan koordinat tidak valid atau berstatus ditutup tidak masuk peringkat. Apabila pengguna belum memilih minat, skor minat ditetapkan netral, bukan nol, agar hasil tidak secara tidak adil menyingkirkan semua destinasi. Setiap komponen memiliki nilai yang dapat dibaca dan diterjemahkan menjadi alasan singkat, sehingga pengguna dapat memahami peringkat yang ditampilkan.

Bobot dan terjemahan alasannya dirangkum pada Tabel 2.6. Bobot merupakan konstanta rancangan yang dapat diubah pada iterasi berikutnya, tetapi setiap perubahan harus diuji kembali terhadap skenario yang sama. Alasan tidak dihasilkan bebas, melainkan dipilih dari komponen dengan kontribusi tertinggi atau dari aturan penyaringan yang memang aktif. Dengan demikian, alasan dapat ditelusuri kembali ke data dan ke rumus.

**Tabel 2.6 Komponen skor rekomendasi dan alasan terkait**

| Komponen | Bobot | Makna penilaian | Contoh alasan yang ditampilkan |
|---|---|---|---|
| Kesesuaian minat | 0,35 | Kecocokan tag destinasi dengan preferensi | "Sesuai minat yang dipilih" |
| Kelayakan waktu | 0,20 | Kecocokan jam aktif dengan jadwal pengguna | "Masuk dalam jam kunjungan" |
| Waktu tempuh | 0,20 | Kedekatan relatif dari titik awal | "Relatif dekat dari titik awal" |
| Status akses | 0,15 | Keterbukaan akses sesuai catatan verifikasi | "Status akses tercatat terbuka" |
| Masukan pengguna | 0,10 | Sinyal simpan atau suka dari data lokal | "Pernah disimpan pengguna" |

Sebagai ilustrasi perhitungan, dua entri rekaan dengan nama umum "Destinasi A" dan "Destinasi B" diberi nilai komponen sebagai berikut. Destinasi A memperoleh 0,8 untuk minat, 0,6 untuk waktu, 0,7 untuk tempuh, 1,0 untuk akses, dan 0,5 untuk masukan, sehingga skor terbobotnya adalah 0,74. Destinasi B memperoleh 0,6; 0,9; 0,4; 1,0; dan 0,0, sehingga skornya 0,62. Keduanya tidak merujuk pada tempat nyata; angka-angka ini hanya memperlihatkan bahwa perubahan satu komponen dapat mengubah peringkat. Alasan untuk A lebih mungkin bersumber dari minat, sedangkan alasan untuk B lebih mungkin bersumber dari kelayakan waktu. Ilustrasi ini tidak dimaksudkan sebagai hasil evaluasi.

Beberapa aturan penyaringan diterapkan sebelum skor dihitung. Destinasi berstatus ditutup dikeluarkan. Destinasi tanpa koordinat valid tidak dapat masuk peringkat karena tidak dapat dipetakan dan tidak dapat dihitung jaraknya. Apabila seluruh kandidat tersaring, antarmuka menampilkan pesan bahwa tidak ada hasil yang memenuhi kondisi, bukan menampilkan daftar kosong tanpa penjelasan. Aturan ini menjaga agar rekomendasi tidak memberikan kesan bahwa sistem gagal tanpa alasan.

Nilai netral pada kondisi tanpa preferensi perlu dibedakan dari nilai nol. Jika skor minat ditetapkan nol, semua destinasi kehilangan kontribusi terbesar dan peringkat ditentukan terutama oleh komponen lain. Hal ini biasanya tidak sesuai dengan kebutuhan pengguna baru yang belum sempat memilih minat. Nilai netral memberi setiap destinasi perlakuan awal yang sama pada komponen tersebut, sehingga komponen lain tetap dapat membedakan hasil tanpa menghukum pengguna karena belum mengisi preferensi.

Keterbatasan pendekatan ini juga perlu dinyatakan. Karena tidak menggunakan data historis, sistem tidak mempelajari preferensi dari perilaku pengguna lain. Karena bobot ditetapkan manual, sistem tidak dapat menyesuaikan diri otomatis terhadap perubahan musim atau kondisi lapangan tanpa pembaruan data. Keduanya merupakan konsekuensi dari keputusan pada tahap awal. Evaluasi pada Bab III dirancang untuk menguji konsistensi perilaku ini, bukan untuk membuktikan bahwa pendekatan lebih unggul daripada metode lain secara umum.

### 2.10 Penyusunan Itinerary dan Estimasi Waktu Tempuh

Penyusun itinerary mengubah kandidat destinasi menjadi jadwal harian. Algoritma greedy insertion memilih kandidat dengan skor tertinggi yang masih layak pada slot waktu yang tersedia, kemudian melakukan perbaikan lokal dengan pertukaran atau penyisipan ulang untuk menurunkan total waktu tempuh. Kendala yang dipertimbangkan meliputi jam buka, durasi kunjungan, jumlah maksimal kunjungan per hari, jeda istirahat, titik awal dan akhir, serta destinasi yang dikunci pengguna.

Estimasi waktu tempuh mengutamakan data edge perjalanan yang terverifikasi. Apabila tidak tersedia, estimasi dihitung dari jarak great-circle menggunakan rumus haversine dibagi kecepatan moda, dengan batas minimum agar estimasi tidak menjadi tidak masuk akal. Baseline evaluasi memakai urutan terdekat-first dan urutan acak deterministik, sehingga perbaikan yang dihasilkan algoritma dapat dibandingkan secara objektif.

Kendala yang dipakai dalam penyusunan jadwal dirangkum pada Tabel 2.7. Setiap kendala memiliki akibat yang jelas apabila dilanggar, sehingga dapat dijadikan dasar kasus uji. Misalnya, pelanggaran jam aktif menghasilkan kunjungan di luar waktu yang tercatat, sedangkan pelanggaran item terkunci mengabaikan pilihan pengguna yang telah dinyatakan.

**Tabel 2.7 Kendala penyusunan itinerary**

| Kendala | Penjelasan operasional | Akibat bila dilanggar |
|---|---|---|
| Jam aktif | Kunjungan harus berada di dalam rentang jam buka yang tercatat | Jadwal tidak dapat dilaksanakan |
| Durasi kunjungan | Setiap destinasi memerlukan waktu minimal yang ditetapkan | Jadwal terlalu padat |
| Batas stop harian | Jumlah kunjungan per hari dibatasi | Pengguna kelelahan atau jadwal tidak realistis |
| Item terkunci | Destinasi yang ditandai pengguna harus tetap ada | Preferensi pengguna diabaikan |
| Titik awal dan akhir | Jadwal dimulai dan diakhiri pada titik yang ditentukan | Rangkaian perjalanan tidak konsisten |
| Jeda istirahat | Selang antarkunjungan memperhitungkan jeda | Waktu tempuh menjadi tidak realistis |

Sebagai ilustrasi, tiga entri rekaan "A", "B", dan "C" diberi jam aktif dan durasi yang berbeda. Jika pengguna memulai pukul 09.00 dan menandai B sebagai item terkunci, algoritma tidak boleh menempatkan A pada slot yang membuat B terlewat dari jam aktifnya. Perbaikan lokal dapat mempertukarkan A dan C untuk menurunkan total estimasi tempuh, tetapi tidak boleh memindahkan B keluar dari jadwal. Ilustrasi ini memakai nama umum dan tidak menunjukkan koordinat atau jam buka tempat nyata.

Greedy insertion bekerja dengan memilih kandidat berperingkat tertinggi yang masih layak pada slot yang tersedia. Kelayakan dihitung dari jam aktif, durasi, jeda, dan batas stop. Setelah jadwal terbentuk, perbaikan lokal mencoba penyisipan ulang atau pertukaran untuk menurunkan total waktu tempuh. Perbaikan diterima hanya apabila kendala tetap terpenuhi. Dengan demikian, efisiensi tidak pernah mengorbankan validitas.

Baseline perbandingan dipilih sederhana agar dapat direproduksi. Urutan terdekat-first mengurutkan kandidat dari jarak ke titik awal tanpa memeriksa jam aktif. Urutan acak deterministik memakai seed tetap agar dapat diulang. Kedua baseline tidak dimaksudkan sebagai produk pesaing, melainkan sebagai pembanding internal untuk melihat apakah algoritma membawa perubahan yang terukur. Hasil perbandingan tetap dinyatakan sebagai bukti internal pada cakupan skenario yang diuji.

Estimasi berbasis haversine digunakan hanya ketika data edge tidak tersedia. Rumus ini menghitung jarak pada permukaan bola berdasarkan koordinat, lalu membaginya dengan kecepatan moda yang diasumsikan. Karena kecepatan merupakan asumsi, hasilnya diberi batas minimum dan tidak dinyatakan sebagai waktu tempuh lapangan. Pada tampilan, estimasi diberi penanda bahwa nilainya berasal dari perkiraan, bukan pengukuran. Hal ini penting agar pengguna tidak mengira aplikasi memiliki data jalan yang sebenarnya tidak dimiliki.

### 2.11 Peta Offline, Global Positioning System, dan Waypoint

Peta pada produk ini memakai pustaka peta berbasis ubin yang dapat menampilkan data dari OpenStreetMap. Unduhan region dan pengelolaan cache ubin memakai pustaka pendukung yang terdokumentasi secara terbuka (flutter_map contributors, n.d.; Flutter Map Tile Caching contributors, n.d.). Akses kepada lokasi perangkat memerlukan izin yang diminta saat runtime sesuai praktik Android (Android Developers, n.d.-a).

Produk menyajikan posisi pengguna marker waypoint, jarak, dan bearing ke titik berikutnya. Pendekatan ini dipilih karena penyediaan navigasi belokan-demi-belokan memerlukan data jaringan jalan dan mesin perutean yang tidak termasuk cakupan. Dengan demikian, antarmuka menyatakan keterbatasan kemampuan secara terbuka, bukan menampilkan instruksi yang tidak dapat dijamin keakuratannya.

Pengelolaan izin lokasi mengikuti prinsip permintaan saat fitur digunakan, bukan saat aplikasi pertama dibuka. Hal ini mengurangi kejutan bagi pengguna dan menjaga dialog privasi tidak bercampur dengan izin sistem. Keadaan izin dan respons aplikasi dirangkum pada Tabel 2.8.

**Tabel 2.8 Keadaan izin lokasi dan respons aplikasi**

| Keadaan izin | Respons aplikasi | Perlakuan pada peta |
|---|---|---|
| Belum diminta | Izin diminta ketika tombol lokasi ditekan | Peta tetap menampilkan waypoint tersimpan |
| Diberikan saat penggunaan | Posisi pengguna ditampilkan | Marker dan bearing diperbarui |
| Ditolak | Pesan aman ditampilkan | Pengguna tetap dapat melihat peta dan waypoint |
| Ditolak permanen | Pesan mengarahkan ke pengaturan sistem | Fitur posisi tidak dipaksakan |

Waypoint berbeda dengan rute. Waypoint hanya menunjukkan titik tujuan yang perlu dicapai pengguna, disertai jarak dan arah umum. Bearing dihitung dari posisi pengguna ke titik tersebut, sehingga nilainya berubah ketika pengguna bergerak. Aplikasi tidak menyimpan riwayat pergerakan pengguna sebagai data perjalanan dan tidak mengirim posisi ke server. Pernyataan ini sejalan dengan kebijakan privasi bahwa lokasi dipakai secara lokal untuk menampilkan arah.

Unduhan peta dibatasi oleh wilayah yang dihitung dari destinasi aktif dan batas jumlah ubin. Pembatasan ini mencegah unduhan berjalan tanpa henti pada perangkat dengan penyimpanan terbatas. Label tombol unduhan dihasilkan dari jumlah destinasi yang memiliki lokasi valid dan batas ubin yang sama dengan batas pada layanan cache. Keselarasan ini mencegah tampilan menyebut angka yang berbeda dari batas sebenarnya, masalah yang ditemukan pada tahap perbaikan sebelumnya.

Keterbatasan peta offline juga dinyatakan. Ubin yang tersedia hanya mencakup region yang diunduh; apabila pengguna berada di luar region, peta dapat kosong. Aplikasi tidak menyembunyikan kondisi ini dengan menampilkan peta daring tanpa pemberitahuan. Pengguna diberi informasi bahwa unduhan awal diperlukan sebelum peta dapat dipakai tanpa jaringan. Hal ini menghubungkan kebutuhan FR-06 dengan NFR-01 tentang offline-first.

### 2.12 Perancangan Antarmuka dan Aksesibilitas

Sistem Desain Material 3 menjadi rujukan untuk komponen, hierarki visual, dan pola interaksi Android (Google, n.d.-b). Pedoman aksesibilitas Flutter menekankan penggunaan label semantics, dukungan pembaca layar, dan pengujian dengan ukuran teks sistem (Google, n.d.-c). Pada produk ini, warna memiliki peran fungsional dan tetap memenuhi rasio kontras yang ditetapkan; status tidak hanya dibedakan oleh warna, tetapi juga oleh teks dan ikon.

Karakter antarmuka dirancang sebagai peta lapangan yang informatif, bukan dasbor statistik generik. Efek visual dibatasi pada panel fungsional dan dimatikan ketika pengguna mengaktifkan pengaturan pengurangan animasi atau memperbesar teks melebihi batas tertentu. Hal ini menjaga keterbacaan dan kinerja pada perangkat dengan koneksi dan sumber daya terbatas.

Penerapan prinsip aksesibilitas dirangkum pada Tabel 2.9. Prinsip ini tidak ditambahkan setelah antarmuka selesai, melainkan menjadi kriteria sejak perancangan komponen. Label pembaca layar tidak hanya dipasang pada tombol, tetapi juga pada bagian yang menyampaikan status, seperti hasil rekomendasi dan keadaan sinkronisasi.

**Tabel 2.9 Prinsip aksesibilitas dan penerapannya**

| Prinsip | Penerapan pada produk | Cara pemeriksaan |
|---|---|---|
| Label yang jelas | Setiap tombol dan status utama memiliki label semantics | Tes Semantics dan runtime TalkBack |
| Kontras memadai | Warna status memenuhi ambang kontras yang ditetapkan | Tes kontras warna |
| Teks dapat diperbesar | Tata letak tetap terbaca pada ukuran teks sistem besar | Pengujian dengan font scale besar |
| Status tidak hanya warna | Status disertai teks atau ikon | Tinjauan widget dan UI dump |
| Efek dapat dikurangi | Animasi dimatikan sesuai pengaturan | Tes kendali efek visual |
| Target sentuh cukup | Tombol utama memiliki area sentuh yang memadai | Tinjauan tata letak |

Keputusan mematikan efek visual pada ukuran teks tertentu merupakan bentuk pengendalian mutu. Efek yang berlebihan dapat mengganggu pembaca layar dan memperberat render pada perangkat dengan sumber daya terbatas. Dengan membatasi efek pada panel fungsional, produk tetap memiliki karakter visual tanpa mengorbankan keterbacaan. Hal ini sejalan dengan pedoman aksesibilitas Flutter yang menekankan dukungan pembaca layar dan pengujian dengan ukuran teks sistem (Google, n.d.-c).

Empat tab utama dipilih untuk menjaga beban kognitif tetap rendah. Jelajah memuat katalog dan rekomendasi, Rencana memuat itinerary, Peta memuat panduan lapangan, dan Profil memuat preferensi serta kebijakan privasi. Rekomendasi tidak dijadikan tab kelima karena ia merupakan mode dari Jelajah. Keputusan ini mengurangi jumlah pilihan yang harus diproses pengguna baru dan menyederhanakan restorasi tab setelah proses aplikasi dimatikan.

Alur privasi juga menjadi bagian dari antarmuka. Dialog pertama kali menyediakan pilihan "Nanti" dan "Setuju"; pilihan "Nanti" tidak menyimpan catatan persetujuan. Kebijakan dapat dibaca kembali dari Profil, sehingga pengguna tidak perlu menunggu dialog muncul untuk mengetahui praktik aplikasi. Tombol hapus data pribadi disertai konfirmasi untuk mencegah penghapusan tidak sengaja. Seluruh alur ini dibahas sebagai bagian dari perancangan antarmuka karena dampaknya langsung pada kepercayaan pengguna.

### 2.13 Pengujian, Keamanan Rilis, dan Observabilitas Lokal

Pengujian perangkat lunak mencakup pengujian unit, integrasi, antarmuka, dan penerimaan yang bertujuan menemukan cacat serta memberikan keyakinan bahwa sistem memenuhi kebutuhan (Sommerville, 2016). Pada produk ini, pengujian otomatis dijalankan melalui kerangka pengujian Flutter, dilengkapi analisis statik, pemeriksaan format, dan audit kode untuk memastikan tidak ada secret yang tertanam di repositori.

Penandatanganan APK rilis mengikuti mekanisme resmi Android, dengan kredensial yang disuntikkan melalui variabel lingkungan atau secret repository dan tidak dicetak pada log (Android Developers, n.d.-b). Observabilitas dibatasi pada logger lokal yang menyimpan ringkasan kejadian dalam memori dan menyamarkan pola sensitif sebelum ditulis ke log perangkat. Tidak ada layanan pelaporan kerusakan eksternal pada cakupan ini. Kebijakan privasi versi 1.0 disusun untuk menggambarkan praktik tersebut, dan persetujuan pengguna dicatat per versi pada penyimpanan lokal; tidak ada pengumpulan data di luar perangkat yang memerlukan izin tambahan.

Jenis pengujian yang dipakai dan tujuannya dirangkum pada Tabel 2.10. Tabel ini membedakan pengujian yang dijalankan otomatis, pengujian yang memerlukan perangkat, dan pemeriksaan yang bersifat dokumenter. Pembedaan ini mencegah klaim bahwa seluruh pengujian memiliki tingkat bukti yang sama.

**Tabel 2.10 Jenis pengujian dan tujuannya**

| Jenis | Objek | Tujuan utama | Bukti yang dihasilkan |
|---|---|---|---|
| Unit | Logika domain dan repositori | Memeriksa aturan, skor, kendala, dan transaksi | Hasil `flutter test` |
| Widget | Komponen dan alur antarmuka | Memeriksa tampilan, semantics, dan perilaku status | Tes widget dan golden |
| Statik | Kode sumber dan berkas teks | Menemukan masalah tipe, format, dan secret tertanam | `flutter analyze`, `dart format`, audit |
| Integrasi | Sinkronisasi dan basis data | Memeriksa alur baca, transaksi, dan pembaruan | Log staging dan basis data uji |
| Runtime | APK pada emulator atau perangkat | Memeriksa pemasangan, tab, izin, dan log perangkat | UI dump, log aman, tangkapan layar |
| Dokumenter | SRS, PRD, RTM, ADR | Memeriksa konsistensi janji dan bukti | Matriks penelusuran dan catatan validasi |

Audit secret tidak hanya mencari pola kata sandi, tetapi juga URL proyek nyata, token, dan kunci yang tidak sengaja tertulis pada berkas teks. Pemeriksaan ini dijalankan pada naskah, dokumentasi, dan berkas pembangun proposal. Hasil audit tidak mencetak nilai yang ditemukan, melainkan hanya jumlah kemunculan, agar informasi sensitif tidak tersebar melalui log. Pendekatan ini sederhana, tetapi efektif untuk mencegah kebocoran yang paling umum pada proyek prototipe.

Observabilitas lokal dipakai untuk memahami kegagalan tanpa mengirim data ke pihak ketiga. Logger menyamarkan pola sensitif sebelum menulis ke log perangkat, sehingga catatan runtime dapat dibagikan sebagai bukti setelah disanitasi. Tidak ada layanan analitik, notifikasi push, atau pelaporan kerusakan eksternal. Keputusan ini mengurangi cakupan pengumpulan data dan disampaikan secara terbuka pada kebijakan privasi versi 1.0.

Penandatanganan rilis dan pengelolaan kredensial juga menjadi bagian dari pengujian. Konfigurasi rilis membaca nilai dari variabel lingkungan; apabila nilai tidak tersedia, build gagal lebih awal. Fail-fast ini disengaja agar aplikasi tidak terbit dengan tanda tangan yang tidak jelas. Build rilis yang digunakan sebagai bukti pada proposal adalah artefak yang dibuat pada tahap validasi sebelumnya; build debug terbaru dipakai untuk memeriksa perubahan kode setelahnya. Pembedaan artefak ini dicatat agar bukti tidak tertukar.

### 2.14 Ringkasan Posisi Tinjauan Pustaka

Rujukan-rujukan di atas membentuk dasar pengembangan yang koheren. Rekayasa kebutuhan dan SDLC memberi struktur proses; Flutter, Dart, Drift, Supabase, dan Riverpod memberi fondasi teknis; algoritma rekomendasi dan itinerary memberi kemampuan komputasi; peta offline serta aksesibilitas memastikan produk dapat dipakai pada konteks lapangan; dan praktik pengujian serta keamanan rilis memberi cara untuk menilai hasil secara objektif. Bab III menjelaskan bagaimana teori dan teknologi tersebut diterapkan dalam tahapan pengembangan yang runut.

Matriks ringkas pada Tabel 2.11 menghubungkan landasan dengan keputusan dan bukti yang diharapkan. Matriks ini bukan daftar hasil akhir, melainkan alat baca untuk memeriksa bahwa tidak ada keputusan teknis yang muncul tanpa dasar. Apabila suatu keputusan tidak memiliki landasan yang jelas, keputusan tersebut perlu dijelaskan sebagai keputusan rancangan yang diuji, bukan dianggap sebagai keharusan teknis.

**Tabel 2.11 Pemetaan landasan, keputusan, dan bukti**

| Landasan | Keputusan pengembangan | Bukti yang diharapkan |
|---|---|---|
| SDLC dan prototipe | Delapan tahap dengan iterasi pada keputusan teknis | Tabel 3.2 dan catatan iterasi |
| Rekayasa kebutuhan | FR/NFR beserta kriteria penerimaan | Tabel 2.2 dan matriks penelusuran |
| Arsitektur offline-first | Drift sebagai sumber baca utama | Pengujian tanpa jaringan |
| Flutter dan Dart | Logika domain murni dipisahkan dari widget | Tes unit tanpa emulator |
| Drift dan SQLite | Transaksi dan migrasi tercatat | Tes basis data dan riwayat skema |
| Supabase dan RLS | Baca publik tanpa penulisan data pribadi | Log staging dan audit |
| Riverpod | Penyedia dapat diganti saat uji | Tes alur gagal dan consent |
| Rekomendasi dan itinerary | Bobot eksplisit dan kendala jadwal | Tes skenario dan perbandingan baseline |
| Peta dan aksesibilitas | Waypoint, izin on-demand, label semantics | UI dump, tes kontras, tes teks besar |
| Pengujian dan keamanan rilis | Audit secret, signing via lingkungan, logger lokal | Hasil statik, build, dan log aman |

Tabel 2.11 merangkum bahwa tinjauan pustaka tidak berdiri sendiri. Setiap landasan memiliki jejak ke dalam rancangan dan jejak ke dalam bukti. Dengan demikian, pembaca dapat mengikuti rantai dari teori ke keputusan, dari keputusan ke kode, dan dari kode ke pengujian. Rantai yang sama akan dipakai kembali pada Bab III ketika prosedur dijelaskan lebih teknis, dan pada Bab V ketika kelebihan serta kekurangan dirangkum.

### 2.15 Penilaian Relevansi dan Anotasi Manual sebagai Landasan Evaluasi

Evaluasi rekomendasi memerlukan acuan yang tidak berasal dari mesin yang dinilai. Tanpa acuan semacam itu, konsistensi alasan hanya membuktikan keteraturan internal, bukan kesesuaian dengan kebutuhan pengguna. Acuan tersebut disusun melalui anotasi manual, yaitu penilaian yang dilakukan oleh pihak yang tidak melihat skor atau peringkat hasil algoritma. Prinsip ini tidak mengharuskan jumlah penilai tetap; jumlah dan cakupan item ditentukan dari beban kerja, risiko, serta kebutuhan analisis pada tahap evaluasi.

Dalam produk ini, anotasi manual dipakai untuk dua tujuan yang berbeda. Tujuan pertama adalah verifikasi metadata destinasi, yang menentukan apakah suatu entri layak masuk katalog aktif. Tujuan kedua adalah penyusunan daftar relevan pada setiap skenario preferensi, yang dipakai sebagai pembanding hasil rekomendasi. Keduanya tidak sama dengan penilaian kebergunaan pengguna. Anotasi menilai data dan kesesuaiannya dengan skenario, sedangkan penilaian kebergunaan menilai pengalaman pengguna saat memakai produk. Pemisahan ini menghindari campuran antara kebenaran informasi dan kenyamanan antarmuka.

Pembedaan ketiga jenis penilaian dirangkum pada Tabel 2.12. Kolom "Yang tidak dapat diklaim" sengaja disertakan untuk membatasi tafsir. Misalnya, daftar relevan yang disusun verifikator bukan merupakan opini pengguna, sehingga tidak boleh dipakai untuk mengklaim kebergunaan. Sebaliknya, skor kebergunaan bukan merupakan bukti bahwa koordinat atau jam buka destinasi benar.

**Tabel 2.12 Pembedaan jenis penilaian dalam evaluasi**

| Jenis penilaian | Objek | Pelaku | Keluaran | Yang tidak dapat diklaim |
|---|---|---|---|---|
| Anotasi verifikasi data | Metadata destinasi dan sumbernya | Verifikator lokal | Status verifikasi per atribut | Bukan bukti lapangan tanpa sumber yang tercatat |
| Anotasi relevansi | Pasangan skenario preferensi dan destinasi | Verifikator buta terhadap skor mesin | Daftar relevan per skenario | Bukan penilaian pengguna tentang produk |
| Penilaian kebergunaan | Pengalaman menyelesaikan tugas | Partisipan dengan anonimisasi | Skor SUS dan catatan tugas | Bukan pembuktian kebenaran data destinasi |

Anotasi yang baik memerlukan buku kode, bukan sekadar daftar label. Buku kode menjelaskan arti setiap kategori, aturan ketika suatu nilai tidak tersedia, dan contoh kasus tepi. Tanpa aturan tersebut, dua penilai dapat menggunakan label yang sama untuk makna yang berbeda. Prosedur lengkapnya dirinci pada Bab III, termasuk pilot, penugasan buta, pengendalian mutu, analisis kesepakatan, dan adjudikasi. Seluruh prosedur pada tahap proposal masih berupa rancangan; tidak ada skor kesepakatan atau jumlah penilai final yang dinyatakan sebagai hasil.

Beberapa keterbatasan tinjauan juga perlu dinyatakan. Landasan yang dipakai terutama berupa buku teks dan dokumentasi resmi, sehingga tidak menyajikan perbandingan luas dengan literatur ilmiah tentang rekomendasi pariwisata. Hal ini disengaja karena fokus tugas akhir adalah produk yang dapat diuji, bukan tinjauan sistematik. Apabila pengembangan lanjutan menuntut perbandingan metode yang lebih luas, tinjauan perlu diperluas dengan sumber yang diverifikasi dan dicantumkan pada daftar pustaka yang diperbarui.

---

## BAB III. METODE PENGEMBANGAN PRODUK

Bab ini menjelaskan cara pengembangan produk dilakukan, mulai dari pendekatan dan tahapan kerja, instrumen pengumpulan data, alat yang dipakai, waktu dan lokasi, penentuan sampel data, teknik pengumpulan dan analisis, strategi pengujian, hingga aspek etika. Uraian disusun runut agar pembaca dapat menelusuri keputusan yang diambil dan membedakan hasil yang sudah memiliki bukti dari pekerjaan yang masih terbuka.

### 3.1 Jenis dan Pendekatan Pengembangan

Pengembangan ini termasuk tugas akhir berbasis produk teknologi informasi. Luaran utama berupa prototipe aplikasi Android yang dapat dijalankan, sedangkan luaran pendukung berupa dokumentasi kebutuhan, rancangan arsitektur, algoritma, pengujian, dan prosedur evaluasi. Pendekatan yang dipakai adalah prototipe iteratif yang berada di dalam kerangka SDLC. Tahapan SDLC dipakai untuk menjaga keterurutan pekerjaan, sedangkan iterasi prototipe dipakai ketika keputusan teknis perlu diuji terhadap bukti sebelum ditetapkan.

Pemilihan pendekatan ini didasarkan pada dua pertimbangan. Pertama, produk melibatkan beberapa teknologi yang saling terhubung, sehingga perubahan pada satu bagian dapat memengaruhi bagian lain; dokumentasi tahapan membantu melacak dampak tersebut. Kedua, kualitas rekomendasi dan itinerary sangat bergantung pada metadata destinasi, sehingga algoritma perlu diuji dengan data yang tersedia dan disesuaikan apabila hasilnya tidak sesuai kendala.

Alternatif pendekatan yang dipertimbangkan adalah pengembangan linier tanpa iterasi algoritma dan pengembangan eksploratif tanpa spesifikasi tertulis. Pendekatan linier ditolak karena keputusan tentang bobot rekomendasi dan batas cache peta baru dapat dinilai setelah prototipe berjalan. Pendekatan eksploratif juga ditolak karena tanpa spesifikasi, perubahan tidak dapat dibedakan antara perbaikan dan perluasan cakupan. Kombinasi SDLC dan prototipe dipilih sebagai jalan tengah: tahap tetap tercatat, tetapi keputusan teknis boleh diuji ulang selama kriteria penerimaannya jelas.

Keputusan-keputusan penting dicatat dalam bentuk ringkas pada Tabel 3.1. Format ini mengikuti gagasan catatan keputusan arsitektur: setiap keputusan menyebut konteks, alternatif, pilihan, dan konsekuensi. Tidak semua keputusan bersifat arsitektural; beberapa merupakan keputusan rancangan algoritma atau antarmuka. Penyatuan dalam satu tabel memudahkan peninjauan tanpa menambah banyak dokumen.

**Tabel 3.1 Keputusan rancangan utama dan konsekuensinya**

| Keputusan | Alternatif yang dipertimbangkan | Alasan pemilihan | Konsekuensi |
|---|---|---|---|
| Drift/SQLite sebagai sumber baca utama | Permintaan langsung ke server | Jaringan tidak merata di lapangan | Konsistensi bersifat eventual |
| Supabase hanya sebagai mirror publik | Klien menulis data ke server | Data pribadi tidak dikirim tanpa keperluan | Tidak ada konflik tulis antarperangkat |
| Rekomendasi content-based dan rule-based | Kolaboratif berbasis data pengguna | Data historis belum tersedia | Bobot harus ditetapkan dan diuji manual |
| Greedy insertion dengan perbaikan lokal | Urutan acak atau terdekat saja | Kendala jam dan item terkunci harus dipenuhi | Perlu baseline untuk perbandingan |
| Peta berbasis waypoint | Navigasi belokan-demi-belokan | Tidak ada data jaringan jalan yang dikelola | Arah bersifat umum, bukan instruksi rute |
| Persetujuan disimpan per versi | Persetujuan sekali untuk selamanya | Kebijakan dapat berubah | Versi baru meminta persetujuan ulang |
| PIN sebagai kunci antarmuka lokal | Autentikasi akun server | Tidak ada akun pengguna pada cakupan ini | PIN dikunci ulang setelah proses dimatikan |

Tabel 3.1 memperlihatkan bahwa setiap kemudahan memiliki konsekuensi. Konsistensi eventual menuntut indikator status, bobot manual menuntut uji skenario, dan waypoint menuntut penyampaian keterbatasan. Pencatatan konsekuensi ini penting agar pembaca tidak mengira keputusan diambil tanpa trade-off. Apabila pembimbing meminta perubahan pada salah satu keputusan, konsekuensi pada tabel ini dapat langsung ditinjau.

### 3.2 Tahapan Pengembangan Produk TI

Tahapan pengembangan terdiri dari delapan kegiatan yang saling berurutan dan dapat kembali ke tahap sebelumnya ketika temuan pengujian memerlukan perbaikan. Ringkasan masukan dan keluaran setiap tahapan ditampilkan pada Tabel 3.2.

**Tabel 3.2 Tahapan pengembangan produk TI dan luarannya**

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

Persona pengguna ditulis sebagai deskripsi kerja, bukan sebagai hasil survei. Persona mencakup tujuan pengguna, kondisi jaringan yang mungkin dihadapi, jenis perangkat, dan keputusan yang perlu diambil di lapangan. Dengan persona ini, pengembang dapat menanyakan apakah suatu fitur membantu pengguna mencapai tujuan tersebut atau hanya menambah kompleksitas. Persona juga dipakai saat menyusun tugas pada penilaian kebergunaan, sehingga skenario tidak terpisah dari kebutuhan yang mendasarinya.

Observasi awal tidak menghasilkan koordinat, jam buka, atau nama destinasi baru. Hal ini sengaja ditegaskan karena proposal tidak boleh menyajikan data lapangan rekaan sebagai temuan. Yang dicatat adalah pola masalah dan batasan lingkungan. Apabila observasi lanjutan menghasilkan data destinasi, data tersebut harus melalui form verifikasi pada subbab 3.3 sebelum masuk katalog aktif. Pemisahan ini menjaga agar catatan observasi dan data produk tidak tercampur.

Keluaran tahap ini berupa daftar masalah, persona, dan asumsi yang tercantum pada Tabel 1.3. Daftar tersebut dipakai pada tahap analisis kebutuhan untuk menentukan aktor dan prioritas. Apabila ada masalah yang tidak dapat diterjemahkan menjadi kebutuhan, masalah itu ditunda dan dinyatakan sebagai pekerjaan lanjutan, bukan dimasukkan ke dalam daftar fitur tanpa dasar.

#### 3.2.2 Analisis dan Spesifikasi Kebutuhan

Analisis kebutuhan menghasilkan daftar aktor dan hak akses, user story, kebutuhan fungsional FR-01 hingga FR-10, dan kebutuhan nonfungsional NFR-01 hingga NFR-07. Setiap kebutuhan disertai kriteria penerimaan yang dapat diuji. Spesifikasi dituangkan dalam dokumen SRS dan PRD, lalu diperiksa kembali terhadap kode dan bukti pengujian. Pemeriksaan ini menghasilkan koreksi terhadap beberapa pernyataan, antara lain batasan pengiriman masukan pengguna dan jumlah percobaan sinkronisasi.

Aktor yang dipertimbangkan hanya dua, yaitu pengguna wisatawan dan verifikator data. Pengguna wisatawan berinteraksi dengan katalog, rekomendasi, itinerary, peta, profil, dan alur persetujuan. Verifikator berinteraksi dengan form observasi dan catatan sumber, bukan dengan antarmuka aplikasi pada cakupan ini. Pengelola server tidak menjadi aktor aplikasi karena klien hanya melakukan pembacaan. Pengurangan jumlah aktor membantu menjaga hak akses tetap sederhana dan dapat diuji.

User story dirumuskan dalam pola singkat: sebagai pengguna, saya ingin melakukan sesuatu agar memperoleh manfaat tertentu. Story tidak ditulis untuk setiap tombol, melainkan untuk alur yang memiliki nilai bagi pengguna. Misalnya, story tentang katalog offline berkaitan dengan kebutuhan membaca data tanpa jaringan, sedangkan story tentang alasan rekomendasi berkaitan dengan kebutuhan memahami peringkat. Setiap story kemudian dipetakan ke FR pada Tabel 2.2.

Validasi spesifikasi dilakukan dengan memeriksa tiga hal: apakah kriteria penerimaan dapat diuji, apakah kebutuhan memiliki pemilik alur yang jelas, dan apakah kebutuhan bertentangan dengan batasan pada Tabel 1.2. Pemeriksaan ini menghasilkan koreksi pada pernyataan yang terlalu luas. Misalnya, pernyataan awal yang menyebut masukan pengguna dikirim ke server disempurnakan menjadi penyimpanan lokal dengan penanda status. Koreksi dicatat sebagai bagian dari validasi internal, bukan sebagai perubahan yang disembunyikan.

#### 3.2.3 Perancangan Arsitektur dan Data

Perancangan arsitektur menetapkan Drift/SQLite sebagai sumber baca utama dan Supabase sebagai mirror konten publik. Keputusan ini dicatat beserta konsekuensinya, termasuk konsistensi eventual dan larangan menulis konten publik dari klien. Skema data dirancang untuk destinasi, edge perjalanan, profil, preferensi, itinerary, masukan, dan metadata sinkronisasi. Kontrak integrasi ditetapkan sebagai permintaan baca dengan penanda waktu pembaruan, bukan aliran data waktu nyata.

Skema dirancang dengan mempertimbangkan empat pertanyaan. Pertama, data apa yang dibaca lebih sering? Katalog dan preferensi dibaca setiap kali aplikasi membuka rekomendasi, sehingga keduanya ditempatkan pada tabel yang dapat diakses cepat. Kedua, data apa yang harus tetap ada setelah proses dimatikan? Profil, preferensi, itinerary, dan catatan persetujuan disimpan persisten. Ketiga, data apa yang boleh diganti saat sinkronisasi? Hanya konten publik. Keempat, data apa yang harus dihapus saat pengguna meminta penghapusan? Data pribadi, bukan katalog dan bukan catatan persetujuan.

Kontrak integrasi hanya mencakup pembacaan konten publik. Permintaan membawa penanda pembaruan terakhir yang dikenal lokal; server mengembalikan baris yang berubah. Klien menerapkan hasil dalam satu transaksi. Apabila permintaan gagal, tidak ada perubahan lokal yang diterapkan, sehingga pengguna tetap melihat salinan yang konsisten. Kontrak ini sengaja sederhana karena cakupan tidak memerlukan penulisan balik, resolusi konflik, atau aliran data langsung.

Migrasi skema dicatat dengan nomor versi. Penambahan catatan persetujuan pada F-10 memakai tabel metadata yang sudah ada, sehingga tidak memerlukan versi migrasi baru. Keputusan ini mengurangi risiko pada data pengguna. Apabila di kemudian hari diperlukan tabel baru, perubahan harus disertai langkah naik dan langkah turun agar pengembang dapat kembali ke versi sebelumnya selama pengujian.

#### 3.2.4 Perancangan Algoritma dan Antarmuka

Perancangan algoritma menetapkan bobot rekomendasi, aturan penyaringan destinasi, dan prosedur penyusunan itinerary. Bobot dipilih sebagai konstanta yang dapat diuji dan diubah pada iterasi berikutnya. Antarmuka dirancang dengan empat tab utama, yaitu Jelajah, Rencana, Peta, dan Profil. Rekomendasi ditempatkan sebagai mode di dalam Jelajah agar tidak menambah tab kelima. Pedoman warna, tipografi, target sentuh, dan kontrak efek visual ditetapkan sebelum implementasi untuk menjaga konsistensi.

Penetapan bobot dilakukan sebelum implementasi antarmuka agar alasan yang ditampilkan memiliki sumber yang jelas. Setiap komponen skor diberi nama yang dipakai baik pada kode maupun pada naskah. Apabila alasan ditampilkan sebagai teks, teks tersebut dipilih dari daftar yang sudah ditetapkan, bukan dihasilkan secara bebas. Dengan demikian, perubahan pada alasan dapat ditelusuri ke perubahan pada bobot atau aturan.

Perancangan antarmuka juga menetapkan batas efek visual. Efek hanya dipakai pada panel yang memiliki fungsi, misalnya penanda status atau transisi antar-mode. Efek dimatikan ketika pengguna memilih pengurangan animasi atau ketika ukuran teks melebihi ambang yang ditetapkan. Keputusan ini diuji dengan tes widget dan pemeriksaan runtime. Tanpa batas ini, efek yang sama dapat mengganggu keterbacaan pada perangkat dengan pengaturan aksesibilitas aktif.

Alur privasi dirancang bersama antarmuka, bukan ditambahkan di akhir. Dialog pertama kali menampilkan kebijakan ringkas dengan dua pilihan, yaitu "Nanti" dan "Setuju". Pilihan "Nanti" tidak menulis catatan, sehingga dialog dapat muncul kembali pada peluncuran berikutnya. Halaman kebijakan juga dapat dibuka dari Profil. Tombol hapus data pribadi memakai konfirmasi agar pengguna tidak menghapus data secara tidak sengaja. Seluruh alur ini diuji dengan widget test yang tercantum pada subbab 3.9.

#### 3.2.5 Implementasi

Implementasi dilakukan secara bertahap sesuai modul. Domain rekomendasi dan itinerary ditulis sebagai kode Dart murni agar dapat diuji tanpa Flutter. Lapisan data memakai Drift dan repositori, lapisan aplikasi memakai Riverpod, dan lapisan presentasi memakai widget Flutter. Konfigurasi lingkungan dibaca dari berkas yang tidak disimpan di repositori. Penandatanganan rilis memakai variabel lingkungan, sehingga kredensial tidak tertanam pada kode sumber.

Urutan implementasi mengikuti ketergantungan. Skema basis data dan repositori dibangun lebih dulu agar modul lain memiliki kontrak yang stabil. Domain rekomendasi dan itinerary menyusul karena tidak bergantung pada widget. Lapisan aplikasi kemudian menyediakan data ke antarmuka. Antarmuka dibangun terakhir agar perubahan pada tampilan tidak memaksa perubahan pada aturan. Urutan ini juga memungkinkan pengujian bertahap: setiap lapis diuji sebelum lapis berikutnya ditambahkan.

Konfigurasi lingkungan dipisahkan dari kode. Berkas konfigurasi staging tidak disimpan pada repositori dan tidak pernah ditampilkan dalam dokumentasi. Kode hanya membaca nilai yang tersedia pada lingkungan menjalankan aplikasi. Apabila nilai tidak ada, aplikasi menampilkan pesan aman dan tetap dapat membaca data lokal. Kebijakan ini mencegah aplikasi berhenti karena konfigurasi yang tidak lengkap, sekaligus mencegah kredensial ikut ter-commit.

Penandatanganan rilis memakai variabel lingkungan dan gagal lebih awal apabila variabel tidak tersedia. Build debug tidak memerlukan kredensial tersebut dan dipakai untuk iterasi cepat. Pembedaan kedua jalur build dicatat agar bukti rilis tidak tertukar dengan bukti debug. Build rilis yang dikutip pada proposal berasal dari tahap validasi sebelumnya; perubahan kode setelahnya diverifikasi dengan build debug dan pengujian otomatis.

#### 3.2.6 Pengujian Otomatis dan Statik

Pengujian otomatis mencakup pengujian unit logika rekomendasi, itinerary, hashing PIN, retry sinkronisasi, paginasi, transaksi basis data, audit secret, penyimpanan persetujuan, dan penghapusan data pribadi. Pengujian widget mencakup tampilan detail destinasi, status sinkronisasi, kontrol efek visual, penanganan kegagalan startup, serta alur dialog dan halaman kebijakan privasi. Analisis statik dan pemeriksaan format dijalankan sebelum setiap build. Hasil verifikasi terakhir menunjukkan pemeriksaan format tanpa perubahan, analisis statik tanpa temuan, dan 88 pengujian lulus tanpa kegagalan.

Pengujian unit ditulis untuk memeriksa aturan, bukan untuk memeriksa tampilan. Misalnya, tes itinerary memastikan item terkunci tetap ada dan jam aktif tidak dilanggar; tes rekomendasi memastikan alasan sesuai dengan komponen yang dominan; tes basis data memastikan penghapusan data pribadi tidak menghapus katalog. Pengujian widget memeriksa bahwa aturan tersebut tersampaikan dengan benar pada antarmuka. Pemisahan ini memudahkan lokalisasi cacat: apakah kesalahan ada pada logika atau pada penyampaiannya.

Format kode dan analisis statik dijalankan sebagai pemeriksaan awal. Format yang konsisten mengurangi perbedaan yang tidak perlu pada tinjauan kode, sedangkan analisis statik menangkap referensi yang tidak valid dan masalah tipe. Audit secret dijalankan sebagai pengujian terpisah agar pola sensitif tidak hanya bergantung pada pembacaan manual. Ketiga pemeriksaan ini murah dan cepat, sehingga dapat dijalankan sebelum pengujian yang lebih berat.

Hasil pengujian dicatat sebagai bukti dengan menyebut perintah dan jumlah kasus. Angka 88 lulus tanpa kegagalan berlaku untuk konfigurasi pada tahap validasi terakhir. Apabila kode berubah, angka tersebut harus dijalankan ulang, bukan dipakai sebagai klaim permanen. Pencatatan ini juga berlaku untuk angka build dan ukuran APK; keduanya bersifat artefak pada waktu tertentu, bukan sifat tetap produk.

#### 3.2.7 Sinkronisasi dan Pengujian Runtime

Sinkronisasi diuji dengan data publik pada lingkungan staging yang terpisah dari repositori. Klien membaca konten melalui REST dan menyimpannya ke Drift dalam satu transaksi. Kegagalan jaringan ditampilkan sebagai status yang aman dan tidak menghentikan alur kerja. Pengujian runtime dilakukan pada emulator Android dengan TalkBack aktif dan ukuran teks sistem dua kali nilai standar. Empat tab dapat dibuka, dan log perangkat tidak menunjukkan kesalahan Flutter atau hentian paksa.

Pengujian runtime tidak dimaksudkan untuk menggantikan pengujian otomatis. Pengujian otomatis memeriksa aturan secara cepat dan berulang, sedangkan runtime memeriksa interaksi dengan sistem operasi, izin, dan tampilan pada perangkat. Keduanya menghasilkan jenis bukti yang berbeda. UI dump dipakai untuk memeriksa apakah tab dan tombol tertentu benar-benar tampil; log yang telah disanitasi dipakai untuk memeriksa apakah ada kesalahan fatal. Hasil keduanya disimpan sebagai artefak pendukung.

Pemeriksaan process death juga menjadi bagian dari runtime. Aplikasi dimatikan oleh sistem, lalu dibuka kembali untuk melihat apakah tab yang dipilih dan rencana tersimpan dapat kembali. PIN sengaja tidak dipulihkan; hal ini merupakan perilaku keamanan yang diharapkan. Draft parameter yang belum disimpan juga tidak dipulihkan dan dinyatakan sebagai batasan. Pemisahan antara keadaan yang dipulihkan dan keadaan yang sengaja dikunci mencegah kesalahan tafsir terhadap hasil pengujian.

Bukti cold start dan render offline memiliki batasan tersendiri. Pengukuran cold start dilakukan sepuluh kali pada artefak rilis dengan satu waktu di atas ambang tiga detik, sehingga target belum dinyatakan terpenuhi. Render tanpa jaringan dibuktikan pada build debug dengan konfigurasi demo berlabel, bukan pada artefak rilis dan dataset nyata. Keduanya dicatat sebagai bukti terbatas dan tidak dijadikan klaim produksi.

#### 3.2.8 Evaluasi dan Perbaikan Lanjutan

Evaluasi akademik direncanakan dengan membandingkan hasil rekomendasi terhadap dua baseline, memeriksa validitas jadwal itinerary, dan mengumpulkan penilaian kebergunaan pengguna. Hasil evaluasi akan dipakai untuk menentukan apakah bobot dan kendala perlu disesuaikan. Pekerjaan yang belum memiliki bukti formal, seperti pengukuran waktu mulai aplikasi dan pengujian render peta tanpa jaringan secara penuh, dicatat sebagai pekerjaan terbuka, bukan dinyatakan selesai.

Perbaikan lanjutan tidak dilakukan secara bebas. Setiap perubahan berawal dari temuan yang memiliki bukti, misalnya label tombol yang tidak sesuai dengan batas ubin, tab yang tidak kembali setelah proses dimatikan, atau alur privasi yang belum tersedia. Temuan dicatat, lalu perbaikan diimplementasikan, lalu diverifikasi ulang dengan perintah yang sama. Siklus ini menjaga agar perubahan dapat ditelusuri dari masalah ke bukti. Apabila perbaikan menimbulkan perubahan pada kebutuhan, matriks penelusuran diperbarui.

Hasil evaluasi juga dapat mengarah pada keputusan untuk tidak mengubah apa pun. Apabila baseline dan algoritma menghasilkan peringkat yang sama pada sebagian skenario, hal tersebut dicatat sebagai temuan, bukan diabaikan. Demikian pula, apabila penilaian kebergunaan menunjukkan bagian yang membingungkan, perbaikan diarahkan pada penjelasan atau tata letak, bukan pada penambahan fitur baru. Prinsip ini menjaga evaluasi tetap menjadi alat pengambilan keputusan.

### 3.3 Observasi, Instrumen Survei, dan Wawancara

Observasi dan pengumpulan data lapangan mengikuti pedoman yang menekankan bahwa setiap baris data destinasi harus memiliki sumber, metode, dan tanggal verifikasi (pedoman internal proyek). Instrumen yang dipakai terdiri dari tiga bagian.

1. **Form observasi destinasi.** Berisi nama, kategori, koordinat, deskripsi faktual, jam buka, kisaran biaya, kontak yang bersedia dipublikasikan, status akses, tag, sumber, metode verifikasi, dan tanggal verifikasi.
2. **Form pengukuran edge perjalanan.** Berisi pasangan destinasi, moda transportasi, durasi, jarak, sumber estimasi, dan catatan kondisi jalan. Estimasi peta diberi penanda berbeda dari pengukuran lapangan.
3. **Pedoman wawancara singkat.** Berisi pertanyaan terbuka tentang kondisi akses, jam buka yang berlaku, dan hal yang perlu diketahui pengunjung pertama kali. Wawancara dilakukan kepada verifikator lokal atau pengelola yang relevan, dengan pencatatan nama atau peran sebagai sumber.

Instrumen tersebut ditinjau oleh verifikator lokal sebelum dipakai secara penuh. Peninjauan mencakup kesesuaian field dengan kebutuhan algoritma, kejelasan pertanyaan, dan kelengkapan informasi sumber. Data yang tidak memiliki sumber dan tanggal verifikasi tidak dimasukkan ke dataset aktif.

Ringkasan ketiga instrumen ditampilkan pada Tabel 3.3. Kolom "Keluaran" menyatakan apa yang dihasilkan setelah instrumen diisi, sedangkan kolom "Pemeriksaan" menyatakan bagaimana kelengkapannya dinilai. Tabel ini dipakai sebagai pegangan saat verifikator meninjau instrumen, sehingga peninjauan tidak bergantung pada ingatan.

**Tabel 3.3 Instrumen pengumpulan data dan keluarannya**

| Instrumen | Keluaran | Pemeriksaan kelengkapan | Catatan privasi |
|---|---|---|---|
| Form observasi destinasi | Satu baris metadata destinasi | Nama, kategori, koordinat, sumber, metode, tanggal terisi | Kontak hanya dicantumkan bila bersedia dipublikasikan |
| Form edge perjalanan | Satu baris pasangan destinasi | Moda, durasi, jarak, sumber estimasi terisi | Tidak memuat identitas pengemudi |
| Pedoman wawancara | Catatan jawaban verifikator | Pertanyaan terbuka terjawab, peran sumber tercatat | Nama atau peran disimpan sebagai atribusi sumber |

Pedoman wawancara dirancang singkat agar tidak membebani verifikator. Daftar pertanyaan ditampilkan pada Tabel 3.4. Pertanyaan bersifat terbuka dan tidak mengarahkan jawaban, misalnya tidak menanyakan "apakah jam buka pukul delapan?" melainkan "pada jam berapa destinasi biasanya dapat dikunjungi?". Pendekatan ini mengurangi risiko jawaban yang hanya mengiyakan pertanyaan.

**Tabel 3.4 Pokok pertanyaan wawancara verifikator**

| Pokok pertanyaan | Tujuan informasi | Tindak lanjut bila jawaban tidak tersedia |
|---|---|---|
| Kondisi akses ke lokasi | Menentukan status akses dan catatan jalan | Status dibiarkan kosong dan ditandai belum terverifikasi |
| Jam kunjungan yang berlaku | Mengisi jam aktif untuk itinerary | Jam tidak diisi; destinasi tetap masuk katalog tanpa penilaian waktu |
| Hal yang perlu diketahui pengunjung baru | Melengkapi deskripsi faktual | Catatan kosong tidak diganti dengan perkiraan penulis |
| Perubahan yang sering terjadi | Menentukan prioritas pembaruan | Dicatat sebagai catatan sumber, bukan sebagai data numerik |

Kesahan instrumen dinilai secara sederhana: apakah field yang ada cukup untuk menjalankan algoritma dan apakah pertanyaan dapat dijawab oleh verifikator tanpa menebak. Instrumen tidak diuji dengan statistik reliabilitas karena tidak dimaksudkan sebagai skala psikometrik. Peninjauan oleh verifikator menjadi pemeriksaan utama. Apabila field tertentu terus kosong, field tersebut dievaluasi apakah perlu dihapus atau diganti pertanyaan, bukan diisi dengan nilai rekaan.

Data demo dan data terverifikasi disimpan terpisah sejak tahap pengumpulan. Pemisahan ini memungkinkan pengujian berjalan sebelum seluruh data lapangan terkumpul, tanpa mencampurkan keduanya. Label "MODE DEMO — bukan data nyata" melekat pada entri sintetis dan tetap tampil pada antarmuka sampai konfigurasi aplikasi tidak memaksa mode demo. Dengan demikian, pembaca bukti dapat membedakan mana hasil uji alur dan mana informasi yang layak dipakai pengunjung.

### 3.4 Alat Pengembangan Produk TI

Alat pengembangan dipilih berdasarkan fungsinya, bukan sekadar spesifikasi perangkat keras. Ringkasan alat dan perannya ditampilkan pada Tabel 3.5.

**Tabel 3.5 Alat pengembangan dan perannya**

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

Pemilihan alat juga mempertimbangkan jejak bukti. Git lokal dipakai untuk menyimpan perubahan tanpa remote, sehingga setiap perbaikan memiliki riwayat. Python dan pustaka dokumen dipakai untuk membangkitkan DOCX dari satu sumber Markdown, sehingga naskah, daftar tabel, dan daftar gambar tidak perlu disunting manual secara terpisah. Word processor dipakai untuk memperbarui daftar isi dan mengekspor PDF. Kombinasi ini memungkinkan naskah diperbaiki teksnya sekali, lalu dibangun ulang dengan format yang konsisten.

Versi alat tercatat pada dokumentasi teknis proyek. Flutter 3.50.0 dan Dart 3.14.0 menjadi rujukan saat menjalankan pengujian. Apabila versi berubah, hasil pengujian perlu dijalankan ulang karena perilaku widget atau generator kode dapat berubah. Pencatatan versi bukan jaminan bahwa semua perangkat memiliki perilaku sama, tetapi memberi konteks bagi pembaca yang mencoba mereproduksi hasil.

Emulator dipilih karena memungkinkan pengujian TalkBack dan ukuran teks tanpa perangkat fisik pada tahap proposal. Keterbatasannya adalah perilaku perangkat nyata dapat berbeda, terutama pada perangkat dengan sumber daya menengah. Oleh karena itu, penggunaan emulator dinyatakan sebagai bukti terbatas, bukan pengganti pengujian perangkat fisik. Hal ini sejalan dengan status NFR-02 yang tetap `P`.

### 3.5 Waktu dan Lokasi Pengembangan

Pengembangan prototipe dan validasi internal dilaksanakan pada rentang 18 sampai 25 November 2026. Kegiatan meliputi penyusunan kebutuhan, perancangan, implementasi, pengujian, perbaikan temuan, dan verifikasi rilis akhir. Lokasi kerja berupa direktori proyek Simeulue Jejak di lingkungan komputer mahasiswa, dengan kegiatan akademik yang terkait di lingkungan Program Studi Teknologi Informasi, Fakultas Sains dan Teknologi, UIN Ar-Raniry Banda Aceh. Pengujian lapangan terbatas pada data yang telah memiliki sumber dan verifikasi; tidak ada kunjungan yang menghasilkan koordinat atau nama destinasi baru tanpa pencatatan sumber.

Rentang tersebut mencatat pelaksanaan validasi internal, bukan jadwal rencana Bab IV. Bab IV menyajikan rencana dalam pekan pada Oktober 2026 sebagai rancangan akademik, sedangkan tanggal pada subbab ini mencatat kapan bukti internal benar-benar dihasilkan. Pembedaan keduanya penting agar proposal tidak mencampurkan rencana dan realisasi. Apabila pembimbing meminta penyesuaian jadwal, Bab IV yang diubah, sedangkan catatan bukti tetap mencerminkan waktu pelaksanaannya.

Kegiatan pada rentang itu tidak berjalan linier. Pengujian menghasilkan temuan yang kembali ke perancangan, misalnya perbaikan label unduhan peta dan restorasi tab. Setiap temuan dicatat dengan tanggal dan bukti, sehingga urutan perbaikan dapat ditelusuri. Hal ini menjadi alasan mengapa beberapa dokumen pendukung memiliki tanggal 26–29 November, yaitu setelah validasi awal 25 November. Tanggal-tanggal tersebut merupakan kelanjutan dari siklus yang sama, bukan kegiatan di luar ruang lingkup.

Lokasi pengujian mencakup lingkungan komputer dan emulator. Tidak ada pengujian pada perangkat fisik menengah yang dapat diklaim sebagai bukti NFR-02. Tidak ada pula kunjungan lapangan yang menghasilkan data destinasi baru selama periode ini. Pernyataan ini sengaja ditegaskan agar pembaca tidak mengira proposal sudah memiliki bukti lapangan penuh. Pengumpulan data lapangan tetap direncanakan sebagai pekerjaan lanjutan dengan instrumen pada subbab 3.3.

### 3.6 Populasi dan Sampel

Populasi data dalam pengembangan ini adalah destinasi wisata di Kabupaten Simeulue yang dapat diverifikasi keberadaan dan informasinya. Sampel pada tahap proposal dibatasi pada tiga destinasi dalam satu klaster percontohan yang telah memiliki koordinat, kategori, deskripsi, status akses, sumber, dan tanggal verifikasi. Sampel ini tidak dimaksudkan untuk generalisasi statistik, melainkan untuk menguji alur produk dan prosedur evaluasi yang dapat direproduksi.

Selain sampel destinasi, digunakan sepuluh skenario preferensi sintetis yang disusun dari metadata nyata, lima sampai delapan calon partisipan untuk penilaian kebergunaan, serta satu atau dua verifikator lokal untuk menyusun daftar relevan pada evaluasi rekomendasi. Identitas partisipan tidak disimpan bersama data penilaian.

Sampel destinasi tidak dipilih secara acak. Kriteria sampel adalah keberadaan koordinat, kategori, deskripsi, status akses, sumber, dan tanggal verifikasi. Kriteria ini ditetapkan karena algoritma tidak dapat dijalankan tanpa atribut tersebut. Akibatnya, sampel tidak dimaksudkan untuk mewakili seluruh destinasi secara statistik; ia berfungsi sebagai uji alur. Generalisasi baru dapat dipertimbangkan setelah dataset diperluas menjadi delapan sampai dua belas destinasi dan pemeriksaan kelengkapan sumber diulang.

Skenario preferensi sintetis disusun dengan mengubah kombinasi minat, durasi, tempo, dan moda. Skenario tidak memakai nama tempat nyata sebagai label penilaian, melainkan identifier internal, agar penilaian tidak dipengaruhi pengetahuan lokasi. Daftar relevan untuk evaluasi rekomendasi disusun oleh verifikator tanpa melihat skor mesin. Urutan ini mengurangi bias yang dapat muncul apabila daftar relevan dibuat setelah mengetahui hasil algoritma.

Jumlah partisipan penilaian kebergunaan sengaja dinyatakan sebagai kisaran. Angka final bergantung pada ketersediaan partisipan pada tahap evaluasi dan tidak dijadikan target statistik. Analisis yang direncanakan bersifat deskriptif, yaitu menyajikan skor per partisipan dan rata-rata. Tidak ada klaim inferensial, misalnya pernyataan bahwa produk lebih baik secara signifikan dari produk lain, karena sampel tidak dirancang untuk pengujian hipotesis.

Verifikator lokal berperan dalam dua kegiatan, yaitu mengisi form observasi dan menyusun daftar relevan. Apabila verifikator tidak tersedia, evaluasi rekomendasi dibatasi pada pemeriksaan konsistensi alasan terhadap bobot, bukan pada perbandingan dengan daftar relevan. Pemberian batas ini mencegah penulis mengganti peran verifikator dengan perkiraan sendiri. Setiap keterbatasan tersebut dicatat pada Bab V sebagai pekerjaan terbuka.

### 3.7 Teknik Pengumpulan Data

Data dikumpulkan dengan empat teknik. **Studi dokumentasi** dipakai untuk mengumpulkan informasi dari sumber publik dan catatan proyek yang memiliki sumber jelas. **Observasi lapangan** dipakai untuk memverifikasi koordinat dan kondisi akses apabila memungkinkan. **Wawancara singkat** dipakai untuk melengkapi jam buka, biaya, dan pengetahuan lokal yang tidak tersedia di sumber tertulis. **Pengujian sistem** dipakai untuk mengumpulkan data kinerja, status sinkronisasi, hasil rekomendasi, validitas jadwal, dan perilaku antarmuka.

Alur pengumpulan data dimulai dari identifikasi kandidat, verifikasi koordinat, verifikasi metadata, pencatatan edge perjalanan, peninjauan kelengkapan sumber, lalu impor ke skema data. Urutan ini ditampilkan pada Gambar 3.1.

**Gambar 3.1 Alur pengumpulan dan verifikasi data destinasi**

![Alur pengumpulan dan verifikasi data destinasi](figure/data_flow.png)

Data yang sudah terkumpul disimpan terpisah dari data demo. Data yang masih bersifat demo tetap memakai label "MODE DEMO — bukan data nyata"; label hanya dihapus setelah data terverifikasi terpasang dan konfigurasi aplikasi tidak memaksa mode demo. Setiap perubahan pada data dicatat sebagai entri baru pada log verifikasi, bukan dengan menimpa riwayat yang lama.

Empat teknik pengumpulan data memiliki peran yang berbeda dan tidak saling menggantikan. Studi dokumentasi memberi jejak sumber tertulis. Observasi memberi kondisi lapangan yang tidak selalu tertulis. Wawancara memberi penjelasan dari pihak yang mengenal lokasi. Pengujian sistem memberi data perilaku produk, bukan data destinasi. Pemisahan ini mencegah data pengujian, misalnya skor rekomendasi, ikut dianggap sebagai informasi destinasi.

Alur pada Gambar 3.1 sengaja berurutan. Verifikasi koordinat dilakukan sebelum verifikasi metadata karena koordinat yang tidak valid membuat destinasi tidak dapat dipetakan. Uji edge dilakukan setelah metadata tersedia karena estimasi memerlukan pasangan destinasi. Peninjauan kelengkapan sumber dilakukan sebelum impor agar entri yang belum lengkap tidak masuk katalog aktif. Apabila ada tahap yang gagal, entri dikembalikan ke tahap sebelumnya, bukan dipaksakan masuk.

Pencatatan sumber bukan sekadar kolom tambahan. Sumber dan tanggal verifikasi ditampilkan pada detail destinasi sehingga pengguna dapat menilai kesegaran informasi. Apabila sumber tidak dapat disebutkan, entri tidak masuk dataset aktif. Aturan ini lebih ketat daripada sekadar mengisi kolom dengan "catatan lapangan", karena catatan tanpa identitas tidak dapat ditelusuri kembali. Dengan demikian, katalog menyimpan jejak verifikasi yang dapat diperiksa.

Data hasil pengujian sistem disimpan terpisah dari data destinasi. Log yang disanitasi, UI dump, dan tangkapan layar menjadi bukti perilaku aplikasi, bukan bukti kebenaran informasi perjalanan. Pemisahan ini penting karena screenshot yang menampilkan label demo harus dibaca sebagai bukti alur, bukan sebagai rekomendasi perjalanan. Pembaca laporan dapat membedakan kedua jenis bukti melalui label dan nama berkas yang tercatat pada dokumentasi.

### 3.8 Analisis dan Evaluasi Data

Analisis data dibagi menjadi tiga bagian.

**Rekomendasi.** Sepuluh skenario preferensi dijalankan pada mesin rekomendasi dengan bobot tetap. Hasil dibandingkan dengan dua baseline, yaitu urutan terdekat dari titik awal dan urutan acak deterministik dengan seed tetap. Metrik yang dipakai adalah precision pada satu dan dua hasil teratas, mean reciprocal rank untuk posisi pertama yang relevan, dan cakupan alasan. Daftar relevan disusun manual oleh verifikator tanpa melihat skor mesin.

**Itinerary.** Sepuluh skenario dengan jam aktif dan titik awal berbeda diuji. Validitas dinilai dari ketiadaan bentrok jam buka, durasi nonnegatif, tidak terlewatinya jam aktif, dan tetap hadirnya item terkunci. Efisiensi dibandingkan dengan baseline terdekat-first, sedangkan stabilitas dilihat dari determinisme hasil untuk input yang sama.

**Kebergunaan.** Penilaian memakai SUS (System Usability Scale) sepuluh item dan tiga sampai lima tugas penyelesaian, yaitu memilih preferensi dan memahami alasan rekomendasi, menyusun itinerary satu hari dengan satu item terkunci, mengunduh region peta dan melihat posisi, serta mengganti profil dengan PIN. Data dianalisis secara deskriptif dengan menyajikan skor per partisipan dan rata-rata. Tidak ada klaim inferensial yang melampaui jumlah sampel yang tersedia.

Agar skenario dapat diulang, setiap skenario diberi identifier dan kombinasi preferensi yang tetap. Tabel 3.6 memperlihatkan contoh struktur skenario rekomendasi. Nilai pada tabel adalah konfigurasi uji, bukan data destinasi nyata. Dengan struktur ini, perubahan bobot dapat diuji kembali pada kombinasi yang sama, sehingga perbandingan tetap adil.

**Tabel 3.6 Contoh struktur skenario preferensi rekomendasi**

| ID | Minat | Durasi | Tempo | Moda | Fokus pemeriksaan |
|---|---|---|---|---|---|
| S-01 | Alam | Setengah hari | Santai | Kendaraan | Kesesuaian minat dominan |
| S-02 | Budaya | Sehari penuh | Cepat | Jalan kaki | Kelayakan waktu dan batas stop |
| S-03 | Alam dan kuliner | Setengah hari | Sedang | Kendaraan | Keseimbangan dua tag |
| S-04 | Tanpa pilihan | Sehari penuh | Santai | Kendaraan | Perilaku skor minat netral |
| S-05 | Alam | Dua hari | Santai | Kendaraan | Konsistensi alasan lintas hari |

Skenario itinerary dirancang terpisah karena kendalanya berbeda. Tabel 3.7 menunjukkan struktur uji yang dipakai untuk memeriksa validitas jadwal. Setiap skenario memiliki titik awal, jam aktif, dan satu item terkunci. Baseline terdekat-first dan acak deterministik dijalankan pada skenario yang sama agar hasil dapat dibandingkan.

**Tabel 3.7 Contoh struktur skenario itinerary**

| ID | Jam mulai | Jam akhir | Item terkunci | Kondisi khusus | Yang diperiksa |
|---|---|---|---|---|---|
| I-01 | 09.00 | 16.00 | Satu destinasi | Semua jam aktif tersedia | Urutan valid |
| I-02 | 10.00 | 15.00 | Satu destinasi | Jam aktif sempit | Tidak ada kunjungan di luar jam |
| I-03 | 08.00 | 17.00 | Dua destinasi | Batas stop penuh | Item terkunci tetap hadir |
| I-04 | 11.00 | 16.00 | Satu destinasi | Estimasi tempuh tidak tersedia | Penggunaan haversine berlabel perkiraan |
| I-05 | 09.00 | 16.00 | Tanpa item terkunci | Jeda istirahat aktif | Jadwal tidak terlalu padat |

Tugas penilaian kebergunaan dirangkum pada Tabel 3.8. Tugas dirumuskan sebagai aktivitas yang dapat diamati, bukan pertanyaan subjektif tentang "kesan" pengguna. Peneliti mencatat apakah tugas selesai, hambatan yang ditemui, dan catatan singkat. SUS tetap dipakai sebagai instrumen deskriptif, tetapi tidak dijadikan satu-satunya ukuran keberhasilan.

**Tabel 3.8 Tugas penilaian kebergunaan**

| Tugas | Aktivitas pengguna | Bukti yang dicatat |
|---|---|---|
| T-01 | Memilih preferensi lalu membuka satu rekomendasi | Preferensi tersimpan; alasan tampil |
| T-02 | Menyusun itinerary dengan satu item terkunci | Jadwal tampil; item terkunci tetap ada |
| T-03 | Mengunduh region peta lalu melihat posisi | Unduhan selesai; posisi tampil bila izin diberikan |
| T-04 | Membuka kebijakan privasi dari Profil | Halaman kebijakan tampil |
| T-05 | Mengubah profil lalu mengunci dengan PIN | PIN tersimpan sebagai hash; antarmuka terkunci |

Analisis rekomendasi memakai tiga metrik deskriptif. Precision pada satu dan dua hasil teratas menunjukkan seberapa banyak hasil teratas masuk daftar relevan. Mean reciprocal rank menunjukkan posisi pertama yang relevan. Cakupan alasan menunjukkan apakah setiap hasil memiliki penjelasan. Ketiganya dihitung dari daftar relevan yang disusun verifikator sebelum melihat skor mesin. Apabila daftar relevan tidak tersedia, metrik tidak dihitung dan evaluasi dinyatakan terbatas pada konsistensi alasan.

Analisis itinerary memakai pemeriksaan kendala, bukan metrik akurasi waktu. Sebuah jadwal dinyatakan valid apabila tidak ada bentrok jam buka, durasi nonnegatif, jam aktif tidak terlewati, dan item terkunci tetap hadir. Stabilitas dilihat dari determinisme hasil untuk input yang sama. Efisiensi dibandingkan dengan baseline melalui total estimasi tempuh. Karena estimasi dapat berupa perkiraan, perbaikan efisiensi dinyatakan relatif terhadap baseline, bukan sebagai penghematan waktu lapangan yang terukur.

Analisis kebergunaan disajikan per partisipan. Skor SUS ditampilkan sebagai daftar dan rata-rata, disertai catatan keberhasilan tugas. Apabila seorang partisipan gagal menyelesaikan tugas, catatan hambatan lebih berguna daripada angka tunggal. Data dianonimkan dengan identifier seperti P-01, P-02, dan seterusnya. Tidak ada nama, kontak, atau informasi lain yang dikumpulkan bersama penilaian.

### 3.9 Strategi Pengujian dan Validasi Produk

Strategi pengujian menggabungkan pengujian otomatis, pengujian statik, dan pengujian runtime. Pengujian otomatis mencakup logika domain, basis data, sinkronisasi, observabilitas lokal, kontras warna, efek visual, dan struktur data. Pengujian statik mencakup format kode, analisis tanpa temuan, serta audit bahwa tidak ada URL proyek nyata, kunci, token, atau password yang tertanam di repositori teks. Pengujian runtime mencakup pemasangan APK tersigned, pembukaan empat tab dengan TalkBack dan ukuran teks besar, serta pemeriksaan log perangkat yang telah disanitasi.

Hasil yang tercatat hingga validasi akhir adalah 88 pengujian lulus tanpa kegagalan, analisis statik tanpa temuan, format tanpa perubahan, APK rilis terverifikasi dengan skema v2 dan satu penandatangan, serta smoke runtime tanpa kesalahan Flutter atau hentian paksa. Matriks penelusuran kebutuhan memetakan kebutuhan ke artefak dan kasus uji, termasuk kasus privasi/konsent yang ditambahkan pada tahap perbaikan, sehingga cakupan yang belum diuji dapat dibedakan secara jelas dari cakupan yang sudah lulus.

Batasan pengujian tetap dinyatakan. Pengukuran waktu mulai aplikasi dan render peta tanpa jaringan baru memiliki bukti terbatas pada artefak dan konfigurasi tertentu, sedangkan pemulihan setelah proses aplikasi dimatikan sistem serta alur privasi/konsent telah diuji secara internal. Validasi formal dengan dataset nyata, perangkat fisik menengah, dan partisipan belum dilakukan. Keterbatasan ini menjadi masukan bagi tahap evaluasi dan penyusunan Bab V.

Agar cakupan pengujian dapat diperiksa, setiap kebutuhan dipetakan ke artefak rancangan, kasus uji, dan status bukti. Matriks pada Tabel 3.9 merupakan ringkasan dari matriks penelusuran lengkap pada dokumentasi proyek. Kolom status sengaja memakai tiga tingkatan, yaitu "Teruji internal" untuk bukti otomatis pada konfigurasi terbatas, "Bukti terbatas" untuk bukti yang baru berlaku pada artefak atau pengaturan tertentu, dan "Direncanakan" untuk kegiatan yang belum dilaksanakan. Pemisahan status ini mencegah pembaca menyamakan rencana dengan hasil.

**Tabel 3.9 Matriks penelusuran kebutuhan ringkas**

| Kebutuhan | Artefak rancangan | Kasus uji utama | Status bukti saat proposal |
|---|---|---|---|
| FR-01 Onboarding preferensi | SRS, model preferensi | Tes penyimpanan dan pemakaian preferensi | Teruji internal |
| FR-02 Profil lokal dan PIN | Skema profil, ADR keamanan | Tes hash PIN dan pemulihan profil | Teruji internal |
| FR-03 Katalog destinasi offline | Skema destinasi, form verifikasi | Tes baca katalog tanpa jaringan | Teruji internal |
| FR-04 Rekomendasi beralasan | Definisi bobot dan alasan | Tes skor, peringkat, dan alasan | Teruji internal |
| FR-05 Pembuat itinerary | Definisi kendala dan greedy insertion | Tes jam aktif, durasi, item terkunci | Teruji internal |
| FR-06 Peta, GPS, dan waypoint | Kontrak cache ubin, alur izin | Tes waypoint, bearing, dan izin lokasi | Teruji internal |
| FR-07 Indikator koneksi dan antrean | Penyedia status sinkronisasi | Tes tampilan status saat gagal | Teruji internal |
| FR-08 Sinkronisasi penanda pembaruan | Kontrak REST, transaksi lokal | Tes pembaruan dan retry terbatas | Teruji internal |
| FR-09 Pengaturan keterbacaan | Pedoman warna dan semantics | Tes kontras, teks besar, label | Teruji internal |
| FR-10 Masukan ringan | Skema masukan lokal | Tes simpan, suka, lapor tanpa pengiriman | Teruji internal |
| NFR-01 Offline-first | Arsitektur Drift sebagai sumber baca | Tes alur inti tanpa jaringan | Bukti terbatas |
| NFR-02 Kinerja | Target cold start dan komputasi | Pengukuran cold start berulang | Bukti terbatas; target belum terpenuhi |
| NFR-03 Cache dan transaksi | Batas ubin, migrasi skema | Tes batas unduhan dan transaksi | Teruji internal |
| NFR-04 Keamanan data | Audit secret, hash PIN | Tes audit dan penyimpanan PIN | Teruji internal |
| NFR-05 Keterpeliharaan | Pemisahan domain dan widget | Tes unit tanpa emulator | Teruji internal |
| NFR-06 Dokumentasi metode | SRS, PRD, RTM, ADR | Tinjauan konsistensi dokumen | Teruji internal |
| NFR-07 Efek visual | Kontrak efek visual | Tes pengurangan animasi | Teruji internal |

Tabel 3.9 menunjukkan bahwa seluruh FR memiliki bukti internal. Hal ini tidak berarti seluruh kebutuhan siap dipakai secara produksi, karena bukti tersebut diperoleh pada konfigurasi uji dan sebagian memakai data demo berlabel "MODE DEMO — bukan data nyata". Dua titik yang perlu mendapat perhatian adalah NFR-01 dan NFR-02. NFR-01 baru dibuktikan pada build debug dengan konfigurasi terbatas, sedangkan NFR-02 memiliki pengukuran dengan satu waktu di atas ambang yang ditetapkan, sehingga target belum dinyatakan tercapai. Keduanya tetap dicatat terbuka pada Bab V.

Perubahan pada F-07 hingga F-10 juga menghasilkan penambahan kasus uji. F-07 menambah pemeriksaan status koneksi dan antrean, F-08 menambah pemeriksaan pembaruan transaksional, F-09 menambah pemeriksaan keterbacaan dan efek visual, sedangkan F-10 menambah pemeriksaan alur persetujuan. Penambahan ini memperlihatkan bahwa perbaikan suatu kebutuhan dapat memperluas cakupan pengujian pada kebutuhan lain. Matriks penelusuran diperbarui setiap kali hal tersebut terjadi.

Kasus uji privasi menjadi bagian yang tidak terpisahkan dari strategi pengujian karena kebijakan privasi harus sesuai dengan perilaku aplikasi. Tabel 3.10 merangkum kasus yang dijalankan pada tahap validasi internal. Setiap kasus memiliki kondisi awal, tindakan, dan hasil yang diharapkan. Hasil tersebut dinyatakan dalam bentuk perilaku yang dapat diamati, bukan dalam bentuk janji dokumen.

**Tabel 3.10 Kasus uji privasi dan persetujuan**

| Kasus | Kondisi awal | Tindakan | Hasil yang diharapkan |
|---|---|---|---|
| P-01 Persetujuan pertama | Belum ada catatan persetujuan | Dialog ditampilkan lalu tombol "Setuju" ditekan | Catatan versi 1.0 tersimpan di metadata lokal |
| P-02 Menunda persetujuan | Belum ada catatan persetujuan | Tombol "Nanti" ditekan | Tidak ada catatan tersimpan; dialog dapat muncul lagi |
| P-03 Versi kebijakan berubah | Tersimpan versi lama | Kebijakan versi baru ditampilkan | Persetujuan diminta ulang untuk versi baru |
| P-04 Membaca kebijakan | Aplikasi telah dibuka | Halaman Profil dibuka lalu kebijakan dipilih | Isi kebijakan versi aktif tampil |
| P-05 Izin lokasi | Tombol lokasi belum ditekan | Tombol lokasi ditekan | Izin diminta saat itu juga, bukan saat onboarding |
| P-06 Izin ditolak | Pengguna menolak izin | Peta dibuka | Peta dan waypoint tetap tampil tanpa posisi pengguna |
| P-07 Hapus data pribadi | Profil, preferensi, dan itinerary ada | Tombol hapus ditekan lalu dikonfirmasi | Data pribadi hilang; katalog dan catatan persetujuan tetap ada |
| P-08 Audit keluaran | Berkas teks proyek tersedia | Pemeriksaan pola sensitif dijalankan | Tidak ada kunci, token, atau URL proyek nyata yang tercetak |

Kasus P-02 dan P-03 memperlihatkan alasan kebijakan versi 1.0 dipakai pada tahap ini. Persetujuan tidak dianggap berlaku selamanya, karena isi kebijakan dapat berubah apabila perilaku aplikasi berubah. Penyimpanan catatan dilakukan pada metadata sinkronisasi lokal, bukan pada server. Dengan demikian, bukti persetujuan tetap berada pada perangkat pengguna dan tidak menambah pengumpulan data eksternal.

Kasus P-07 memeriksa batas penghapusan. Katalog destinasi dan edge perjalanan dipertahankan karena merupakan konten publik, sedangkan profil, preferensi, itinerary, dan masukan pengguna dihapus. Catatan persetujuan juga dipertahankan supaya jejak versi kebijakan tidak hilang. Keputusan ini sudah dinyatakan pada Tabel 2.4 dan kini diuji secara eksplisit, sehingga dokumen dan perilaku tidak bertentangan.

Kriteria evaluasi dirangkum pada Tabel 3.11. Tabel ini dipakai untuk menentukan kapan suatu bagian dinyatakan siap ditinjau dan kapan bagian tersebut harus tetap ditandai sebagai pekerjaan terbuka. Kriteria ditulis sebelum evaluasi dijalankan agar penilaian tidak berubah setelah melihat hasil.

**Tabel 3.11 Kriteria evaluasi dan status bukti**

| Aspek evaluasi | Kriteria yang dipakai | Status saat proposal | Tindak lanjut |
|---|---|---|---|
| Fungsi inti | Alur katalog, rekomendasi, itinerary, dan peta dapat dijalankan | Teruji internal | Ulangi dengan dataset terverifikasi |
| Konsistensi data | Pembaruan publik diterapkan dalam satu transaksi | Teruji internal | Uji dengan beberapa perangkat dan kondisi jaringan |
| Kinerja | Cold start memenuhi ambang yang ditetapkan | Bukti terbatas | Ulangi pada artefak rilis dan perangkat fisik menengah |
| Offline penuh | Fitur inti bekerja tanpa jaringan setelah unduhan awal | Bukti terbatas | Uji dengan dataset nyata dan artefak rilis |
| Privasi | Persetujuan per versi, izin on-demand, hapus data lokal | Teruji internal | Ulangi pada skenario pengguna nyata |
| Rekomendasi | Alasan sesuai komponen dominan dan daftar relevan verifikator | Dirancang; sebagian teruji | Lengkapi daftar relevan lalu hitung metrik |
| Itinerary | Tidak ada pelanggaran kendala dan hasil deterministik | Teruji internal | Uji dengan jumlah destinasi lebih besar |
| Kebergunaan | Tugas selesai dan skor SUS disajikan deskriptif | Dirancang | Libatkan partisipan dengan anonimisasi |

Status pada Tabel 3.11 tidak dinyatakan sebagai nilai akhir. Apabila evaluasi lanjutan menghasilkan bukti baru, status diperbarui dan alasan perubahan dicatat. Sebaliknya, apabila evaluasi tidak dapat dilakukan karena keterbatasan partisipan atau data, status dibiarkan dan dinyatakan sebagai batasan. Dengan demikian, tabel ini berfungsi sebagai alat pengendali klaim, bukan sebagai daftar pencapaian yang dibela.

Pembedaan antara validasi internal dan evaluasi akademik perlu ditegaskan sekali lagi. Validasi internal dijalankan oleh pengembang dengan perintah otomatis, pemeriksaan statik, dan pengamatan runtime terbatas. Evaluasi akademik melibatkan tinjauan pembimbing, artefak yang disepakati, dataset yang diverifikasi, serta partisipan yang diberi informasi yang jelas. Keduanya saling melengkapi, tetapi tidak dapat saling menggantikan. Proposal ini berada pada tahap sebelum evaluasi akademik, sehingga seluruh pernyataan yang berkaitan dengan kebergunaan dan kinerja disampaikan sebagai rancangan atau bukti terbatas.

### 3.10 Etika, Privasi, dan Batasan Penelitian

Pengumpulan data destinasi tidak mempublikasikan nomor pribadi tanpa izin, lokasi sensitif tanpa pertimbangan pengelola, atau foto tanpa sumber dan lisensi yang jelas. Setiap sumber dicantumkan pada detail destinasi. Partisipan penilaian kebergunaan diberi penjelasan singkat tentang tujuan pengumpulan, diberi pilihan untuk tidak mengikuti, dan datanya dianonimkan.

Data pribadi seperti preferensi dan PIN tetap lokal; PIN adalah hash bergaram dan hanya mengunci antarmuka, bukan autentikasi akun. Logger menyamarkan pola sensitif dan tidak mengirim log. Kebijakan versi 1.0, persetujuan per versi, dan tombol hapus data pribadi tersedia; izin lokasi tetap on-demand dan dapat ditolak. Nilai konfigurasi lingkungan tidak ditampilkan, tidak disalin ke dokumentasi, dan tidak dicetak pada log.

Aspek etika tidak hanya mencakup data pribadi, tetapi juga kejujuran penyampaian informasi. Aplikasi tidak boleh menampilkan data demo seolah-olah data tersebut berasal dari verifikasi lapangan. Label "MODE DEMO — bukan data nyata" dipertahankan pada entri sintetis sampai data terverifikasi terpasang dan konfigurasi tidak lagi memaksa mode demo. Estimasi waktu tempuh diberi penanda sebagai perkiraan apabila berasal dari perhitungan jarak, bukan dari catatan edge terverifikasi. Panduan peta dinyatakan sebagai waypoint dan arah umum, bukan instruksi belokan-demi-belokan.

Potensi risiko dan cara mengatasinya dirangkum pada Tabel 3.12. Mitigasi ditulis sebagai tindakan yang memang dapat dilakukan pada cakupan ini. Apabila suatu risiko hanya dapat diatasi setelah evaluasi lanjutan, tabel menyatakannya sebagai pekerjaan terbuka, bukan sebagai tindakan yang sudah selesai.

**Tabel 3.12 Aspek etika, risiko, dan mitigasi**

| Aspek | Risiko yang mungkin timbul | Mitigasi pada tahap proposal | Status |
|---|---|---|---|
| Sumber destinasi | Data tanpa jejak sumber dianggap valid | Kolom sumber, metode, dan tanggal wajib diisi | Diterapkan |
| Data demo | Entri sintetis disalahartikan sebagai informasi nyata | Label "MODE DEMO — bukan data nyata" tampil pada antarmuka dan bukti uji | Diterapkan |
| Informasi pribadi | Nomor kontak atau lokasi sensitif dipublikasikan | Kontak hanya dicantumkan dengan persetujuan pengelola | Diterapkan pada form |
| Partisipan penilaian | Identitas atau penilaian partisipan dapat ditautkan | Identifier P-01 dan seterusnya; nama tidak dikumpulkan | Dirancang untuk evaluasi |
| Persetujuan | Pengguna tidak mengetahui praktik aplikasi | Kebijakan versi 1.0 dapat dibaca dari Profil; persetujuan per versi | Diterapkan |
| Izin lokasi | Izin diminta tanpa konteks sehingga mengejutkan | Izin diminta hanya saat tombol lokasi ditekan | Diterapkan |
| Data pribadi lokal | Preferensi dan itinerary ikut terkirim | Klien hanya membaca konten publik; audit pengiriman data | Diterapkan |
| Kredensial | Kunci atau token tertanam pada berkas teks | Variabel lingkungan, gitignore, audit tanpa mencetak nilai | Diterapkan |
| Klaim kinerja | Bukti terbatas disampaikan sebagai hasil final | Status NFR-02 dinyatakan belum terpenuhi | Diterapkan |
| Observasi lapangan | Penulis mengisi data rekaan sebagai temuan | Koordinat dan jam buka tidak ditulis tanpa sumber | Diterapkan |

Tabel 3.12 menegaskan bahwa etika dalam pengembangan produk tidak berhenti pada pernyataan persetujuan. Ia mencakup cara data dikumpulkan, cara label dipakai, cara kredensial dijaga, dan cara klaim dibatasi. Misalnya, keputusan untuk tidak mencetak nilai konfigurasi pada log merupakan tindakan etis sekaligus teknis, karena mencegah informasi sensitif tersebar melalui artefak yang dibagikan.

Batasan penelitian juga dinyatakan dengan jelas. Proposal ini tidak melakukan generalisasi ke seluruh destinasi di Kabupaten Simeulue, tidak mengukur keakuratan navigasi lapangan, tidak menguji produk pada perangkat fisik menengah, dan tidak mengklaim validasi statistik. Batasan tersebut bukan kekurangan yang disembunyikan, melainkan konsekuensi dari tahap pengembangan yang masih berupa rencana dengan bukti internal terbatas. Apabila ruang lingkup diperluas pada laporan akhir, batasan ini harus ditinjau ulang dan dinyatakan dengan status baru.

### 3.11 Luaran Tahap Ini dan Pekerjaan Lanjutan

Luaran yang telah dihasilkan pada tahap ini adalah prototipe Android yang dapat dijalankan, dokumentasi kebutuhan dan arsitektur, skema data, spesifikasi algoritma, matriks penelusuran kebutuhan, serta bukti pengujian internal. Dokumen persyaratan berstatus siap untuk ditinjau pembimbing, bukan disetujui secara final.

Perapihan kosakata peta, pengukuran cold start, uji offline build debug, pemulihan proses, serta kebijakan privasi/konsent telah dilakukan. Pekerjaan lanjutan yang tercatat adalah bukti kinerja dan offline dengan artefak rilis serta dataset nyata, smoke runtime F-10, perluasan dataset menjadi delapan sampai dua belas destinasi, dan evaluasi dengan partisipan. Pekerjaan ini sengaja dibiarkan terbuka agar laporan akhir tidak memuat klaim tanpa bukti.

Luaran tahap ini dikelompokkan menjadi tiga kategori. Kategori pertama berupa artefak yang dapat dijalankan, seperti kode sumber dan APK prototipe. Kategori kedua berupa artefak rancangan, seperti SRS, PRD, catatan keputusan, skema data, dan spesifikasi algoritma. Kategori ketiga berupa artefak bukti, seperti hasil pengujian otomatis, catatan runtime yang disanitasi, matriks penelusuran kebutuhan, dan ringkasan validasi internal. Ketiganya perlu disebutkan secara terpisah agar pembaca tidak mengira bahwa dokumentasi saja sudah membuktikan perilaku produk.

**Tabel 3.13 Luaran tahap ini dan statusnya**

| Luaran | Bentuk | Status saat proposal | Keterangan |
|---|---|---|---|
| Prototipe Android | Kode sumber dan APK prototipe | Tersedia untuk pengujian internal | Build debug terbaru; build rilis dari tahap validasi sebelumnya |
| Spesifikasi kebutuhan | SRS dan PRD | Siap ditinjau pembimbing | Bukan persetujuan final |
| Catatan keputusan rancangan | Ringkasan alternatif, pilihan, konsekuensi | Tersedia | Memuat keputusan F-07 hingga F-10 |
| Skema dan migrasi data | Definisi tabel dan riwayat versi | Tersedia | Persetujuan disimpan pada metadata yang sudah ada |
| Spesifikasi algoritma | Bobot rekomendasi dan kendala itinerary | Tersedia | Bobot bersifat konstanta yang dapat diuji ulang |
| Matriks penelusuran kebutuhan | Pemetaan FR/NFR ke artefak dan uji | Tersedia | Status bukti dibedakan pada Tabel 3.9 |
| Bukti pengujian otomatis | Hasil unit, widget, statik, dan audit | Tersedia | Berlaku untuk konfigurasi pada waktu pengujian |
| Bukti runtime | UI dump, log aman, tangkapan layar | Tersedia secara terbatas | Emulator dan konfigurasi demo berlabel |
| Instrumen pengumpulan data | Form observasi dan pedoman wawancara | Tersedia sebagai templat | Belum menghasilkan data destinasi baru |
| Protokol evaluasi | Skenario, baseline, instrumen, kriteria | Dirancang | Belum dilaksanakan dengan partisipan |
| Dataset terverifikasi | Delapan sampai dua belas destinasi | Direncanakan | Tahap proposal memakai tiga entri percontohan |
| Evaluasi kebergunaan | Skor SUS dan catatan tugas | Direncanakan | Identitas partisipan tidak disimpan |

Tabel 3.13 memperlihatkan bahwa sebagian besar luaran rancangan sudah tersedia, sementara luaran yang bergantung pada data lapangan dan partisipan masih direncanakan. Status "siap ditinjau pembimbing" tidak sama dengan "disetujui". Pernyataan ini penting karena proposal sering dibaca sebagai dokumen yang sudah final, padahal ia masih memerlukan masukan akademik sebelum evaluasi dilaksanakan.

Pekerjaan lanjutan yang tercantum pada tabel tidak bersifat opsional. Verifikasi destinasi, pengukuran kinerja pada artefak rilis, dan evaluasi partisipan merupakan syarat agar klaim pada laporan akhir dapat dipertanggungjawabkan. Apabila salah satu tidak dapat dilaksanakan, keterbatasannya harus dinyatakan pada Bab V dan tidak diganti dengan perkiraan. Dengan demikian, luaran proposal tetap jujur terhadap tahap pengembangan yang sebenarnya.

### 3.12 Prosedur Anotasi Independen untuk Verifikasi Data dan Daftar Relevan

Subbab 3.8 merencanakan daftar relevan yang disusun verifikator sebelum melihat skor mesin. Subbab ini merinci prosedur tersebut sekaligus memperluasnya ke verifikasi metadata destinasi. Keduanya merupakan tugas anotasi, yaitu proses memberi label pada unit data menurut aturan yang ditetapkan. Yang dimaksud independen di sini adalah setiap penilai memberi label pada item yang ditugaskan tanpa melihat label penilai lain dan tanpa melihat konsensus sementara. Syarat ini penting karena daftar relevan yang dibuat setelah mengetahui peringkat mesin tidak lagi dapat dijadikan acuan yang adil.

Dua tugas anotasi dibedakan sejak awal. Anotasi verifikasi menilai apakah atribut destinasi memiliki sumber, metode, dan tanggal yang dapat dipertanggungjawabkan. Anotasi relevansi menilai apakah suatu destinasi sesuai dengan skenario preferensi tertentu. Keduanya menghasilkan keluaran yang berbeda dan tidak saling menggantikan. Status seluruh prosedur pada tahap proposal adalah **Direncanakan**; belum ada label produksi, skor kesepakatan, atau jumlah penilai akhir yang dinyatakan sebagai hasil.

Beberapa prinsip dipakai secara konsisten. Data sumber diperlakukan sebagai berkas yang tidak diubah; pekerjaan dilakukan pada salinan berversi dengan identifier item yang stabil. Label asli setiap penilai disimpan terpisah beserta waktu, versi buku kode, dan perubahan yang dilakukan. Perbedaan tidak disatukan secara diam-diam, melainkan dicatat dan diselesaikan melalui adjudikasi yang terdokumentasi. Data yang mengandung informasi pribadi tidak dikirim ke alat eksternal tanpa izin yang jelas.

#### 3.12.1 Objek, Unit, dan Batas Anotasi

Unit anotasi berbeda dengan unit analisis. Pada verifikasi metadata, unit anotasi adalah satu pasangan destinasi–atribut, misalnya pasangan antara suatu entri dan jam aktifnya, sedangkan unit analisis adalah satu entri destinasi. Pada penilaian relevansi, unit anotasi adalah satu pasangan skenario–destinasi, sedangkan unit analisis adalah satu skenario preferensi. Pembedaan ini menentukan cara menghitung kesepakatan dan cara menyusun daftar relevan. Apabila keduanya dicampur, hasil dapat tampak konsisten padahal unit yang dibandingkan berbeda.

Identifier item tidak boleh bergantung pada urutan baris. Setiap entri diberi `item_id` stabil yang tetap sama ketika salinan kerja diurutkan ulang. Salinan sumber bersifat hanya-baca dan disimpan terpisah dari salinan kerja. Manifak mencatat sumber, tanggalperolehan, versi atau hash bila memungkinkan, metode pemilihan, riwayat transformasi, pengecualian, dan penanggung jawab. Apabila data sensitif ditemukan, identitasnya disamarkan sejauh tidak merusak kegunaan penelitian. Keberadaan data di tempat publik tidak dijadikan dasar untuk menyimpulkan izin atau persetujuan.

Objek, unit, dan batas kedua tugas dirangkum pada Tabel 3.14. Aturan eksklusi pada tabel ini tidak berarti data dibuang. Entri yang tidak memenuhi syarat tetap dicatat, tetapi tidak dimasukkan ke katalog aktif atau ke perhitungan metrik tanpa keputusan lebih lanjut.

**Tabel 3.14 Objek, unit, dan batas anotasi**

| Tugas anotasi | Unit anotasi | Unit analisis | Skala label | Aturan inklusi | Aturan eksklusi | Penggunaan hilir |
|---|---|---|---|---|---|---|
| Verifikasi metadata destinasi | Satu pasangan destinasi–atribut | Satu entri destinasi | Nominal: terverifikasi, belum terverifikasi, tidak berlaku, tidak dapat ditentukan | Entri memiliki sumber dan catatan metode | Entri tanpa sumber tidak masuk katalog aktif, tetapi tetap dicatat | Kelayakan entri dan pembaruan katalog |
| Penilaian relevansi rekomendasi | Satu pasangan skenario–destinasi | Satu skenario preferensi | Ordinal: sangat relevan, cukup relevan, tidak relevan, tidak dapat dinilai | Destinasi lolos penyaringan dasar | Skenario dengan preferensi tidak lengkap dicatat terpisah | Daftar relevan untuk metrik deskriptif |

#### 3.12.2 Buku Kode dan Aturan Keputusan

Buku kode menjadi pegangan bersama bagi seluruh penilai. Isinya meliputi definisi tugas, unit anotasi, nama dan arti label, aturan inklusi dan eksklusi, aturan batas untuk nilai yang kabur, prioritas ketika dua aturan bertentangan, serta penanganan nilai kosong. Buku kode juga memuat contoh kasus umum, kasus tepi, dan contoh tandingan yang memperlihatkan mengapa suatu label tidak dipakai. Setiap versi memiliki pemilik, tanggal berlaku, dan catatan perubahan. Perubahan pada buku kode tidak boleh disamarkan sebagai koreksi kecil apabila ia mengubah arti label.

Label perlu dibedakan secara operasional. Kategori "tidak dapat ditentukan" tidak sama dengan "tidak ada data", dan keduanya tidak sama dengan "tidak berlaku". Percampuran ketiganya dapat membuat entri yang sebenarnya belum diperiksa tampak sudah dinilai. Tabel 3.15 dan Tabel 3.16 menetapkan arti masing-masing kategori untuk kedua tugas anotasi.

**Tabel 3.15 Kategori label verifikasi dan aturan keputusan**

| Kode | Makna operasional | Bukti minimum | Perlakuan pada katalog |
|---|---|---|---|
| V1 Terverifikasi | Atribut memiliki sumber, metode, dan tanggal serta nilainya konsisten dengan catatan | Sumber terbaca dan metode tercatat | Masuk katalog aktif dan dapat dipakai perhitungan |
| V2 Belum terverifikasi | Sumber tersedia tetapi nilai atribut belum dikonfirmasi | Sumber tercatat, nilai masih mengambang | Tetap tampil dengan penanda, tidak dipakai penilaian waktu |
| V3 Tidak berlaku | Atribut memang tidak berlaku untuk entri tersebut | Alasan ketidakberlakuan tercatat | Kolom dinyatakan tidak berlaku, bukan dibiarkan kosong tanpa keterangan |
| V4 Tidak dapat ditentukan | Bukti yang ada saling bertentangan atau tidak cukup | Catatan pertentangan tersedia | Tidak masuk perhitungan dan dikirim ke adjudikasi |
| V5 Tidak ada data | Field benar-benar belum diisi | Tidak ada catatan sumber untuk field itu | Tidak diisi perkiraan; dicatat sebagai pekerjaan verifikasi |

**Tabel 3.16 Kategori relevansi dan aturan keputusan**

| Kode | Makna operasional | Contoh kondisi ilustratif | Perlakuan pada evaluasi |
|---|---|---|---|
| R2 Sangat relevan | Memenuhi minat utama dan layak pada durasi skenario | "Destinasi A" pada skenario dengan minat alam dan durasi setengah hari | Masuk daftar relevan tingkat atas |
| R1 Cukup relevan | Memenuhi sebagian minat atau layak dengan penyesuaian | "Destinasi B" yang cocok secara tematis tetapi memerlukan waktu lebih lama | Masuk daftar relevan tambahan |
| R0 Tidak relevan | Tidak memenuhi minat atau melanggar kendala skenario | "Destinasi C" yang berada di luar durasi yang ditentukan | Tidak masuk daftar relevan |
| R9 Tidak dapat dinilai | Atribut pendukung tidak tersedia sehingga keputusan tidak dapat dibuat | Jam aktif tidak memiliki sumber | Dikeluarkan dari metrik dan dicatat untuk adjudikasi |

Nama "Destinasi A", "Destinasi B", dan "Destinasi C" pada Tabel 3.16 adalah contoh ilustratif, bukan nama tempat nyata. Konteks ini dipakai agar pembaca memahami aturan tanpa mengira bahwa proposal memiliki data lapangan. Kasus tepi dicantumkan secara eksplisit dalam buku kode, misalnya destinasi yang memenuhi minat tetapi jam aktifnya belum terverifikasi. Untuk kasus tersebut, aturan prioritas ditetapkan sebelum anotasi dimulai, bukan diputuskan setelah melihat hasil penilaian.

#### 3.12.3 Pilot dan Kalibrasi

Pilot dijalankan sebelum anotasi produksi. Item pilot dipilih untuk mencakup kasus umum, kasus jarang, kasus ambigu, dan kasus tepi. Seluruh penilai membuka item pilot secara independen sebelum ada diskusi. Setelah label terkunci, perbedaan ditinjau untuk menemukan bagian buku kode yang kabur atau aturan yang belum saling mendukung. Label pilot tidak disatukan diam-diam ke dalam data produksi; keduanya disimpan sebagai versi yang berbeda.

Apabila buku kode berubah secara material, kalibrasi diulang pada sebagian item. Kriteria kesiapan produksi ditetapkan sebelum pilot, bukan setelah melihat angka kesepakatan. Kriteria tersebut disusun berdasarkan jenis tugas dan risiko kesalahan, sehingga tidak ada ambang universal yang dipakai tanpa dasar. Apabila kriteria belum terpenuhi, perbaikan diarahkan pada kejelasan aturan dan contoh, bukan pada penghapusan penilai semata untuk menaikkan angka.

**Tabel 3.17 Rencana pilot dan kriteria kesiapan**

| Langkah | Tindakan | Keluaran | Kriteria kesiapan yang direncanakan |
|---|---|---|---|
| P1 Pemilihan item pilot | Pilih campuran kasus umum, jarang, ambigu, dan tepi | Daftar item pilot dengan `item_id` | Setiap kategori label terwakili |
| P2 Anotasi buta | Setiap penilai membuka item tanpa melihat label rekan | Label pilot terkunci per penilai | Tidak ada label yang mengikuti hasil rekan |
| P3 Tinjauan perbedaan | Bandingkan label dan catat pola perbedaan | Daftar perbedaan beserta penjelasan | Setiap perbedaan memiliki penjelasan awal |
| P4 Revisi buku kode | Perbarui definisi, aturan, dan log perubahan | Buku kode versi baru | Versi, pemilik, dan tanggal berlaku jelas |
| P5 Kalibrasi ulang | Ulangi sebagian item setelah revisi material | Label kalibrasi baru | Kriteria kesiapan terpenuhi sebelum produksi |

#### 3.12.4 Penugasan Buta dan Pencatatan Label

Pola penugasan ditentukan dari desain evaluasi, bukan dari kebiasaan. Penugasan tumpang tindih penuh berarti setiap penilai memberi label pada seluruh item yang sama; penugasan sebagian berarti ada himpunan item bersama untuk mengukur kesepakatan ditambah item yang dikerjakan secara tunggal. Keduanya dapat digunakan selama alasan pemilihannya dicatat dan cakupan item bersama cukup untuk analisis yang direncanakan. Urutan item diacak atau diseimbangkan sedapat mungkin agar tidak muncul bias sistematis dari posisi item.

Sebelum analisis kesepakatan dijalankan, setiap kiriman label dikunci dan disalin sebagai potongan waktu tertentu. Label penilai lain dan hasil adjudikasi tidak ditampilkan hingga penguncian selesai. Penilai dinyatakan dengan identifier samaran, bukan nama, agar catatan penilaian tidak melekat pada identitas pribadi. Perubahan setelah penguncian disimpan sebagai catatan baru, bukan dengan menimpa catatan lama.

**Tabel 3.18 Field catatan anotasi independen**

| Field | Isi | Tujuan | Catatan privasi |
|---|---|---|---|
| `annotator_id` | Identifier samaran penilai | Menelusuri pola tanpa membuka identitas | Tidak memakai nama atau kontak |
| `assignment_id` | Identifier paket penugasan | Menghubungkan item ke penilai dan sesi | Stabil antarversi berkas |
| `item_id` | Identifier entri yang stabil | Mengikat label ke item, bukan ke urutan baris | Tidak bergantung pada posisi |
| `guideline_version` | Versi buku kode saat penilaian | Menjelaskan aturan yang dipakai | Dicatat untuk setiap kiriman |
| `label` | Kategori sesuai domain label | Hasil penilaian utama | Domain dibatasi oleh buku kode |
| `confidence` | Tingkat keyakinan bila digunakan | Membantu tinjauan kasus sulit | Bersifat opsional dan didefinisikan sebelumnya |
| `rationale` | Alasan singkat bila diperlukan | Menjelaskan keputusan pada kasus tepi | Tidak memuat data pribadi yang tidak perlu |
| `annotated_at` | Waktu kiriman terkunci | Melacak urutan dan perubahan | Disimpan tanpa identitas perangkat |
| `status` | Keadaan kiriman, misalnya terkunci atau perlu tinjauan | Mengendalikan alur kerja | Tidak diubah tanpa catatan |

#### 3.12.5 Pengendalian Mutu Berlapis

Pengendalian mutu tidak bergantung pada satu pemeriksaan akhir. Pemeriksaan dimulai dari validasi skema, dilanjutkan pada kelengkapan dan duplikasi, kemudian pada kepatuhan terhadap aturan buku kode. Diagnostik dilakukan per penilai dan per kategori label untuk melihat apakah suatu kategori sering menimbulkan keraguan. Tinjauan titik oleh peninjau yang memahami aturan dipakai untuk contoh yang paling sulit. Pemeriksaan pergeseran waktu dipakai apabila anotasi berlangsung dalam beberapa sesi.

Butiran tersembunyi atau pemeriksaan perhatian hanya direncanakan apakah diperlukan dan dapat dibenarkan secara metodologis. Pada cakupan ini, butiran semacam itu tidak direncanakan karena tidak ada sumber uji yang disetujui untuk tujuan tersebut. Keputusan ini dinyatakan terbuka agar tidak menimbulkan kesan bahwa pemeriksaan telah dilakukan.

**Tabel 3.19 Lapis pengendalian mutu dan tindakan**

| Lapis | Yang diperiksa | Tindakan bila ada temuan | Status pada proposal |
|---|---|---|---|
| Validasi skema | Field wajib, domain label, tipe nilai, keunikan ID | Kiriman ditolak dan dikembalikan untuk diperbaiki | Dirancang |
| Kelengkapan dan duplikasi | Item belum dinilai, kiriman ganda, penugasan kosong | Item dicatat ulang dalam paket perbaikan | Dirancang |
| Kepatuhan aturan | Batas kategori, aturan prioritas, kasus tepi | Item dikirim ke tinjauan aturan | Dirancang |
| Diagnostik penilai dan label | Distribusi label, pola keraguan, perubahan waktu | Perluasan contoh dan revisi buku kode | Dirancang |
| Tinjauan titik | Contoh item yang paling sulit | Catatan peninjau ditambahkan tanpa menimpa label asli | Dirancang |
| Cakupan tumpang tindih | Item bersama yang sah untuk analisis | Cakupan diperbaiki sebelum metrik dihitung | Dirancang |

Kesepakatan rendah tidak langsung diartikan sebagai kelemahan penilai. Penyebabnya dapat berupa label yang kabur, prevalensi kategori yang timpang, item yang sulit, atau buku kode yang belum cukup rinci. Oleh karena itu, tindakan pertama adalah memeriksa pola perbedaan, bukan menghapus penilai atau item sulit. Penghapusan yang dilakukan semata-mata untuk menaikkan angka kesepakatan akan merusak kejujuran evaluasi.

#### 3.12.6 Analisis Kesepakatan yang Sesuai Tugas

Metrik kesepakatan dipilih setelah unit anotasi, jenis skala, jumlah penilai per item, pola tumpang tindih, dan pola data hilang ditetapkan. Memilih metrik sebelum hal tersebut jelas dapat menghasilkan angka yang tidak dapat ditafsirkan. Bersama metrik, laporan tetap menyertakan persentase kesepakatan mentah dan distribusi tiap kategori. Keduanya memberi konteks ketika suatu kategori sangat jarang muncul, karena koefisien yang dikoreksi terhadap kebetulan dapat berubah tajam akibat prevalensi.

Untuk data nominal dengan dua penilai, digunakan ukuran kesepakatan yang sesuai untuk pasangan penilai; untuk lebih dari dua penilai, digunakan ukuran yang sesuai dengan jumlah dan pola penilaian tersebut. Untuk data ordinal, bobot jarak antarkategori ditetapkan lebih dulu dan dinyatakan dalam laporan. Untuk tugas peringkat, ukuran yang dipakai harus sesuai dengan desain peringkat dan perlakuan terhadap peringkat yang hilang. Untuk catatan alasan berbentuk teks, analisis dilakukan secara terstruktur, bukan dengan mengubah teks menjadi angka tanpa aturan.

**Tabel 3.20 Rencana analisis kesepakatan per jenis tugas**

| Tugas | Jenis skala | Metrik yang dipertimbangkan | Dilaporkan bersama | Batasan yang dijaga |
|---|---|---|---|---|
| Verifikasi metadata | Nominal | Ukuran kesepakatan untuk data nominal sesuai jumlah penilai | Persentase kesepakatan mentah dan distribusi kategori | Prevalensi kelas dan ukuran sampel |
| Penilaian relevansi | Ordinal | Ukuran terboboti bila jarak antarkategori ditetapkan | Distribusi kategori dan pola perbedaan satu tingkat | Bobot dinyatakan sebelum hasil dilihat |
| Daftar peringkat | Peringkat | Ukuran kesepakatan peringkat yang sesuai desain | Cakupan item bersama dan peringkat hilang | Peringkat kosong tidak dianggap setuju |
| Catatan alasan | Teks bebas | Tinjauan kualitatif terstruktur | Contoh kalimat dan kategori alasan | Tidak dibuat skor tanpa aturan penilaian |

Angka kesepakatan tinggi tidak membuktikan bahwa label sesuai dengan kenyataan lapangan. Angka tersebut hanya menunjukkan bahwa penilai menggunakan aturan secara serupa. Sebaliknya, angka rendah dapat mengarah pada perbaikan buku kode. Cara menangani data hilang dan metode ketidakpastian, misalnya selang kepercayaan bila memungkinkan, dinyatakan dalam laporan evaluasi. Koefisien dari tugas berbeda tidak dibandingkan seolah-olah dapat ditukarkan.

#### 3.12.7 Adjudikasi, Ekspor, dan Status

Label independen dibekukan sebelum tinjauan perbedaan. Daftar perbedaan memuat `item_id`, pola label, versi buku kode, dan catatan awal. Peninjau mengambil keputusan akhir berdasarkan bukti sumber dan buku kode, bukan berdasarkan keinginan menaikkan kesepakatan. Keputusan disimpan bersama alasan, identifier peninjau, tanggal, dan usulan perubahan buku kode. Label asli tetap tidak diubah; label hasil adjudikasi ditempatkan pada kolom atau berkas yang terpisah.

Apabila perbedaan menunjukkan cacat sistematis pada buku kode, versi buku kode diperbarui dan item yang terdampak ditentukan untuk dinilai ulang. Keputusan ini lebih penting daripada sekadar memilih label mayoritas, karena cacat aturan akan berulang pada item berikutnya. Prosedur ini menghubungkan kembali Bab III dengan Bab V: daftar relevan yang dipakai pada evaluasi menjadi dapat ditelusuri sumber dan keputusannya.

**Tabel 3.21 Artefak ekspor anotasi dan pemeriksaan akhir**

| Artefak | Isi | Pemeriksaan sebelum dinyatakan siap |
|---|---|---|
| Referensi data mentah | Salinan sumber bersifat hanya-baca dan manifest | Versi atau hash tercatat; berkas tidak diubah |
| Buku kode berversi | Definisi label, aturan, dan log perubahan | Versi aktif, pemilik, dan tanggal berlaku jelas |
| Register penugasan | `assignment_id`, `item_id`, penilai, dan cakupan bersama | ID unik dan cakupan item bersama terbaca |
| Berkas anotasi per penilai | Label asli, waktu kunci, dan versi buku kode | Tidak ada timpaan dan urutan kiriman lengkap |
| Laporan mutu dan kesepakatan | Hasil pemeriksaan, metrik, prevalensi, dan sampel | Metrik sesuai desain; sampel dinyatakan |
| Log perbedaan dan adjudikasi | Item, pola label, keputusan, dan alasan | Label asli tetap tersimpan terpisah |
| Dataset akhir teradjukasi | Kolom label akhir yang terpisah dari label asli | Kunci unik, domain label valid, referensi utuh |
| Log eksklusi dan transformasi | Item yang dikeluarkan beserta alasannya | Tidak ada penghapusan tanpa catatan |
| README dan kamus data | Skema berkas, makna field, dan batasan | Pembaca dapat mengulang alur ekspor |

Status prosedur ini pada tahap proposal adalah **Direncanakan**. Gerbang pemeriksaan mutu dan ekspor belum dilalui, sehingga tidak ada pernyataan bahwa anotasi selesai atau dataset final tersedia. Pernyataan ini menjaga konsistensi dengan status keseluruhan produk yang masih berupa prototipe dengan bukti internal terbatas. Evaluasi akademik dapat dimulai hanya setelah buku kode, pilot, penugasan, pemeriksaan, adjudikasi, dan ekspor dijalankan sesuai prosedur ini.

Bab III dengan demikian menutup rantai dari landasan teknis pada Bab II ke prosedur yang dapat diulang, termasuk prosedur anotasi independen pada subbab 3.12. Bab IV mengatur kapan prosedur tersebut dijalankan, sedangkan Bab V menilai apa yang sudah dan belum dapat diklaim berdasarkan bukti yang dihasilkan. Pembaca yang ingin memeriksa konsistensi dapat membandingkan Tabel 1.1, Tabel 2.11, Tabel 3.9, dan Tabel 3.13 secara berurutan.

---

## BAB IV. JADWAL KEGIATAN

Bab ini menyajikan rencana waktu pengembangan produk dalam bentuk matriks. Waktu dinyatakan dalam pekan pada Oktober 2026, dengan tanggal kalender yang diambil dari bulan tersebut, agar jadwal dapat disesuaikan dengan kalender akademik dan ketersediaan pembimbing. Beberapa kegiatan sengaja direncanakan berjalan paralel karena luaran suatu kegiatan dapat langsung menjadi masukan bagi kegiatan berikutnya.

### 4.1 Asumsi dan Ruang Lingkup Waktu

Rencana mencakup lima pekan pada Oktober 2026, yaitu 1–7, 8–14, 15–21, 22–28, dan 29–31 Oktober. Studi literatur dan perumusan masalah berlangsung pada pekan pertama, diikuti oleh analisis kebutuhan dan rancangan arsitektur. Pengumpulan data destinasi dan implementasi modul inti berjalan bersamaan pada pekan kedua dan ketiga. Pengujian, perbaikan, serta penyusunan laporan dilakukan pada pekan keempat dan kelima. Seluruh uraian ini adalah rencana, bukan catatan realisasi; dengan demikian tidak ada klaim bahwa kegiatan telah selesai sesuai jadwal.

Penjadwalan memakai satuan pekan agar keluaran dapat diperiksa tanpa tergantung pada jam harian. Setiap pekan diberi satu fokus utama dan satu keluaran yang dapat ditunjukkan, misalnya dokumen kebutuhan, skema data, modul yang lolos uji, atau catatan hasil evaluasi. Fokus tunggal ini tidak berarti hanya satu kegiatan berjalan; kegiatan pendukung boleh berjalan paralel selama tidak menggeser keluaran utama. Dengan satuan pekan, keterlambatan dapat dilihat lebih awal dari ketiadaan keluaran, bukan dari perkiraan subjektif.

Tanggal pada Bab III mencatat kapan bukti internal dihasilkan, sedangkan tanggal pada bab ini merupakan rancangan akademik. Keduanya tidak dapat disatukan. Apabila pembimbing menyesuaikan kalender seminar, jadwal pada bab ini yang diperbarui, sementara catatan bukti pada Bab III tetap menunjukkan waktu pelaksanaannya. Pemisahan ini mencegah dokumen menyatakan bahwa pengujian dilakukan pada pekan yang sebenarnya belum terjadi.

Beberapa kegiatan direncanakan paralel karena hubungannya bersifat bertahap, bukan menunggu penuh. Pengumpulan data dapat dimulai sebelum seluruh arsitektur final selama format form observasi sudah disepakati. Implementasi modul inti dapat dimulai sebelum seluruh destinasi terverifikasi selama kontrak skema data sudah stabil. Pengujian dapat dijalankan per modul tanpa menunggu aplikasi lengkap. Keputusan ini mengurangi risiko seluruh kegiatan menumpuk pada pekan akhir, tetapi menuntut disiplin pencatatan agar perubahan format tidak merusak data yang sudah masuk.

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

Tanda x pada matriks menunjukkan pekan saat kegiatan direncanakan berlangsung. Baris yang memuat lebih dari satu tanda x menunjukkan kegiatan yang berlangsung lebih dari satu pekan atau berjalan paralel dengan kegiatan lain. Matriks ini tidak menyatakan bahwa semua kegiatan selesai tepat pada pekan yang ditandai; ia hanya menunjukkan alokasi waktu yang direncanakan.

Agar matriks dapat dipantau, setiap pekan dilengkapi indikator yang dapat diperiksa. Indikator pada Tabel 4.2 dirumuskan sebagai keluaran yang terlihat, bukan sebagai persentase kemajuan yang subjektif. Apabila indikator belum tercapai, kegiatan pada pekan berikutnya tetap dapat dilaksanakan sebagian, tetapi keterlambatan dicatat dan penyesuaian dilakukan sesuai subbab 4.3.

**Tabel 4.2 Indikator penyelesaian tiap pekan**

| Pekan | Fokus utama | Indikator yang diperiksa | Bentuk keluaran |
|---|---|---|---|
| 1–7 Oktober | Studi literatur dan rumusan masalah | Sumber terkumpul, pertanyaan penelitian dirumuskan | Ringkasan pustaka dan daftar pertanyaan |
| 8–14 Oktober | Analisis kebutuhan dan rancangan | FR/NFR beserta kriteria penerimaan tersusun | SRS, PRD, catatan keputusan |
| 15–21 Oktober | Pengumpulan data dan modul inti | Form terisi, skema stabil, modul domain lolos uji | Data percontohan dan kode modul |
| 22–28 Oktober | Integrasi, pengujian, dan perbaikan | Alur utama berjalan, temuan dicatat dan diperbaiki | Bukti uji dan catatan perbaikan |
| 29–31 Oktober | Evaluasi dan penyusunan laporan | Skenario dijalankan, naskah Bab I–V tersusun | Draf laporan akhir dan lampiran |

Indikator pada Tabel 4.2 tidak dijadikan syarat mutlak yang membenarkan penghapusan cakupan. Apabila indikator pekan ketiga belum tercapai karena data belum terverifikasi, pengujian alur tetap dapat dijalankan dengan data demo berlabel, tetapi evaluasi dengan data nyata ditunda dan dinyatakan sebagai pekerjaan terbuka. Dengan demikian, penjadwalan tetap memberi jalan keluar tanpa mengorbankan kejujuran klaim.

### 4.3 Ketergantungan dan Penyesuaian

Analisis kebutuhan menjadi prasyarat rancangan arsitektur, sedangkan rancangan data menjadi prasyarat pengumpulan destinasi dan implementasi penyimpanan lokal. Pengujian tidak menunggu seluruh modul selesai; setiap modul diuji setelah selesai agar perbaikan dapat dilakukan bertahap. Penyusunan laporan memakai bukti uji yang dihasilkan sepanjang kegiatan, sehingga tidak menumpuk di akhir jadwal. Apabila suatu kegiatan mundur, penyesuaian dilakukan dengan menggeser kegiatan yang bukan prasyarat, bukan dengan mengurangi cakupan pengujian.

Hubungan antarkegiatan dan titik pengecekan dirangkum pada Tabel 4.3. Yang dimaksud milestone di sini adalah titik ketika keluaran tertentu diharapkan dapat diperiksa, bukan pernyataan bahwa kegiatan sudah disetujui. Setiap milestone memiliki ketergantungan, sehingga keterlambatan pada satu titik dapat diketahui dampaknya lebih awal.

**Tabel 4.3 Ketergantungan kegiatan dan titik pengecekan**

| Kegiatan | Prasyarat | Kegiatan lanjutan | Titik pengecekan |
|---|---|---|---|
| Studi literatur dan rumusan | Topik dan pedoman program studi | Analisis kebutuhan | Pertanyaan penelitian tidak bertumpang tindih |
| Analisis kebutuhan | Rumusan masalah dan ruang lingkup | Rancangan arsitektur dan data | Setiap FR memiliki kriteria penerimaan |
| Rancangan data | Kriteria penerimaan dan form observasi | Pengumpulan data dan implementasi | Skema dapat menyimpan sumber dan verifikasi |
| Pengumpulan data | Format form dan kriteria sampel | Rekomendasi dan itinerary | Entri memiliki sumber, metode, dan tanggal |
| Implementasi domain | Definisi bobot dan kendala | Integrasi antarmuka | Tes unit domain lolos |
| Integrasi antarmuka | Penyedia data dan kontrak domain | Pengujian runtime | Empat tab dapat dibuka |
| Pengujian dan perbaikan | Modul terpasang | Evaluasi dan laporan | Temuan memiliki bukti dan tindak lanjut |
| Evaluasi dan laporan | Skenario, baseline, instrumen | Peninjauan pembimbing | Naskah dan lampiran siap ditinjau |

Tabel 4.3 memperlihatkan bahwa jalur kritis berada pada rantai rumusan masalah, kebutuhan, rancangan data, implementasi domain, pengujian, dan laporan. Kegiatan pengumpulan data berada dekat jalur kritis karena algoritma bergantung pada metadata. Apabila pengumpulan data terlambat, kegiatan implementasi masih dapat berjalan dengan data berlabel, tetapi evaluasi tidak dapat dinyatakan selesai. Pembedaan ini membantu menjaga agar keterlambatan tidak ditutup dengan klaim yang belum didukung bukti.

Risiko jadwal tidak dihindari dengan menambah cakupan, melainkan dengan menyiapkan penyesuaian yang proporsional. Tabel 4.4 memuat risiko yang realistis pada pengembangan tugas akhir dan tindakan yang direncanakan. Tindakan ditulis secara umum karena jadwal belum dijalankan; keputusan final tetap berada pada peninjauan akademik.

**Tabel 4.4 Risiko jadwal dan penyesuaian yang direncanakan**

| Risiko | Dampak pada keluaran | Penyesuaian yang direncanakan | Batas yang tidak dikorbankan |
|---|---|---|---|
| Verifikator tidak tersedia | Form observasi dan daftar relevan tertunda | Pakai data percontohan berlabel untuk uji alur | Tidak mengisi data rekaan sebagai temuan |
| Perubahan skema saat implementasi | Modul yang sudah diuji perlu diperbaiki | Catat migrasi dan jalankan ulang tes terkait | Riwayat skema tidak dihapus |
| Keterlambatan modul domain | Integrasi antarmuka bergeser | Uji domain lebih dulu tanpa widget | Tes rekomendasi dan itinerary tidak dilewati |
| Koneksi staging tidak stabil | Uji sinkronisasi tertunda | Uji alur gagal dan retry dengan penyedia tiruan | Status kegagalan tetap ditampilkan |
| Partisipan penilaian tidak tersedia | Skor SUS tidak terkumpul | Evaluasi dibatasi pada skenario dan tugas internal | Tidak mengklaim penilaian pengguna |
| Pengajuan seminar bergeser | Penyusunan naskah tertekan | Gunakan naskah bertahap yang sudah dibangun per bab | Tinjauan pembimbing tidak diganti validasi internal |

Penyesuaian pada Tabel 4.4 memiliki satu prinsip bersama, yaitu menjaga bukti tetap lebih penting daripada sekadar mengejar tanggal. Apabila suatu kegiatan tidak dapat diselesaikan, luaran yang terdampak dinyatakan terbuka, bukan dianggap selesai karena jadwal sudah lewat. Hal ini konsisten dengan perlakuan NFR-02 pada Bab III dan Bab V, yang tetap berstatus belum terpenuhi meskipun pengukuran sudah dilakukan.

Pemantauan jadwal direncanakan dengan cara sederhana. Pada akhir setiap pekan, penulis mencatat indikator yang tercapai, indikator yang tertunda, alasan penundaan, dan penyesuaian yang dipilih. Catatan ini tidak dipublikasikan sebagai hasil penelitian, melainkan dipakai sebagai bahan peninjauan dan lampiran apabila diperlukan. Dengan pemantauan seperti ini, keterlambatan terlihat sebelum menjadi akumulasi pada pekan akhir.

### 4.4 Penutup Jadwal

Rencana pada bab ini berhenti pada titik peninjauan pembimbing. Ia tidak mencakup unggahan aplikasi, penerapan layanan produksi, atau pengumuman hasil kepada wisatawan. Semua kegiatan setelah titik tersebut berada di luar cakupan proposal dan memerlukan keputusan tersendiri. Dengan batas ini, jadwal dapat dinilai secara wajar sesuai dengan status produk yang masih berupa prototipe untuk evaluasi akademik.

---

## BAB V. KELEBIHAN DAN KEKURANGAN PRODUK

Bab ini merangkum hasil dan batasan produk berdasarkan bukti internal pengujian, tanpa perbandingan dengan produk komersial yang belum diuji. Penilaian dilakukan terhadap janji yang dibuat pada Bab I dan prosedur yang dirancang pada Bab III, bukan terhadap produk lain yang belum dijalankan pada lingkungan yang sama. Setiap kelebihan yang disebutkan harus memiliki bukti pendukung; setiap kekurangan yang disebutkan harus memiliki keterangan apakah sudah ditangani, sedang ditangani, atau menjadi pekerjaan terbuka.

Status produk pada akhir proposal adalah prototipe yang telah melalui serangkaian pemeriksaan internal, bukan layanan yang siap dipakai secara luas. Pernyataan ini menentukan cara membaca seluruh bab: kata "teruji" selalu berarti teruji pada konfigurasi dan artefak tertentu, sedangkan kata "dirancang" berarti prosedur sudah disiapkan tetapi belum dijalankan dengan partisipan. Dengan pembedaan ini, kelebihan tidak dibesar-besarkan dan kekurangan tidak disembunyikan.

### 5.1 Kelebihan Produk

**Katalog dapat dibuka tanpa jaringan.** Basis data lokal menjadi sumber utama, sehingga destinasi, preferensi, dan itinerary tetap tersedia saat koneksi terputus. Sinkronisasi tidak menimpa data lokal sebelum transaksi berhasil.

**Alasan rekomendasi dapat ditelusuri.** Mesin rekomendasi memakai bobot eksplisit dan menyertakan alasan pada setiap hasil.

**Itinerary memperhatikan jam aktif.** Penyusun jadwal memeriksa jam buka, durasi, dan item terkunci serta mempertahankan pilihan pengguna.

**Peta dan aksesibilitas menjadi bagian produk.** Region peta diundang ke cache ubin; kontrol utama memiliki label pembaca layar dan diuji pada teks besar serta ambang kontras.

**Kredensial tidak tertanam di repositori.** Penandatanganan rilis membaca kredensial dari variabel lingkungan dan diaudit otomatis.

Kelima kelebihan tersebut tidak berdiri sendiri. Katalog offline menyediakan data bagi rekomendasi dan itinerary; alasan rekomendasi membuat peringkat dapat dipahami; itinerary yang memenuhi kendala membuat jadwal dapat dilaksanakan; peta dan aksesibilitas membuat produk dapat dipakai di lapangan; pengelolaan kredensial menjaga praktik tersebut tidak menimbulkan risiko baru. Rantai ini menunjukkan bahwa kelebihan produk lebih bersifat keterpaduan alur daripada keunggulan satu fitur tertentu.

Bukti pendukung untuk setiap kelebihan dirangkum pada Tabel 5.1. Kolom "Batas bukti" sengaja disertakan agar pembaca tidak mengira bahwa bukti internal berlaku tanpa syarat. Misalnya, kemampuan membaca katalog tanpa jaringan dibuktikan pada konfigurasi uji dengan data berlabel; hal itu berbeda dengan pembuktian pada seluruh destinasi dan seluruh perangkat.

**Tabel 5.1 Kelebihan produk dan bukti pendukungnya**

| Kelebihan | Bukti pendukung | Batas bukti |
|---|---|---|
| Katalog dapat dibaca tanpa jaringan | Tes unit basis data dan pengujian alur inti | Konfigurasi uji; sebagian memakai data demo berlabel |
| Pembaruan tidak merusak data lokal | Tes transaksi dan penanda pembaruan | Lingkungan staging dengan kondisi terbatas |
| Alasan rekomendasi dapat ditelusuri | Tes skor, peringkat, dan pemetaan alasan | Bobot masih konstanta; belum diuji pada dataset luas |
| Itinerary memenuhi kendala | Tes jam aktif, durasi, batas stop, item terkunci | Jumlah destinasi pada skenario masih terbatas |
| Peta dan aksesibilitas tersedia | Tes waypoint, izin, kontras, teks besar, semantics | Emulator; belum pada perangkat fisik menengah |
| Privasi diterapkan secara lokal | Tes persetujuan per versi, izin on-demand, hapus data | Belum diuji dengan partisipan pengguna |
| Kredensial tidak tertanam | Analisis statik, audit secret, variabel lingkungan | Audit berkas teks; bukan pengganti pengelolaan rahasia produksi |

Tabel 5.1 memperlihatkan bahwa bukti yang paling kuat bersifat otomatis dan dapat diulang, sedangkan bukti yang paling lemah bergantung pada konteks perangkat dan partisipan. Hal ini bukan alasan untuk mengabaikan pengujian lanjutan; justru menunjukkan di mana pengujian lanjutan harus difokuskan. Evaluasi akademik sebaiknya dimulai dari baris yang memiliki batas bukti paling besar, yaitu kinerja, offline dengan dataset nyata, dan kebergunaan.

### 5.2 Kekurangan dan Batasan

**Data belum terverifikasi.** Entri pengujian adalah data demo berlabel "MODE DEMO — bukan data nyata"; nama, koordinat, dan jam bukanya belum layak dipakai sebagai informasi perjalanan.

**Bukti kinerja dan offline masih terbatas.** Cold start memiliki satu outlier di atas tiga detik; render offline dibuktikan pada build debug `MODE DEMO`. Pemulihan proses dan privasi/konsent baru diuji internal, belum pada dataset nyata dan perangkat fisik menengah.

**Privasi dan persetujuan telah diterapkan secara lokal.** Kebijakan versi 1.0, persetujuan per versi, dan hapus data pribadi tersedia tanpa layanan eksternal. PIN tetap mengunci antarmuka, bukan autentikasi akun; smoke runtime khusus belum dilakukan.

**Evaluasi masih terbatas.** Dataset nyata yang direncanakan berjumlah delapan sampai dua belas destinasi, dan penilaian kebergunaan dengan partisipan belum dilaksanakan.

**Produk belum siap produksi.** Kredensial rilis tidak tersedia di repositori, konfigurasi lingkungan tidak dibagikan, dan belum ada unggahan ke toko aplikasi.

Kekurangan di atas memiliki sifat yang berbeda-beda. Ada kekurangan yang sudah memiliki perbaikan pada kode tetapi belum diuji ulang dengan artefak dan data final, ada kekurangan yang memang memerlukan data lapangan, dan ada kekurangan yang berada di luar cakupan proposal. Menggabungkan ketiganya dalam satu daftar tanpa penjelasan dapat menyesatkan pembaca. Oleh karena itu, Tabel 5.2 memisahkan dampak, penanganan saat ini, dan status lanjutan untuk setiap kekurangan.

**Tabel 5.2 Kekurangan, dampak, dan status penanganan**

| Kekurangan | Dampak bagi pengguna atau evaluasi | Penanganan saat ini | Status lanjutan |
|---|---|---|---|
| Data destinasi belum terverifikasi | Informasi belum layak dipakai sebagai panduan perjalanan | Label demo dipertahankan; form verifikasi disiapkan | Wajib sebelum evaluasi akademik |
| Jumlah destinasi masih terbatas | Peringkat dan jadwal belum menguji keragaman kasus | Tiga entri percontohan dipakai untuk uji alur | Diperluas menjadi delapan sampai dua belas entri |
| Target kinerja belum terpenuhi | Pengalaman mulai aplikasi belum konsisten | Pengukuran berulang sudah dilakukan | Ulangi pada artefak rilis dan perangkat menengah |
| Render offline penuh belum berbukti | Peta tanpa jaringan baru diuji pada pengaturan terbatas | Uji build debug dengan data berlabel | Uji dengan dataset nyata dan artefak rilis |
| Pemulihan proses baru diuji internal | Perilaku pada perangkat nyata belum diketahui | Tes alur pemulihan dan PIN tersedia | Ulangi pada skenario runtime lanjutan |
| Privasi belum diuji dengan partisipan | Pemahaman pengguna terhadap kebijakan belum terukur | Kebijakan versi 1.0 dan alur persetujuan tersedia | Sertakan dalam tugas penilaian kebergunaan |
| Rekomendasi belum dibandingkan dengan daftar relevan | Mutu peringkat belum dapat dinilai secara deskriptif | Instrumen dan skenario dirancang | Daftar relevan disusun verifikator sebelum evaluasi |
| Produk belum siap produksi | Tidak dapat didistribusikan sebagai layanan umum | Kredensial dan konfigurasi dijaga di luar repositori | Memerlukan keputusan akademik dan teknis terpisah |

Tabel 5.2 menunjukkan bahwa sebagian besar kekurangan memiliki jalur penanganan yang jelas, tetapi belum memiliki bukti akhir. Hal ini wajar pada tahap proposal. Yang tidak dapat diterima adalah menyatakan kekurangan tersebut sudah selesai hanya karena perbaikan kode sudah ditulis. Oleh karena itu, status lanjutan pada tabel selalu diarahkan ke pengujian ulang atau ke keputusan yang belum diambil, bukan ke pernyataan keberhasilan.

Batasan lain yang perlu disebutkan adalah cakupan perbandingan. Proposal tidak membandingkan produk dengan aplikasi pariwisata komersial, karena perbandingan tersebut memerlukan lingkungan, data, dan izin yang tidak termasuk ruang lingkup. Baseline yang dipakai bersifat internal, yaitu urutan terdekat-first dan urutan acak deterministik. Hasil perbandingan tersebut menjelaskan perilaku algoritma, bukan posisi produk di pasar. Pernyataan ini menjaga agar Bab V tidak mengklaim keunggulan yang tidak diuji.

### 5.3 Arah Penyempurnaan

Verifikasi destinasi menjadi prasyarat sebelum data demo dihapus. Bukti internal kinerja, offline, pemulihan proses, dan privasi telah dikumpulkan; validasi lanjutan memakai artefak rilis, dataset nyata, perangkat fisik menengah, dan partisipan sebelum evaluasi akademik.

Arah penyempurnaan dirumuskan sebagai urutan, bukan sebagai daftar keinginan. Ada pekerjaan yang harus selesai lebih dulu karena menjadi input bagi pekerjaan lain. Data terverifikasi harus tersedia sebelum label demo dihapus. Artefak rilis harus tersedia sebelum pengukuran kinerja final. Daftar relevan dari verifikator harus tersedia sebelum metrik rekomendasi dihitung. Instrumen penilaian harus disetujui sebelum partisipan dilibatkan. Urutan ini mencegah evaluasi dilakukan dengan bahan yang belum siap.

**Tabel 5.3 Arah penyempurnaan dan prasyaratnya**

| Arah penyempurnaan | Prasyarat | Keluaran yang diharapkan | Dampak pada klaim |
|---|---|---|---|
| Verifikasi dan perluasan dataset | Form observasi dan verifikator tersedia | Delapan sampai dua belas entri bersumber | Label demo dapat dihapus setelah konfigurasi disesuaikan |
| Penghapusan label demo | Dataset terverifikasi terpasang | Katalog yang dapat dipakai sebagai informasi uji | Bukti uji tidak lagi bergantung pada data sintetis |
| Pengukuran kinerja ulang | Artefak rilis dan perangkat menengah tersedia | Pengukuran cold start dengan ambang yang ditetapkan | Status NFR-02 dapat ditinjau kembali |
| Uji offline dengan data nyata | Unduhan region dan dataset terverifikasi | Bukti fitur inti tanpa jaringan | NFR-01 memperoleh bukti yang lebih kuat |
| Evaluasi rekomendasi | Daftar relevan verifikator tersedia | Metrik deskriptif dan konsistensi alasan | Mutu peringkat dapat dilaporkan secara proporsional |
| Evaluasi itinerary skala lebih besar | Jumlah destinasi diperluas | Uji kendala dan perbandingan baseline | Stabilitas jadwal lebih meyakinkan |
| Penilaian kebergunaan | Partisipan dan instrumen disepakati | Skor SUS dan catatan tugas teranonim | Kebergunaan dapat dinyatakan dengan batas sampel |
| Tinjauan kebijakan privasi | Perilaku aplikasi final tetap sesuai dokumen | Versi kebijakan dan catatan persetujuan yang mutakhir | Pernyataan privasi selaras dengan produk |

Tabel 5.3 mengakhiri rangkaian penelusuran yang dimulai dari Tabel 1.1. Pertanyaan pada Bab I dipetakan ke metode pada Bab III, bukti pada Bab III dinilai pada Bab V, dan kekurangan pada Bab V dikembalikan menjadi prasyarat penyempurnaan. Dengan demikian, proposal tidak ditutup dengan kesimpulan bahwa produk sudah sempurna, melainkan dengan daftar pekerjaan yang masih harus dibuktikan.

Sikap ini penting karena produk teknologi informasi sering dinilai dari tampilan saat demonstrasi. Demonstrasi yang berhasil tidak membuktikan bahwa data dapat dipertanggungjawabkan, bahwa kinerja stabil pada perangkat lain, atau bahwa pengguna memahami alasan yang ditampilkan. Evaluasi akademik yang direncanakan pada Bab III dan Bab IV dirancang untuk menjawab pertanyaan-pertanyaan tersebut dengan instrumen yang dapat diulang. Hingga evaluasi itu dilaksanakan, status produk tetap berupa prototipe dengan bukti internal terbatas dan belum production ready.

Pernyataan terakhir ini bukan penolakan terhadap produk, melainkan batas yang disengaja. Dengan menyebut apa yang sudah dan apa yang belum, naskah memberi pembimbing pegangan yang jelas untuk menentukan prioritas tinjauan. Perbaikan berikutnya dapat diarahkan pada data, bukti kinerja, atau kebergunaan sesuai dengan kebutuhan, tanpa mengubah janji awal yang telah ditetapkan pada Bab I.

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
