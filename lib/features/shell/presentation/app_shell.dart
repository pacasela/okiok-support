import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/notifications/notification_prefs.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/push/push_providers.dart';
import '../../../core/push/push_service.dart';
import '../../../core/realtime/ws_providers.dart';
import '../../../core/theme/tokens.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  StreamSubscription<String>? _pushRoutes;
  StreamSubscription<String>? _notificationTaps;

  @override
  void initState() {
    super.initState();
    _pushRoutes = ref.read(pushServiceProvider).routes.listen((route) {
      if (mounted) context.push(route);
    });
    // Нажатие на локальное уведомление (WebSocket-событие): payload — веб-ссылка
    // (`/support/tickets/:id` и т.п.), переводим её в маршрут приложения.
    _notificationTaps = NotificationService.instance.payloads.listen((payload) {
      final route = resolvePushRoute(payload, '');
      if (route != null && mounted) context.push(route);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authed = ref.read(authControllerProvider).value != null;
      ref.read(pushServiceProvider).init(authed: authed);
      final initialPayload = NotificationService.instance.takeInitialPayload();
      if (initialPayload != null && mounted) {
        final route = resolvePushRoute(initialPayload, '');
        if (route != null) context.push(route);
      }
    });
  }

  @override
  void dispose() {
    _pushRoutes?.cancel();
    _notificationTaps?.cancel();
    super.dispose();
  }

  void _handleRealtime(Map<String, dynamic> event) {
    if (event['type'] == 'notification') {
      final prefs = ref.read(notificationPrefsProvider);
      final notification = event['notification'];
      if (prefs.realtime && notification is Map) {
        NotificationService.instance.show(
          title: notification['title']?.toString() ?? 'OkiOk Support',
          body: notification['message']?.toString() ?? '',
          payload: notification['link']?.toString(),
          sound: prefs.sound,
          vibration: prefs.vibration,
        );
      }
    }
    ref.read(realtimeTickProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(wsEventsProvider, (_, next) {
      next.whenData(_handleRealtime);
    });

    final c = context.oki;
    final navigationShell = widget.navigationShell;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.outline.withValues(alpha: 0.4))),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                _NavItem(
                  index: 0,
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Главная',
                  navigationShell: navigationShell,
                ),
                _NavItem(
                  index: 1,
                  icon: Icons.support_agent_outlined,
                  activeIcon: Icons.support_agent_rounded,
                  label: 'Обращения',
                  navigationShell: navigationShell,
                ),
                _NavItem(
                  index: 2,
                  icon: Icons.people_alt_outlined,
                  activeIcon: Icons.people_alt_rounded,
                  label: 'Пользователи',
                  navigationShell: navigationShell,
                ),
                _NavItem(
                  index: 3,
                  icon: Icons.sell_outlined,
                  activeIcon: Icons.sell_rounded,
                  label: 'Объявления',
                  navigationShell: navigationShell,
                ),
                _NavItem(
                  index: 4,
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Профиль',
                  navigationShell: navigationShell,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.index,
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.navigationShell,
  });

  final int index;
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final selected = navigationShell.currentIndex == index;
    final color = selected ? c.primary : c.muted;
    return Expanded(
      child: InkWell(
        onTap: () => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? activeIcon : icon, size: 23, color: color),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.texts.labelSmall?.copyWith(
                color: color,
                fontSize: 10,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
