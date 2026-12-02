// GENERATED CODE - DO NOT MODIFY BY HAND
// **************************************************************************
// This is a temporary hand-written stub so the project compiles
// before you run `dart run build_runner build`.

part of 'user_profile.dart';

UserProfile _$UserProfileFromJson(Map<String, dynamic> json) {
  return UserProfile(
    id: json['id'] as String,
    fullName: json['full_name'] as String? ?? json['fullName'] as String? ?? '',
    phone: json['phone'] as String?,
    dateOfBirth: json['date_of_birth'] != null
        ? DateTime.tryParse(json['date_of_birth'] as String)
        : (json['dateOfBirth'] != null
            ? DateTime.tryParse(json['dateOfBirth'] as String)
            : null),
    gender: json['gender'] as String?,
    bio: json['bio'] as String?,
    location: json['location'] as String?,
    education: json['education'] as String?,
    employmentStatus:
        json['employment_status'] as String? ?? json['employmentStatus'] as String?,
    churchId: json['church_id'] as String? ?? json['churchId'] as String?,
    churchName: json['church_name'] as String? ?? json['churchName'] as String?,
    fatherName: json['father_name'] as String? ?? json['fatherName'] as String?,
    motherName: json['mother_name'] as String? ?? json['motherName'] as String?,
    photoUrls: (json['photo_urls'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList() ??
        (json['photoUrls'] as List<dynamic>?)
            ?.map((e) => e as String)
            .toList() ??
        const [],
    isVerifiedByChurch: json['is_verified_by_church'] as bool? ??
        json['isVerifiedByChurch'] as bool? ??
        false,
    prayerCount: json['prayer_count'] as int? ?? json['prayerCount'] as int? ?? 0,
    createdAt: json['created_at'] != null
        ? DateTime.parse(json['created_at'] as String)
        : (json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now()),
    updatedAt: json['updated_at'] != null
        ? DateTime.parse(json['updated_at'] as String)
        : (json['updatedAt'] != null
            ? DateTime.parse(json['updatedAt'] as String)
            : DateTime.now()),
  );
}

Map<String, dynamic> _$UserProfileToJson(UserProfile instance) =>
    <String, dynamic>{
      'id': instance.id,
      'full_name': instance.fullName,
      'phone': instance.phone,
      'date_of_birth': instance.dateOfBirth?.toIso8601String(),
      'gender': instance.gender,
      'bio': instance.bio,
      'location': instance.location,
      'education': instance.education,
      'employment_status': instance.employmentStatus,
      'church_id': instance.churchId,
      'church_name': instance.churchName,
      'father_name': instance.fatherName,
      'mother_name': instance.motherName,
      'photo_urls': instance.photoUrls,
      'is_verified_by_church': instance.isVerifiedByChurch,
      'prayer_count': instance.prayerCount,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
