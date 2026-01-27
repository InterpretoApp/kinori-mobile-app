class ChatModel {
  final int roomId;
  final int roomType;
  final String? name;
  final String? groupCoverImage;
  final String createdAt;
  final int memberStatus;
  final int lastMessageId;
  final String lastMessage;
  final int lastMessageType;
  final String lastMessageTime;
  final int lastSenderId;
  final String senderFName;
  final String? senderLName;
  final String senderProfileImg;
  final int unreadCount;

  ChatModel({
    required this.roomId,
    required this.roomType,
    this.name,
    this.groupCoverImage,
    required this.createdAt,
    required this.memberStatus,
    required this.lastMessageId,
    required this.lastMessage,
    required this.lastMessageType,
    required this.lastMessageTime,
    required this.lastSenderId,
    required this.senderFName,
    this.senderLName,
    required this.senderProfileImg,
    required this.unreadCount,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    return ChatModel(
      roomId: json['room_id'] ?? 0,
      roomType: json['room_type'] ?? 0,
      name: json['name'],
      groupCoverImage: json['group_cover_image'],
      createdAt: json['created_at'] ?? '',
      memberStatus: json['member_status'] ?? 0,
      lastMessageId: json['last_message_id'] ?? 0,
      lastMessage: json['last_message'] ?? '',
      lastMessageType: json['last_message_type'] ?? 0,
      lastMessageTime: json['last_message_time'] ?? '',
      lastSenderId: json['last_sender_id'] ?? 0,
      senderFName: json['sender_f_name'] ?? '',
      senderLName: json['sender_l_name'],
      senderProfileImg: json['sender_profile_img'] ?? '',
      unreadCount: json['unread_count'] ?? 0,
    );
  }

  String get displayName => name ?? senderFName;

  String get fullSenderName => senderLName != null
      ? '$senderFName $senderLName'
      : senderFName;

  String get profileImage => groupCoverImage ?? senderProfileImg;

  bool get isOnline => memberStatus == 1;

  String get formattedTime {
    try {
      final messageTime = DateTime.parse(lastMessageTime);
      final now = DateTime.now();
      final difference = now.difference(messageTime);

      if (difference.inDays == 0) {
        final hour = messageTime.hour;
        final minute = messageTime.minute.toString().padLeft(2, '0');
        final period = hour >= 12 ? 'PM' : 'AM';
        final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
        return '$displayHour:$minute $period';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return '${messageTime.day}/${messageTime.month}/${messageTime.year}';
      }
    } catch (e) {
      return lastMessageTime;
    }
  }
}