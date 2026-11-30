import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/app.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/database/app_database.dart';

import '../support/privacy_overrides.dart';

class _FailingOnceCatalogNotifier extends CatalogNotifier {
  int _calls = 0;

  @override
  Future<void> load() async {
    _calls++;
    if (_calls == 1) throw StateError('simulasi kegagalan penyimpanan lokal');
    await super.load();
  }
}

void main() {
  testWidgets(
    'kegagalan startup menampilkan error + retry, bukan spinner permanen',
    (WidgetTester tester) async {
      final database = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(database.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            catalogProvider.overrideWith(_FailingOnceCatalogNotifier.new),
            acceptedPrivacyConsentOverride,
          ],
          child: const SimeulueJejakApp(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Gagal memuat aplikasi'), findsOneWidget);
      expect(find.text('Coba lagi'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);

      await tester.tap(find.text('Coba lagi'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Gagal memuat aplikasi'), findsNothing);
      expect(find.text('Jelajah'), findsWidgets);
      expect(find.text('Profil'), findsWidgets);
    },
  );
}
