import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/security/permissions.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/oki_button.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_chips.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_fields.dart';
import '../../../core/widgets/oki_image.dart';
import '../../../core/widgets/oki_sheet.dart';
import '../data/staff_models.dart';
import '../data/staff_providers.dart';

class StaffManagementPage extends ConsumerWidget {
  const StaffManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(staffListProvider);
    final canManage = ref.watch(permissionCheckerProvider)(Permission.staffManage);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Сотрудники'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(staffListProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: staff.when(
        loading: () => const OkiSkeletonList(),
        error: (error, _) => OkiErrorView(
          message: errorMessage(error),
          onRetry: () => ref.invalidate(staffListProvider),
        ),
        data: (items) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(
            OkiSpacing.lg,
            OkiSpacing.sm,
            OkiSpacing.lg,
            OkiSpacing.xxl,
          ),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: OkiSpacing.sm),
          itemBuilder: (_, index) {
            final member = items[index];
            return OkiCard(
              onTap: canManage
                  ? () => showOkiSheet<void>(
                        context,
                        (_) => _StaffEditSheet(member: member),
                      )
                  : null,
              padding: const EdgeInsets.all(OkiSpacing.md),
              child: Row(
                children: [
                  OkiAvatar(imageUrl: member.avatar, name: member.name, size: 38),
                  const SizedBox(width: OkiSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                member.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.texts.titleSmall,
                              ),
                            ),
                            const SizedBox(width: 6),
                            OkiChip(
                              label: Labels.roleOf(member.role),
                              foreground: context.oki.onPrimaryContainer,
                              background: context.oki.primaryContainer,
                              dense: true,
                            ),
                            if (member.isBlocked) ...[
                              const SizedBox(width: 4),
                              OkiChip(
                                label: 'Блок',
                                foreground: context.oki.error,
                                background: context.oki.errorBg,
                                dense: true,
                              ),
                            ],
                          ],
                        ),
                        Text(
                          member.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.texts.bodySmall
                              ?.copyWith(color: context.oki.muted),
                        ),
                        Text(
                          '${member.openTickets} в работе'
                          '${member.grants.isNotEmpty ? ' · +${member.grants.length} прав' : ''}'
                          '${member.revokes.isNotEmpty ? ' · -${member.revokes.length} прав' : ''}',
                          style: context.texts.labelSmall
                              ?.copyWith(color: context.oki.muted),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    canManage ? Icons.chevron_right_rounded : Icons.lock_outline_rounded,
                    color: context.oki.muted,
                    size: 18,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StaffEditSheet extends ConsumerStatefulWidget {
  const _StaffEditSheet({required this.member});

  final StaffMember member;

  @override
  ConsumerState<_StaffEditSheet> createState() => _StaffEditSheetState();
}

class _StaffEditSheetState extends ConsumerState<_StaffEditSheet> {
  late String _role = widget.member.role;
  late Map<String, bool> _desired = _effectiveFor(_role);
  bool _saving = false;

  Map<String, bool> _effectiveFor(String role) {
    final defaults = Permission.defaultsForRole(role);
    final all = defaults.contains('*');
    return {
      for (final permission in Permission.all)
        permission: all
            ? true
            : widget.member.grants.contains(permission)
                ? true
                : widget.member.revokes.contains(permission)
                    ? false
                    : defaults.contains(permission),
    };
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final defaults = Permission.defaultsForRole(_role);
      final all = defaults.contains('*');
      final grants = <String>[];
      final revokes = <String>[];
      for (final permission in Permission.all) {
        final byDefault = all || defaults.contains(permission);
        final want = _desired[permission] ?? byDefault;
        if (want && !byDefault) grants.add(permission);
        if (!want && byDefault) revokes.add(permission);
      }
      await ref.read(staffRepositoryProvider).update(
            widget.member.id,
            role: _role,
            grants: grants,
            revokes: revokes,
          );
      ref.invalidate(staffListProvider);
      if (mounted) {
        Navigator.of(context).pop();
        showOkiToast(context, 'Права сотрудника обновлены');
      }
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final groups = <String, List<String>>{};
    for (final permission in Permission.all.toList()..sort()) {
      final group = permission.split('.').first;
      groups.putIfAbsent(group, () => []).add(permission);
    }
    const groupLabels = {
      'tickets': 'Обращения',
      'users': 'Пользователи',
      'listings': 'Объявления',
      'payments': 'Финансы',
      'admin_requests': 'Запросы администратору',
      'moderation': 'Модерация',
      'staff': 'Сотрудники',
      'audit': 'Аудит',
    };
    final isAdminRole = _role == 'admin';

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.85,
      child: Column(
        children: [
          OkiSheetHeader(
            title: widget.member.name,
            subtitle: widget.member.email,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                OkiLabeledField(
                  label: 'Роль',
                  child: DropdownButtonFormField<String>(
                    initialValue: _role,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(value: 'user', child: Text('Пользователь')),
                      DropdownMenuItem(value: 'operator', child: Text('Оператор')),
                      DropdownMenuItem(
                        value: 'senior_operator',
                        child: Text('Старший оператор'),
                      ),
                      DropdownMenuItem(value: 'admin', child: Text('Администратор')),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _role = value;
                        _desired = _effectiveFor(value);
                      });
                    },
                  ),
                ),
                const SizedBox(height: OkiSpacing.md),
                if (isAdminRole)
                  OkiCard(
                    padding: const EdgeInsets.all(OkiSpacing.md),
                    color: c.infoBg,
                    borderColor: c.info.withValues(alpha: 0.4),
                    child: Text(
                      'Администратор имеет все права. Отдельные разрешения настраиваются только для операторов.',
                      style: context.texts.bodySmall?.copyWith(color: c.info),
                    ),
                  )
                else
                  for (final group in groups.entries) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: OkiSpacing.md, bottom: 2),
                      child: Text(
                        groupLabels[group.key] ?? group.key,
                        style: context.texts.titleSmall,
                      ),
                    ),
                    OkiCard(
                      padding: const EdgeInsets.symmetric(horizontal: OkiSpacing.sm),
                      child: Column(
                        children: [
                          for (final permission in group.value)
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              value: _desired[permission] ??
                                  Permission.defaultsForRole(_role).contains(permission),
                              onChanged: (value) => setState(
                                () => _desired[permission] = value,
                              ),
                              title: Text(
                                Permission.labels[permission] ?? permission,
                                style: context.texts.bodySmall,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                const SizedBox(height: OkiSpacing.lg),
                OkiButton(
                  label: 'Сохранить',
                  icon: Icons.save_rounded,
                  loading: _saving,
                  onPressed: _saving ? null : _save,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
