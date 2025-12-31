class NotificationModel {
  int uid;
  String title;
  String message;
  int type;
  int typeId;
  int sendBy;
  int isStore;

  NotificationModel({
    this.uid = 0,
    this.title = '',
    this.message = '',
    this.type = 0,
    this.typeId = 0,
    this.sendBy = 0,
    this.isStore = 0,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        uid: json['uid'] ?? 0,
        title: json['title'] ?? '',
        message: json['message'] ?? '',
        type: json['type'] ?? 0,
        typeId: json['type_id'] ?? 0,
        sendBy: json['send_by'] ?? 0,
        isStore: json['is_store'] ?? 0,
      );

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'title': title,
      'message': message,
      'type': type,
      'type_id': typeId,
      'send_by': sendBy,
      'is_store': isStore,
    };
  }
}
