import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:simeulue_jejak/app/app.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/database/app_database.dart';
import 'package:simeulue_jejak/core/privacy/privacy_policy.dart';
import 'package:simeulue_jejak/core/privacy/privacy_repository.dart';
import 'package:simeulue_jejak/features/profile/presentation/screens/privacy_policy_screen.dart';

Widget _appWithDatabase(AppDatabase database) {
  return ProviderScope(
    overrides: [appDatabaseProvider.overrideWithValue(database)],
    child: const SimeulueJejakApp(),
  );
}

Future<void> _pumpStartup(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump();
}

void main() {
  testWidgets(
    'FC-04 persetujuan pertama kali: Nanti tidak menyimpan, Setuju persist',
    (tester) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);
      final privacyRepository = PrivacyRepository(database);

      await tester.pumpWidget(_appWithDatabase(database));
      await _pumpStartup(tester);

      expect(find.text(privacyPolicyTitle), findsOneWidget);
      expect(find.text('Setuju'), findsOneWidget);
      expect(find.text('Nanti'), findsOneWidget);

      await tester.tap(find.text('Nanti'));
      await tester.pump();
      expect(find.text(privacyPolicyTitle), findsNothing);
      expect(
        await privacyRepository.hasAccepted(privacyPolicyVersion),
        isFalse,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(_appWithDatabase(database));
      await _pumpStartup(tester);

      expect(find.text(privacyPolicyTitle), findsOneWidget);
      await tester.tap(find.text('Setuju'));
      await tester.pump();
      expect(find.text(privacyPolicyTitle), findsNothing);
      expect(await privacyRepository.hasAccepted(privacyPolicyVersion), isTrue);
    },
  );

  testWidgets('FC-05 halaman kebijakan menampilkan seluruh bagian', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PrivacyPolicyScreen()));

    expect(find.text('Versi $privacyPolicyVersion'), findsOneWidget);
    for (final section in privacyPolicySections) {
      final heading = find.text(section.heading);
      await tester.scrollUntilVisible(heading, 100);
      expect(heading, findsOneWidget);
    }
  });
}
