import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/routing/route_paths.dart';
import '../../../core/security/permissions.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/oki_button.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_chips.dart';
import '../../../core/widgets/oki_fields.dart';
import '../../../core/widgets/oki_image.dart';
import '../../../core/widgets/oki_sheet.dart';
import 'widgets/staff_profile_edit_sheet.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await showOkiConfirm(
      context,
      title: 'Выйти из аккаунта?',
      message: 'Сессия будет завершена на этом устройстве.',
      confirmLabel: 'Выйти',
      destructive: true,
    );
    if (!ok) return;
    await ref.read(authControllerProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oki;
    final me = ref.watch(authControllerProvider).value;
    final themeMode = ref.watch(themeControllerProvider);
    final permissions = ref.watch(permissionCheckerProvider);
    final apiBase = ref.watch(apiBaseUrlProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          OkiSpacing.lg,
          OkiSpacing.sm,
          OkiSpacing.lg,
          OkiSpacing.xxl,
        ),
        children: [
          OkiCard(
            padding: const EdgeInsets.all(OkiSpacing.lg),
            child: Row(
              children: [
                OkiAvatar(imageUrl: me?.user.avatar, name: me?.user.name, size: 52),
                const SizedBox(width: OkiSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        me?.user.name ?? 'Сотрудник',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.titleMedium,
                      ),
                      Text(
                        me?.user.email ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.bodySmall?.copyWith(color: c.muted),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          OkiChip(
                            label: me?.user.roleLabel ?? '',
                            foreground: c.onPrimaryContainer,
                            background: c.primaryContainer,
                            dense: true,
                          ),
                          const SizedBox(width: 6),
                          OkiChip(
                            label: '${me?.permissions.length ?? 0} прав',
                            foreground: c.muted,
                            background: c.surfaceContainer,
                            dense: true,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Изменить профиль',
                  onPressed: me == null
                      ? null
                      : () => showOkiSheet<void>(
                            context,
                            (_) => StaffProfileEditSheet(user: me.user),
                          ),
                  icon: Icon(Icons.edit_outlined, size: 18, color: c.muted),
                ),
              ],
            ),
          ),
          const OkiSectionHeader('Оформление'),
          OkiCard(
            padding: const EdgeInsets.all(OkiSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Тема приложения', style: context.texts.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: OkiSpacing.sm,
                  runSpacing: OkiSpacing.sm,
                  children: [
                    for (final item in const [
                      (ThemeMode.light, 'Светлая'),
                      (ThemeMode.dark, 'Тёмная'),
                      (ThemeMode.system, 'Системная'),
                    ])
                      OkiFilterChip(
                        label: item.$2,
                        selected: themeMode == item.$1,
                        onTap: () => ref
                            .read(themeControllerProvider.notifier)
                            .setMode(item.$1),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const OkiSectionHeader('Уведомления'),
          OkiCard(
            padding: EdgeInsets.zero,
            child: OkiListTile(
              leading: Icon(Icons.notifications_none_rounded, color: c.primary),
              title: 'Уведомления и звук',
              subtitle: 'Push, звук, вибрация и шаблоны',
              trailing: Icon(Icons.chevron_right_rounded, color: c.muted),
              onTap: () => context.push(Routes.notifications),
            ),
          ),
          if (permissions(Permission.staffStats) ||
              permissions(Permission.staffManage) ||
              permissions(Permission.auditView) ||
              permissions(Permission.adminRequestsReview) ||
              permissions(Permission.adminRequestsCreate)) ...[
            const OkiSectionHeader('Администрирование'),
            OkiCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  if (permissions(Permission.adminRequestsReview) ||
                      permissions(Permission.adminRequestsCreate))
                    OkiListTile(
                      leading: Icon(Icons.gavel_rounded, color: c.warning),
                      title: 'Запросы администратору',
                      subtitle: 'Согласование и история',
                      trailing: Icon(Icons.chevron_right_rounded, color: c.muted),
                      onTap: () => context.push(Routes.adminRequests),
                    ),
                  if (permissions(Permission.staffStats))
                    OkiListTile(
                      leading: Icon(Icons.insights_rounded, color: c.primary),
                      title: 'Статистика сотрудников',
                      subtitle: 'Нагрузка и качество обработки',
                      trailing: Icon(Icons.chevron_right_rounded, color: c.muted),
                      onTap: () => context.push(Routes.staffStats),
                    ),
                  if (permissions(Permission.staffManage))
                    OkiListTile(
                      leading: Icon(Icons.manage_accounts_outlined, color: c.primary),
                      title: 'Сотрудники и роли',
                      subtitle: 'Роли и granular-права',
                      trailing: Icon(Icons.chevron_right_rounded, color: c.muted),
                      onTap: () => context.push(Routes.staff),
                    ),
                  if (permissions(Permission.auditView))
                    OkiListTile(
                      leading: Icon(Icons.history_rounded, color: c.primary),
                      title: 'Журнал действий',
                      subtitle: 'Аудит операций сотрудников',
                      trailing: Icon(Icons.chevron_right_rounded, color: c.muted),
                      onTap: () => context.push(Routes.audit),
                    ),
                ],
              ),
            ),
          ],
          const OkiSectionHeader('Подключение'),
          OkiCard(
            padding: const EdgeInsets.all(OkiSpacing.md),
            child: Column(
              children: [
                OkiDetailRow('Сервер', Uri.parse(apiBase).host),
                OkiDetailRow(
                  'Соединение',
                  apiBase.startsWith('https') ? 'Защищённое (HTTPS)' : 'Локальное (HTTP)',
                  valueColor: apiBase.startsWith('https') ? c.success : c.warning,
                ),
                OkiDetailRow('Версия', '1.0.0 (1)'),
                const OkiDetailRow('Приложение', 'OkiOk Support'),
              ],
            ),
          ),
          const SizedBox(height: OkiSpacing.xl),
          OkiButton(
            label: 'Выйти из аккаунта',
            icon: Icons.logout_rounded,
            outlined: true,
            onPressed: () => _logout(context, ref),
          ),
          const SizedBox(height: OkiSpacing.md),
          Text(
            'OkiOk Support · внутреннее приложение',
            textAlign: TextAlign.center,
            style: context.texts.labelSmall?.copyWith(color: c.muted),
          ),
        ],
      ),
    );
  }
}
