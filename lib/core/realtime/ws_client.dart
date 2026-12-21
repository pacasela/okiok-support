import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

/// WebSocket client for the existing OkiOk `/ws` endpoint.
///
/// Auth uses the `access_token.<jwt>` subprotocol (the server's supported
/// native-client mechanism), never a token in the URL. Auto-reconnects with
/// backoff and re-subscribes to open conversations.
class WsClient {
  WsClient({required this.url, required this.token});

  final String url;
  final String? Function() token;

  final _events = StreamController<Map<String, dynamic>>.broadcast();
  final Set<String> _conversations = {};
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  int _attempt = 0;
  bool _disposed = false;
  bool _connecting = false;

  Stream<Map<String, dynamic>> get events => _events.stream;

  void connect() {
    if (_disposed || _connecting || _channel != null) return;
    // A pending reconnect must not open a second socket after a manual connect.
    _reconnectTimer?.cancel();
    final value = token();
    if (value == null || value.isEmpty) return;
    _connecting = true;
    try {
      final channel = WebSocketChannel.connect(
        Uri.parse(url),
        protocols: ['access_token.$value'],
      );
      _channel = channel;
      _subscription = channel.stream.listen(
        _onData,
        onDone: _handleDisconnect,
        onError: (_) => _handleDisconnect(),
        cancelOnError: true,
      );
      _pingTimer?.cancel();
      _pingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
        _send({'type': 'ping'});
      });
      _attempt = 0;
      for (final id in _conversations) {
        _send({'type': 'subscribe', 'channel': 'conversation', 'id': id});
      }
    } catch (_) {
      _handleDisconnect();
    } finally {
      _connecting = false;
    }
  }

  void _onData(dynamic raw) {
    try {
      final decoded = jsonDecode(raw.toString());
      if (decoded is Map<String, dynamic>) _events.add(decoded);
    } catch (_) {
      // Ignore malformed frames: the socket must stay usable.
    }
  }

  void _handleDisconnect() {
    _pingTimer?.cancel();
    _pingTimer = null;
    _subscription?.cancel();
    _subscription = null;
    _channel = null;
    if (_disposed) return;
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    const delays = [2, 5, 10, 20, 30, 60];
    final delay = Duration(seconds: delays[_attempt.clamp(0, delays.length - 1)]);
    _attempt++;
    _reconnectTimer = Timer(delay, connect);
  }

  void _send(Map<String, dynamic> message) {
    try {
      _channel?.sink.add(jsonEncode(message));
    } catch (_) {
      // Connection is closing; reconnect logic takes over.
    }
  }

  void subscribeConversation(String id) {
    if (id.isEmpty) return;
    _conversations.add(id);
    _send({'type': 'subscribe', 'channel': 'conversation', 'id': id});
  }

  void unsubscribeConversation(String id) {
    _conversations.remove(id);
    _send({'type': 'unsubscribe', 'channel': 'conversation', 'id': id});
  }

  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    await _subscription?.cancel();
    _subscription = null;
    try {
      await _channel?.sink.close();
    } catch (_) {
      // Already closed.
    }
    _channel = null;
  }

  void dispose() {
    _disposed = true;
    disconnect();
    _events.close();
  }
}
