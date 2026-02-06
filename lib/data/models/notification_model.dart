class NotificationModel {
  final int id;
  final int userId;
  final String title;
  final String message;
  final String type;
  final int typeId;
  final dynamic payload;
  final int status;
  final DateTime createdAt;
  final DateTime updatedAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.typeId,
    this.payload,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      title: json['title'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? '',
      typeId: json['type_id'] ?? 0,
      payload: json['payload'],
      status: json['status'] ?? 0,
      createdAt: _parseDateTime(json['created_at']),
      updatedAt: _parseDateTime(json['updated_at']),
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'message': message,
      'type': type,
      'type_id': typeId,
      'payload': payload,
      'status': status,
      'created_at': createdAt.toUtc().toIso8601String(),
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }
}