import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/chat_message.dart';
import '../data/models/conversation.dart';
import '../data/repositories/chat_repository.dart';
import 'auth_provider.dart';

// ─── Conversations list ───────────────────────────────────────────────────────

final conversationsProvider =
    StateNotifierProvider<ConversationsNotifier, ConversationsState>((ref) {
  return ConversationsNotifier(ref);
});

class ConversationsState {
  final bool isLoading;
  final List<Conversation> conversations;
  final String? error;

  const ConversationsState({
    this.isLoading = false,
    this.conversations = const [],
    this.error,
  });

  ConversationsState copyWith({
    bool? isLoading,
    List<Conversation>? conversations,
    String? error,
    bool clearError = false,
  }) {
    return ConversationsState(
      isLoading: isLoading ?? this.isLoading,
      conversations: conversations ?? this.conversations,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ConversationsNotifier extends StateNotifier<ConversationsState> {
  ConversationsNotifier(this._ref) : super(const ConversationsState());

  final Ref _ref;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final list =
          await _ref.read(chatRepositoryProvider).fetchConversations();
      state = state.copyWith(isLoading: false, conversations: list);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }
}

// ─── Chat detail room ─────────────────────────────────────────────────────────

final chatDetailProvider = StateNotifierProvider.family<ChatDetailNotifier,
    ChatDetailState, String>((ref, matchId) {
  return ChatDetailNotifier(ref, matchId);
});

class ChatDetailState {
  final bool isLoading;
  final bool isSending;
  final List<ChatMessage> messages;
  final String? error;

  const ChatDetailState({
    this.isLoading = false,
    this.isSending = false,
    this.messages = const [],
    this.error,
  });

  ChatDetailState copyWith({
    bool? isLoading,
    bool? isSending,
    List<ChatMessage>? messages,
    String? error,
    bool clearError = false,
  }) {
    return ChatDetailState(
      isLoading: isLoading ?? this.isLoading,
      isSending: isSending ?? this.isSending,
      messages: messages ?? this.messages,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ChatDetailNotifier extends StateNotifier<ChatDetailState> {
  ChatDetailNotifier(this._ref, this.matchId) : super(const ChatDetailState()) {
    init();
  }

  final Ref _ref;
  final String matchId;
  StreamSubscription<List<ChatMessage>>? _subscription;

  Future<void> init() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = _ref.read(chatRepositoryProvider);
      final initial = await repo.fetchMessages(matchId: matchId);
      state = state.copyWith(isLoading: false, messages: initial);

      final currentUser = _ref.read(authProvider).user;
      if (currentUser != null) {
        await repo.markAsRead(
            matchId: matchId, currentUserId: currentUser.id);
      }

      // Stream realtime messages
      _subscription?.cancel();
      _subscription = repo.streamMessages(matchId: matchId).listen(
        (realtimeList) {
          state = state.copyWith(messages: realtimeList);
          if (currentUser != null) {
            repo.markAsRead(matchId: matchId, currentUserId: currentUser.id);
          }
        },
        onError: (err) {
          state = state.copyWith(error: err.toString());
        },
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final user = _ref.read(authProvider).user;
    if (user == null) return;

    state = state.copyWith(isSending: true, clearError: true);
    try {
      final msg = await _ref.read(chatRepositoryProvider).sendMessage(
            matchId: matchId,
            senderId: user.id,
            content: trimmed,
          );
      // Append if not already added by realtime stream
      if (!state.messages.any((m) => m.id == msg.id)) {
        state = state.copyWith(
          messages: [...state.messages, msg],
          isSending: false,
        );
      } else {
        state = state.copyWith(isSending: false);
      }
    } catch (e) {
      state = state.copyWith(isSending: false, error: e.toString());
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
