import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/prayer_request.dart';
import '../../providers/auth_provider.dart';
import '../../providers/api_log_provider.dart';
import '../../services/api_log_service.dart';

final prayerRepositoryProvider = Provider<PrayerRepository>((ref) {
  return PrayerRepository(
    ref.read(supabaseClientProvider),
    ref.read(apiLogProvider),
  );
});

class PrayResult {
  const PrayResult({
    required this.ok,
    required this.alreadyPrayed,
    required this.prayCount,
    this.reason,
  });

  final bool ok;
  final bool alreadyPrayed;
  final int prayCount;
  final String? reason;

  factory PrayResult.fromJson(Map<String, dynamic> json) {
    return PrayResult(
      ok: json['ok'] as bool? ?? false,
      alreadyPrayed: json['already_prayed'] as bool? ?? false,
      prayCount: json['pray_count'] as int? ?? 0,
      reason: json['reason'] as String?,
    );
  }
}

class PrayerRepository {
  PrayerRepository(this._client, this._logs);
  final SupabaseClient _client;
  final ApiLogService _logs;

  /// Global wall via hardened RPC (hides anonymous identity).
  Future<List<PrayerRequest>> fetchPrayers({
    int limit = 20,
    int offset = 0,
  }) async {
    final data = await _logs.run(
      'Getting prayer wall',
      () => _client.rpc(
        'get_prayer_wall',
        params: {
          'p_limit': limit,
          'p_offset': offset,
        },
      ),
    );

    return (data as List)
        .map((e) => PrayerRequest.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<PrayerRequest> createPrayer({
    required String userId,
    required String userName,
    String? userPhotoUrl,
    required String content,
    bool isAnonymous = false,
  }) async {
    final payload = {
      'user_id': userId,
      'user_name': isAnonymous ? 'Anonymous' : userName,
      'user_photo_url': isAnonymous ? null : userPhotoUrl,
      'content': content,
      'is_anonymous': isAnonymous,
    };

    final data = await _logs.run(
      'Posting prayer request',
      () => _client
          .from('prayer_requests')
          .insert(payload)
          .select()
          .single(),
    );

    return PrayerRequest.fromJson(Map<String, dynamic>.from(data));
  }

  /// Atomic pray + dedupe. [requesterUserId] is optional (legacy).
  Future<PrayResult> prayFor(String prayerId, {String? requesterUserId}) async {
    final params = <String, dynamic>{
      'prayer_id': prayerId,
    };
    if (requesterUserId != null && requesterUserId.isNotEmpty) {
      params['requester_id'] = requesterUserId;
    }

    final data = await _logs.run(
      'Recording prayer',
      () => _client.rpc('increment_prayer_count', params: params),
    );
    return PrayResult.fromJson(Map<String, dynamic>.from(data as Map));
  }
}
