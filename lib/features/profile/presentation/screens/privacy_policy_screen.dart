import 'package:material_ui/material_ui.dart';

import 'package:simeulue_jejak/core/privacy/privacy_policy.dart';
import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';
import 'package:simeulue_jejak/core/widgets/section_card.dart';

/// Halaman kebijakan privasi yang dapat dibuka kapan saja dari tab Profil.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(privacyPolicyTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Semantics(
              label: 'Versi kebijakan privasi $privacyPolicyVersion',
              child: const Text(
                'Versi $privacyPolicyVersion',
                style: TextStyle(
                  fontFamily: 'IBMPlexMono',
                  fontSize: 12,
                  color: AppColors.inkMuted,
                ),
              ),
            ),
          ),
          for (final section in privacyPolicySections)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: SectionCard(
                title: section.heading,
                child: Text(
                  section.body,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.ink,
                    height: 1.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
