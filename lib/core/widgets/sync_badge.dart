import 'package:material_ui/material_ui.dart';

import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';

/// Status sinkronisasi konten.
enum SyncStatus { online, offline, syncing, failed, upToDate }

/// Badge status koneksi & sinkronisasi. Selalu teks + ikon, bukan warna saja.
class SyncBadge extends StatelessWidget {
  const SyncBadge({super.key, required this.status, this.lastSyncedAt});

  final SyncStatus status;
  final DateTime? lastSyncedAt;

  @override
  Widget build(BuildContext context) {
    final (icon, label, color) = _resolve(status);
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
          Text(
            label,
            style: TextStyle(
              fontFamily: status == SyncStatus.syncing ? null : 'IBMPlexMono',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          if (lastSyncedAt != null && status != SyncStatus.syncing) ...[
            const SizedBox(width: 4),
            Text(
              _formatTime(lastSyncedAt!),
              style: const TextStyle(
                fontFamily: 'IBMPlexMono',
                fontSize: 10,
                color: AppColors.inkMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }

  (IconData, String, Color) _resolve(SyncStatus status) {
    switch (status) {
      case SyncStatus.online:
        return (Icons.wifi, 'Online', AppColors.coastalGreenInk);
      case SyncStatus.offline:
        return (Icons.wifi_off, 'Offline', AppColors.deepSea);
      case SyncStatus.syncing:
        return (Icons.sync, 'Menyinkronkan...', AppColors.terracottaInk);
      case SyncStatus.failed:
        return (Icons.error_outline, 'Gagal sync', AppColors.danger);
      case SyncStatus.upToDate:
        return (
          Icons.check_circle_outline,
          'Terbaru',
          AppColors.coastalGreenInk,
        );
    }
  }

  String _formatTime(DateTime dt) {
    final local = dt.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}
