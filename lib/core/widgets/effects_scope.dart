import 'package:material_ui/material_ui.dart';

import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';

/// Guard aksesibilitas untuk efek dekoratif.
///
/// Mengikuti docs/05-design-system.md §5.6: parallax dan blur wajib
/// dikurangi/dimatikan saat reduced motion atau teks sistem besar.
abstract final class EffectsScope {
  static bool reduceEffects(BuildContext context) {
    final media = MediaQuery.of(context);
    return media.disableAnimations ||
        textScaleOf(context) > AppParallax.maxTextScale;
  }

  static bool parallaxAllowed(BuildContext context) => !reduceEffects(context);

  static double textScaleOf(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1);
}
