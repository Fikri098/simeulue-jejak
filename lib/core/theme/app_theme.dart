import 'package:material_ui/material_ui.dart';

import 'tokens/app_tokens.dart';

abstract final class AppColors {
  static const deepSea = Color(0xFF102A3B);
  static const sand = Color(0xFFE9D8B4);

  /// Aksen dekoratif (splash/highlight). Untuk teks, ikon, border status,
  /// dan latar tombol pakai [terracottaInk] yang memenuhi kontras WCAG.
  static const terracotta = Color(0xFFE76F51);

  /// Aksen dekoratif non-teks. Untuk teks/status sukses pakai
  /// [coastalGreenInk] yang memenuhi kontras WCAG.
  static const coastalGreen = Color(0xFF2A9D8F);

  static const ink = Color(0xFF1B1B1B);
  static const surface = Color(0xFFFBF7EF);
  static const surfaceAlt = Color(0xFFF1E9D8);
  static const rule = Color(0xFFD8CEBB);
  static const inkMuted = Color(0xFF4A4A47);
  static const tertiaryContainer = Color(0xFFCDEEE8);
  static const onTertiaryContainer = Color(0xFF0B3B35);
  static const danger = Color(0xFFB3261E);
  static const dangerSurface = Color(0xFFFFDAD6);
  static const demoSurface = Color(0xFFFFE8D6);

  /// Terakota untuk teks/icon/border pada permukaan terang dan latar
  /// FilledButton. 6.34:1 vs putih, 5.93:1 vs [surface], 4.51:1 vs [sand].
  static const terracottaInk = Color(0xFFA83B20);

  /// Hijau pesisir untuk teks/status online-sukses.
  /// 6.10:1 vs [surface], 5.27:1 vs [tertiaryContainer].
  static const coastalGreenInk = Color(0xFF17695F);
}

ThemeData buildAppTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.deepSea,
    onPrimary: Colors.white,
    secondary: AppColors.terracottaInk,
    onSecondary: Colors.white,
    tertiary: AppColors.coastalGreenInk,
    onTertiary: Colors.white,
    error: AppColors.danger,
    onError: Colors.white,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    surfaceContainerHighest: AppColors.sand,
    onSurfaceVariant: AppColors.inkMuted,
    outline: AppColors.inkMuted,
    outlineVariant: AppColors.rule,
    shadow: Colors.transparent,
    scrim: Color(0x88000000),
    inverseSurface: AppColors.deepSea,
    onInverseSurface: Colors.white,
    inversePrimary: AppColors.sand,
    primaryContainer: AppColors.sand,
    onPrimaryContainer: AppColors.deepSea,
    secondaryContainer: Color(0xFFFFD9CC),
    onSecondaryContainer: Color(0xFF5B1E0E),
    tertiaryContainer: Color(0xFFCDEEE8),
    onTertiaryContainer: Color(0xFF0B3B35),
    errorContainer: AppColors.dangerSurface,
    onErrorContainer: Color(0xFF410E0B),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.surface,
    fontFamily: 'PlusJakartaSans',
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        fontFamily: 'Fraunces',
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: AppColors.deepSea,
      ),
      headlineSmall: TextStyle(
        fontFamily: 'Fraunces',
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: AppColors.deepSea,
      ),
      titleLarge: TextStyle(
        fontFamily: 'Fraunces',
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: AppColors.deepSea,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: AppColors.deepSea,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.deepSea,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: AppColors.ink),
      bodyMedium: TextStyle(fontSize: 16, height: 1.45, color: AppColors.ink),
      bodySmall: TextStyle(
        fontSize: 12,
        height: 1.4,
        color: AppColors.inkMuted,
      ),
      labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      labelSmall: TextStyle(
        fontFamily: 'IBMPlexMono',
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: AppColors.inkMuted,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.deepSea,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Fraunces',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: Colors.white,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.sand,
      elevation: 0,
      height: 64,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AppColors.deepSea : AppColors.inkMuted,
        );
      }),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.rule),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.terracottaInk,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, AppSpacing.touchMin),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.deepSea,
        minimumSize: const Size(0, 46),
        side: const BorderSide(color: AppColors.deepSea),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        borderSide: const BorderSide(color: AppColors.rule),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        borderSide: const BorderSide(color: AppColors.rule),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        borderSide: const BorderSide(color: AppColors.deepSea, width: 1.6),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.sand,
      side: const BorderSide(color: AppColors.rule),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.rule,
      thickness: 1,
      space: 1,
    ),
  );
}
