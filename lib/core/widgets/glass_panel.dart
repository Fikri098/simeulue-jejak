import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';
import 'package:simeulue_jejak/core/widgets/effects_scope.dart';

/// Panel glassmorphism untuk permukaan fungsional (kontrol peta, header sticky).
///
/// Dilarang dipakai sebagai latar kartu daftar atau form panjang.
/// Scrim solid menjaga kontras teks ≥ 4.5:1 di atas tile peta.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.sm),
    this.elevation = AppElevationLevel.medium,
    this.radius = AppRadius.lg,
    this.useBlur = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final AppElevationLevel elevation;
  final double radius;
  final bool useBlur;

  @override
  Widget build(BuildContext context) {
    final reduced = EffectsScope.reduceEffects(context);
    final blur = useBlur && !reduced;

    final panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(
          alpha: blur ? AppGlass.surfaceAlpha : 1,
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: AppColors.rule.withValues(
            alpha: blur ? AppGlass.borderAlpha : 1,
          ),
        ),
        boxShadow: elevation == AppElevationLevel.none
            ? null
            : AppElevation.of(AppColors.ink, elevation, reduced: reduced),
      ),
      child: child,
    );

    if (!blur) return panel;

    return RepaintBoundary(
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: AppGlass.sigma,
          sigmaY: AppGlass.sigma,
        ),
        child: panel,
      ),
    );
  }
}
