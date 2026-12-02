import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'user_profile.g.dart';

@JsonSerializable()
class UserProfile extends Equatable {
  final String id;
  final String fullName;
  final String? phone;
  final DateTime? dateOfBirth;
  final String? gender; // 'male' | 'female'
  final String? bio;
  final String? location; // city / country
  final String? education;
  final String? employmentStatus;
  final String? churchId;
  final String? churchName;
  final String? fatherName;
  final String? motherName;
  final List<String> photoUrls;
  final bool isVerifiedByChurch;
  final int prayerCount; // how many times others prayed for this user
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.id,
    required this.fullName,
    this.phone,
    this.dateOfBirth,
    this.gender,
    this.bio,
    this.location,
    this.education,
    this.employmentStatus,
    this.churchId,
    this.churchName,
    this.fatherName,
    this.motherName,
    this.photoUrls = const [],
    this.isVerifiedByChurch = false,
    this.prayerCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  int? get age {
    if (dateOfBirth == null) return null;
    final now = DateTime.now();
    int years = now.year - dateOfBirth!.year;
    if (now.month < dateOfBirth!.month ||
        (now.month == dateOfBirth!.month && now.day < dateOfBirth!.day)) {
      years--;
    }
    return years;
  }

  String get primaryPhoto =>
      photoUrls.isNotEmpty ? photoUrls.first : '';

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);

  Map<String, dynamic> toJson() => _$UserProfileToJson(this);

  UserProfile copyWith({
    String? fullName,
    String? phone,
    DateTime? dateOfBirth,
    String? gender,
    String? bio,
    String? location,
    String? education,
    String? employmentStatus,
    String? churchId,
    String? churchName,
    String? fatherName,
    String? motherName,
    List<String>? photoUrls,
    bool? isVerifiedByChurch,
    int? prayerCount,
  }) {
    return UserProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      education: education ?? this.education,
      employmentStatus: employmentStatus ?? this.employmentStatus,
      churchId: churchId ?? this.churchId,
      churchName: churchName ?? this.churchName,
      fatherName: fatherName ?? this.fatherName,
      motherName: motherName ?? this.motherName,
      photoUrls: photoUrls ?? this.photoUrls,
      isVerifiedByChurch: isVerifiedByChurch ?? this.isVerifiedByChurch,
      prayerCount: prayerCount ?? this.prayerCount,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        fullName,
        phone,
        dateOfBirth,
        gender,
        bio,
        location,
        education,
        employmentStatus,
        churchId,
        churchName,
        fatherName,
        motherName,
        photoUrls,
        isVerifiedByChurch,
        prayerCount,
      ];
}
