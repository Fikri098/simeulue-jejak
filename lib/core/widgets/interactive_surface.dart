import 'package:material_ui/material_ui.dart';

import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';
import 'package:simeulue_jejak/core/widgets/effects_scope.dart';

/// Permukaan interaktif dengan state hovered / pressed / focused / disabled.
///
/// `hovered` berguna di web/desktop; di Android state yang dipakai adalah
/// `pressed` dan `focused`. Label wajib diisi agar TalkBack tetap bekerja.
class InteractiveSurface extends StatefulWidget {
  const InteractiveSurface({
    super.key,
    required this.child,
    required this.label,
    this.onTap,
    this.selected = false,
    this.elevation = AppElevationLevel.none,
    this.radius = AppRadius.md,
    this.padding = const EdgeInsets.all(AppSpacing.sm),
  });

  final Widget child;
  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final AppElevationLevel elevation;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  State<InteractiveSurface> createState() => _InteractiveSurfaceState();
}

class _InteractiveSurfaceState extends State<InteractiveSurface> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onTap != null;
  bool get _active => _enabled && (_hovered || _pressed || _focused);

  @override
  Widget build(BuildContext context) {
    final reduced = EffectsScope.reduceEffects(context);
    final color = _resolveColor();
    final border = widget.selected || _focused
        ? AppColors.terracottaInk
        : AppColors.rule;
    final shadows = widget.elevation == AppElevationLevel.none || !_active
        ? const <BoxShadow>[]
        : AppElevation.of(
            AppColors.ink,
            _pressed ? AppElevationLevel.medium : widget.elevation,
            reduced: reduced,
          );

    return Semantics(
      button: _enabled,
      enabled: _enabled,
      selected: widget.selected,
      label: widget.label,
      child: Focus(
        onFocusChange: (focused) => setState(() => _focused = focused),
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() {
            _hovered = false;
            _pressed = false;
          }),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              onTapDown: (_) => setState(() => _pressed = true),
              onTapUp: (_) => setState(() => _pressed = false),
              onTapCancel: () => setState(() => _pressed = false),
              splashColor: AppColors.terracotta.withValues(alpha: 0.12),
              highlightColor: AppColors.terracotta.withValues(alpha: 0.06),
              child: AnimatedContainer(
                duration: reduced ? Duration.zero : AppMotion.fast,
                curve: AppMotion.ease,
                padding: widget.padding,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(widget.radius),
                  border: Border.all(color: border),
                  boxShadow: shadows.isEmpty ? null : shadows,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _resolveColor() {
    if (!_enabled) return _hovered ? AppColors.surfaceAlt : AppColors.surface;
    if (widget.selected || _pressed) return AppColors.sand;
    if (_hovered || _focused) return AppColors.surfaceAlt;
    return AppColors.surface;
  }
}
