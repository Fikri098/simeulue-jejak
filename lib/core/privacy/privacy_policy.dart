/// Teks kebijakan privasi untuk prototipe akademik Simeulue Jejak.
///
/// Pernyataan di bawah sengaja mengikuti implementasi aktual: penyimpanan
/// lokal Drift, pengunduhan katalog publik dari Supabase, izin lokasi sesuai
/// permintaan, dan logger lokal tanpa jaringan. Tidak ada nama, kontak, atau
/// alamat yang mengarang identitas pengelola.
const String privacyPolicyVersion = '1.0';

const String privacyPolicyTitle = 'Kebijakan Privasi';

const String privacyConsentSummary =
    'Aplikasi menyimpan preferensi, rencana perjalanan, dan PIN dalam bentuk '
    'hash hanya di perangkat. Katalog publik diunduh dari Supabase; tidak ada '
    'data pribadi yang diunggah, tidak ada analytics, dan tidak ada pelaporan '
    'kerusakan eksternal. Lokasi hanya diminta saat tombol lokasi pada peta '
    'ditekan dan dapat ditolak.';

class PrivacyPolicySection {
  const PrivacyPolicySection({required this.heading, required this.body});

  final String heading;
  final String body;
}

const List<PrivacyPolicySection> privacyPolicySections = <PrivacyPolicySection>[
  PrivacyPolicySection(
    heading: '1. Lingkup',
    body:
        'Kebijakan ini berlaku untuk prototipe Android Simeulue Jejak. '
        'Aplikasi tidak memiliki akun, tidak mendaftarkan pengguna, dan '
        'tidak menyediakan layanan produksi atau dukungan pelanggan.',
  ),
  PrivacyPolicySection(
    heading: '2. Data yang disimpan di perangkat',
    body:
        'Aplikasi menyimpan nama tampilan, preferensi rekomendasi '
        '(minat, waktu, moda transportasi, dan ukuran teks), destinasi '
        'yang ditandai, rencana perjalanan, laporan data usang, metadata '
        'sinkronisasi, serta catatan persetujuan kebijakan. PIN disimpan '
        'sebagai hash bergaram, bukan teks asli, dan hanya mengunci '
        'antarmuka; PIN bukan autentikasi akun.',
  ),
  PrivacyPolicySection(
    heading: '3. Data yang dikirim',
    body:
        'Sinkronisasi hanya mengunduh konten katalog publik dari '
        'Supabase. Preferensi, rencana, laporan, dan PIN tidak dikirim ke '
        'server. Aplikasi tidak memakai layanan analytics, iklan, '
        'notifikasi push, atau pelaporan kerusakan pihak ketiga.',
  ),
  PrivacyPolicySection(
    heading: '4. Lokasi',
    body:
        'Izin lokasi diminta hanya saat pengguna menekan tombol lokasi '
        'pada tab Peta. Permintaan dapat ditolak; aplikasi tetap dapat '
        'memakai peta dan destinasi tersimpan. Posisi yang diperoleh '
        'dipakai untuk menampilkan titik dan arah pada layar, tidak '
        'disimpan ke server. Izin dapat dicabut melalui pengaturan '
        'Android perangkat.',
  ),
  PrivacyPolicySection(
    heading: '5. Log perangkat',
    body:
        'Logger aplikasi hanya menulis ringkasan kejadian ke log '
        'perangkat untuk diagnosis lokal. Pola yang menyerupai URL, '
        'token, kunci, kata sandi, atau PIN disamarkan sebelum ditulis. '
        'Isi log tidak dikirim ke pihak ketiga.',
  ),
  PrivacyPolicySection(
    heading: '6. Penyimpanan dan penghapusan',
    body:
        'Data disimpan di perangkat sampai pengguna menghapusnya. '
        'Tombol "Hapus data pribadi" pada tab Profil mengatur ulang '
        'preferensi ke nilai awal serta menghapus rencana, laporan usang, '
        'nama tampilan, dan PIN. Katalog publik dan cache peta tidak '
        'terhapus; cache peta dapat dihapus terpisah melalui tombol pada '
        'tab Peta. Catatan versi kebijakan yang disetujui tetap disimpan '
        'agar status persetujuan dapat ditampilkan kembali.',
  ),
  PrivacyPolicySection(
    heading: '7. Persetujuan dan perubahan',
    body:
        'Persetujuan diminta saat aplikasi pertama kali dibuka dan '
        'dapat dilihat lagi pada tab Profil. Versi kebijakan dicatat '
        'bersama waktu persetujuan. Apabila versi berubah, aplikasi '
        'meminta persetujuan ulang.',
  ),
  PrivacyPolicySection(
    heading: '8. Pertanyaan',
    body:
        'Prototipe ini tidak menyediakan akun atau layanan pelanggan. '
        'Pertanyaan teknis disampaikan melalui pengelola proyek akademik '
        'yang terkait dengan prototipe ini.',
  ),
];
