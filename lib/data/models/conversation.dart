import 'package:equatable/equatable.dart';

class Conversation extends Equatable {
  final String matchId;
  final String partnerId;
  final String partnerName;
  final String? partnerPhotoUrl;
  final String? partnerChurchName;
  final bool isVerifiedByChurch;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool isOnline;

  const Conversation({
    required this.matchId,
    required this.partnerId,
    required this.partnerName,
    this.partnerPhotoUrl,
    this.partnerChurchName,
    this.isVerifiedByChurch = false,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount = 0,
    this.isOnline = false,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      matchId: json['match_id'] as String,
      partnerId: json['partner_id'] as String,
      partnerName: json['partner_name'] as String? ?? 'User',
      partnerPhotoUrl: json['partner_photo_url'] as String?,
      partnerChurchName: json['partner_church_name'] as String?,
      isVerifiedByChurch: json['is_verified_by_church'] as bool? ?? false,
      lastMessage: json['last_message'] as String?,
      lastMessageAt: json['last_message_at'] != null
          ? DateTime.parse(json['last_message_at'] as String)
          : null,
      unreadCount: (json['unread_count'] as num?)?.toInt() ?? 0,
      isOnline: false,
    );
  }

  Conversation copyWith({
    String? lastMessage,
    DateTime? lastMessageAt,
    int? unreadCount,
    bool? isOnline,
  }) {
    return Conversation(
      matchId: matchId,
      partnerId: partnerId,
      partnerName: partnerName,
      partnerPhotoUrl: partnerPhotoUrl,
      partnerChurchName: partnerChurchName,
      isVerifiedByChurch: isVerifiedByChurch,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  @override
  List<Object?> get props => [
        matchId,
        partnerId,
        partnerName,
        partnerPhotoUrl,
        partnerChurchName,
        isVerifiedByChurch,
        lastMessage,
        lastMessageAt,
        unreadCount,
        isOnline,
      ];
}
