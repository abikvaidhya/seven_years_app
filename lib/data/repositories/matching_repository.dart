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
  prayForThem,
  connectWithThem;

  String get apiValue {
    switch (this) {
      case SwipeDirection.prayForThem:
        return 'pray';
      case SwipeDirection.connectWithThem:
        return 'connect';
    }
  }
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
    if (limit <= 0) return const [];

    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Cannot load discovery profiles while signed out');
    }

    final ownProfile = await _logs.run(
      'Getting profile gender for discovery',
      () => _client
          .from('profiles')
          .select('gender')
          .eq('id', userId)
          .maybeSingle(),
    );
    final ownGender = (ownProfile?['gender'] as String?)?.trim().toLowerCase();
    final wantedGender = switch (ownGender) {
      'female' => 'male',
      'male' => 'female',
      _ => throw StateError(
          'Set your profile gender to male or female to discover profiles',
        ),
    };

    final profiles = <UserProfile>[];
    var pageOffset = offset;
    const pageSize = 20;

    while (profiles.length < limit) {
      final data = await _logs.run(
        'Getting matching profiles',
        () => _client.rpc(
          'get_discovery_profiles',
          params: {
            'p_limit': pageSize,
            'p_offset': pageOffset,
          },
        ),
      );
      final rows = data as List;

      for (final row in rows) {
        final map = Map<String, dynamic>.from(row as Map);
        final profileGender =
            (map['gender'] as String?)?.trim().toLowerCase();
        if (profileGender != wantedGender) continue;

        // Discovery cards omit private fields; fill required timestamps if absent.
        map.putIfAbsent('created_at', () => DateTime.now().toIso8601String());
        map.putIfAbsent('updated_at', () => DateTime.now().toIso8601String());
        map.putIfAbsent('full_name', () => '');
        profiles.add(UserProfile.fromJson(map));
        if (profiles.length == limit) break;
      }

      if (rows.length < pageSize) break;
      pageOffset += rows.length;
    }

    return profiles;
  }

  Future<SwipeResult> recordSwipe({
    required String toUserId,
    required SwipeDirection direction,
  }) async {
    final data = await _logs.run(
      direction == SwipeDirection.connectWithThem
          ? 'Connecting with them'
          : 'Praying for them',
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
