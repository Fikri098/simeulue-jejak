part of 'rencana_screen.dart';

class _ParamRow extends StatelessWidget {
  const _ParamRow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        child,
      ],
    );
  }
}

class _PlanResult extends StatelessWidget {
  const _PlanResult({required this.plan, required this.destinations});

  final ItineraryPlan plan;
  final List<Destination> destinations;

  @override
  Widget build(BuildContext context) {
    final byId = <String, Destination>{
      for (final item in destinations) item.id: item,
    };
    final days = <int>{for (final stop in plan.stops) stop.dayIndex}.toList()
      ..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final day in days) ...[
          // Day header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.deepSea,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                Text(
                  'HARI ${day + 1}',
                  style: const TextStyle(
                    fontFamily: 'IBMPlexMono',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
                const Spacer(),
                Flexible(
                  child: Text(
                    '${plan.travelMinutesByDay[day] ?? 0} min tempuh',
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'IBMPlexMono',
                      fontSize: 11,
                      color: AppColors.sand,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final stop in plan.stopsForDay(day))
            _StopCard(stop: stop, destination: byId[stop.destinationId]),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }
}

class _StopCard extends StatelessWidget {
  const _StopCard({required this.stop, required this.destination});

  final PlannedStop stop;
  final Destination? destination;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: InteractiveSurface(
        label:
            'Stop ${destination?.name ?? stop.destinationId}, ${_minute(stop.startMinute)}',
        radius: AppRadius.md,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Time column (mono)
            SizedBox(
              width: 72,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _minute(stop.startMinute),
                    style: const TextStyle(
                      fontFamily: 'IBMPlexMono',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepSea,
                    ),
                  ),
                  Text(
                    _minute(stop.endMinute),
                    style: const TextStyle(
                      fontFamily: 'IBMPlexMono',
                      fontSize: 11,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            // Vertical line
            Container(width: 2, height: 48, color: AppColors.rule),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          destination?.name ?? stop.destinationId,
                          style: const TextStyle(
                            fontFamily: 'Fraunces',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deepSea,
                          ),
                        ),
                      ),
                      if (stop.locked)
                        const Padding(
                          padding: EdgeInsets.only(left: AppSpacing.xs),
                          child: Icon(
                            Icons.lock_outline,
                            size: 14,
                            color: AppColors.terracottaInk,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    destination?.category ?? '',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.inkMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _minute(int value) {
    final hour = value ~/ 60;
    final minute = value % 60;
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}
