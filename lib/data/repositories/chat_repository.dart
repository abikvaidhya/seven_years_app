import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/chat_message.dart';
import '../models/conversation.dart';
import '../../providers/auth_provider.dart';
import '../../providers/api_log_provider.dart';
import '../../services/api_log_service.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(
    ref.read(supabaseClientProvider),
    ref.read(apiLogProvider),
  );
});

class ChatRepository {
  ChatRepository(this._client, this._logs);
  final SupabaseClient _client;
  final ApiLogService _logs;

  Future<List<Conversation>> fetchConversations() async {
    final data = await _logs.run(
      'Getting conversations',
      () => _client.rpc('get_user_conversations'),
    );
    return (data as List)
        .map((e) => Conversation.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<List<ChatMessage>> fetchMessages({
    required String matchId,
    int limit = 50,
  }) async {
    final data = await _logs.run(
      'Getting chat messages',
      () => _client
          .from('messages')
          .select()
          .eq('match_id', matchId)
          .order('created_at', ascending: true)
          .limit(limit),
    );

    return (data as List)
        .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<ChatMessage> sendMessage({
    required String matchId,
    required String senderId,
    required String content,
  }) async {
    final payload = {
      'match_id': matchId,
      'sender_id': senderId,
      'content': content.trim(),
    };

    final data = await _logs.run(
      'Sending message',
      () => _client.from('messages').insert(payload).select().single(),
    );

    return ChatMessage.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> markAsRead({
    required String matchId,
    required String currentUserId,
  }) async {
    await _logs.run(
      'Marking messages as read',
      () => _client
          .from('messages')
          .update({'is_read': true})
          .eq('match_id', matchId)
          .neq('sender_id', currentUserId)
          .eq('is_read', false),
    );
  }

  Stream<List<ChatMessage>> streamMessages({required String matchId}) {
    final entry = _logs.start('Streaming chat messages');
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('match_id', matchId)
        .order('created_at', ascending: true)
        .map((rows) => rows
            .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e)))
            .toList())
        .transform(
          StreamTransformer<List<ChatMessage>, List<ChatMessage>>.fromHandlers(
            handleData: (data, sink) {
              if (entry.status == ApiLogStatus.running) {
                _logs.success(entry);
              }
              sink.add(data);
            },
            handleError: (error, stackTrace, sink) {
              _logs.failure(entry, error);
              sink.addError(error, stackTrace);
            },
          ),
        );
  }
}
