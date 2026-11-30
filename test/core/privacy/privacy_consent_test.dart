import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:simeulue_jejak/core/database/app_database.dart' as db;
import 'package:simeulue_jejak/core/privacy/privacy_policy.dart';
import 'package:simeulue_jejak/core/privacy/privacy_repository.dart';

void main() {
  test('FC-01 persetujuan tersimpan dan terbaca ulang', () async {
    final database = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = PrivacyRepository(database);

    expect(await repository.hasAccepted(privacyPolicyVersion), isFalse);
    await repository.accept(privacyPolicyVersion);

    final reopened = PrivacyRepository(database);
    expect(await reopened.hasAccepted(privacyPolicyVersion), isTrue);
    expect(await reopened.hasAccepted('versi-lain'), isFalse);

    await reopened.clear();
    expect(await reopened.hasAccepted(privacyPolicyVersion), isFalse);
  });

  test('FC-02 kunci persetujuan memakai versi kebijakan', () async {
    final database = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = PrivacyRepository(database);

    await repository.accept('1.0');
    await repository.accept('2.0');

    expect(await repository.hasAccepted('1.0'), isTrue);
    expect(await repository.hasAccepted('2.0'), isTrue);
    expect(
      PrivacyRepository.consentKey(privacyPolicyVersion),
      'privacy_consent:$privacyPolicyVersion',
    );
  });
}
