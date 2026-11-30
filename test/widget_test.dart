import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simeulue_jejak/app/app.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/database/app_database.dart';

import 'support/privacy_overrides.dart';

void main() {
  testWidgets('aplikasi menampilkan shell navigasi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(
            AppDatabase.forTesting(NativeDatabase.memory()),
          ),
          acceptedPrivacyConsentOverride,
        ],
        child: const SimeulueJejakApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Jelajah'), findsWidgets);
    expect(find.text('Rencana'), findsWidgets);
    expect(find.text('Peta'), findsWidgets);
    expect(find.text('Profil'), findsWidgets);
  });
}
