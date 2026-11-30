# 24. Draf patch F-09 — restorasi tab dan jalur rencana tersimpan (diterapkan dan diverifikasi 29 Nov 2026)

Status dokumen: draf teknis 27 Nov 2026, diverifikasi ulang 29 Nov 2026. Patch sudah **diterapkan** ke `lib/` dan `test/` sesuai permintaan eksplisit dan telah lulus `flutter analyze`, `flutter test` (**83 passed, 0 failed**), `git diff --check`, serta build debug. Ini tetap validasi internal, bukan persetujuan pembimbing. Hasil verifikasi aktual tercatat di [`23-f09-lifecycle-state-restoration.md`](23-f09-lifecycle-state-restoration.md) §23.9.

## 24.1 Prinsip perbaikan

| Prinsip | Keputusan |
|---|---|
| State dipulihkan | Hanya indeks tab navigasi. |
| State sengaja tidak dipulihkan | `sessionProvider`, PIN, `_started`, `_startupError`, draft parameter, filter, dan kamera peta. |
| Persistensi existing | `ItineraryRepository.loadLatest()` dipakai lewat tombol eksplisit, bukan autosave. |
| API Flutter | SDK terpasang memakai `MaterialApp.restorationScopeId`; `restorationId` pada `MaterialApp` tidak tersedia. |
| Lokasi `RestorationMixin` | Harus berada **di bawah** `RootRestorationScope` yang dibuat `MaterialApp`. Meletakkannya di `_SimeulueJejakAppState` (di atas `MaterialApp`) membuat restorasi diam-diam nonaktif. |
| Verifikasi | Widget test memakai `tester.restartAndRestore()`; `RestorationTester` tidak tersedia di SDK terpasang. |

Bukti pendukung: `AndroidManifest.xml:16` (`configChanges`), baseline `am kill` di [`23-f09-lifecycle-state-restoration.md`](23-f09-lifecycle-state-restoration.md) §23.6, dan [`evidence/f09_lifecycle_baseline.txt`](evidence/f09_lifecycle_baseline.txt).

## 24.2 Patch A — `lib/app/app.dart`

### 24.2.1 Hapus `_index` dari state aplikasi

```diff
 class _SimeulueJejakAppState extends ConsumerState<SimeulueJejakApp> {
-  int _index = 0;
   bool _started = false;
   String? _startupError;
```

### 24.2.2 Ganti cabang shell memakai widget restorable

```diff
     } else {
-      body = Scaffold(
-        body: IndexedStack(
-          index: _index,
-          children: const [
-            JelajahScreen(),
-            RencanaScreen(),
-            PetaScreen(),
-            ProfilScreen(),
-          ],
-        ),
-        bottomNavigationBar: NavigationBar(
-          selectedIndex: _index,
-          onDestinationSelected: (value) => setState(() => _index = value),
-          destinations: const [
-            NavigationDestination(
-              icon: Icon(Icons.explore_outlined),
-              selectedIcon: Icon(Icons.explore),
-              label: 'Jelajah',
-            ),
-            NavigationDestination(
-              icon: Icon(Icons.route_outlined),
-              selectedIcon: Icon(Icons.route),
-              label: 'Rencana',
-            ),
-            NavigationDestination(
-              icon: Icon(Icons.map_outlined),
-              selectedIcon: Icon(Icons.map),
-              label: 'Peta',
-            ),
-            NavigationDestination(
-              icon: Icon(Icons.person_outline),
-              selectedIcon: Icon(Icons.person),
-              label: 'Profil',
-            ),
-          ],
-        ),
-      );
+      body = const _RestorableShell();
     }
```

### 24.2.3 Aktifkan scope restorasi pada `MaterialApp`

```diff
       child: MaterialApp(
         title: 'Simeulue Jejak',
+        restorationScopeId: 'simeulue-jejak',
         debugShowCheckedModeBanner: false,
```

### 24.2.4 Tambahkan `_RestorableShell` di akhir `lib/app/app.dart`

