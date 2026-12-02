import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/prayer_request.dart';
import '../data/repositories/prayer_repository.dart';
import 'auth_provider.dart';

final prayerProvider =
    StateNotifierProvider<PrayerNotifier, PrayerState>((ref) {
  return PrayerNotifier(ref);
});

class PrayerState {
  final bool isLoading;
  final List<PrayerRequest> prayers;
  final String? error;

  const PrayerState({
    this.isLoading = false,
    this.prayers = const [],
    this.error,
  });

  PrayerState copyWith({
    bool? isLoading,
    List<PrayerRequest>? prayers,
    String? error,
    bool clearError = false,
  }) {
    return PrayerState(
      isLoading: isLoading ?? this.isLoading,
      prayers: prayers ?? this.prayers,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class PrayerNotifier extends StateNotifier<PrayerState> {
  PrayerNotifier(this._ref) : super(const PrayerState());

  final Ref _ref;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final list = await _ref.read(prayerRepositoryProvider).fetchPrayers();
      state = state.copyWith(isLoading: false, prayers: list);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        prayers: const [],
        error: e.toString(),
      );
    }
  }

  Future<void> prayFor(PrayerRequest prayer) async {
    if (prayer.alreadyPrayed) return;

    final previous = state.prayers;
    state = state.copyWith(
      prayers: state.prayers.map((p) {
        if (p.id != prayer.id) return p;
        return p.copyWith(
          prayCount: p.prayCount + 1,
          alreadyPrayed: true,
        );
      }).toList(),
    );

    try {
      final result = await _ref.read(prayerRepositoryProvider).prayFor(
            prayer.id,
            requesterUserId: prayer.userId,
          );

      state = state.copyWith(
        prayers: state.prayers.map((p) {
          if (p.id != prayer.id) return p;
          return p.copyWith(
            prayCount: result.prayCount,
            alreadyPrayed: result.alreadyPrayed || result.ok,
          );
        }).toList(),
      );

      if (!result.ok && result.reason == 'own_prayer') {
        state = state.copyWith(prayers: previous);
      }
    } catch (_) {
      state = state.copyWith(prayers: previous);
    }
  }

  Future<void> addPrayer({
    required String content,
    bool isAnonymous = false,
  }) async {
    final auth = _ref.read(authProvider);
    final user = auth.user;
    final profile = auth.profile;
    if (user == null) throw Exception('Not signed in');

    final created = await _ref.read(prayerRepositoryProvider).createPrayer(
          userId: user.id,
          userName: profile?.fullName ?? user.email ?? 'User',
          userPhotoUrl: profile?.primaryPhoto,
          content: content,
          isAnonymous: isAnonymous,
        );

    state = state.copyWith(prayers: [created, ...state.prayers]);
  }
}
