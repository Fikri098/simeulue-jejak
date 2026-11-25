import 'package:material_ui/material_ui.dart';

/// Token jarak. Tidak ada magic number di widget; pakai ini.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;

  /// Jarak minimum antar elemen sentuh dan tepi layar (thumb zone).
  static const double touchMin = 48;
  static const double touchPrimary = 56;
}

/// Token radius. Bervariasi by peran, bukan seragam.
abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 6;
  static const double md = 10;
  static const double lg = 14;
  static const double xl = 20;
  static const double pill = 999;
}

/// Token durasi transisi. 150-250 ms, tidak dekoratif.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 250);
  static const Curve ease = Curves.easeOutCubic;
}

/// Tingkat elevasi. Dipakai hanya untuk permukaan transient/overlay.
enum AppElevationLevel { none, low, medium, high }

/// Token bayangan. Warna disuntikkan pemanggil (AppColors/ColorScheme),
/// bukan Color(0xFF...) di widget.
abstract final class AppElevation {
  static const double lowDy = 1;
  static const double lowBlur = 4;
  static const double lowAlpha = 0.10;
  static const double mediumDy = 3;
  static const double mediumBlur = 10;
  static const double mediumAlpha = 0.14;
  static const double highDy = 6;
  static const double highBlur = 20;
  static const double highAlpha = 0.18;

  static List<BoxShadow> of(
    Color color,
    AppElevationLevel level, {
    bool reduced = false,
  }) {
    final factor = reduced ? 0.35 : 1.0;
    switch (level) {
      case AppElevationLevel.none:
        return const <BoxShadow>[];
      case AppElevationLevel.low:
        return <BoxShadow>[
          BoxShadow(
            color: color.withValues(alpha: lowAlpha * factor),
            offset: Offset(0, lowDy * factor),
            blurRadius: lowBlur * factor,
          ),
        ];
      case AppElevationLevel.medium:
        return <BoxShadow>[
          BoxShadow(
            color: color.withValues(alpha: mediumAlpha * factor),
            offset: Offset(0, mediumDy * factor),
            blurRadius: mediumBlur * factor,
          ),
        ];
      case AppElevationLevel.high:
        return <BoxShadow>[
          BoxShadow(
            color: color.withValues(alpha: highAlpha * factor),
            offset: Offset(0, highDy * factor),
            blurRadius: highBlur * factor,
          ),
        ];
    }
  }
}

/// Token glassmorphism untuk panel fungsional, bukan latar daftar.
abstract final class AppGlass {
  static const double sigma = 8;
  static const double reducedSigma = 3;
  static const double surfaceAlpha = 0.88;
  static const double borderAlpha = 0.55;
  static const double scrimAlpha = 0.32;
}

/// Batas aman parallax scrolling.
abstract final class AppParallax {
  static const double maxFactor = 0.20;
  static const double maxTextScale = 1.3;
  static const double maxOffset = 24;
}