```dart
class _RestorableShell extends StatefulWidget {
  const _RestorableShell();

  @override
  State<_RestorableShell> createState() => _RestorableShellState();
}

class _RestorableShellState extends State<_RestorableShell>
    with RestorationMixin<_RestorableShell> {
  final RestorableInt _tabIndex = RestorableInt(0);

  @override
  String get restorationId => 'nav_shell';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    super.restoreState(oldBucket, initialRestore);
    registerForRestoration(_tabIndex, 'index');
  }

  @override
  void dispose() {
    _tabIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tabIndex.value,
        children: const [
          JelajahScreen(),
          RencanaScreen(),
          PetaScreen(),
          ProfilScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex.value,
        onDestinationSelected: (value) =>
            setState(() => _tabIndex.value = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Jelajah',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route),
            label: 'Rencana',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Peta',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
```

Catatan implementasi:

- Tidak ada import baru: `package:material_ui/material_ui.dart` sudah mengekspor `package:flutter/widgets.dart`, tempat `RestorationMixin`, `RestorationBucket`, dan `RestorableInt` berada. Hal ini tetap harus dikonfirmasi oleh `flutter analyze`.
- `sessionProvider` tidak pernah didaftarkan ke bundle. Setelah process death, `PinGateScreen` tetap muncul untuk profil ber-PIN.
- `MaterialApp.home` berada di bawah `RootRestorationScope` yang dibuat `WidgetsApp` dari `restorationScopeId`, sehingga `registerForRestoration` memiliki bucket induk.

## 24.3 Patch B — `lib/features/itinerary/presentation/screens/rencana_screen.dart`

Tujuan: memakai `ItineraryRepository.loadLatest()` (`itinerary_repository.dart:87-129`) agar rencana tersimpan tidak terasa hilang setelah process death. Tombol eksplisit dipilih supaya draft yang sedang disusun tidak ditimpa tanpa persetujuan pengguna.

### 24.3.1 Import dan field

```diff
 import 'package:simeulue_jejak/app/providers.dart';
+import 'package:simeulue_jejak/core/observability/app_logger.dart';
 import 'package:simeulue_jejak/core/theme/app_theme.dart';
@@
   ItineraryPlan? _plan;
   String? _message;
+  bool _loadingSaved = false;
```

### 24.3.2 Tombol di panel parameter

```diff
                     label: const Text('Susun rencana'),
                   ),
                 ),
+                const SizedBox(height: AppSpacing.sm),
+                SizedBox(
+                  width: double.infinity,
+                  child: OutlinedButton.icon(
+                    onPressed: _loadingSaved ? null : _loadLatest,
+                    icon: const Icon(Icons.history, size: 18),
+                    label: Text(
+                      _loadingSaved ? 'Memuat rencana...' : 'Muat rencana tersimpan',
+                    ),
+                  ),
+                ),
               ],
```

### 24.3.3 Metode `_loadLatest`

```dart
  Future<void> _loadLatest() async {
    final profile = ref.read(profileProvider).profile;
    if (profile == null || _loadingSaved) return;
    setState(() => _loadingSaved = true);
    try {
      final saved = await ref
          .read(itineraryRepositoryProvider)
          .loadLatest(profile.id);
      if (!mounted) return;
      if (saved == null) {
        setState(() {
          _loadingSaved = false;
          _message = 'Belum ada rencana tersimpan.';
        });
        return;
      }
      final stops = saved.stops
          .map(
            (stop) => PlannedStop(
              destinationId: stop.destinationId,
              dayIndex: stop.dayIndex,
              startMinute: stop.startMinute,
              endMinute: stop.endMinute,
              locked: stop.locked,
            ),
          )
          .toList();
      setState(() {
        _loadingSaved = false;
        _plan = ItineraryPlan(
          stops: stops,
          travelMinutesByDay: const <int, int>{},
          // Catatan sengaja masuk violations agar panel tidak mengklaim rencana
          // tervalidasi: estimasi tempuh tidak dihitung ulang dari data tersimpan.
          violations: const <String>[
            'Estimasi tempuh belum dihitung ulang dari data tersimpan.',
          ],
        );
        _message = 'Rencana tersimpan ditampilkan: ${saved.title}';
      });
    } catch (error, stack) {
      AppLogger.error(
        'Gagal memuat rencana tersimpan',
        error,
        stack,
        source: 'itinerary',
      );
      if (!mounted) return;
      setState(() {
        _loadingSaved = false;
        _message = 'Rencana tersimpan gagal dimuat.';
      });
    }
  }
```

