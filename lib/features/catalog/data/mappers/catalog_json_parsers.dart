import 'dart:convert';

/// Parser aman untuk JSON Supabase / Drift.
String requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String && value.trim().isNotEmpty) return value.trim();
  throw FormatException('Field $key wajib berupa teks');
}

String? optionalString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  return value is String && value.trim().isNotEmpty ? value.trim() : null;
}

double requiredDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  final parsed = _asDouble(value);
  if (parsed == null) throw FormatException('Field $key wajib berupa angka');
  return parsed;
}

double? optionalDouble(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  return _asDouble(value);
}

int requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  final parsed = _asInt(value);
  if (parsed == null) throw FormatException('Field $key wajib berupa bulat');
  return parsed;
}

int? optionalInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  return _asInt(value);
}

bool? optionalBool(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is bool) return value;
  if (value is String) {
    if (value.toLowerCase() == 'true') return true;
    if (value.toLowerCase() == 'false') return false;
  }
  if (value is num) return value != 0;
  return null;
}

DateTime requiredDateTime(Map<String, dynamic> json, String key) {
  final parsed = optionalDateTime(json[key]);
  if (parsed == null) throw FormatException('Field $key wajib berupa waktu');
  return parsed;
}

DateTime? optionalDateTime(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value.toUtc();
  if (value is String) return DateTime.tryParse(value)?.toUtc();
  return null;
}

double? _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int? _asInt(Object? value) {
  if (value is num) return value.round();
  if (value is String) return int.tryParse(value);
  return null;
}

Map<String, dynamic>? decodeJsonObject(String raw) {
  if (raw.trim().isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    return decoded is Map<String, dynamic> ? decoded : null;
  } on FormatException {
    return null;
  }
}
