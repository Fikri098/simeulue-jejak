import 'package:material_ui/material_ui.dart';

import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';
import 'package:simeulue_jejak/core/widgets/effects_scope.dart';

/// Lapisan latar dengan parallax scroll-linked.
///
/// Dipakai hanya pada header/status non-kritis. Faktor dibatasi token
/// dan efek dimatikan saat reduced motion / teks besar.
class ParallaxOffset extends StatelessWidget {
  const ParallaxOffset({
    super.key,
    required this.scrollOffset,
    required this.child,
    this.factor = AppParallax.maxFactor,
  });

  final double scrollOffset;
  final Widget child;
  final double factor;

  @override
  Widget build(BuildContext context) {
    if (!EffectsScope.parallaxAllowed(context)) return child;

    final safeFactor = factor.clamp(0.0, AppParallax.maxFactor);
    final shift = (scrollOffset * safeFactor).clamp(
      -AppParallax.maxOffset,
      AppParallax.maxOffset,
    );
    return Transform.translate(offset: Offset(0, shift), child: child);
  }
}