Taruh metode ini sebelum `_minuteLabel` di `rencana_screen.dart:328`.

## 24.4 Draf test — `test/app/state_restoration_test.dart`

File baru; belum dibuat. Angka pass/final belum diketahui sampai `flutter test` dijalankan.

```dart
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/app.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/database/app_database.dart';
import 'package:simeulue_jejak/features/profile/data/repositories/profile_repository.dart';
import 'package:simeulue_jejak/features/profile/presentation/screens/pin_gate_screen.dart';

void main() {
  testWidgets('TC-32 tab dipulihkan setelah restartAndRestore', (tester) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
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
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 2);
  });

  testWidgets('TC-34 sesi PIN tidak ikut dipulihkan', (tester) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = ProfileRepository(database);
    final profile = await repository.ensureProfile();
    await repository.setPin(profile.id, '1234');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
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
```

Draf test tambahan untuk TC-35 (repository level, dalam file yang sama atau `test/features/itinerary/load_latest_test.dart`):

```dart
test('TC-35 loadLatest mengembalikan rencana terakhir tanpa menulis ulang', () async {
  final database = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(database.close);
  final profileRepository = ProfileRepository(database);
  final profile = await profileRepository.ensureProfile();

  await database.into(database.destinations).insert(
        db.DestinationsCompanion.insert(
          id: 'd1',
          slug: 'd1',
          name: 'Destinasi Uji',
          category: 'alam',
          latitude: -2,
          longitude: 96,
          updatedAt: DateTime.now().toUtc(),
        ),
      );

  final repository = ItineraryRepository(database);
  await repository.savePlan(
    profileId: profile.id,
    title: 'Rencana Uji',
    plan: const ItineraryPlan(
      stops: [
        PlannedStop(
          destinationId: 'd1',
          dayIndex: 0,
          startMinute: 480,
          endMinute: 540,
        ),
      ],
      travelMinutesByDay: <int, int>{0: 0},
      violations: <String>[],
    ),
    byId: const <String, Destination>{
      'd1': Destination(
        id: 'd1',
        name: 'Destinasi Uji',
        description: '',
        category: 'alam',
        location: LatLng(-2, 96),
      ),
    },
  );

  final saved = await repository.loadLatest(profile.id);
  expect(saved?.title, 'Rencana Uji');
  expect(saved?.stops.single.destinationName, 'Destinasi Uji');
  expect(saved?.stops.single.startMinute, 480);
});
```

Import tambahan untuk potongan di atas: `app_database.dart as db`, `LatLng`, `Destination`, `ItineraryPlan`/`PlannedStop`, dan `ItineraryRepository`. Sesuaikan dengan gaya import berkas test yang sudah ada.

TC-33 **tidak** memiliki widget test: `configChanges` ditangani Android, bukan Flutter. Eksekusinya tetap memakai `adb shell settings put system accelerometer_rotation 0`/`user_rotation 1` dan `uiautomator dump`, seperti baseline di §23.6.

## 24.5 Eksekusi dan hasil aktual — 29 Nov 2026

