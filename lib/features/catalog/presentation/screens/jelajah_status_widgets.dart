part of 'jelajah_screen.dart';

class _DemoBanner extends StatelessWidget {
  const _DemoBanner({required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.demoSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.terracottaInk, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xxs,
            ),
            decoration: BoxDecoration(
              color: AppColors.terracottaInk,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: const Text(
              'DEMO',
              style: TextStyle(
                fontFamily: 'IBMPlexMono',
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Expanded(
            child: Text(
              DemoCatalog.banner,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.online,
    required this.lastSyncedAt,
    required this.isDemo,
    required this.syncStatus,
  });

  final bool online;
  final DateTime? lastSyncedAt;
  final bool isDemo;
  final CatalogSyncStatus syncStatus;

  @override
  Widget build(BuildContext context) {
    final label = lastSyncedAt == null
        ? 'Belum pernah sinkron'
        : 'Sinkron ${_format(lastSyncedAt!)}';
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        _StatusChip(
          icon: online ? Icons.wifi : Icons.wifi_off,
          label: online ? 'Online' : 'Offline',
          color: online ? AppColors.coastalGreenInk : AppColors.deepSea,
        ),
        _StatusChip(
          icon: Icons.sync,
          label: label,
          color: AppColors.inkMuted,
          mono: true,
        ),
        if (syncStatus == CatalogSyncStatus.syncing)
          const _StatusChip(
            icon: Icons.sync,
            label: 'Menyinkronkan...',
            color: AppColors.terracottaInk,
            mono: true,
          ),
        if (syncStatus == CatalogSyncStatus.failure)
          const _StatusChip(
            icon: Icons.error_outline,
            label: 'Gagal sync',
            color: AppColors.danger,
            mono: true,
          ),
        if (isDemo)
          const _StatusChip(
            icon: Icons.science_outlined,
            label: 'MODE DEMO',
            color: AppColors.terracottaInk,
            mono: true,
          ),
      ],
    );
  }

  String _format(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.color,
    this.mono = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.rule),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: mono ? 'IBMPlexMono' : null,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              softWrap: true,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
