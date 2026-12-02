// GENERATED CODE - DO NOT MODIFY BY HAND
// Hand-maintained stub aligned with get_prayer_wall / prayer_requests columns.

part of 'prayer_request.dart';

PrayerRequest _$PrayerRequestFromJson(Map<String, dynamic> json) {
  return PrayerRequest(
    id: json['id'] as String,
    userId: json['user_id'] as String? ?? json['userId'] as String?,
    userName: json['user_name'] as String? ?? json['userName'] as String? ?? '',
    userPhotoUrl:
        json['user_photo_url'] as String? ?? json['userPhotoUrl'] as String?,
    content: json['content'] as String,
    prayCount: json['pray_count'] as int? ?? json['prayCount'] as int? ?? 0,
    isAnonymous:
        json['is_anonymous'] as bool? ?? json['isAnonymous'] as bool? ?? false,
    createdAt: json['created_at'] != null
        ? DateTime.parse(json['created_at'] as String)
        : (json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now()),
    alreadyPrayed: json['already_prayed'] as bool? ??
        json['alreadyPrayed'] as bool? ??
        false,
  );
}

Map<String, dynamic> _$PrayerRequestToJson(PrayerRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'user_name': instance.userName,
      'user_photo_url': instance.userPhotoUrl,
      'content': instance.content,
      'pray_count': instance.prayCount,
      'is_anonymous': instance.isAnonymous,
      'created_at': instance.createdAt.toIso8601String(),
      'already_prayed': instance.alreadyPrayed,
    };
