import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/routing/route_paths.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/oki_image.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_chips.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_logo.dart';
import '../../notifications/data/notifications_providers.dart';
import '../../tickets/data/ticket_models.dart';
import '../../tickets/data/tickets_providers.dart';
import '../../tickets/presentation/widgets/ticket_tile.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oki;
    final me = ref.watch(authControllerProvider).value;
    final dashboard = ref.watch(dashboardProvider);
    final unread = ref.watch(unreadNotificationsProvider).value ?? 0;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: OkiSpacing.lg,
        title: const OkiLogo(fontSize: 22, showSupport: false),
        actions: [
          IconButton(
            tooltip: 'Уведомления',
            onPressed: () => context.push(Routes.notifications),
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none_rounded),
                if (unread > 0)
                  Positioned(right: -5, top: -3, child: OkiBadge(unread)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: OkiSpacing.lg),
            child: GestureDetector(
              onTap: () => context.go(Routes.profile),
              child: OkiAvatar(imageUrl: me?.user.avatar, name: me?.user.name, size: 32),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardProvider);
          ref.invalidate(unreadNotificationsProvider);
          await ref.read(dashboardProvider.future);
        },
        child: dashboard.when(
          loading: () => const OkiSkeletonList(),
          error: (error, _) => OkiErrorView(
            message: errorMessage(error),
            onRetry: () => ref.invalidate(dashboardProvider),
          ),
          data: (data) => ListView(
            padding: const EdgeInsets.fromLTRB(
              OkiSpacing.lg,
              OkiSpacing.sm,
              OkiSpacing.lg,
              OkiSpacing.xxl,
            ),
            children: [
              _Greeting(name: me?.user.name ?? 'сотрудник', role: me?.user.roleLabel ?? ''),
              const SizedBox(height: OkiSpacing.lg),
              _MetricsGrid(stats: data.stats),
              const SizedBox(height: OkiSpacing.md),
              _TodayCard(stats: data.stats),
              const OkiSectionHeader('Быстрые действия'),
              const _QuickActions(),
              OkiSectionHeader(
                'Последние обращения',
                actionLabel: 'Все',
                onAction: () => context.go(Routes.tickets),
              ),
              if (data.recentTickets.isEmpty)
                OkiCard(
                  child: Text(
                    'Новых обращений нет',
                    style: context.texts.bodySmall?.copyWith(color: c.muted),
                  ),
                )
              else
                for (final ticket in data.recentTickets) ...[
                  TicketTile(
                    ticket: ticket,
                    onTap: () => context.push(Routes.ticket(ticket.id)),
                  ),
                  const SizedBox(height: OkiSpacing.sm),
                ],
              if (me?.isAdmin == true || me?.isSenior == true) ...[
                const OkiSectionHeader('Администрирование'),
                OkiCard(
                  onTap: () => context.push(Routes.adminRequests),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: c.warningBg,
                          borderRadius: BorderRadius.circular(OkiRadii.sm),
                        ),
                        child: Icon(Icons.gavel_rounded, color: c.warning, size: 18),
                      ),
                      const SizedBox(width: OkiSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Запросы администратору', style: context.texts.titleSmall),
                            Text(
                              data.stats.pendingAdminRequests > 0
                                  ? '${data.stats.pendingAdminRequests} ожидают решения'
                                  : 'Нет ожидающих запросов',
                              style: context.texts.bodySmall?.copyWith(color: c.muted),
                            ),
                          ],
                        ),
                      ),
                      if (data.stats.pendingAdminRequests > 0)
                        OkiBadge(data.stats.pendingAdminRequests, color: c.warning),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right_rounded, color: c.muted),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.name, required this.role});

  final String name;
  final String role;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Добрый день, $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.texts.titleLarge,
              ),
            ),
            OkiChip(
              label: role,
              foreground: c.onPrimaryContainer,
              background: c.primaryContainer,
              dense: true,
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          'Рабочая панель оператора · ${formatDate(DateTime.now())}',
          style: context.texts.bodySmall?.copyWith(color: c.muted),
        ),
      ],
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final items = <Widget>[
      OkiMetric(
        label: 'Новые',
        value: '${stats.newCount}',
        icon: Icons.fiber_new_outlined,
        color: c.primary,
      ),
      OkiMetric(
        label: 'Мои',
        value: '${stats.mine}',
        icon: Icons.assignment_ind_outlined,
        color: c.info,
      ),
      OkiMetric(
        label: 'В работе',
        value: '${stats.inProgress}',
        icon: Icons.pending_actions_rounded,
        color: c.warning,
      ),
      OkiMetric(
        label: 'Ожидают ответа',
        value: '${stats.waitingUser}',
        icon: Icons.mark_chat_unread_outlined,
        color: c.accent,
      ),
      OkiMetric(
        label: 'Ожидают админа',
        value: '${stats.waitingAdmin}',
        icon: Icons.admin_panel_settings_outlined,
        color: c.warning,
      ),
      OkiMetric(
        label: 'Просроченные',
        value: '${stats.overdue}',
        icon: Icons.timer_off_outlined,
        color: c.error,
      ),
      OkiMetric(
        label: 'Решено сегодня',
        value: '${stats.resolvedToday}',
        icon: Icons.task_alt_rounded,
        color: c.success,
      ),
      OkiMetric(
        label: 'Срочные',
        value: '${stats.urgent}',
        icon: Icons.priority_high_rounded,
        color: c.error,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - OkiSpacing.sm) / 2;
        return Wrap(
          spacing: OkiSpacing.sm,
          runSpacing: OkiSpacing.sm,
          children: [for (final item in items) SizedBox(width: width, child: item)],
        );
      },
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.stats});

  final DashboardStats stats;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final rows = [
      ('Создано сегодня', '${stats.createdToday}', Icons.add_comment_outlined),
      ('Закрыто сегодня', '${stats.closedToday}', Icons.done_all_rounded),
      ('Мои решённые', '${stats.myResolvedToday}', Icons.person_outline_rounded),
      ('Средний первый ответ', '${stats.avgFirstResponseMin} мин', Icons.speed_rounded),
    ];
    return OkiCard(
      padding: const EdgeInsets.symmetric(horizontal: OkiSpacing.md, vertical: OkiSpacing.sm),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, color: c.outline.withValues(alpha: 0.35)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  Icon(rows[i].$3, size: 16, color: c.muted),
                  const SizedBox(width: OkiSpacing.sm),
                  Expanded(
                    child: Text(
                      rows[i].$1,
                      style: context.texts.bodySmall?.copyWith(color: c.muted),
                    ),
                  ),
                  Text(
                    rows[i].$2,
                    style: context.texts.titleSmall,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final actions = <(IconData, String, String)>[
      (Icons.person_search_rounded, 'Найти пользователя', Routes.users),
      (Icons.sell_outlined, 'Найти объявление', Routes.listings),
      (Icons.shield_outlined, 'Модерация', Routes.moderation),
      (Icons.receipt_long_outlined, 'Найти платёж', Routes.payments),
      (Icons.add_comment_outlined, 'Создать обращение', Routes.ticketNew),
      (Icons.gavel_rounded, 'Запросы администратору', Routes.adminRequests),
    ];
    return OkiCard(
      padding: const EdgeInsets.all(OkiSpacing.sm),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = (constraints.maxWidth - OkiSpacing.sm * 2) / 3;
          return Wrap(
            spacing: OkiSpacing.sm,
            runSpacing: OkiSpacing.sm,
            children: [
              for (final action in actions)
                SizedBox(
                  width: width,
                  child: _QuickAction(
                    icon: action.$1,
                    label: action.$2,
                    onTap: () => context.push(action.$3),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OkiRadii.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: OkiSpacing.md, horizontal: 4),
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: c.circle,
                borderRadius: BorderRadius.circular(OkiRadii.md),
              ),
              child: Icon(icon, size: 19, color: c.primary),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.texts.labelSmall?.copyWith(
                color: c.text,
                fontWeight: FontWeight.w600,
                fontSize: 10.5,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
