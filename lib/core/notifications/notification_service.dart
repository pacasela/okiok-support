import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Foreground notification display for realtime events received over the
/// WebSocket. True background push (app killed) requires the RuStore Push
/// project for this package to be provisioned; the server side
/// (`POST /api/auth/push-token`) is already in place.
class NotificationService {
  NotificationService._();

  static final instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<String> _payloads = StreamController<String>.broadcast();
  bool _ready = false;
  String? _initialPayload;

  static const _channelId = 'okiok_support';

  /// Payload-ссылки нажатых локальных уведомлений (пока приложение открыто).
  Stream<String> get payloads => _payloads.stream;

  /// Payload уведомления, по которому приложение было запущено (холодный старт).
  /// Забирается один раз при подписке в AppShell.
  String? takeInitialPayload() {
    final value = _initialPayload;
    _initialPayload = null;
    return value;
  }

  Future<void> init() async {
    if (_ready) return;
    try {
      const android = AndroidInitializationSettings('ic_stat_okiok');
      const settings = InitializationSettings(android: android);
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            _payloads.add(payload);
          }
        },
      );
      try {
        final launch = await _plugin.getNotificationAppLaunchDetails();
        if (launch?.didNotificationLaunchApp == true) {
          final payload = launch?.notificationResponse?.payload;
          if (payload != null && payload.isNotEmpty) {
            _initialPayload = payload;
          }
        }
      } catch (_) {
        // Сведения о холодном запуске недоступны — не критично.
      }
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              _channelId,
              'OkiOk Support',
              description: 'Обращения, сообщения и запросы администратору',
              importance: Importance.high,
            ),
          );
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  Future<bool> requestPermission() async {
    if (!_ready) return false;
    try {
      final result = await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      return result ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<void> show({
    required String title,
    required String body,
    String? payload,
    bool sound = true,
    bool vibration = true,
  }) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        id: DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            'OkiOk Support',
            importance: Importance.high,
            priority: Priority.high,
            playSound: sound,
            enableVibration: vibration,
            styleInformation: BigTextStyleInformation(body),
          ),
        ),
        payload: payload,
      );
    } catch (_) {
      // A notification failure must never break the app.
    }
  }
}
