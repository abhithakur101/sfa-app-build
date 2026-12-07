import 'package:firebase_messaging/firebase_messaging.dart';

/// Data model encapsulating FCM Push Notification fields for both Firebase Console
/// and future backend API notification payloads.
class NotificationPayload {
  final String? title;
  final String? body;
  final String? type;
  final String? route;
  final String? id;
  final Map<String, dynamic> rawData;

  NotificationPayload({
    this.title,
    this.body,
    this.type,
    this.route,
    this.id,
    Map<String, dynamic>? rawData,
  }) : rawData = rawData ?? {};

  /// Constructs a [NotificationPayload] safely from a Firebase [RemoteMessage].
  factory NotificationPayload.fromRemoteMessage(RemoteMessage message) {
    final Map<String, dynamic> dataMap = Map<String, dynamic>.from(message.data);

    // Extract title from message.notification or custom data fields
    final String? title = message.notification?.title ??
        dataMap['title']?.toString() ??
        dataMap['notification_title']?.toString() ??
        dataMap['subject']?.toString();

    // Extract body from message.notification or custom data fields
    final String? body = message.notification?.body ??
        dataMap['body']?.toString() ??
        dataMap['message']?.toString() ??
        dataMap['description']?.toString();

    // Extract type, route, id safely
    final String? type = dataMap['type']?.toString() ??
        dataMap['notification_type']?.toString() ??
        dataMap['event_type']?.toString();

    final String? route = dataMap['route']?.toString() ??
        dataMap['screen']?.toString() ??
        dataMap['target_screen']?.toString() ??
        dataMap['navigation_route']?.toString();

    final String? id = dataMap['id']?.toString() ??
        dataMap['entity_id']?.toString() ??
        dataMap['reference_id']?.toString() ??
        dataMap['target_id']?.toString();

    return NotificationPayload(
      title: title,
      body: body,
      type: type,
      route: route,
      id: id,
      rawData: dataMap,
    );
  }

  /// Constructs a [NotificationPayload] from a raw map (e.g. from local notification payload).
  factory NotificationPayload.fromMap(Map<String, dynamic> map) {
    return NotificationPayload(
      title: map['title']?.toString(),
      body: map['body']?.toString(),
      type: map['type']?.toString() ?? map['notification_type']?.toString(),
      route: map['route']?.toString() ?? map['screen']?.toString(),
      id: map['id']?.toString() ?? map['entity_id']?.toString(),
      rawData: map,
    );
  }

  /// Converts the payload to a JSON-encodable map.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'body': body,
      'type': type,
      'route': route,
      'id': id,
      ...rawData,
    };
  }

  @override
  String toString() {
    return 'NotificationPayload(title: $title, body: $body, type: $type, route: $route, id: $id, rawData: $rawData)';
  }
}
