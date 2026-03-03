class ChatMessageModel {
  final int id;
  final int roomId;
  final int senderId;
  final int messageType;
  final String content;
  final String? fileUrl;
  final int? replyTo;
  final int edited;
  int isReported;
  final int status;
  final int isRequest;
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
    required this.isReported,
    required this.status,
    this.isRequest = 0,
    required this.createdAt,
    required this.updatedAt,
    required this.fName,
    this.lName,
    required this.profileImg,
  });

  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    try {
      return ChatMessageModel(
        id: _parseIntRequired(json['id'], 0),
        roomId: _parseIntRequired(json['room_id'], 0),
        senderId: _parseIntRequired(json['sender_id'], 0),
        messageType: _parseIntRequired(json['message_type'], 0),
        content: _parseString(json['content'], ''),
        fileUrl: json['file_url'] != null ? _parseString(json['file_url'], '') : null,
        replyTo: _parseIntNullable(json['reply_to']),
        edited: _parseIntRequired(json['edited'], 0),
        isReported: _parseIntRequired(json['is_reported'], 0),
        status: _parseIntRequired(json['status'], 0),
        isRequest: _parseIntRequired(json['is_request'], 0),
        createdAt: _parseString(json['created_at'], DateTime.now().toIso8601String()),
        updatedAt: _parseString(json['updated_at'], DateTime.now().toIso8601String()),
        fName: _parseString(json['f_name'], ''),
        lName: json['l_name'] != null ? _parseString(json['l_name'], '') : null,
        profileImg: _parseString(json['profile_img'], ''),
      );
    } catch (e) {
      return ChatMessageModel(
        id: 0,
        roomId: 0,
        senderId: 0,
        messageType: 1,
        content: '',
        fileUrl: null,
        replyTo: null,
        edited: 0,
        isReported: 0,
        status: 0,
        isRequest: 0,
        createdAt: DateTime.now().toIso8601String(),
        updatedAt: DateTime.now().toIso8601String(),
        fName: '',
        lName: null,
        profileImg: '',
      );
    }
  }

  static int _parseIntRequired(dynamic value, int defaultValue) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed ?? defaultValue;
    }
    if (value is double) return value.toInt();
    return defaultValue;
  }

  static int? _parseIntNullable(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      return int.tryParse(value);
    }
    if (value is double) return value.toInt();
    return null;
  }

  static String _parseString(dynamic value, String defaultValue) {
    if (value == null) return defaultValue;
    if (value is String) return value;
    return value.toString();
  }

  String get senderName {
    try {
      if (lName != null && lName!.isNotEmpty) {
        return '$fName $lName'.trim();
      }
      return fName.isNotEmpty ? fName : 'Unknown';
    } catch (e) {
      return 'Unknown';
    }
  }

  bool get isEdited {
    try {
      return edited == 1;
    } catch (e) {
      return false;
    }
  }

  bool get isReportedMsg {
    try {
      return isReported == 1;
    } catch (e) {
      return false;
    }
  }

  bool get isRequestMessage {
    try {
      return isRequest == 1;
    } catch (e) {
      return false;
    }
  }

  String get formattedTime {
    try {
      if (createdAt.isEmpty) return '';

      DateTime messageTime;

      if (createdAt.endsWith('Z') || createdAt.contains('+')) {
        messageTime = DateTime.parse(createdAt).toLocal();
      } else {
        messageTime = DateTime.parse(createdAt + 'Z').toLocal();
      }

      final hour = messageTime.hour;
      final minute = messageTime.minute.toString().padLeft(2, '0');
      final period = hour >= 12 ? 'PM' : 'AM';
      final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
      return '$displayHour:$minute $period';
    } catch (e) {
      try {
        if (createdAt.length >= 5) {
          return createdAt.substring(0, 5);
        }
        return createdAt;
      } catch (_) {
        return '';
      }
    }
  }

  String get formattedDate {
    try {
      if (createdAt.isEmpty) return '';

      DateTime messageTime;

      if (createdAt.endsWith('Z') || createdAt.contains('+')) {
        messageTime = DateTime.parse(createdAt).toLocal();
      } else {
        messageTime = DateTime.parse(createdAt + 'Z').toLocal();
      }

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
      try {
        if (createdAt.length >= 10) {
          return createdAt.substring(0, 10);
        }
        return createdAt;
      } catch (_) {
        return '';
      }
    }
  }

  bool isMyMessage(int currentUserId) {
    try {
      return senderId == currentUserId;
    } catch (e) {
      return false;
    }
  }

  ChatMessageModel copyWith({
    int? id,
    int? roomId,
    int? senderId,
    int? messageType,
    String? content,
    String? fileUrl,
    int? replyTo,
    int? edited,
    int? isReported,
    int? status,
    int? isRequest,
    String? createdAt,
    String? updatedAt,
    String? fName,
    String? lName,
    String? profileImg,
  }) {
    try {
      return ChatMessageModel(
        id: id ?? this.id,
        roomId: roomId ?? this.roomId,
        senderId: senderId ?? this.senderId,
        messageType: messageType ?? this.messageType,
        content: content ?? this.content,
        fileUrl: fileUrl ?? this.fileUrl,
        replyTo: replyTo ?? this.replyTo,
        edited: edited ?? this.edited,
        isReported: isReported ?? this.isReported,
        status: status ?? this.status,
        isRequest: isRequest ?? this.isRequest,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        fName: fName ?? this.fName,
        lName: lName ?? this.lName,
        profileImg: profileImg ?? this.profileImg,
      );
    } catch (e) {
      return this;
    }
  }

  Map<String, dynamic> toJson() {
    try {
      return {
        'id': id,
        'room_id': roomId,
        'sender_id': senderId,
        'message_type': messageType,
        'content': content,
        'file_url': fileUrl,
        'reply_to': replyTo,
        'edited': edited,
        'is_reported': isReported,
        'status': status,
        'is_request': isRequest,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'f_name': fName,
        'l_name': lName,
        'profile_img': profileImg,
      };
    } catch (e) {
      return {};
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatMessageModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}