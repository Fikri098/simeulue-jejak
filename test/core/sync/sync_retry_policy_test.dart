import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/core/sync/sync_retry_policy.dart';

void main() {
  group('SyncRetryPolicy', () {
    test('backoff eksponensial hingga batas maksimum', () {
      expect(SyncRetryPolicy.delayFor(1), const Duration(seconds: 30));
      expect(SyncRetryPolicy.delayFor(2), const Duration(seconds: 60));
      expect(SyncRetryPolicy.delayFor(3), const Duration(seconds: 120));
      expect(SyncRetryPolicy.delayFor(4), const Duration(minutes: 4));
    });

    test('tidak menjadwalkan retry di luar batas', () {
      expect(SyncRetryPolicy.shouldRetry(0), isFalse);
      expect(SyncRetryPolicy.shouldRetry(1), isTrue);
      expect(SyncRetryPolicy.shouldRetry(4), isTrue);
      expect(SyncRetryPolicy.shouldRetry(5), isFalse);
      expect(SyncRetryPolicy.delayFor(5), Duration.zero);
    });
  });
}
