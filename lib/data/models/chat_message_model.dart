/*class ChatMessageModel {
  final String message;
  final String time;
  final bool isMe;

  ChatMessageModel({
    required this.message,
    required this.time,
    required this.isMe,
  });
}*/



class ChatMessageModel {
  final int id;
  final int roomId;
  final int senderId;
  final int messageType;
  final String content;
  final String? fileUrl;
  final int? replyTo;
  final int edited;
  final int status;
  final String createdAt;
  final String updatedAt;
  final String fName;
  final String? lName;
  final String profileImg;

  ChatMessageModel({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.messageType,
    required this.content,
    this.fileUrl,
    this.replyTo,
    required this.edited,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.fName,
    this.lName,
    required this.profileImg,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] ?? 0,
      roomId: json['room_id'] ?? 0,
      senderId: json['sender_id'] ?? 0,
      messageType: json['message_type'] ?? 0,
      content: json['content'] ?? '',
      fileUrl: json['file_url'],
      replyTo: json['reply_to'],
      edited: json['edited'] ?? 0,
      status: json['status'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      fName: json['f_name'] ?? '',
      lName: json['l_name'],
      profileImg: json['profile_img'] ?? '',
    );
  }

  String get senderName => lName != null ? '$fName $lName' : fName;

  bool get isEdited => edited == 1;

  String get formattedTime {
    try {
      final messageTime = DateTime.parse(createdAt);
      final hour = messageTime.hour;
      final minute = messageTime.minute.toString().padLeft(2, '0');
      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      return '$displayHour:$minute $period';
    } catch (e) {
      return createdAt;
    }
  }

  String get formattedDate {
    try {
      final messageTime = DateTime.parse(createdAt);
      final now = DateTime.now();
      final difference = now.difference(messageTime);

      if (difference.inDays == 0) {
        return 'Today';
      } else if (difference.inDays == 1) {
        return 'Yesterday';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      } else {
        return '${messageTime.day}/${messageTime.month}/${messageTime.year}';
      }
    } catch (e) {
      return createdAt;
    }
  }
}