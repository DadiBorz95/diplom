enum NotificationType {
  appointment,
  reminder,
  completed,
  alert,
}

class NotificationModel {
  int? id;
  int? clientId;
  String title;
  String message;
  NotificationType type;
  bool isRead;
  DateTime createdAt;
  String? actionUrl;

  NotificationModel({
    this.id,
    this.clientId,
    required this.title,
    required this.message,
    required this.type,
    this.isRead = false,
    DateTime? createdAt,
    this.actionUrl,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientId': clientId,
      'title': title,
      'message': message,
      'type': type.toString().split('.').last,
      'isRead': isRead ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'actionUrl': actionUrl,
    };
  }

  static NotificationModel fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as int?,
      clientId: map['clientId'] as int?,
      title: map['title'] as String,
      message: map['message'] as String,
      type: NotificationType.values.firstWhere(
        (e) => e.toString().split('.').last == map['type'],
        orElse: () => NotificationType.alert,
      ),
      isRead: (map['isRead'] as int) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
      actionUrl: map['actionUrl'] as String?,
    );
  }
}
