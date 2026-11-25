import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/database/app_database.dart';
import 'package:simeulue_jejak/core/demo/demo_catalog.dart';
import 'package:simeulue_jejak/features/catalog/presentation/screens/destination_detail_screen.dart';
import 'package:simeulue_jejak/features/catalog/presentation/screens/jelajah_screen.dart';
import 'package:simeulue_jejak/features/itinerary/presentation/screens/rencana_screen.dart';
import 'package:simeulue_jejak/features/profile/data/repositories/profile_repository.dart';
import 'package:simeulue_jejak/features/profile/presentation/screens/pin_gate_screen.dart';
import 'package:simeulue_jejak/features/profile/presentation/screens/profil_screen.dart';

Widget _wrap(Widget child, double scale) {
  return ProviderScope(
    overrides: [
      appDatabaseProvider.overrideWithValue(
        AppDatabase.forTesting(NativeDatabase.memory()),
      ),
    ],
    child: MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: child,
      ),
    ),
  );
}

void main() {
  final firstDestination = DemoCatalog.entries().first.toDomain();

  for (final scale in <double>[1.3, 2.0]) {
    testWidgets('Jelajah @${scale}x tidak overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrap(const JelajahScreen(), scale));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Rencana @${scale}x tidak overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrap(const RencanaScreen(), scale));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Profil @${scale}x tidak overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(_wrap(const ProfilScreen(), scale));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('PinGate @${scale}x tidak overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _wrap(
          const PinGateScreen(
            profile: LocalProfile(id: 'p1', displayName: 'Demo'),
          ),
          scale,
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Detail destinasi @${scale}x tidak overflow', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        _wrap(DestinationDetailScreen(destination: firstDestination), scale),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });
  }
}
