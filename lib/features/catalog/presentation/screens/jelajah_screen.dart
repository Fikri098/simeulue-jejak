import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/demo/demo_catalog.dart';
import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';
import 'package:simeulue_jejak/core/widgets/glass_panel.dart';
import 'package:simeulue_jejak/core/widgets/interactive_surface.dart';
import 'package:simeulue_jejak/core/widgets/parallax_offset.dart';
import 'package:simeulue_jejak/core/widgets/safe_error_view.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/catalog/presentation/screens/destination_detail_screen.dart';
import 'package:simeulue_jejak/features/catalog/presentation/widgets/destination_card.dart';
import 'package:simeulue_jejak/features/profile/domain/entities/user_preferences.dart';
import 'package:simeulue_jejak/features/recommendation/domain/services/recommendation_engine.dart';

part 'jelajah_filter_widgets.dart';
part 'jelajah_state_widgets.dart';
part 'jelajah_status_widgets.dart';

class JelajahScreen extends ConsumerStatefulWidget {
  const JelajahScreen({super.key});

  @override
  ConsumerState<JelajahScreen> createState() => _JelajahScreenState();
}

class _JelajahScreenState extends ConsumerState<JelajahScreen> {
  final TextEditingController _search = TextEditingController();
  final ScrollController _scroll = ScrollController();
  double _scrollOffset = 0;
  String _query = '';
  String? _category;
  bool _recommendationMode = false;
  final Set<String> _saved = <String>{};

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
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogState = ref.watch(catalogProvider);
    final preferencesState = ref.watch(preferencesProvider);
    final pinned = ref.watch(pinnedDestinationsProvider);
    final preferences =
        preferencesState.snapshot?.preferences ?? const UserPreferences();
    final online = ref.watch(connectivityProvider).value ?? false;

    final recommendations = _recommendationMode
        ? const RecommendationEngine().rank(
            destinations: catalogState.destinations,
            preferences: preferences,
          )
        : const <RecommendationResult>[];
    final recommendationById = <String, RecommendationResult>{
      for (final result in recommendations) result.destination.id: result,
    };

    final filtered = catalogState.destinations.where((destination) {
      final matchesQuery =
          _query.isEmpty ||
          destination.name.toLowerCase().contains(_query.toLowerCase()) ||
          destination.category.toLowerCase().contains(_query.toLowerCase());
      final matchesCategory =
          _category == null || destination.category == _category;
      return matchesQuery && matchesCategory;
    }).toList();

    final ordered = _recommendationMode
        ? (filtered
              .where((item) => recommendationById.containsKey(item.id))
              .toList()
            ..sort(
              (a, b) => recommendationById[b.id]!.score.compareTo(
                recommendationById[a.id]!.score,
              ),
            ))
        : filtered;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jelajah'),
        actions: [
          Semantics(
            label: 'Muat ulang katalog',
            button: true,
            child: IconButton(
              onPressed: () => ref.read(catalogProvider.notifier).load(),
              icon: const Icon(Icons.refresh),
              tooltip: 'Muat ulang katalog',
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(catalogProvider.notifier).load(),
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            if (catalogState.isDemo) _DemoBanner(online: online),
            if (catalogState.error != null)
              SafeErrorView(
                message: catalogState.error!,
                onRetry: () => ref.read(catalogProvider.notifier).load(),
                retryLabel: 'Muat ulang',
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: ParallaxOffset(
                scrollOffset: _scrollOffset,
                child: GlassPanel(
                  elevation: AppElevationLevel.low,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: _StatusRow(
                    online: online,
                    lastSyncedAt: catalogState.lastSyncedAt,
                    isDemo: catalogState.isDemo,
                    syncStatus: catalogState.syncStatus,
                  ),
                ),
              ),
            ),
            if (catalogState.syncStatus == CatalogSyncStatus.failure &&
                catalogState.syncMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: SafeErrorView(
                  message: catalogState.syncMessage!,
                  onRetry: () => ref
                      .read(catalogProvider.notifier)
                      .syncIfOnline(force: true),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari destinasi atau kategori',
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: AppSpacing.md),
            _ModeTabs(
              recommendationMode: _recommendationMode,
              totalCount: filtered.length,
              onChange: (value) => setState(() => _recommendationMode = value),
            ),
            const SizedBox(height: AppSpacing.md),
            _CategoryFilters(
              selected: _category,
              onChanged: (value) => setState(() => _category = value),
              destinations: catalogState.destinations,
            ),
            const SizedBox(height: AppSpacing.md),
            if (catalogState.isLoading)
              const _LoadingRow()
            else if (ordered.isEmpty)
              _EmptyState(
                onReload: () => ref.read(catalogProvider.notifier).load(),
              )
            else
              for (final destination in ordered)
                DestinationCard(
                  destination: destination,
                  recommendation: recommendationById[destination.id],
                  saved: _saved.contains(destination.id),
                  pinned: pinned.contains(destination.id),
                  onTap: () => _openDetail(context, destination),
                  onSave: () => setState(() {
                    if (_saved.contains(destination.id)) {
                      _saved.remove(destination.id);
                    } else {
                      _saved.add(destination.id);
                    }
                  }),
                  onPin: () => ref
                      .read(pinnedDestinationsProvider.notifier)
                      .toggle(destination.id),
                  onReport: () => _reportOutdated(context, destination),
                ),
          ],
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, Destination destination) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DestinationDetailScreen(destination: destination),
      ),
    );
  }

  Future<void> _reportOutdated(
    BuildContext context,
    Destination destination,
  ) async {
    final profile = ref.read(profileProvider).profile;
    if (profile == null) return;
    await ref
        .read(catalogRepositoryProvider)
        .addFeedback(
          profileId: profile.id,
          destinationId: destination.id,
          type: 'data_usang',
          note: 'Dilaporkan dari aplikasi',
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Laporan tersimpan lokal dan akan disinkronkan nanti.'),
      ),
    );
  }
}
