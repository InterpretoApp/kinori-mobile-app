import 'package:flutter_kinori/data/models/community_model.dart';

class GroupChatModel {
  final int roomId;
  final int roomType;
  final String? name;
  final String? description;
  final String? groupCoverImage;
  final String createdAt;
  final int memberStatus;
  final int? lastMessageId;
  final String? lastMessage;
  final int? lastMessageType;
  final String? lastMessageTime;
  final int? lastSenderId;
  final String? senderFName;
  final String? senderLName;
  final String? senderProfileImg;
  final int unreadCount;
  final int? isOnline;
  final String? lastSeen;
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
      createdAt: json['created_at'] ?? '',
      memberStatus: json['member_status'] ?? 0,
      lastMessageId: json['last_message_id'],
      lastMessage: json['last_message'],
      lastMessageType: json['last_message_type'],
      lastMessageTime: json['last_message_time'],
      lastSenderId: json['last_sender_id'],
      senderFName: json['sender_f_name'],
      senderLName: json['sender_l_name'],
      senderProfileImg: json['sender_profile_img'],
      unreadCount: json['unread_count'] ?? 0,
      isOnline: json['is_online'],
      lastSeen: json['last_seen'],
      userProfileImg: json['user_profile_img'] != null
          ? List<String>.from(json['user_profile_img'])
          : null,
      memberCount: json['member_count'],
    );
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
      createdAt: createdAt,
      memberCount: memberCount ?? 0,
      isMember: 1,
    );
  }

  String get formattedTime {
    if (lastMessageTime == null) return '';

    try {
      DateTime messageTime;

      if (lastMessageTime!.endsWith('Z') || lastMessageTime!.contains('+')) {
        messageTime = DateTime.parse(lastMessageTime!).toLocal();
      } else {
        messageTime = DateTime.parse(lastMessageTime! + 'Z').toLocal();
      }

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final messageDate = DateTime(messageTime.year, messageTime.month, messageTime.day);

      final difference = today.difference(messageDate).inDays;

      if (difference == 0) {
        final hour = messageTime.hour;
        final minute = messageTime.minute.toString().padLeft(2, '0');
        final period = hour >= 12 ? 'PM' : 'AM';
        final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
        return '$displayHour:$minute $period';
      } else if (difference == 1) {
        return 'Yesterday';
      } else if (difference < 7) {
        return '${difference}d ago';
      } else {
        return '${messageDate.day}/${messageDate.month}/${messageDate.year}';
      }
    } catch (e) {
      return lastMessageTime ?? '';
    }
  }

  GroupChatModel copyWith({
    int? roomId,
    int? roomType,
    String? name,
    String? description,
    String? groupCoverImage,
    String? createdAt,
    int? memberStatus,
    int? lastMessageId,
    String? lastMessage,
    int? lastMessageType,
    String? lastMessageTime,
    int? lastSenderId,
    String? senderFName,
    String? senderLName,
    String? senderProfileImg,
    int? unreadCount,
    int? isOnline,
    String? lastSeen,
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