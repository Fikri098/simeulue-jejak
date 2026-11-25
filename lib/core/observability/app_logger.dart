import 'dart:developer' as developer;

import 'package:flutter/foundation.dart' show kDebugMode;

enum AppLogLevel { info, warning, error }

class AppLogEntry {
  const AppLogEntry({
    required this.time,
    required this.level,
    required this.source,
    required this.message,
  });

  final DateTime time;
  final AppLogLevel level;
  final String source;
  final String message;

  @override
  String toString() =>
      '${time.toIso8601String()} [${_label(level)}] $source: $message';

  static String _label(AppLogLevel level) => switch (level) {
    AppLogLevel.info => 'INFO',
    AppLogLevel.warning => 'WARN',
    AppLogLevel.error => 'ERROR',
  };
}

/// Logger lokal tanpa jaringan.
///
/// Semua teks dinamis disanitasi sebelum disimpan atau dikirim ke logcat.
/// Exception mentah tidak pernah dipakai sebagai pesan: `Object.toString()`
/// dapat memuat URL, kunci, atau token.
class AppLogger {
  AppLogger._();

  static const int _maxEntries = 50;
  static const int _maxMessageLength = 400;
  static const int _maxDetailLength = 800;

  static final List<AppLogEntry> _entries = <AppLogEntry>[];

  static final RegExp _urlPattern = RegExp(
    r'https?://[^\s]+',
    caseSensitive: false,
  );
  static final RegExp _jwtPattern = RegExp(
    r'eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+',
  );
  static final RegExp _supabaseKeyPattern = RegExp(
    r'sb_(?:publishable|secret)_[A-Za-z0-9_-]{8,}',
    caseSensitive: false,
  );
  static final RegExp _sensitiveAssignmentPattern = RegExp(
    r'(\b(?:supabase_url|supabase_anon_key|api[_-]?key|token|password|pin|secret)\s*[:=]\s*)([^\s,;]+)',
    caseSensitive: false,
  );

  static List<AppLogEntry> get entries => List.unmodifiable(_entries);

  static void clear() => _entries.clear();

  static void info(String message, {String source = 'app'}) {
    _record(level: AppLogLevel.info, source: source, message: message);
  }

  static void warning(String message, {String source = 'app'}) {
    _record(level: AppLogLevel.warning, source: source, message: message);
  }

  static void error(
    String message,
    Object error,
    StackTrace? stackTrace, {
    String source = 'app',
  }) {
    final detail = stackTrace?.toString();
    _record(
      level: AppLogLevel.error,
      source: source,
      message: '$message (${error.runtimeType})',
      detail: detail,
    );
  }

  static String redact(String input) {
    var text = input.replaceAll(_urlPattern, '[URL dihapus]');
    text = text.replaceAll(_jwtPattern, '[token dihapus]');
    text = text.replaceAll(_supabaseKeyPattern, '[kunci dihapus]');
    text = text.replaceAllMapped(
      _sensitiveAssignmentPattern,
      (match) => '${match.group(1)}[dihapus]',
    );
    return _truncate(text, _maxMessageLength);
  }

  static void _record({
    required AppLogLevel level,
    required String source,
    required String message,
    String? detail,
  }) {
    final entry = AppLogEntry(
      time: DateTime.now().toUtc(),
      level: level,
      source: redact(source),
      message: redact(message),
    );
    _entries.add(entry);
    if (_entries.length > _maxEntries) {
      _entries.removeAt(0);
    }

    developer.log(
      entry.toString(),
      name: 'simeuluejejak',
      level: _levelValue(level),
    );
    if (detail != null && kDebugMode) {
      final sanitizedDetail = redact(detail);
      developer.log(
        sanitizedDetail.substring(
          0,
          sanitizedDetail.length < _maxDetailLength
              ? sanitizedDetail.length
              : _maxDetailLength,
        ),
        name: 'simeuluejejak.detail',
        level: _levelValue(level),
      );
    }
  }

  static String _truncate(String value, int maxLength) =>
      value.length <= maxLength ? value : '${value.substring(0, maxLength)}…';

  static int _levelValue(AppLogLevel level) => switch (level) {
    AppLogLevel.info => 800,
    AppLogLevel.warning => 900,
    AppLogLevel.error => 1000,
  };
}
