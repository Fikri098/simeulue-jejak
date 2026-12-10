import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/core/demo/demo_catalog.dart';
import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/features/catalog/presentation/widgets/destination_card.dart';
import 'package:simeulue_jejak/features/profile/domain/entities/user_preferences.dart';
import 'package:simeulue_jejak/features/recommendation/domain/services/recommendation_engine.dart';

void main() {
  final firstDest = DemoCatalog.entries().first.toDomain();
  // Baseline golden dihasilkan di Windows. Rendering font/platform berbeda di
  // Linux CI, jadi perbandingan piksel lintas-OS dilewati di non-Windows.
  final bool skipNonWindowsGolden = !Platform.isWindows;

  testWidgets('DestinationCard basic golden', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: DestinationCard(
              destination: firstDest,
              saved: false,
              pinned: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(DestinationCard),
      matchesGoldenFile('goldens/destination_card.png'),
    );
  }, skip: skipNonWindowsGolden);

  testWidgets('DestinationCard with recommendation golden', (tester) async {
    const prefs = UserPreferences(
      interests: {'pantai', 'alam'},
      availableMinutesPerDay: 480,
    );
    const engine = RecommendationEngine();
    final recs = engine.rank(
      destinations: DemoCatalog.entries().map((e) => e.toDomain()).toList(),
      preferences: prefs,
    );
    final rec = recs.firstWhere((r) => r.destination.id == firstDest.id);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: DestinationCard(
              destination: firstDest,
              recommendation: rec,
              saved: true,
              pinned: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(DestinationCard),
      matchesGoldenFile('goldens/destination_card_rec.png'),
    );
  }, skip: skipNonWindowsGolden);
}
