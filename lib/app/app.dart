import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/observability/app_logger.dart';
import 'package:simeulue_jejak/core/privacy/privacy_policy.dart';
import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/features/catalog/presentation/screens/jelajah_screen.dart';
import 'package:simeulue_jejak/features/itinerary/presentation/screens/rencana_screen.dart';
import 'package:simeulue_jejak/features/maps/presentation/screens/peta_screen.dart';
import 'package:simeulue_jejak/features/profile/presentation/screens/pin_gate_screen.dart';
import 'package:simeulue_jejak/features/profile/presentation/screens/privacy_policy_screen.dart';
import 'package:simeulue_jejak/features/profile/presentation/screens/profil_screen.dart';

class SimeulueJejakApp extends ConsumerStatefulWidget {
  const SimeulueJejakApp({super.key});

  @override
  ConsumerState<SimeulueJejakApp> createState() => _SimeulueJejakAppState();
}

class _SimeulueJejakAppState extends ConsumerState<SimeulueJejakApp> {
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
      await ref.read(privacyConsentProvider.notifier).load();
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
    final consentState = ref.watch(privacyConsentProvider);
    final profile = profileState.profile;

    final theme = buildAppTheme();
    final mediaQueryData = MediaQueryData.fromView(View.of(context));

    // Kombinasikan skala teks dari sistem (Android Font size / Display size)
    // dengan preferensi lokal (1.0 / 1.15 / 1.3). Jangan timpa skala sistem.
    final platformFactor = mediaQueryData.textScaler.scale(16) / 16;
    final effectiveScaler = TextScaler.linear(platformFactor * fontScale);

    // Persetujuan diminta hanya setelah startup berhasil dan pengguna sudah
    // berada di shell. Layar PIN didahulukan agar dialog tidak menghalangi
    // pembukaan kunci.
    final shellVisible = profile == null || !profile.hasPin || sessionUnlocked;
    final needsConsent =
        _started &&
        _startupError == null &&
        shellVisible &&
        !consentState.isLoading &&
        !consentState.isCurrentAccepted;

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
      body = const _RestorableShell();
    }

    return MediaQuery(
      data: mediaQueryData.copyWith(textScaler: effectiveScaler),
      child: MaterialApp(
        title: 'Simeulue Jejak',
        restorationScopeId: 'simeulue-jejak',
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: _PrivacyConsentPrompt(enabled: needsConsent, child: body),
      ),
    );
  }
}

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

/// Menampilkan persetujuan kebijakan privasi sekali per sesi aplikasi.
///
/// Widget ini berada di bawah [MaterialApp] agar `showDialog` memiliki
/// [Navigator] yang sah. Tombol "Nanti" tidak menyimpan persetujuan; pengguna
/// dapat membaca dan menyetujui kebijakan kemudian dari tab Profil.
class _PrivacyConsentPrompt extends ConsumerStatefulWidget {
  const _PrivacyConsentPrompt({required this.enabled, required this.child});

  final bool enabled;
  final Widget child;

  @override
  ConsumerState<_PrivacyConsentPrompt> createState() =>
      _PrivacyConsentPromptState();
}

class _PrivacyConsentPromptState extends ConsumerState<_PrivacyConsentPrompt> {
  bool _prompted = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybePrompt());
  }

  @override
  void didUpdateWidget(covariant _PrivacyConsentPrompt oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybePrompt();
  }

  void _maybePrompt() {
    if (!widget.enabled || _prompted || !mounted) return;
    _prompted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _show());
  }

  Future<void> _show() async {
    if (!mounted) return;
    final accepted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text(privacyPolicyTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(privacyConsentSummary),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: () => Navigator.of(dialogContext).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => const PrivacyPolicyScreen(),
                  ),
                ),
                icon: const Icon(Icons.description_outlined),
                label: const Text('Baca kebijakan lengkap'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Nanti'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Setuju'),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    await ref.read(privacyConsentProvider.notifier).accept();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
