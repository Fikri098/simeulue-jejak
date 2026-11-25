import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';
import 'package:simeulue_jejak/core/widgets/section_card.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';

part 'destination_detail_widgets.dart';

class DestinationDetailScreen extends ConsumerWidget {
  const DestinationDetailScreen({super.key, required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pinned = ref.watch(pinnedDestinationsProvider);
    final isPinned = pinned.contains(destination.id);

    return Scaffold(
      appBar: AppBar(title: Text(destination.name)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Header: nama + kategori + status akses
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
                  destination.name,
                  style: const TextStyle(
                    fontFamily: 'Fraunces',
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.3,
                    color: AppColors.deepSea,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    _StatusChip(
                      label: destination.category,
                      color: AppColors.deepSea,
                    ),
                    _StatusChip(
                      label: _accessLabel(destination.accessStatus),
                      color: _accessColor(destination.accessStatus),
                    ),
                    _StatusChip(
                      label: destination.openingHours.isKnown
                          ? 'Jam terverifikasi'
                          : 'Jam belum terverifikasi',
                      color: destination.openingHours.isKnown
                          ? AppColors.coastalGreenInk
                          : AppColors.inkMuted,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  destination.description,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Data lapangan
          SectionCard(
            title: 'Data lapangan',
            child: Column(
              children: [
                _DetailRow(
                  label: 'Koordinat',
                  value: destination.location == null
                      ? 'Belum tersedia'
                      : '${destination.location!.latitude.toStringAsFixed(5)}, ${destination.location!.longitude.toStringAsFixed(5)}',
                  mono: true,
                ),
                _DetailRow(
                  label: 'Durasi kunjungan',
                  value: '${destination.typicalVisitMinutes} menit',
                  mono: true,
                ),
                _DetailRow(
                  label: 'Tingkat biaya',
                  value: destination.costLevel == 0
                      ? 'Rendah'
                      : destination.costLevel == 1
                      ? 'Sedang'
                      : 'Tinggi',
                ),
                _DetailRow(
                  label: 'Sumber data',
                  value: destination.sourceNote ?? '-',
                ),
                _DetailRow(
                  label: 'Verifikasi',
                  value:
                      destination.verifiedAt?.toLocal().toString() ??
                      'Belum diverifikasi',
                  mono: true,
                ),
                if (destination.tags.isNotEmpty)
                  _DetailRow(label: 'Tag', value: destination.tags.join(', ')),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          // Aksi
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => ref
                  .read(pinnedDestinationsProvider.notifier)
                  .toggle(destination.id),
              icon: Icon(
                isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                size: 18,
              ),
              label: Text(
                isPinned ? 'Hapus dari rencana' : 'Tambah ke rencana',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final profile = ref.read(profileProvider).profile;
                if (profile == null) return;
                await ref
                    .read(catalogRepositoryProvider)
                    .addFeedback(
                      profileId: profile.id,
                      destinationId: destination.id,
                      type: 'data_usang',
                      note: 'Dilaporkan dari detail destinasi',
                    );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Laporan tersimpan lokal.')),
                );
              },
              icon: const Icon(Icons.flag_outlined, size: 18),
              label: const Text('Laporkan data usang'),
            ),
          ),
        ],
      ),
    );
  }

  String _accessLabel(AccessStatus status) {
    switch (status) {
      case AccessStatus.terbuka:
        return 'Terbuka';
      case AccessStatus.bermusim:
        return 'Bermusim';
      case AccessStatus.perluPanduan:
        return 'Perlu panduan';
      case AccessStatus.aksesTerbatas:
        return 'Akses terbatas';
      case AccessStatus.ditutup:
        return 'Ditutup';
    }
  }

  Color _accessColor(AccessStatus status) {
    switch (status) {
      case AccessStatus.terbuka:
        return AppColors.coastalGreenInk;
      case AccessStatus.bermusim:
        return AppColors.terracottaInk;
      case AccessStatus.perluPanduan:
        return AppColors.deepSea;
      case AccessStatus.aksesTerbatas:
        return AppColors.inkMuted;
      case AccessStatus.ditutup:
        return AppColors.danger;
    }
  }
}
