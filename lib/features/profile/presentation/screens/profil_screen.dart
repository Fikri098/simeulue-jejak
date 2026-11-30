import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/geo/lat_lng.dart';
import 'package:simeulue_jejak/core/observability/app_logger.dart';
import 'package:simeulue_jejak/core/privacy/privacy_policy.dart';
import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';
import 'package:simeulue_jejak/core/widgets/effects_scope.dart';
import 'package:simeulue_jejak/core/widgets/glass_panel.dart';
import 'package:simeulue_jejak/core/widgets/interactive_surface.dart';
import 'package:simeulue_jejak/core/widgets/parallax_offset.dart';
import 'package:simeulue_jejak/core/widgets/section_card.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/profile/domain/entities/user_preferences.dart';
import 'package:simeulue_jejak/features/profile/presentation/screens/privacy_policy_screen.dart';

part 'profil_widgets.dart';

const List<String> _interestOptions = <String>[
  'pantai',
  'alam',
  'budaya',
  'sejarah',
  'kuliner',
];

class ProfilScreen extends ConsumerStatefulWidget {
  const ProfilScreen({super.key});

  @override
  ConsumerState<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends ConsumerState<ProfilScreen> {
  final TextEditingController _nameController = TextEditingController();
  final ScrollController _scroll = ScrollController();
  double _scrollOffset = 0;
  Set<String> _interests = <String>{};
  int _availableMinutes = 480;
  TransportMode _transportMode = TransportMode.motor;
  bool _needsAccessibility = false;
  int _activeStart = 8 * 60;
  int _activeEnd = 17 * 60;
  double _fontScale = 1.0;
  bool _initialized = false;
  String? _syncMessage;
  String? _privacyMessage;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (!mounted) return;
      setState(() => _scrollOffset = _scroll.offset);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileProvider);
    final preferencesState = ref.watch(preferencesProvider);
    final startupIssues = ref.watch(startupIssuesProvider);
    final consentState = ref.watch(privacyConsentProvider);
    final online = ref.watch(connectivityProvider).value ?? false;
    final profile = profileState.profile;
    final snapshot = preferencesState.snapshot;

