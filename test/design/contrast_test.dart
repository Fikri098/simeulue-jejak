import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:simeulue_jejak/core/theme/app_theme.dart';

/// Rasio kontras WCAG 2.1 dihitung dari token, bukan dari nilai hex yang
/// ditulis ulang di widget. Mengunci perbaikan kontras aksen.
double _channel(int value) {
  final c = value / 255.0;
  return c <= 0.03928
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
}

double _luminance(Color color) {
  final argb = color.toARGB32();
  return 0.2126 * _channel((argb >> 16) & 0xFF) +
      0.7152 * _channel((argb >> 8) & 0xFF) +
      0.0722 * _channel(argb & 0xFF);
}

double _contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('Kontras aksen pada permukaan terang', () {
    test('teks putih di atas tombol utama minimal 4.5:1', () {
      expect(
        _contrast(Colors.white, AppColors.terracottaInk),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('terakota sebagai teks di atas surface minimal 4.5:1', () {
      expect(
        _contrast(AppColors.terracottaInk, AppColors.surface),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('terakota sebagai border UI di atas sand minimal 3:1', () {
      expect(
        _contrast(AppColors.terracottaInk, AppColors.sand),
        greaterThanOrEqualTo(3.0),
      );
    });

    test('hijau pesisir sebagai teks status minimal 4.5:1', () {
      expect(
        _contrast(AppColors.coastalGreenInk, AppColors.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(AppColors.coastalGreenInk, AppColors.tertiaryContainer),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('teks dasar tetap memenuhi kontras', () {
      expect(
        _contrast(AppColors.ink, AppColors.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(AppColors.inkMuted, AppColors.surface),
        greaterThanOrEqualTo(4.5),
      );
    });
  });

  test('ColorScheme memakai token aksen yang lolos kontras', () {
    final scheme = buildAppTheme().colorScheme;
    expect(scheme.secondary, AppColors.terracottaInk);
    expect(scheme.onSecondary, Colors.white);
    expect(scheme.tertiary, AppColors.coastalGreenInk);
    expect(scheme.onTertiary, Colors.white);
  });
}
