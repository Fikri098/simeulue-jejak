import 'package:simeulue_jejak/app/privacy_provider.dart';
import 'package:simeulue_jejak/core/privacy/privacy_policy.dart';

/// Override untuk tes yang ingin langsung berada pada kondisi persetujuan
/// diberikan, sehingga dialog pertama kali tidak menghalangi interaksi.
class _AcceptedPrivacyConsentNotifier extends PrivacyConsentNotifier {
  @override
  PrivacyConsentState build() =>
      const PrivacyConsentState(acceptedVersion: privacyPolicyVersion);

  @override
  Future<void> load() async {
    // Startup juga memanggil load(); override ini sengaja tidak menimpa
    // status yang sudah disetujui oleh override build() di atas.
  }
}

final acceptedPrivacyConsentOverride = privacyConsentProvider.overrideWith(
  _AcceptedPrivacyConsentNotifier.new,
);
