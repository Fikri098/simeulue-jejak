/// Kebijakan retry sinkronisasi tanpa jaringan tambahan.
///
/// Backoff eksponensial membatasi percobaan otomatis agar perubahan status
/// jaringan yang berulang tidak memicu badai permintaan ke Supabase.
class SyncRetryPolicy {
  const SyncRetryPolicy._();

  static const int maxAttempts = 4;
  static const Duration baseDelay = Duration(seconds: 30);
  static const Duration maxDelay = Duration(minutes: 4);

  static bool shouldRetry(int failureCount) =>
      failureCount > 0 && failureCount <= maxAttempts;

  static Duration delayFor(int failureCount) {
    if (!shouldRetry(failureCount)) return Duration.zero;
    final multiplier = 1 << (failureCount - 1);
    final seconds = baseDelay.inSeconds * multiplier;
    final capped = seconds < maxDelay.inSeconds ? seconds : maxDelay.inSeconds;
    return Duration(seconds: capped);
  }
}
