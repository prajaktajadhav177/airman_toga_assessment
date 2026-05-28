enum NotificationType { flightReminder, studyReminder, ftoUpdate, instructorFeedback, syncUpdate }

extension NotificationTypeExtension on NotificationType {
  String get label {
    switch (this) {
      case NotificationType.flightReminder:
        return 'Flight Reminder';
      case NotificationType.studyReminder:
        return 'Study Reminder';
      case NotificationType.ftoUpdate:
        return 'FTO Update';
      case NotificationType.instructorFeedback:
        return 'Instructor Feedback';
      case NotificationType.syncUpdate:
        return 'Sync Update';
    }
  }

  static NotificationType fromString(String value) {
    switch (value) {
      case 'flight_reminder':
        return NotificationType.flightReminder;
      case 'study_reminder':
        return NotificationType.studyReminder;
      case 'fto_update':
        return NotificationType.ftoUpdate;
      case 'instructor_feedback':
        return NotificationType.instructorFeedback;
      default:
        return NotificationType.syncUpdate;
    }
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime time;
  final bool isRead;

  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.time,
    required this.isRead,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) => NotificationItem(
        id: json['id'] as String,
        title: json['title'] as String,
        message: json['message'] as String,
        type: NotificationTypeExtension.fromString(json['type'] as String),
        time: DateTime.parse(json['time'] as String),
        isRead: json['is_read'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'type': type.name,
        'time': time.toIso8601String(),
        'is_read': isRead,
      };

  NotificationItem copyWith({bool? isRead}) => NotificationItem(
        id: id,
        title: title,
        message: message,
        type: type,
        time: time,
        isRead: isRead ?? this.isRead,
      );
}