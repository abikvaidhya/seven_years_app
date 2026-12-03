import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/user_profile.dart';
import '../data/repositories/matching_repository.dart';

final matchingProvider =
    StateNotifierProvider<MatchingNotifier, MatchingState>((ref) {
  return MatchingNotifier(ref);
});

class MatchingState {
  final bool isLoading;
  final List<UserProfile> profiles;
  final String? lastMatchId;
  final String? error;

  const MatchingState({
    this.isLoading = false,
    this.profiles = const [],
    this.lastMatchId,
    this.error,
  });

  MatchingState copyWith({
    bool? isLoading,
    List<UserProfile>? profiles,
    String? lastMatchId,
    String? error,
    bool clearMatch = false,
    bool clearError = false,
  }) {
    return MatchingState(
      isLoading: isLoading ?? this.isLoading,
      profiles: profiles ?? this.profiles,
      lastMatchId: clearMatch ? null : (lastMatchId ?? this.lastMatchId),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class MatchingNotifier extends StateNotifier<MatchingState> {
  MatchingNotifier(this._ref) : super(const MatchingState());

  final Ref _ref;

  Future<void> load({int limit = 20}) async {
    state = state.copyWith(isLoading: true, clearError: true, clearMatch: true);
    try {
      final list = await _ref
          .read(matchingRepositoryProvider)
          .fetchDiscovery(limit: limit);
      state = state.copyWith(isLoading: false, profiles: list);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        profiles: const [],
        error: e.toString(),
      );
    }
  }

  Future<SwipeResult?> prayForThem(UserProfile profile) {
    return _recordSwipe(profile, SwipeDirection.prayForThem);
  }

  Future<SwipeResult?> connectWithThem(UserProfile profile) {
    return _recordSwipe(profile, SwipeDirection.connectWithThem);
  }

  Future<SwipeResult?> _recordSwipe(
    UserProfile profile,
    SwipeDirection direction,
  ) async {
    try {
      final result = await _ref.read(matchingRepositoryProvider).recordSwipe(
            toUserId: profile.id,
            direction: direction,
          );
      if (result.matched) {
        state = state.copyWith(lastMatchId: result.matchId);
      }
      return result;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }
}
