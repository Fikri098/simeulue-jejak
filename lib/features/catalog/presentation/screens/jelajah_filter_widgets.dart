part of 'jelajah_screen.dart';

class _ModeTabs extends StatelessWidget {
  const _ModeTabs({
    required this.recommendationMode,
    required this.totalCount,
    required this.onChange,
  });

  final bool recommendationMode;
  final int totalCount;
  final ValueChanged<bool> onChange;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.rule)),
      ),
      child: Row(
        children: [
          _Tab(
            label: 'Semua',
            count: totalCount,
            selected: !recommendationMode,
            onTap: () => onChange(false),
          ),
          _Tab(
            label: 'Rekomendasi',
            count: totalCount,
            selected: recommendationMode,
            onTap: () => onChange(true),
            icon: Icons.explore_outlined,
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InteractiveSurface(
        label: '$label, $count item',
        selected: selected,
        onTap: onTap,
        radius: AppRadius.sm,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSpacing.touchMin),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? AppColors.terracottaInk : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            runSpacing: 2,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: selected
                      ? AppColors.terracottaInk
                      : AppColors.inkMuted,
                ),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? AppColors.terracottaInk
                      : AppColors.inkMuted,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '$count',
                style: const TextStyle(
                  fontFamily: 'IBMPlexMono',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryFilters extends StatelessWidget {
  const _CategoryFilters({
    required this.selected,
    required this.onChanged,
    required this.destinations,
  });

  final String? selected;
  final ValueChanged<String?> onChanged;
  final List<Destination> destinations;

  @override
  Widget build(BuildContext context) {
    final categories = destinations.map((d) => d.category).toSet().toList()
      ..sort();
    final counts = <String, int>{
      for (final c in categories)
        c: destinations.where((d) => d.category == c).length,
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _CategoryChip(
            label: 'Semua',
            count: destinations.length,
            selected: selected == null,
            onTap: () => onChanged(null),
          ),
          const SizedBox(width: AppSpacing.xs),
          for (final category in categories) ...[
            _CategoryChip(
              label: category,
              count: counts[category] ?? 0,
              selected: selected == category,
              onTap: () => onChanged(selected == category ? null : category),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InteractiveSurface(
      label: '$label, $count item',
      selected: selected,
      onTap: onTap,
      radius: AppRadius.pill,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.touchMin),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: AppColors.deepSea,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: const TextStyle(
                fontFamily: 'IBMPlexMono',
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
