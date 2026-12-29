enum NotificationTargetRole {
  borrower,
  librarian,
}

class AppNotificationModel {
  final String id;
  final String title;
  final String body;
  final NotificationTargetRole targetRole;
  final DateTime createdAt;
  final bool isRead;

  const AppNotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.targetRole,
    required this.createdAt,
    this.isRead = false,
  });

  String get formattedDate {
    final y = createdAt.year.toString().padLeft(4, '0');
    final m = createdAt.month.toString().padLeft(2, '0');
    final d = createdAt.day.toString().padLeft(2, '0');
    final h = createdAt.hour.toString().padLeft(2, '0');
    final min = createdAt.minute.toString().padLeft(2, '0');
    return '$y-$m-$d • $h:$min';
  }

  AppNotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    NotificationTargetRole? targetRole,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return AppNotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      targetRole: targetRole ?? this.targetRole,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'targetRole': targetRole.name,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
    };
  }

  factory AppNotificationModel.fromJson(Map<String, dynamic> json) {
    final roleStr = (json['targetRole'] ?? 'borrower').toString();
    final role = roleStr == 'librarian'
        ? NotificationTargetRole.librarian
        : NotificationTargetRole.borrower;

    return AppNotificationModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      targetRole: role,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      isRead: json['isRead'] == true,
    );
  }
}
