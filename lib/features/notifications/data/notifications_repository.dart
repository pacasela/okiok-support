import '../../../core/api/api_client.dart';
import 'notification_models.dart';

class NotificationsRepository {
  NotificationsRepository(this._api);

  final ApiClient _api;

  Future<List<AppNotification>> list({int limit = 50, int offset = 0}) async {
    final data = await _api.get('/notifications', query: {'limit': limit, 'offset': offset});
    final list = data['notifications'];
    if (list is! List) return const [];
    return list
        .whereType<Map>()
        .map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e)))
        .toList(growable: false);
  }

  Future<int> unreadCount() async {
    final data = await _api.get('/notifications/unread-count');
    final count = data['count'];
    return count is num ? count.toInt() : 0;
  }

  Future<void> markRead(String id) async {
    await _api.post('/notifications/$id/read');
  }

  Future<void> markAllRead() async {
    await _api.post('/notifications/read-all');
  }

  Future<NotificationSettings> settings() async {
    final data = await _api.get('/notifications/settings');
    final settings = data['settings'];
    return NotificationSettings.fromJson(
      settings is Map ? Map<String, dynamic>.from(settings) : const {},
    );
  }

  Future<NotificationSettings> updateSettings({
    required bool email,
    required bool site,
  }) async {
    final data = await _api.put('/notifications/settings', data: {'email': email, 'site': site});
    final settings = data['settings'];
    return NotificationSettings.fromJson(
      settings is Map ? Map<String, dynamic>.from(settings) : const {},
    );
  }
}
