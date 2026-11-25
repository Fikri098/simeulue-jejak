import 'package:material_ui/material_ui.dart';

import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';
import 'package:simeulue_jejak/core/widgets/interactive_surface.dart';
import 'package:simeulue_jejak/features/catalog/domain/entities/destination.dart';
import 'package:simeulue_jejak/features/recommendation/domain/services/recommendation_engine.dart';

part 'destination_card_widgets.dart';

class DestinationCard extends StatelessWidget {
  const DestinationCard({
    super.key,
    required this.destination,
    this.recommendation,
    this.saved = false,
    this.pinned = false,
    this.onTap,
    this.onSave,
    this.onPin,
    this.onReport,
  });

  final Destination destination;
  final RecommendationResult? recommendation;
  final bool saved;
  final bool pinned;
  final VoidCallback? onTap;
  final VoidCallback? onSave;
  final VoidCallback? onPin;
  final VoidCallback? onReport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hoursLabel = destination.openingHours.isKnown
        ? 'Jam buka terverifikasi'
        : 'Jam buka belum terverifikasi';
    final coordLabel = destination.location == null
        ? 'Koordinat belum ada'
        : '${destination.location!.latitude.toStringAsFixed(3)}, '
              '${destination.location!.longitude.toStringAsFixed(3)}';

    return InteractiveSurface(
      label: destination.name,
      onTap: onTap,
      radius: AppRadius.lg,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      style: const TextStyle(
                        fontFamily: 'Fraunces',
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: AppColors.deepSea,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${destination.category} - ${accessLabel(destination.accessStatus)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (recommendation != null)
                _ScoreBadge(score: recommendation!.score),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            destination.description,
            style: theme.textTheme.bodyMedium,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: 6,
            children: [
              _FieldChip(
                icon: Icons.place_outlined,
                label: coordLabel,
                mono: true,
              ),
              _FieldChip(icon: Icons.schedule_outlined, label: hoursLabel),
              if (destination.sourceNote != null)
                _FieldChip(
                  icon: Icons.source_outlined,
                  label: destination.sourceNote!,
                ),
            ],
          ),
          if (recommendation != null && recommendation!.reasons.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: const Border(
                  left: BorderSide(color: AppColors.terracottaInk, width: 3),
                ),
              ),
              child: Text(
                recommendation!.reasons.take(2).join(' - '),
                style: theme.textTheme.bodySmall,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _ActionPill(
                icon: saved ? Icons.favorite : Icons.favorite_border,
                label: saved ? 'Tersimpan' : 'Simpan',
                onTap: onSave,
                semantics: saved ? 'Hapus simpanan' : 'Simpan destinasi',
              ),
              _ActionPill(
                icon: pinned ? Icons.push_pin : Icons.push_pin_outlined,
                label: pinned ? 'Di rencana' : 'Rencana',
                onTap: onPin,
                semantics: pinned ? 'Hapus dari rencana' : 'Tambah ke rencana',
              ),
              _ActionPill(
                icon: Icons.flag_outlined,
                label: 'Lapor',
                onTap: onReport,
                semantics: 'Laporkan data usang',
              ),
              const Icon(Icons.chevron_right, color: AppColors.inkMuted),
            ],
          ),
        ],
      ),
    );
  }
}