1. Patch A, Patch B, dan test di §24.4 sudah diterapkan. Tidak ada `sessionProvider` atau PIN yang disimpan ke restoration bucket.
2. Urutan verifikasi dijalankan lewat [`scripts/verify_f09.ps1`](../scripts/verify_f09.ps1): `dart format --output=none --set-exit-if-changed lib test` (0 file berubah), `flutter analyze` (No issues found!), `flutter test --reporter compact` (**83 passed, 0 failed**), dan `git diff --check` (exit 0). Script kini memeriksa exit code tiap perintah dan tidak gagal karena warning CRLF Git.
3. `app-debug.apk` dibangun ulang (190.324.616 byte, 29 Nov 05:29). *Hot reload tidak cukup* untuk uji process death karena kode harus ada di APK yang dijalankan ulang; build debug tidak memerlukan env signing.
4. Runtime TC-32/TC-33/TC-34 diulang di emulator dengan urutan baseline `am kill` yang sama; PID baru, UI dump, dan `E/flutter`/`FATAL EXCEPTION` tercatat di [`evidence/f09_runtime_postfix.txt`](evidence/f09_runtime_postfix.txt).
5. TC-35 dijalankan lewat UI: simpan rencana, process death, buka `Rencana`, tekan **Muat rencana tersimpan**. Judul rencana dan 4 stop tampil; DB tetap `itineraries=1`, `itinerary_items=4`.
6. Status dokumen diperbarui di `docs/23` §23.5–23.9, `docs/20` §20.10, `docs/21` §21.10, `docs/10` (TC-32–TC-35), `docs/07` §7.6, dan `docs/15` dari “baseline/gagal” menjadi hasil pasca-perbaikan yang teramati.
7. Emulator dikembalikan ke orientasi otomatis (`user_rotation=0`, `accelerometer_rotation=1`) dan aplikasi di-`force-stop`. Jaringan tidak diubah pada sesi ini.

## 24.6 Kriteria penerimaan F-09

| ID | Kriteria pasca-perbaikan |
|---|---|
| TC-32 | PID berubah setelah `am kill`, namun tab `Peta` tetap `selected="true"`; `IndexedStack.index == 2`; `E/flutter` = 0. |
| TC-33 | Tab tetap terpilih setelah rotasi; draft parameter yang belum disimpan boleh hilang dan dinyatakan demikian di dokumentasi produk. |
| TC-34 | `PinGateScreen` muncul lagi setelah process death; field PIN kosong; tidak ada PIN plaintext di logcat maupun bundle. |
| TC-35 | Rencana terakhir tampil lewat tombol `Muat rencana tersimpan`; tidak ada penulisan baris baru ke Drift. |
| Statik | `dart format`, `flutter analyze`, `flutter test`, dan `git diff --check` bersih. |
| Batasan | Tanpa deploy, tanpa Play Store, tanpa rotasi kunci, tanpa `config.staging.json`, tanpa commit. |

Kriteria di atas terpenuhi pada 29 Nov 2026 untuk TC-32 (`S4`), TC-34 (`S4`), dan TC-35 (`S4`). TC-33 tetap `P`: tab dan rencana tampil setelah rotasi, tetapi draft parameter sengaja tidak dipulihkan. Statik `flutter test` berakhir **83 passed, 0 failed**, bukan 80 seperti rencana awal, karena test TC-32/34/35 ikut dijalankan.

## 24.7 Batasan draf

- Patch ini sudah diterapkan dan diverifikasi compiler/analyzer pada 29 Nov 2026: `flutter analyze` No issues found! dan `flutter test` 83 passed, 0 failed. Perubahan pada `restorationScopeId`, `RestorationMixin`, dan `restartAndRestore()` tidak lagi hanya berasal dari pemeriksaan sumber SDK.
- Alternatif yang **tidak dipilih**: menaruh `RestorationMixin` di `_SimeulueJejakAppState` tanpa `RootRestorationScope` di atasnya (restorasi akan nonaktif), autosave draft, `shared_preferences`/`flutter_secure_storage`, serta menulis sesi/PIN ke `SavedInstanceState`.
- Kegagalan TC-32 sempat terjadi karena `find.byType(IndexedStack)` mencocokkan `IndexedStack` internal `InputDecorator`; finder diganti menjadi predicate `children.length == 4` sebelum verifikasi akhir.
- Status aplikasi tetap **belum production ready** meskipun F-09 sudah terverifikasi, karena NFR-02 masih `P`, render offline rilis/dataset nyata belum diuji, placeholder proposal belum diisi, dan pembimbing belum meninjau; F-10 telah ditutup untuk ruang lingkup yang disepakati pada 29 Nov (`docs/25`).
