/// Konfigurasi runtime yang disuntikkan melalui `--dart-define-from-file`.
///
/// Tidak ada URL, kunci, atau PIN yang ditulis permanen di source code.
class AppConfig {
  final String supabaseUrl;
  final String supabaseAnonKey;
  final bool forceDemo;

  /// Default aman: tanpa define, aplikasi berjalan dengan data demo.
  const AppConfig({
    this.supabaseUrl = '',
    this.supabaseAnonKey = '',
    this.forceDemo = true,
  });

  static AppConfig fromEnvironment() {
    return const AppConfig(
      supabaseUrl: String.fromEnvironment('SUPABASE_URL'),
      supabaseAnonKey: String.fromEnvironment('SUPABASE_ANON_KEY'),
      forceDemo: bool.fromEnvironment('FORCE_DEMO', defaultValue: true),
    );
  }

  /// Fail-fast untuk build release. Tanpa guard ini, APK dapat terdistribusi
  /// sebagai demo atau tanpa endpoint sehingga fitur inti tampak rusak.
  /// Tidak memeriksa isi kunci; hanya memastikan keduanya disuntikkan.
  static void assertReleaseConfig(AppConfig config, {required bool isRelease}) {
    if (!isRelease) return;
    if (config.forceDemo) {
      throw StateError(
        'Build release harus memakai FORCE_DEMO=false. '
        'Tambahkan --dart-define=FORCE_DEMO=false pada perintah build.',
      );
    }
    if (!config.hasSupabaseConfig) {
      throw StateError(
        'Build release harus menyuntik SUPABASE_URL dan SUPABASE_ANON_KEY '
        'melalui --dart-define-from-file atau --dart-define.',
      );
    }
  }

  AppConfig copyWith({
    String? supabaseUrl,
    String? supabaseAnonKey,
    bool? forceDemo,
  }) {
    return AppConfig(
      supabaseUrl: supabaseUrl ?? this.supabaseUrl,
      supabaseAnonKey: supabaseAnonKey ?? this.supabaseAnonKey,
      forceDemo: forceDemo ?? this.forceDemo,
    );
  }

  /// Dipakai bila inisialisasi Supabase gagal: sinkronisasi tidak dicoba,
  /// tetapi katalog lokal dan seluruh fitur offline tetap tersedia.
  AppConfig get withoutSupabase =>
      copyWith(supabaseUrl: '', supabaseAnonKey: '');

  bool get hasSupabaseConfig =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;

  /// Ringkasan aman untuk ditampilkan di UI. Tidak pernah memuat kunci.
  String get syncConfigLabel {
    if (!hasSupabaseConfig) return 'Supabase belum dikonfigurasi';
    final uri = Uri.tryParse(supabaseUrl);
    final host = uri?.host ?? 'host tidak dikenal';
    return 'Supabase terkonfigurasi ($host)';
  }
}
