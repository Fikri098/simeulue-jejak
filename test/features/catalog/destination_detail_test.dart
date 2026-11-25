import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/core/geo/lat_lng.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/catalog/presentation/screens/destination_detail_screen.dart';

void main() {
  testWidgets('TC-03 jam buka kosong ditandai "belum terverifikasi"', (
    tester,
  ) async {
    const destination = Destination(
      id: 'd1',
      name: 'Destinasi Demo',
      description: 'Deskripsi',
      category: 'alam',
      location: LatLng(-2.5, 96.0),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(
            db.AppDatabase.forTesting(NativeDatabase.memory()),
          ),
        ],
        child: const MaterialApp(
          home: DestinationDetailScreen(destination: destination),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Jam belum terverifikasi'), findsOneWidget);
  });
}