    if (!_initialized && snapshot != null) {
      _initialized = true;
      _nameController.text = profile?.displayName ?? '';
      final preferences = snapshot.preferences;
      _interests = Set<String>.from(preferences.interests);
      _availableMinutes = preferences.availableMinutesPerDay;
      _transportMode = preferences.transportMode;
      _needsAccessibility = preferences.needsAccessibility;
      _activeStart = preferences.activeStartMinute;
      _activeEnd = preferences.activeEndMinute;
      _fontScale = snapshot.fontScale;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: profileState.isLoading || preferencesState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: ParallaxOffset(
                    scrollOffset: _scrollOffset,
                    child: GlassPanel(
                      elevation: AppElevationLevel.low,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              profile?.displayName ?? 'Profil lokal',
                              style: Theme.of(context).textTheme.titleMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            profile?.hasPin == true
                                ? 'PIN aktif'
                                : 'PIN belum diset',
                            style: const TextStyle(
                              fontFamily: 'IBMPlexMono',
                              fontSize: 11,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (startupIssues.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: SectionCard(
                      title: 'Status startup',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final issue in startupIssues)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xs,
                              ),
                              child: Semantics(
                                label: 'Masalah startup: $issue',
                                child: Text(
                                  issue,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.ink,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                // Profil lokal
                SectionCard(
                  title: 'Profil lokal',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nama tampilan',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Icon(
                            profile?.hasPin == true
                                ? Icons.lock
                                : Icons.lock_open,
                            size: 14,
                            color: profile?.hasPin == true
                                ? AppColors.coastalGreenInk
                                : AppColors.inkMuted,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            profile?.hasPin == true
                                ? 'PIN aktif (perlindungan antarmuka)'
                                : 'PIN belum diset',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const Text(
                        'PIN bukan login akun. Data tetap tersimpan di perangkat.',
                        style: TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          OutlinedButton(
                            onPressed: () => _setPin(context),
                            child: Text(
                              profile?.hasPin == true ? 'Ubah PIN' : 'Set PIN',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          if (profile?.hasPin == true)
                            OutlinedButton(
                              onPressed: () async {
                                await ref
                                    .read(profileProvider.notifier)
                                    .clearPin();
                                ref.read(sessionProvider.notifier).lock();
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('PIN dihapus.')),
                                );
                              },
                              child: const Text('Hapus PIN'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Preferensi
                SectionCard(
                  title: 'Preferensi rekomendasi',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Minat',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          for (final interest in _interestOptions)
                            _InterestChip(
                              label: interest,
                              selected: _interests.contains(interest),
                              onTap: () => setState(() {
                                if (_interests.contains(interest)) {
                                  _interests.remove(interest);
                                } else {
                                  _interests.add(interest);
                                }
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<int>(
                        initialValue: _availableMinutes,
                        decoration: const InputDecoration(
                          labelText: 'Menit tersedia per hari',
                        ),
                        items: const [240, 360, 480, 600, 720]
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text('$value menit'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _availableMinutes = value ?? 480),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DropdownButtonFormField<TransportMode>(
                        initialValue: _transportMode,
                        decoration: const InputDecoration(
                          labelText: 'Moda transportasi',
                        ),
                        items: TransportMode.values
                            .map(
                              (mode) => DropdownMenuItem(
                                value: mode,
                                child: Text(mode.name),
                              ),
                            )
                            .toList(),
                        onChanged: (value) => setState(
                          () => _transportMode = value ?? TransportMode.motor,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Material(
                        color: Colors.transparent,
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Butuh data aksesibilitas'),
                          value: _needsAccessibility,
                          onChanged: (value) =>
                              setState(() => _needsAccessibility = value),
                        ),
                      ),
                      DropdownButtonFormField<int>(
                        initialValue: _activeStart,
                        decoration: const InputDecoration(
                          labelText: 'Jam aktif mulai',
                        ),
                        items: [7, 8, 9, 10]
                            .map(
                              (hour) => DropdownMenuItem(
                                value: hour * 60,
                                child: Text(_minute(hour * 60)),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _activeStart = value ?? 8 * 60),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DropdownButtonFormField<int>(
                        initialValue: _activeEnd,
                        decoration: const InputDecoration(
                          labelText: 'Jam aktif selesai',
                        ),
                        items: [15, 16, 17, 18, 19]
                            .map(
                              (hour) => DropdownMenuItem(
                                value: hour * 60,
                                child: Text(_minute(hour * 60)),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _activeEnd = value ?? 17 * 60),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DropdownButtonFormField<double>(
                        initialValue: _fontScale,
                        decoration: const InputDecoration(
                          labelText: 'Ukuran teks',
                        ),
                        items: const [1.0, 1.15, 1.3]
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text('${value}x'),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _fontScale = value ?? 1.0),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => _save(context),
                          child: const Text('Simpan preferensi'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Sinkronisasi
                SectionCard(
                  title: 'Sinkronisasi',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            online ? Icons.wifi : Icons.wifi_off,
                            size: 16,
                            color: online
                                ? AppColors.coastalGreenInk
                                : AppColors.deepSea,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            online ? 'Perangkat online.' : 'Perangkat offline.',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: online ? () => _sync(context) : null,
                          icon: const Icon(Icons.sync, size: 18),
                          label: const Text('Sinkronkan konten'),
                        ),
                      ),
                      if (_syncMessage != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          _syncMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Privasi
                SectionCard(
                  title: 'Privasi',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        consentState.isCurrentAccepted
                            ? 'Kebijakan privasi versi ${consentState.acceptedVersion} telah disetujui.'
                            : 'Kebijakan privasi belum disetujui pada perangkat ini.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          TextButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const PrivacyPolicyScreen(),
                              ),
                            ),
                            icon: const Icon(
                              Icons.description_outlined,
                              size: 18,
                            ),
                            label: const Text('Lihat kebijakan privasi'),
                          ),
                          if (!consentState.isCurrentAccepted)
                            FilledButton(
                              onPressed: () => _acceptPrivacy(context),
                              child: const Text('Setujui kebijakan'),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      OutlinedButton.icon(
                        onPressed: _deleting
                            ? null
                            : () => _confirmDeleteData(context),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: Text(
                          _deleting ? 'Menghapus…' : 'Hapus data pribadi',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      const Text(
                        'Menghapus preferensi, rencana, laporan usang, nama '
                        'tampilan, dan PIN. Katalog publik serta cache peta '
                        'tetap tersimpan.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.inkMuted,
                          height: 1.4,
                        ),
                      ),
                      if (_privacyMessage != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _privacyMessage!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.coastalGreenInk,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Atribusi
                const SectionCard(
                  title: 'Atribusi & lisensi',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'flutter_map_tile_caching berlisensi GPL-3.0. Source code aplikasi harus dirilis dengan lisensi kompatibel.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.inkMuted,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      Text(
                        'Font: Plus Jakarta Sans, Fraunces, IBM Plex Mono (SIL OFL).',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.inkMuted,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _save(BuildContext context) async {
    final profile = ref.read(profileProvider).profile;
    if (profile == null) return;
    await ref
        .read(profileProvider.notifier)
        .setDisplayName(
          _nameController.text.trim().isEmpty
              ? profile.displayName
              : _nameController.text.trim(),
        );
    final preferences = UserPreferences(
      interests: _interests,
      availableMinutesPerDay: _availableMinutes,
      transportMode: _transportMode,
      needsAccessibility: _needsAccessibility,
      startPoint:
          (ref.read(preferencesProvider).snapshot?.preferences.startPoint ??
          const LatLng(0, 0)),
      activeStartMinute: _activeStart,
      activeEndMinute: _activeEnd,
    );
    await ref.read(preferencesProvider.notifier).save(preferences, _fontScale);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Preferensi tersimpan.')));
  }

  Future<void> _sync(BuildContext context) async {
    final notifier = ref.read(catalogProvider.notifier);
    await notifier.syncIfOnline(force: true);
    final state = ref.read(catalogProvider);
    if (!context.mounted) return;
    setState(
      () => _syncMessage =
          state.syncMessage ?? 'Sinkronisasi tidak tersedia saat ini.',
    );
    await notifier.load();
    if (ref.read(profileProvider).profile != null) {
      final profile = ref.read(profileProvider).profile!;
      await ref.read(preferencesProvider.notifier).load(profile.id);
    }
  }

  Future<void> _setPin(BuildContext context) async {
    final controller = TextEditingController();
    final pin = await showDialog<String>(
      context: context,
      builder: (context) => Center(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: AppElevation.of(
              AppColors.ink,
              AppElevationLevel.high,
              reduced: EffectsScope.reduceEffects(context),
            ),
          ),
          child: AlertDialog(
            title: const Text('Set PIN'),
            content: TextField(
              controller: controller,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'PIN 4-8 digit'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, controller.text.trim()),
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
    if (pin == null || pin.isEmpty) return;
    if (!context.mounted) return;
    await _persistPin(context, pin);
  }

  Future<void> _persistPin(BuildContext context, String pin) async {
    try {
      await ref.read(profileProvider.notifier).setPin(pin);
      ref.read(sessionProvider.notifier).unlock();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN tersimpan. Tidak ada pemulihan PIN di MVP.'),
        ),
      );
    } catch (error, stack) {
      AppLogger.error('PIN gagal disimpan', error, stack, source: 'profil');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('PIN gagal disimpan. Coba lagi.'),
          action: SnackBarAction(
            label: 'Coba lagi',
            onPressed: () => _persistPin(context, pin),
          ),
        ),
      );
    }
  }

  Future<void> _acceptPrivacy(BuildContext context) async {
    await ref.read(privacyConsentProvider.notifier).accept();
    if (!context.mounted) return;
    setState(
      () => _privacyMessage =
          'Kebijakan privasi versi $privacyPolicyVersion disetujui.',
    );
  }

  Future<void> _confirmDeleteData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus data pribadi?'),
        content: const Text(
          'Preferensi, rencana, laporan usang, nama tampilan, dan PIN akan '
          'dihapus atau dikembalikan ke nilai awal. Katalog dan cache peta '
          'tidak ikut dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    setState(() => _deleting = true);
    try {
      await ref.read(profileProvider.notifier).deletePersonalData();
      ref.read(pinnedDestinationsProvider.notifier).clear();
      ref.read(sessionProvider.notifier).lock();
      final profile = ref.read(profileProvider).profile;
      if (profile != null) {
        await ref.read(preferencesProvider.notifier).load(profile.id);
      }
      _initialized = false;
      if (!context.mounted) return;
      setState(
        () => _privacyMessage =
            'Data pribadi dihapus. Preferensi kembali ke nilai awal.',
      );
    } catch (error, stack) {
      AppLogger.error('Penghapusan data gagal', error, stack, source: 'profil');
      if (!context.mounted) return;
      setState(() => _privacyMessage = 'Penghapusan gagal. Coba lagi.');
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  String _minute(int value) {
    final hour = value ~/ 60;
    final minute = value % 60;
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}
