import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_profile.dart';
import '../../providers/auth_provider.dart';
import '../../providers/api_log_provider.dart';
import '../../services/api_log_service.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(
    ref.read(supabaseClientProvider),
    ref.read(apiLogProvider),
  );
});

class ProfileRepository {
  ProfileRepository(this._client, this._logs);

  final SupabaseClient _client;
  final ApiLogService _logs;

  Future<UserProfile?> getProfile(String userId) async {
    final data = await _logs.run(
      'Getting user profile',
      () => _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle(),
    );

    if (data == null) return null;
    return UserProfile.fromJson(Map<String, dynamic>.from(data));
  }

  /// Updates only client-editable columns through a security-definer RPC.
  Future<UserProfile> upsertProfile(UserProfile profile) async {
    final payload = <String, dynamic>{
      'p_full_name': profile.fullName,
      'p_phone': profile.phone,
      'p_date_of_birth':
          profile.dateOfBirth?.toIso8601String().split('T').first,
      'p_gender': profile.gender,
      'p_bio': profile.bio,
      'p_location': profile.location,
      'p_education': profile.education,
      'p_employment_status': profile.employmentStatus,
      'p_church_id': profile.churchId,
      'p_church_name': profile.churchName,
      'p_father_name': profile.fatherName,
      'p_mother_name': profile.motherName,
      'p_photo_urls': profile.photoUrls,
    };

    final data = await _logs.run(
      'Updating user information',
      () => _client.rpc('update_own_profile', params: payload),
    );
    if (data is! Map) {
      throw StateError('Profile update returned an invalid result');
    }

    return UserProfile.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> deleteOwnAppData() async {
    await _logs.run(
      'Deleting account data',
      () => _client.rpc('delete_own_app_data'),
    );
  }

  Future<String> uploadPhoto({
    required String userId,
    required List<int> bytes,
    String contentType = 'image/jpeg',
  }) async {
    final ext = contentType.contains('png')
        ? 'png'
        : contentType.contains('webp')
            ? 'webp'
            : 'jpg';
    final path = '$userId/${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _logs.run(
      'Uploading profile photo',
      () => _client.storage.from('profile-photos').uploadBinary(
            path,
            Uint8List.fromList(bytes),
            fileOptions:
                FileOptions(contentType: contentType, upsert: true),
          ),
    );
    return _client.storage.from('profile-photos').getPublicUrl(path);
  }
}
