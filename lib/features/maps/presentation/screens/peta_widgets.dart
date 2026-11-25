part of 'peta_screen.dart';

class _MapPanel extends StatelessWidget {
  const _MapPanel({
    required this.destinations,
    required this.selectedId,
    required this.onSelected,
    required this.currentPosition,
    required this.bearingLabel,
    required this.bearingDegrees,
    required this.parallaxOffset,
    required this.parallaxEnabled,
    required this.onLocate,
    required this.downloading,
    required this.downloadProgress,
    required this.onDownload,
    required this.onClear,
  });

  final List<Destination> destinations;
  final String? selectedId;
  final ValueChanged<String?> onSelected;
  final map.LatLng? currentPosition;
  final String? bearingLabel;
  final double? bearingDegrees;
  final double parallaxOffset;
  final bool parallaxEnabled;
  final VoidCallback onLocate;
  final bool downloading;
  final double? downloadProgress;
  final VoidCallback onDownload;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      elevation: AppElevationLevel.medium,
      padding: const EdgeInsets.all(AppSpacing.md),
      radius: AppRadius.lg,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<String>(
            initialValue: selectedId,
            decoration: const InputDecoration(labelText: 'Waypoint tujuan'),
            items: destinations
                .map(
                  (item) =>
                      DropdownMenuItem(value: item.id, child: Text(item.name)),
                )
                .toList(),
            onChanged: onSelected,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: ParallaxOffset(
                  scrollOffset: parallaxEnabled ? parallaxOffset : 0,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentPosition == null
                            ? 'Posisi belum tersedia.'
                            : bearingDegrees == null
                            ? 'Arah ke tujuan belum dihitung.'
                            : 'Bearing ${bearingDegrees!.round()} deg - $bearingLabel',
                        style: const TextStyle(
                          fontFamily: 'IBMPlexMono',
                          fontSize: 12,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              InteractiveSurface(
                label: 'Posisi saya',
                onTap: onLocate,
                radius: AppRadius.lg,
                elevation: AppElevationLevel.high,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: AppSpacing.touchMin,
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.my_location,
                        size: 16,
                        color: AppColors.deepSea,
                      ),
                      SizedBox(width: AppSpacing.xs),
                      Text(
                        'Posisi saya',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.deepSea,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.rule),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.download_outlined,
                      size: 14,
                      color: AppColors.deepSea,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        downloading
                            ? 'Mengunduh tile... ${downloadProgress?.toStringAsFixed(0) ?? 0}%'
                            : 'Cache peta: unduh region demo (maks. 5.000 tile)',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
                if (downloading) ...[
                  const SizedBox(height: AppSpacing.xs),
                  LinearProgressIndicator(
                    value: downloadProgress != null
                        ? downloadProgress! / 100
                        : null,
                    color: AppColors.terracottaInk,
                    backgroundColor: AppColors.rule,
                  ),
                ],
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    TextButton(
                      onPressed: downloading ? null : onDownload,
                      child: const Text('Unduh'),
                    ),
                    TextButton(onPressed: onClear, child: const Text('Reset')),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
