import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:simeulue_jejak/app/core_providers.dart';
import 'package:simeulue_jejak/core/privacy/privacy_policy.dart';
import 'package:simeulue_jejak/core/privacy/privacy_repository.dart';

final privacyRepositoryProvider = Provider<PrivacyRepository>((ref) {
  return PrivacyRepository(ref.watch(appDatabaseProvider));
});

class PrivacyConsentState {
  const PrivacyConsentState({this.acceptedVersion, this.isLoading = false});

  final String? acceptedVersion;
  final bool isLoading;

  bool get isCurrentAccepted => acceptedVersion == privacyPolicyVersion;
}

class PrivacyConsentNotifier extends Notifier<PrivacyConsentState> {
  @override
  PrivacyConsentState build() => const PrivacyConsentState(isLoading: true);

  Future<void> load() async {
    String? version;
    try {
      final accepted = await ref
          .read(privacyRepositoryProvider)
          .hasAccepted(privacyPolicyVersion);
      version = accepted ? privacyPolicyVersion : null;
    } catch (_) {
      version = null;
    }
    state = PrivacyConsentState(acceptedVersion: version, isLoading: false);
  }

  Future<void> accept() async {
    await ref.read(privacyRepositoryProvider).accept(privacyPolicyVersion);
    state = const PrivacyConsentState(acceptedVersion: privacyPolicyVersion);
  }
}

final privacyConsentProvider =
    NotifierProvider<PrivacyConsentNotifier, PrivacyConsentState>(
      PrivacyConsentNotifier.new,
    );
