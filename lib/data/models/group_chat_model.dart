import 'package:flutter_kinori/data/models/community_model.dart';
import 'package:flutter_kinori/presentation/utils/date_time_helper.dart';

class GroupChatModel {
  final int roomId;
  final int roomType;
  final String? name;
  final String? description;
  final String? groupCoverImage;
  final DateTime createdAt;
  final int memberStatus;
  final int? lastMessageId;
  final String? lastMessage;
  final int? lastMessageType;
  final DateTime? lastMessageTime;
  final int? lastSenderId;
  final String? senderFName;
  final String? senderLName;
  final String? senderProfileImg;
  final int unreadCount;
  final int? isOnline;
  final DateTime? lastSeen;
  final List<String>? userProfileImg;
  final int? memberCount;

  GroupChatModel({
    required this.roomId,
    required this.roomType,
    this.name,
    this.description,
    this.groupCoverImage,
    required this.createdAt,
    required this.memberStatus,
    this.lastMessageId,
    this.lastMessage,
    this.lastMessageType,
    this.lastMessageTime,
    this.lastSenderId,
    this.senderFName,
    this.senderLName,
    this.senderProfileImg,
    required this.unreadCount,
    this.isOnline,
    this.lastSeen,
    this.userProfileImg,
    this.memberCount,
  });

  factory GroupChatModel.fromJson(Map<String, dynamic> json) {
    return GroupChatModel(
      roomId: json['room_id'] ?? 0,
      roomType: json['room_type'] ?? 0,
      name: json['name'],
      description: json['description'],
      groupCoverImage: json['group_cover_image'],
      createdAt: _parseDateTime(json['created_at']),
      memberStatus: json['member_status'] ?? 0,
      lastMessageId: json['last_message_id'],
      lastMessage: json['last_message'],
      lastMessageType: json['last_message_type'],
      lastMessageTime: json['last_message_time'] != null
          ? _parseDateTime(json['last_message_time'])
          : null,
      lastSenderId: json['last_sender_id'],
      senderFName: json['sender_f_name'],
      senderLName: json['sender_l_name'],
      senderProfileImg: json['sender_profile_img'],
      unreadCount: json['unread_count'] ?? 0,
      isOnline: json['is_online'],
      lastSeen: json['last_seen'] != null
          ? _parseDateTime(json['last_seen'])
          : null,
      userProfileImg: json['user_profile_img'] != null
          ? List<String>.from(json['user_profile_img'])
          : null,
      memberCount: json['member_count'],
    );
  }

  static DateTime _parseDateTime(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return DateTime.now();
    }

    try {
      if (!dateTimeString.endsWith('Z') &&
          !dateTimeString.contains('+') &&
          !dateTimeString.contains('-', 10)) {
        return DateTime.parse(dateTimeString + 'Z').toLocal();
      }
      return DateTime.parse(dateTimeString).toLocal();
    } catch (e) {
      return DateTime.now();
    }
  }

  String get displayName => name ?? '';

  List<String> get groupProfileImages {
    if (userProfileImg != null && userProfileImg!.isNotEmpty) {
      return userProfileImg!;
    }
    return [];
  }

  String get membersText {
    if (memberCount == null) return '';
    return '$memberCount';
  }

  CommunityModel toCommunityModel() {
    return CommunityModel(
      communityId: roomId,
      name: name ?? '',
      description: description,
      groupCoverImage: groupCoverImage,
      autoCriteria: '',
      createdAt: createdAt.toIso8601String(),
      memberCount: memberCount ?? 0,
      isMember: 1,
    );
  }

  String get formattedTime {
    if (lastMessageTime == null) return '';

    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final messageDate = DateTime(
          lastMessageTime!.year,
          lastMessageTime!.month,
          lastMessageTime!.day
      );

      final difference = today.difference(messageDate).inDays;

      if (difference == 0) {
        return DateTimeHelper.formatTime(lastMessageTime!);
      } else if (difference == 1) {
        return 'Yesterday';
      } else if (difference < 7) {
        return '${difference}d ago';
      } else {
        return '${messageDate.day}/${messageDate.month}/${messageDate.year}';
      }
    } catch (e) {
      return '';
    }
  }

  GroupChatModel copyWith({
    int? roomId,
    int? roomType,
    String? name,
    String? description,
    String? groupCoverImage,
    DateTime? createdAt,
    int? memberStatus,
    int? lastMessageId,
    String? lastMessage,
    int? lastMessageType,
    DateTime? lastMessageTime,
    int? lastSenderId,
    String? senderFName,
    String? senderLName,
    String? senderProfileImg,
    int? unreadCount,
    int? isOnline,
    DateTime? lastSeen,
    List<String>? userProfileImg,
    int? memberCount,
  }) {
    return GroupChatModel(
      roomId: roomId ?? this.roomId,
      roomType: roomType ?? this.roomType,
      name: name ?? this.name,
      description: description ?? this.description,
      groupCoverImage: groupCoverImage ?? this.groupCoverImage,
      createdAt: createdAt ?? this.createdAt,
      memberStatus: memberStatus ?? this.memberStatus,
      lastMessageId: lastMessageId ?? this.lastMessageId,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageType: lastMessageType ?? this.lastMessageType,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastSenderId: lastSenderId ?? this.lastSenderId,
      senderFName: senderFName ?? this.senderFName,
      senderLName: senderLName ?? this.senderLName,
      senderProfileImg: senderProfileImg ?? this.senderProfileImg,
      unreadCount: unreadCount ?? this.unreadCount,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      userProfileImg: userProfileImg ?? this.userProfileImg,
      memberCount: memberCount ?? this.memberCount,
    );
  }
}