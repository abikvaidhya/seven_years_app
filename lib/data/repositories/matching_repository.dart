import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/api_log_provider.dart';
import '../../services/api_log_service.dart';

final matchingRepositoryProvider = Provider<MatchingRepository>((ref) {
  return MatchingRepository(
    ref.read(supabaseClientProvider),
    ref.read(apiLogProvider),
  );
});

enum SwipeDirection {
  like,
  pass;

  String get apiValue => name;
}

class SwipeResult {
  const SwipeResult({
    required this.ok,
    required this.matched,
    this.matchId,
  });

  final bool ok;
  final bool matched;
  final String? matchId;

  factory SwipeResult.fromJson(Map<String, dynamic> json) {
    return SwipeResult(
      ok: json['ok'] as bool? ?? false,
      matched: json['matched'] as bool? ?? false,
      matchId: json['match_id'] as String?,
    );
  }
}

class MatchingRepository {
  MatchingRepository(this._client, this._logs);
  final SupabaseClient _client;
  final ApiLogService _logs;

  Future<List<UserProfile>> fetchDiscovery({
    int limit = 20,
    int offset = 0,
  }) async {
    final data = await _logs.run(
      'Getting matching profiles',
      () => _client.rpc(
        'get_discovery_profiles',
        params: {
          'p_limit': limit,
          'p_offset': offset,
        },
      ),
    );

    return (data as List).map((e) {
      final map = Map<String, dynamic>.from(e as Map);
      // Discovery cards omit private fields; fill required timestamps if absent.
      map.putIfAbsent('created_at', () => DateTime.now().toIso8601String());
      map.putIfAbsent('updated_at', () => DateTime.now().toIso8601String());
      map.putIfAbsent('full_name', () => '');
      return UserProfile.fromJson(map);
    }).toList();
  }

  Future<SwipeResult> recordSwipe({
    required String toUserId,
    required SwipeDirection direction,
  }) async {
    final data = await _logs.run(
      direction == SwipeDirection.like ? 'Sending like' : 'Passing profile',
      () => _client.rpc(
        'record_swipe',
        params: {
          'p_to_user_id': toUserId,
          'p_direction': direction.apiValue,
        },
      ),
    );
    return SwipeResult.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<UserProfile> getMatchPartnerCard(String matchId) async {
    final data = await _logs.run(
      'Getting match details',
      () => _client.rpc(
        'get_match_partner_card',
        params: {'p_match_id': matchId},
      ),
    );

    final row = data is List ? data.first : data;
    return UserProfile.fromJson(Map<String, dynamic>.from(row as Map));
  }

  Future<void> unmatch(String matchId) async {
    await _logs.run(
      'Unmatching user',
      () => _client.rpc('unmatch', params: {'p_match_id': matchId}),
    );
  }
}
