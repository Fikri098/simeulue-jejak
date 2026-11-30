import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/app/app.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/database/app_database.dart';

import '../support/privacy_overrides.dart';

void main() {
  testWidgets('shell: setiap kontrol utama punya label Semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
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

      // Tab navigasi (label disediakan NavigationBar; dicek via teks)
      expect(find.text('Jelajah'), findsWidgets);
      expect(find.text('Rencana'), findsWidgets);
      expect(find.text('Peta'), findsWidgets);
      expect(find.text('Profil'), findsWidgets);

      // Jelajah: tombol refresh
      expect(find.bySemanticsLabel('Muat ulang katalog'), findsOneWidget);

      // Jelajah: 3 aksi pada kartu demo
      expect(
        find.bySemanticsLabel(RegExp('Simpan destinasi|Hapus simpanan')),
        findsWidgets,
      );
      expect(
        find.bySemanticsLabel(RegExp('Tambah ke rencana|Hapus dari rencana')),
        findsWidgets,
      );
      expect(
        find.bySemanticsLabel(RegExp('Laporkan data usang')),
        findsWidgets,
      );

      // Mode tabs menyatakan state terpilih
      expect(find.bySemanticsLabel(RegExp('Semua, .* item')), findsWidgets);
      expect(
        find.bySemanticsLabel(RegExp('Rekomendasi, .* item')),
        findsWidgets,
      );
    } finally {
      handle.dispose();
    }
  });
}
