import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/realtime/ws_providers.dart';
import 'notification_models.dart';
import 'notifications_repository.dart';

final notificationsRepositoryProvider = Provider<NotificationsRepository>(
  (ref) => NotificationsRepository(ref.watch(apiClientProvider)),
);

final notificationsListProvider = FutureProvider<List<AppNotification>>((ref) {
  ref.watch(realtimeTickProvider);
  return ref.watch(notificationsRepositoryProvider).list();
});

final unreadNotificationsProvider = FutureProvider<int>((ref) {
  ref.watch(realtimeTickProvider);
  return ref.watch(notificationsRepositoryProvider).unreadCount();
});

final notificationSettingsProvider = FutureProvider<NotificationSettings>(
  (ref) => ref.watch(notificationsRepositoryProvider).settings(),
);
