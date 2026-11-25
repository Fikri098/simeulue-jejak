import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';
import 'package:simeulue_jejak/core/widgets/glass_panel.dart';
import 'package:simeulue_jejak/core/widgets/interactive_surface.dart';
import 'package:simeulue_jejak/core/widgets/parallax_offset.dart';

void main() {
  testWidgets('InteractiveSurface menyediakan label dan selected', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: InteractiveSurface(
            label: 'Pantai Lasikin',
            selected: true,
            onTap: () {},
            child: const Text('Pantai Lasikin'),
          ),
        ),
      ),
    );

    final surface = find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.label == 'Pantai Lasikin',
    );
    expect(surface, findsOneWidget);
    expect(
      tester.getSemantics(surface).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    handle.dispose();
  });

  testWidgets('GlassPanel memakai blur hanya saat efek diizinkan', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: GlassPanel(child: Text('Panel'))),
      ),
    );
    expect(find.byWidgetPredicate((w) => w is BackdropFilter), findsOneWidget);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(body: GlassPanel(child: Text('Panel'))),
        ),
      ),
    );
    expect(find.byWidgetPredicate((w) => w is BackdropFilter), findsNothing);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(2.0)),
        child: MaterialApp(
          home: Scaffold(body: GlassPanel(child: Text('Panel'))),
        ),
      ),
    );
    expect(find.byWidgetPredicate((w) => w is BackdropFilter), findsNothing);
  });

  testWidgets('ParallaxOffset dimatikan saat reduced motion atau teks besar', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ParallaxOffset(scrollOffset: 100, child: Text('Header')),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(ParallaxOffset),
        matching: find.byType(Transform),
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: Scaffold(
            body: ParallaxOffset(scrollOffset: 100, child: Text('Header')),
          ),
        ),
      ),
    );
    expect(
      find.descendant(
        of: find.byType(ParallaxOffset),
        matching: find.byType(Transform),
      ),
      findsNothing,
    );
  });

  test('AppElevation mengikuti peran, bukan angka bebas', () {
    expect(AppElevation.of(AppColors.ink, AppElevationLevel.none), isEmpty);
    expect(
      AppElevation.of(AppColors.ink, AppElevationLevel.medium),
      isNotEmpty,
    );
    expect(
      AppElevation.of(
        AppColors.ink,
        AppElevationLevel.high,
        reduced: true,
      ).first.blurRadius,
      lessThan(AppElevation.highBlur),
    );
  });
}
