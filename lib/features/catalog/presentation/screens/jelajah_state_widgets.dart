part of 'jelajah_screen.dart';

class _LoadingRow extends StatelessWidget {
  const _LoadingRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          LinearProgressIndicator(
            color: AppColors.terracottaInk,
            backgroundColor: AppColors.rule,
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            'Memuat katalog...',
            style: TextStyle(fontSize: 12, color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onReload});

  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          CustomPaint(size: const Size(120, 80), painter: _EmptyMapPainter()),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Tidak ada destinasi yang cocok.',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Coba ubah filter atau muat ulang katalog.',
            style: TextStyle(fontSize: 13, color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: onReload,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Muat ulang'),
          ),
        ],
      ),
    );
  }
}

class _EmptyMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = AppColors.rule
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final accent = Paint()
      ..color = AppColors.terracottaInk
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    for (double x = 0; x <= size.width; x += 16) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (double y = 0; y <= size.height; y += 16) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    final cx = size.width / 2;
    final cy = size.height / 2;
    canvas.drawCircle(Offset(cx, cy - 6), 8, accent);
    canvas.drawLine(Offset(cx, cy + 2), Offset(cx, cy + 12), accent);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
