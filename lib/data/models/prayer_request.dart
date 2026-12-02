import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'prayer_request.g.dart';

@JsonSerializable()
class PrayerRequest extends Equatable {
  final String id;
  /// Null when the wall hides an anonymous author.
  final String? userId;
  final String userName;
  final String? userPhotoUrl;
  final String content;
  final int prayCount;
  final bool isAnonymous;
  final DateTime createdAt;
  final bool alreadyPrayed;

  const PrayerRequest({
    required this.id,
    this.userId,
    required this.userName,
    this.userPhotoUrl,
    required this.content,
    this.prayCount = 0,
    this.isAnonymous = false,
    required this.createdAt,
    this.alreadyPrayed = false,
  });

  factory PrayerRequest.fromJson(Map<String, dynamic> json) =>
      _$PrayerRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PrayerRequestToJson(this);

  PrayerRequest copyWith({
    int? prayCount,
    bool? alreadyPrayed,
  }) {
    return PrayerRequest(
      id: id,
      userId: userId,
      userName: userName,
      userPhotoUrl: userPhotoUrl,
      content: content,
      prayCount: prayCount ?? this.prayCount,
      isAnonymous: isAnonymous,
      createdAt: createdAt,
      alreadyPrayed: alreadyPrayed ?? this.alreadyPrayed,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        content,
        prayCount,
        isAnonymous,
        createdAt,
        alreadyPrayed,
      ];
}
