import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/observability/app_logger.dart';
import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/features/catalog/presentation/screens/jelajah_screen.dart';
import 'package:simeulue_jejak/features/itinerary/presentation/screens/rencana_screen.dart';
import 'package:simeulue_jejak/features/maps/presentation/screens/peta_screen.dart';
import 'package:simeulue_jejak/features/profile/presentation/screens/pin_gate_screen.dart';
import 'package:simeulue_jejak/features/profile/presentation/screens/profil_screen.dart';

class SimeulueJejakApp extends ConsumerStatefulWidget {
  const SimeulueJejakApp({super.key});

  @override
  ConsumerState<SimeulueJejakApp> createState() => _SimeulueJejakAppState();
}

class _SimeulueJejakAppState extends ConsumerState<SimeulueJejakApp> {
  int _index = 0;
  bool _started = false;
  String? _startupError;

  @override
  void initState() {
    super.initState();
    Future.microtask(_start);
  }

  Future<void> _start() async {
    if (!mounted) return;
    setState(() {
      _started = false;
      _startupError = null;
    });
    try {
      await ref.read(profileProvider.notifier).load();
      final profile = ref.read(profileProvider).profile;
      if (profile != null) {
        await ref.read(preferencesProvider.notifier).load(profile.id);
      }
      await ref.read(catalogProvider.notifier).load();
      // Sinkronisasi sengaja fire-and-forget: jangan blokir startup.
      // Statusnya ditampilkan lewat catalogProvider.
      unawaited(ref.read(catalogProvider.notifier).syncIfOnline());
      if (profile != null && profile.pinHash == null) {
        ref.read(sessionProvider.notifier).unlock();
      }
      if (mounted) setState(() => _started = true);
    } catch (error, stack) {
      AppLogger.error('Startup gagal', error, stack, source: 'startup');
      // Pesan generik: exception dapat memuat detail storage/supabase.
      if (mounted) {
        setState(
          () => _startupError = 'Aplikasi gagal memuat data lokal. Coba lagi; data yang tersimpan tidak dihapus.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<bool?>(connectivityProvider.select((value) => value.value), (
      previous,
      next,
    ) {
      if (next == true && (previous == false || previous == null)) {
        ref.read(catalogProvider.notifier).syncIfOnline();
      }
    });
    final preferencesState = ref.watch(preferencesProvider);
    final fontScale = preferencesState.snapshot?.fontScale ?? 1.0;
    final profileState = ref.watch(profileProvider);
    final sessionUnlocked = ref.watch(sessionProvider);
    final profile = profileState.profile;

    final theme = buildAppTheme();
    final mediaQueryData = MediaQueryData.fromView(View.of(context));

    // Kombinasikan skala teks dari sistem (Android Font size / Display size)
    // dengan preferensi lokal (1.0 / 1.15 / 1.3). Jangan timpa skala sistem.
    final platformFactor = mediaQueryData.textScaler.scale(16) / 16;
    final effectiveScaler = TextScaler.linear(platformFactor * fontScale);

    Widget body;
    if (!_started || profileState.isLoading) {
      if (_startupError != null) {
        body = Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Semantics(
                label: 'Gagal memuat aplikasi',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.error_outline, size: 32),
                    const SizedBox(height: 16),
                    const Text(
                      'Gagal memuat aplikasi',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_startupError!),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _start,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      } else {
        body = const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
    } else if (profile != null && profile.hasPin && !sessionUnlocked) {
      body = PinGateScreen(profile: profile);
    } else {
      body = Scaffold(
        body: IndexedStack(
          index: _index,
          children: const [
            JelajahScreen(),
            RencanaScreen(),
            PetaScreen(),
            ProfilScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (value) => setState(() => _index = value),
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

    return MediaQuery(
      data: mediaQueryData.copyWith(textScaler: effectiveScaler),
      child: MaterialApp(
        title: 'Simeulue Jejak',
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: body,
      ),
    );
  }
}
