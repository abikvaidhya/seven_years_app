import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/models/user_profile.dart';
import '../data/repositories/profile_repository.dart';
import 'api_log_provider.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final notifier = AuthNotifier(ref);
  ref.onDispose(notifier.disposeListener);
  return notifier;
});

class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final bool isProfileComplete;
  final User? user;
  final UserProfile? profile;
  final String? error;

  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.isProfileComplete = false,
    this.user,
    this.profile,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    bool? isProfileComplete,
    User? user,
    UserProfile? profile,
    String? error,
    bool clearUser = false,
    bool clearProfile = false,
    bool clearError = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      user: clearUser ? null : (user ?? this.user),
      profile: clearProfile ? null : (profile ?? this.profile),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

bool isProfileComplete(UserProfile? profile) {
  if (profile == null) return false;
  return profile.fullName.trim().isNotEmpty;
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._ref) : super(const AuthState()) {
    _authSub =
        _ref.read(supabaseClientProvider).auth.onAuthStateChange.listen((data) {
      unawaited(_onAuthEvent(data.event, data.session));
    });
  }

  final Ref _ref;
  StreamSubscription<dynamic>? _authSub;

  void disposeListener() {
    _authSub?.cancel();
    _authSub = null;
  }

  Future<void> initialize() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final session = _ref.read(supabaseClientProvider).auth.currentSession;
      await _applySession(session);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        isProfileComplete: false,
        clearUser: true,
        clearProfile: true,
        error: e.toString(),
      );
    }
  }

  Future<void> _onAuthEvent(AuthChangeEvent event, Session? session) async {
    switch (event) {
      case AuthChangeEvent.signedOut:
        state = const AuthState();
        return;
      case AuthChangeEvent.signedIn:
      case AuthChangeEvent.tokenRefreshed:
      case AuthChangeEvent.userUpdated:
      case AuthChangeEvent.initialSession:
        await _applySession(session);
        return;
      default:
        return;
    }
  }

  Future<void> _applySession(Session? session) async {
    if (session == null) {
      state = const AuthState(isLoading: false);
      return;
    }

    try {
      final profile = await _ref
          .read(profileRepositoryProvider)
          .getProfile(session.user.id);
      state = AuthState(
        isLoading: false,
        isAuthenticated: true,
        isProfileComplete: isProfileComplete(profile),
        user: session.user,
        profile: profile,
      );
    } catch (e) {
      state = AuthState(
        isLoading: false,
        isAuthenticated: true,
        isProfileComplete: false,
        user: session.user,
        error: e.toString(),
      );
    }
  }

  Future<void> signOut() async {
    await _ref.read(apiLogProvider).run(
      'Logging out',
      () => _ref.read(supabaseClientProvider).auth.signOut(),
    );
    state = const AuthState();
  }

  Future<void> refreshProfile() async {
    final user = state.user;
    if (user == null) return;
    final profile =
        await _ref.read(profileRepositoryProvider).getProfile(user.id);
    state = state.copyWith(
      profile: profile,
      isProfileComplete: isProfileComplete(profile),
      clearProfile: profile == null,
    );
  }
}
