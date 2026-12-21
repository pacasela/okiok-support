import '../../../core/utils/json.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.link,
    required this.read,
    required this.createdAt,
  });

  final String id;
  final String type;
  final String title;
  final String message;
  final String? link;
  final bool read;
  final DateTime? createdAt;

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: asStringOr(json['id']),
        type: asStringOr(json['type'], 'info'),
        title: asStringOr(json['title']),
        message: asStringOr(json['message']),
        link: asString(json['link']),
        read: asBool(json['read']),
        createdAt: asDate(json['created_at']),
      );
}

class NotificationSettings {
  const NotificationSettings({required this.email, required this.site});

  final bool email;
  final bool site;

  factory NotificationSettings.fromJson(Map<String, dynamic> json) => NotificationSettings(
        email: asBool(json['email'], true),
        site: asBool(json['site'], true),
      );
}
