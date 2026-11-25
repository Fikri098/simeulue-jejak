import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simeulue_jejak/app/providers.dart';
import 'package:simeulue_jejak/core/theme/app_theme.dart';
import 'package:simeulue_jejak/core/theme/tokens/app_tokens.dart';
import 'package:simeulue_jejak/features/profile/data/repositories/profile_repository.dart';

class PinGateScreen extends ConsumerStatefulWidget {
  const PinGateScreen({super.key, required this.profile});

  final LocalProfile profile;

  @override
  ConsumerState<PinGateScreen> createState() => _PinGateScreenState();
}

class _PinGateScreenState extends ConsumerState<PinGateScreen> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Lock icon in a circle
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.sand,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.rule),
                    ),
                    child: const Icon(
                      Icons.lock_outline,
                      size: 32,
                      color: AppColors.deepSea,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text(
                    'Masukkan PIN',
                    style: TextStyle(
                      fontFamily: 'Fraunces',
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: AppColors.deepSea,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'PIN hanya proteksi antarmuka pada perangkat ini, bukan autentikasi akun.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.inkMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    controller: _controller,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'PIN 4-8 digit',
                      errorText: _error,
                      prefixIcon: const Icon(Icons.dialpad, size: 18),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _unlock,
                      child: const Text('Buka'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _unlock() async {
    final pin = _controller.text.trim();
    final valid = await ref.read(profileProvider.notifier).verifyPin(pin);
    if (valid) {
      ref.read(sessionProvider.notifier).unlock();
      return;
    }
    setState(() => _error = 'PIN salah.');
  }
}
