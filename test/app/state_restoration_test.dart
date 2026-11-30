import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/app.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/database/app_database.dart';
import 'package:simeulue_jejak/features/profile/data/repositories/profile_repository.dart';
import 'package:simeulue_jejak/features/profile/presentation/screens/pin_gate_screen.dart';

import '../support/privacy_overrides.dart';

void main() {
  testWidgets('TC-32 tab dipulihkan setelah restartAndRestore', (tester) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          acceptedPrivacyConsentOverride,
        ],
        child: const SimeulueJejakApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Peta'),
      ),
    );
    await tester.pump();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );

    await tester.restartAndRestore();
    await tester.pump(const Duration(seconds: 1));

    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );
    // InputDecorator juga memakai IndexedStack; pilih shell 4 tab, bukan internal TextField.
    final stackFinder = find.byWidgetPredicate(
      (widget) => widget is IndexedStack && widget.children.length == 4,
    );
    expect(tester.widget<IndexedStack>(stackFinder).index, 2);
  });

  testWidgets('TC-34 sesi PIN tidak ikut dipulihkan', (tester) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = ProfileRepository(database);
    final profile = await repository.ensureProfile();
    await repository.setPin(profile.id, '1234');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          acceptedPrivacyConsentOverride,
        ],
        child: const SimeulueJejakApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(PinGateScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), '1234');
    await tester.tap(find.text('Buka'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(PinGateScreen), findsNothing);

    await tester.restartAndRestore();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(PinGateScreen), findsOneWidget);
    expect(find.text('1234'), findsNothing);
  });
}
