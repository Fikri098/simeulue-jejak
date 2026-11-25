import 'package:material_ui/material_ui.dart';

import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';

/// Tampilan error ringkas dengan pesan aman dan aksi opsional.
///
/// Dipakai ulang agar Jelajah dan Peta memiliki pola error yang sama.
/// Pesan yang dikirim ke widget ini harus berupa teks aman, bukan
/// `error.toString()`.
class SafeErrorView extends StatelessWidget {
  const SafeErrorView({
    super.key,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Coba lagi',
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Masalah: $message',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.dangerSurface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.danger),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: AppColors.danger,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    message,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.danger,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
            if (onRetry != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: Text(retryLabel),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.danger,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
