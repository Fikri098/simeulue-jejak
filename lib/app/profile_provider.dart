import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:simeulue_jejak/app/core_providers.dart';
import 'package:simeulue_jejak/core/observability/app_logger.dart';
import 'package:simeulue_jejak/features/profile/data/repositories/profile_repository.dart';
import 'package:simeulue_jejak/features/profile/domain/entities/user_preferences.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(appDatabaseProvider));
});

class LocalProfileState {
  final LocalProfile? profile;
  final bool isLoading;

  const LocalProfileState({this.profile, this.isLoading = false});
}

class LocalProfileNotifier extends Notifier<LocalProfileState> {
  @override
  LocalProfileState build() => const LocalProfileState(isLoading: true);

  Future<void> load() async {
    state = const LocalProfileState(isLoading: true);
    final profile = await ref.read(profileRepositoryProvider).ensureProfile();
    state = LocalProfileState(profile: profile, isLoading: false);
  }

  Future<void> setPin(String pin) async {
    final profile = state.profile;
    if (profile == null) return;
    await ref.read(profileRepositoryProvider).setPin(profile.id, pin);
    await load();
  }

  Future<void> setDisplayName(String displayName) async {
    final profile = state.profile;
    if (profile == null) return;
    await ref
        .read(profileRepositoryProvider)
        .setDisplayName(profile.id, displayName);
    await load();
  }

  Future<void> clearPin() async {
    final profile = state.profile;
    if (profile == null) return;
    await ref.read(profileRepositoryProvider).clearPin(profile.id);
    await load();
  }

  Future<void> deletePersonalData() async {
    final profile = state.profile;
    if (profile == null) return;
    await ref.read(profileRepositoryProvider).deletePersonalData(profile.id);
    await load();
  }

  Future<bool> verifyPin(String pin) async {
    final profile = state.profile;
    if (profile == null) return false;
    return ref.read(profileRepositoryProvider).verifyPin(profile.id, pin);
  }
}

final profileProvider =
    NotifierProvider<LocalProfileNotifier, LocalProfileState>(
      LocalProfileNotifier.new,
    );

class PreferencesState {
  final PreferencesSnapshot? snapshot;
  final bool isLoading;
  final String? error;

  const PreferencesState({this.snapshot, this.isLoading = false, this.error});
}

class PreferencesNotifier extends Notifier<PreferencesState> {
  @override
  PreferencesState build() => const PreferencesState(isLoading: true);

  Future<void> load(String profileId) async {
    state = const PreferencesState(isLoading: true);
    try {
      final snapshot = await ref
          .read(profileRepositoryProvider)
          .loadPreferences();
      state = PreferencesState(snapshot: snapshot, isLoading: false);
    } catch (error, stack) {
      AppLogger.error(
        'Preferensi gagal dimuat',
        error,
        stack,
        source: 'preferences',
      );
      state = const PreferencesState(
        isLoading: false,
        error: 'Preferensi gagal dimuat.',
      );
    }
  }

  Future<void> save(UserPreferences preferences, double fontScale) async {
    final profile = ref.read(profileProvider).profile;
    if (profile == null) return;
    await ref
        .read(profileRepositoryProvider)
        .savePreferences(profile.id, preferences, fontScale);
    await load(profile.id);
  }
}

final preferencesProvider =
    NotifierProvider<PreferencesNotifier, PreferencesState>(
      PreferencesNotifier.new,
    );

class PinnedNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String id) {
    final next = Set<String>.from(state);
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    state = next;
  }

  void clear() => state = <String>{};
}

final pinnedDestinationsProvider =
    NotifierProvider<PinnedNotifier, Set<String>>(PinnedNotifier.new);
