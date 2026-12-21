import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/notifications/notification_prefs.dart';
import '../../../core/push/push_service.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_sheet.dart';
import '../data/notification_models.dart';
import '../data/notifications_providers.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  IconData _iconFor(String type) => switch (type) {
        'support' => Icons.support_agent_rounded,
        'admin_request' => Icons.gavel_rounded,
        'payment' => Icons.payments_outlined,
        'moderation' => Icons.shield_outlined,
        'message' => Icons.chat_bubble_outline_rounded,
        'order' => Icons.shopping_bag_outlined,
        'system' => Icons.settings_outlined,
        _ => Icons.notifications_none_rounded,
      };

  Future<void> _markAllRead(WidgetRef ref) async {
    await ref.read(notificationsRepositoryProvider).markAllRead();
    ref.invalidate(notificationsListProvider);
    ref.invalidate(unreadNotificationsProvider);
  }

  Future<void> _openSettings(BuildContext context, WidgetRef ref) async {
    await showOkiSheet<void>(
      context,
      (sheetContext) => const _NotificationSettingsSheet(),
    );
    ref.invalidate(notificationSettingsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsListProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Уведомления'),
        actions: [
          IconButton(
            tooltip: 'Настройки',
            onPressed: () => _openSettings(context, ref),
            icon: const Icon(Icons.tune_rounded),
          ),
          IconButton(
            tooltip: 'Прочитать все',
            onPressed: () => _markAllRead(ref),
            icon: const Icon(Icons.done_all_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(notificationsListProvider);
          ref.invalidate(unreadNotificationsProvider);
          await ref.read(notificationsListProvider.future);
        },
        child: notifications.when(
          loading: () => const OkiSkeletonList(),
          error: (error, _) => OkiErrorView(
            message: errorMessage(error),
            onRetry: () => ref.invalidate(notificationsListProvider),
          ),
          data: (items) => items.isEmpty
              ? ListView(
                  children: const [
                    SizedBox(height: 80),
                    OkiEmptyState(
                      title: 'Уведомлений нет',
                      icon: Icons.notifications_none_rounded,
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    OkiSpacing.lg,
                    OkiSpacing.sm,
                    OkiSpacing.lg,
                    OkiSpacing.xxl,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: OkiSpacing.sm),
                  itemBuilder: (_, index) {
                    final item = items[index];
                    return _NotificationCard(
                      notification: item,
                      icon: _iconFor(item.type),
                      onTap: () async {
                        if (!item.read) {
                          await ref.read(notificationsRepositoryProvider).markRead(item.id);
                          ref.invalidate(notificationsListProvider);
                          ref.invalidate(unreadNotificationsProvider);
                        }
                        final route = resolvePushRoute(item.link ?? '', item.type);
                        if (route != null && context.mounted) context.push(route);
                      },
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.icon,
    required this.onTap,
  });

  final AppNotification notification;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return OkiCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OkiSpacing.md),
      color: notification.read ? null : c.primaryContainer.withValues(alpha: 0.35),
      borderColor: notification.read ? null : c.primary.withValues(alpha: 0.3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: c.circle,
              borderRadius: BorderRadius.circular(OkiRadii.sm),
            ),
            child: Icon(icon, size: 17, color: c.primary),
          ),
          const SizedBox(width: OkiSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.titleSmall,
                      ),
                    ),
                    if (!notification.read)
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  notification.message,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.bodySmall?.copyWith(color: c.muted),
                ),
                const SizedBox(height: 3),
                Text(
                  timeAgo(notification.createdAt),
                  style: context.texts.labelSmall?.copyWith(color: c.muted, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationSettingsSheet extends ConsumerWidget {
  const _NotificationSettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oki;
    final local = ref.watch(notificationPrefsProvider);
    final localController = ref.read(notificationPrefsProvider.notifier);
    final server = ref.watch(notificationSettingsProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const OkiSheetHeader(
          title: 'Настройки уведомлений',
          subtitle: 'Звук и вибрация применяются на устройстве',
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              Text('На устройстве', style: context.texts.titleSmall),
              const SizedBox(height: 4),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: local.realtime,
                onChanged: localController.setRealtime,
                title: const Text('Уведомления в реальном времени'),
                subtitle: Text(
                  'Показывать события по WebSocket',
                  style: context.texts.bodySmall?.copyWith(color: c.muted),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: local.sound,
                onChanged: localController.setSound,
                title: const Text('Звук'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: local.vibration,
                onChanged: localController.setVibration,
                title: const Text('Вибрация'),
              ),
              const Divider(height: 24),
              Text('На сервере', style: context.texts.titleSmall),
              const SizedBox(height: 4),
              server.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(12),
                  child: OkiLoading(),
                ),
                error: (error, _) => Text(
                  errorMessage(error),
                  style: context.texts.bodySmall?.copyWith(color: c.error),
                ),
                data: (settings) => Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: settings.site,
                      onChanged: (value) async {
                        await ref.read(notificationsRepositoryProvider).updateSettings(
                              email: settings.email,
                              site: value,
                            );
                        ref.invalidate(notificationSettingsProvider);
                      },
                      title: const Text('Уведомления на сайте'),
                      subtitle: Text(
                        'Включает и push-доставку на устройство',
                        style: context.texts.bodySmall?.copyWith(color: c.muted),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: settings.email,
                      onChanged: (value) async {
                        await ref.read(notificationsRepositoryProvider).updateSettings(
                              email: value,
                              site: settings.site,
                            );
                        ref.invalidate(notificationSettingsProvider);
                      },
                      title: const Text('Email-уведомления'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
