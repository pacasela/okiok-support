import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_rustore_push/flutter_rustore_push.dart';

import '../routing/route_paths.dart';

/// Maps a push payload link (from the CMS) to a route of the support app.
String? resolvePushRoute(String link, String type) {
  final path = link.trim();
  final kind = type.trim();
  if (path.isEmpty) {
    return switch (kind) {
      'support' || 'message' => Routes.tickets,
      'admin_request' => Routes.adminRequests,
      'moderation' => Routes.moderation,
      'payment' => Routes.payments,
      _ => Routes.notifications,
    };
  }
  final uri = Uri.tryParse(path);
  final segments = (uri?.path ?? path)
      .split('/')
      .where((segment) => segment.isNotEmpty)
      .toList(growable: false);
  if (segments.isEmpty) return Routes.notifications;

  switch (segments.first) {
    case 'messages':
      return segments.length >= 2 ? Routes.ticket(segments[1]) : Routes.tickets;
    case 'support':
      if (segments.length >= 3 && segments[1] == 'requests') {
        return Routes.adminRequest(segments[2]);
      }
      if (segments.length >= 3 && segments[1] == 'tickets') {
        return Routes.ticket(segments[2]);
      }
      return segments.length >= 2 ? Routes.ticket(segments[1]) : Routes.tickets;
    case 'admin':
      if (segments.length >= 2 && segments[1] == 'support') return Routes.tickets;
      return Routes.profile;
    case 'wallet':
      return Routes.payments;
    case 'product':
      return Routes.listings;
    case 'profile':
      return Routes.profile;
    default:
      return null;
  }
}

/// RuStore Push integration (mirrors the OkiOk main app).
///
/// Responsibilities:
///  * read the RuStore project id injected into AndroidManifest;
///  * obtain the device push token and register it with the CMS;
///  * forward notification clicks as in-app routes;
///  * remove the token on sign-out.
class PushService {
  PushService({
    required this.registerToken,
    required this.deleteToken,
    required this.onMessage,
  });

  final Future<void> Function(String token, String projectId) registerToken;
  final Future<void> Function(String token) deleteToken;
  final void Function() onMessage;

  static const MethodChannel _channel = MethodChannel('ru.okiok.okiok_support/push');

  final _routes = StreamController<String>.broadcast();
  Stream<String> get routes => _routes.stream;

  String _token = '';
  String _projectId = '';
  bool _initialized = false;
  bool _authed = false;

  Future<void> init({required bool authed}) async {
    _authed = authed;
    if (_initialized) {
      if (authed) await _register();
      return;
    }
    _initialized = true;

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onPushClick') _handlePayload(call.arguments);
    });

    // Cold-start click payload, if the app was opened from a push.
    try {
      final initial = await _channel.invokeMethod<Object?>('getInitialLink');
      _handlePayload(initial);
    } catch (_) {
      // Native channel unavailable (e.g. tests).
    }

    try {
      _projectId = await _channel.invokeMethod<String>('getPushProjectId') ?? '';
    } catch (_) {
      _projectId = '';
    }
    // Without a RuStore project id the SDK must not be initialised: it would
    // silently fail and spam errors. The id comes from gradle.properties.
    if (_projectId.isEmpty) return;

    try {
      await RustorePushClient.attachCallbacks(
        onNewToken: (value) {
          _token = '$value';
          unawaited(_register());
        },
        onError: (_) {},
        onMessageReceived: (_) => onMessage(),
        onMessageOpenedApp: (value) => _handleData(value?.data),
      );
      final available = await RustorePushClient.available();
      if (!available) return;
      try {
        final initialMessage = await RustorePushClient.getInitialMessage();
        _handleData(initialMessage?.data);
      } catch (_) {
        // No initial message.
      }
      _token = await RustorePushClient.getToken();
      await _register();
    } catch (_) {
      // Push unavailable on this device/ROM: the app keeps working with WS.
    }
  }

  /// Called when the session appears or disappears.
  Future<void> setAuthed(bool authed) async {
    _authed = authed;
    if (authed) {
      await _register();
    } else {
      await _unregister();
    }
  }

  Future<void> _register() async {
    if (!_authed || _token.isEmpty || _projectId.isEmpty) return;
    try {
      await registerToken(_token, _projectId);
    } catch (_) {
      // Token will be retried on the next app start / login.
    }
  }

  Future<void> _unregister() async {
    if (_token.isEmpty) return;
    try {
      await deleteToken(_token);
    } catch (_) {
      // Server-side cleanup also happens when the token is reassigned.
    }
  }

  void _handlePayload(Object? payload) {
    if (payload == null) return;
    if (payload is String) {
      final route = resolvePushRoute(payload, '');
      if (route != null) _routes.add(route);
      return;
    }
    if (payload is Map) {
      _handleData(payload.map((k, v) => MapEntry(k.toString(), v?.toString())));
    }
  }

  void _handleData(Map<String?, String?>? data) {
    if (data == null) return;
    final type = (data['type'] ?? '').trim();
    final link = (data['link'] ?? '').trim();
    if (link.isEmpty && type.isEmpty) return;
    final route = resolvePushRoute(link, type);
    if (route != null) _routes.add(route);
  }

  void dispose() {
    _routes.close();
  }
}
