import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/observability/app_logger.dart';
import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';
import 'package:simeulue_jejak/core/widgets/effects_scope.dart';
import 'package:simeulue_jejak/core/widgets/glass_panel.dart';
import 'package:simeulue_jejak/core/widgets/interactive_surface.dart';
import 'package:simeulue_jejak/core/widgets/parallax_offset.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/itinerary/domain/services/itinerary_planner.dart';
import 'package:simeulue_jejak/features/profile/domain/entities/user_preferences.dart';

part 'rencana_widgets.dart';

class RencanaScreen extends ConsumerStatefulWidget {
  const RencanaScreen({super.key});

  @override
  ConsumerState<RencanaScreen> createState() => _RencanaScreenState();
}

class _RencanaScreenState extends ConsumerState<RencanaScreen> {
  final ScrollController _scroll = ScrollController();
  double _scrollOffset = 0;
  int _dayCount = 1;
  int _activeStart = 8 * 60;
  int _activeEnd = 17 * 60;
  int _maxStops = 4;
  ItineraryPlan? _plan;
  String? _message;
  bool _loadingSaved = false;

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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogState = ref.watch(catalogProvider);
    final preferencesState = ref.watch(preferencesProvider);
    final pinned = ref.watch(pinnedDestinationsProvider);
    final preferences =
        preferencesState.snapshot?.preferences ?? const UserPreferences();

    return Scaffold(
      appBar: AppBar(title: const Text('Rencana')),
      body: ListView(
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
                    const Icon(
                      Icons.route,
                      size: 18,
                      color: AppColors.terracottaInk,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        '$_dayCount hari, ${pinned.length} destinasi terkunci',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    Text(
                      '${catalogState.destinations.length} kandidat',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Parameter panel
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.rule),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Parameter rencana',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                _ParamRow(
                  label: 'Jumlah hari',
                  child: DropdownButtonFormField<int>(
                    initialValue: _dayCount,
                    decoration: const InputDecoration(labelText: 'Hari'),
                    items: [1, 2, 3]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text('$value hari'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _dayCount = value ?? 1),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _ParamRow(
                  label: 'Mulai aktif',
                  child: DropdownButtonFormField<int>(
                    initialValue: _activeStart,
                    decoration: const InputDecoration(labelText: 'Mulai'),
                    items: [7, 8, 9, 10]
                        .map(
                          (hour) => DropdownMenuItem(
                            value: hour * 60,
                            child: Text(_minuteLabel(hour * 60)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _activeStart = value ?? 8 * 60),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _ParamRow(
                  label: 'Selesai aktif',
                  child: DropdownButtonFormField<int>(
                    initialValue: _activeEnd,
                    decoration: const InputDecoration(labelText: 'Selesai'),
                    items: [15, 16, 17, 18, 19]
                        .map(
                          (hour) => DropdownMenuItem(
                            value: hour * 60,
                            child: Text(_minuteLabel(hour * 60)),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _activeEnd = value ?? 17 * 60),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _ParamRow(
                  label: 'Maks. stop/hari',
                  child: DropdownButtonFormField<int>(
                    initialValue: _maxStops,
                    decoration: const InputDecoration(labelText: 'Stop'),
                    items: [2, 3, 4, 5, 6]
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text('$value stop'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _maxStops = value ?? 4),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: catalogState.destinations.isEmpty
                        ? null
                        : () => _buildPlan(
                            catalogState.destinations,
                            preferences,
                          ),
                    icon: const Icon(Icons.route, size: 18),
                    label: const Text('Susun rencana'),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _loadingSaved ? null : _loadLatest,
                    icon: const Icon(Icons.history, size: 18),
                    label: Text(
                      _loadingSaved
                          ? 'Memuat rencana...'
                          : 'Muat rencana tersimpan',
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_message != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: _plan != null && _plan!.violations.isEmpty
                    ? AppColors.tertiaryContainer
                    : AppColors.demoSurface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: _plan != null && _plan!.violations.isEmpty
                      ? AppColors.coastalGreenInk
                      : AppColors.terracottaInk,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _plan != null && _plan!.violations.isEmpty
                        ? Icons.check_circle_outline
                        : Icons.info_outline,
                    size: 16,
                    color: _plan != null && _plan!.violations.isEmpty
                        ? AppColors.coastalGreenInk
                        : AppColors.terracottaInk,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _message!,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (_plan != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.rule),
                boxShadow: AppElevation.of(
                  AppColors.ink,
                  AppElevationLevel.medium,
                  reduced: EffectsScope.reduceEffects(context),
                ),
              ),
              child: _PlanResult(
                plan: _plan!,
                destinations: catalogState.destinations,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () =>
                    _savePlan(context, _plan!, catalogState.destinations),
                icon: const Icon(Icons.save_outlined, size: 18),
                label: const Text('Simpan rencana'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _buildPlan(List<Destination> destinations, UserPreferences preferences) {
    final pinned = ref.read(pinnedDestinationsProvider);
    final request = ItineraryRequest(
      rankedCandidates: destinations
          .where((item) => item.isRecommendable)
          .toList(),
      pinnedDestinationIds: pinned.toList(),
      dayCount: _dayCount,
      activeStartMinute: _activeStart,
      activeEndMinute: _activeEnd,
      maxStopsPerDay: _maxStops,
      startPoint:
          preferences.startPoint.latitude == 0 &&
              preferences.startPoint.longitude == 0
          ? (destinations.isNotEmpty && destinations.first.location != null
                ? destinations.first.location!
                : preferences.startPoint)
          : preferences.startPoint,
      transportMode: preferences.transportMode,
      graph: ref.read(catalogProvider).graph,
      referenceDate: DateTime.now(),
      restMinutes: 30,
    );
    final plan = ItineraryPlanner().build(request);
    setState(() {
      _plan = plan;
      _message = plan.violations.isEmpty
          ? 'Rencana selesai disusun.'
          : 'Rencana disusun dengan catatan: ${plan.violations.join('; ')}';
    });
  }

  Future<void> _savePlan(
    BuildContext context,
    ItineraryPlan plan,
    List<Destination> destinations,
  ) async {
    final profile = ref.read(profileProvider).profile;
    if (profile == null) return;
    final byId = <String, Destination>{
      for (final item in destinations) item.id: item,
    };
    await ref
        .read(itineraryRepositoryProvider)
        .savePlan(
          profileId: profile.id,
          title: 'Rencana ${DateTime.now().toLocal()}',
          plan: plan,
          byId: byId,
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Rencana tersimpan lokal.')));
  }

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

  String _minuteLabel(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}
