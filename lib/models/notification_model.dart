class NotificationModel {
  final String title;
  final String message;

  NotificationModel({
    required this.title,
    required this.message,
  });

  Map<String, dynamic> toMap() {
    return {
      "title": title,
      "message": message,
    };
  }
}