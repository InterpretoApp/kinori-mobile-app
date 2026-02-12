class ChatModel {
  final int? roomId;
  final int roomType;
  final String? name;
  final String? description;
  final String? groupCoverImage;
  final String createdAt;
  final int? memberStatus;
  final int? lastMessageId;
  final String lastMessage;
  final int lastMessageType;
  final String lastMessageTime;
  final int lastSenderId;
  final String senderFName;
  final String? senderLName;
  final String senderProfileImg;
  final int unreadCount;
  final bool isSocketConnected;
  final int? isOnlineStatus;
  final String? lastSeen;
  final String? hometownCity;
  final String? birthplaceCity;
  final String? currentCity;
  final String? familyCity;
  final int? requestId;
  final int? requestStatus;
  final int? isRequest;
  final int isBlocked;

  ChatModel({
    this.roomId,
    required this.roomType,
    this.name,
    this.description,
    this.groupCoverImage,
    required this.createdAt,
    this.memberStatus,
    this.lastMessageId,
    required this.lastMessage,
    required this.lastMessageType,
    required this.lastMessageTime,
    required this.lastSenderId,
    required this.senderFName,
    this.senderLName,
    required this.senderProfileImg,
    required this.unreadCount,
    this.isSocketConnected = false,
    this.isOnlineStatus,
    this.lastSeen,
    this.hometownCity,
    this.birthplaceCity,
    this.currentCity,
    this.familyCity,
    this.requestId,
    this.requestStatus,
    this.isRequest,
    this.isBlocked = 0,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json, {bool isSocketConnected = false}) {
    return ChatModel(
      roomId: json['room_id'],
      roomType: json['room_type'] ?? 0,
      name: json['name'],
      description: json['description'],
      groupCoverImage: json['group_cover_image'],
      createdAt: json['created_at'] ?? '',
      memberStatus: json['member_status'],
      lastMessageId: json['last_message_id'],
      lastMessage: json['last_message'] ?? '',
      lastMessageType: json['last_message_type'] ?? 0,
      lastMessageTime: json['last_message_time'] ?? '',
      lastSenderId: json['last_sender_id'] ?? 0,
      senderFName: json['sender_f_name'] ?? '',
      senderLName: json['sender_l_name'],
      senderProfileImg: json['sender_profile_img'] ?? '',
      unreadCount: json['unread_count'] ?? 0,
      isSocketConnected: isSocketConnected,
      isOnlineStatus: json['is_online'],
      lastSeen: json['last_seen'],
      hometownCity: json['hometown_city'],
      birthplaceCity: json['birthplace_city'],
      currentCity: json['current_city'],
      familyCity: json['family_city'],
      requestId: json['request_id'],
      requestStatus: json['request_status'],
      isRequest: json['is_request'],
      isBlocked: json['is_blocked'] ?? 0,
    );
  }

  String get displayName => name ?? senderFName;

  String get fullSenderName => senderLName != null
      ? '$senderFName $senderLName'
      : senderFName;

  String get profileImage => groupCoverImage ?? senderProfileImg;

  bool get isOnline => isSocketConnected || (isOnlineStatus == 1);

  bool get isPendingRequest => isRequest == 1 && requestStatus == 0;

  String get locationText {
    final from = hometownCity ?? birthplaceCity;
    final to = currentCity;

    if (from != null && to != null) {
      return '$from → $to';
    } else if (from != null) {
      return from;
    } else if (to != null) {
      return to;
    }
    return '';
  }

  String get formattedTime {
    try {
      DateTime messageTime;

      if (lastMessageTime.endsWith('Z') || lastMessageTime.contains('+')) {
        messageTime = DateTime.parse(lastMessageTime).toLocal();
      } else {
        messageTime = DateTime.parse(lastMessageTime + 'Z').toLocal();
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
      return lastMessageTime;
    }
  }

  ChatModel copyWith({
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
    bool? isSocketConnected,
    int? isOnlineStatus,
    String? lastSeen,
    String? hometownCity,
    String? birthplaceCity,
    String? currentCity,
    String? familyCity,
    int? requestId,
    int? requestStatus,
    int? isRequest,
    int? isBlocked,
  }) {
    return ChatModel(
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
      isSocketConnected: isSocketConnected ?? this.isSocketConnected,
      isOnlineStatus: isOnlineStatus ?? this.isOnlineStatus,
      lastSeen: lastSeen ?? this.lastSeen,
      hometownCity: hometownCity ?? this.hometownCity,
      birthplaceCity: birthplaceCity ?? this.birthplaceCity,
      currentCity: currentCity ?? this.currentCity,
      familyCity: familyCity ?? this.familyCity,
      requestId: requestId ?? this.requestId,
      requestStatus: requestStatus ?? this.requestStatus,
      isRequest: isRequest ?? this.isRequest,
      isBlocked: isBlocked ?? this.isBlocked,
    );
  }
}