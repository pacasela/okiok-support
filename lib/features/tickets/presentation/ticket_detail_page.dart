import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/routing/route_paths.dart';
import '../../../core/realtime/ws_providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_chips.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_image.dart';
import '../../../core/widgets/oki_sheet.dart';
import '../../chat/data/chat_models.dart';
import '../../chat/presentation/widgets/message_bubble.dart';
import '../../chat/presentation/widgets/ticket_composer.dart';
import '../../staff/data/staff_models.dart';
import '../../staff/data/staff_providers.dart';
import '../../tickets/data/ticket_models.dart';
import '../../tickets/data/tickets_providers.dart';

class TicketDetailPage extends ConsumerStatefulWidget {
  const TicketDetailPage({super.key, required this.ticketId});

  final String ticketId;

  @override
  ConsumerState<TicketDetailPage> createState() => _TicketDetailPageState();
}

class _TicketDetailPageState extends ConsumerState<TicketDetailPage> {
  TicketDetailBundle? _bundle;
  List<ChatMessage> _messages = const [];
  List<QuickMessage> _quick = const [];
  bool _loading = true;
  Object? _error;
  int _tab = 0;
  StreamSubscription<Map<String, dynamic>>? _wsSub;

  @override
  void initState() {
    super.initState();
    _load();
    final ws = ref.read(wsClientProvider);
    ws.subscribeConversation(widget.ticketId);
    _wsSub = ws.events.listen((event) {
      if (event['type'] == 'new_message' &&
          '${event['conversationId']}' == widget.ticketId) {
        _refreshMessages();
      }
      if (event['type'] == 'notification') {
        _refreshMessages();
      }
    });
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    ref.read(wsClientProvider).unsubscribeConversation(widget.ticketId);
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final repo = ref.read(ticketsRepositoryProvider);
      final bundle = await repo.detail(widget.ticketId);
      final messages = await repo.messages(widget.ticketId);
      final quick = await repo.quickMessages();
      if (!mounted) return;
      setState(() {
        _bundle = bundle;
        _messages = messages;
        _quick = quick;
        _loading = false;
        _error = null;
      });
      repo.markRead(widget.ticketId).catchError((_) {});
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  Future<void> _refreshMessages() async {
    try {
      final messages = await ref.read(ticketsRepositoryProvider).messages(widget.ticketId);
      if (!mounted) return;
      setState(() => _messages = messages);
    } catch (_) {
      // Realtime refresh is best-effort; the manual refresh still works.
    }
  }

  Future<void> _update({
    String? status,
    String? priority,
    String? category,
    String? assignedOperatorId,
    bool clearAssignee = false,
  }) async {
    try {
      await ref.read(ticketsRepositoryProvider).update(
            widget.ticketId,
            status: status,
            priority: priority,
            category: category,
            assignedOperatorId: assignedOperatorId,
            clearAssignee: clearAssignee,
          );
      if (!mounted) return;
      showOkiToast(context, 'Обращение обновлено');
      await _load(silent: true);
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    }
  }

  Future<void> _pickStatus() async {
    final ticket = _bundle!.ticket;
    final selected = await showOkiSheet<String>(
      context,
      (sheetContext) => _OptionSheet(
        title: 'Статус обращения',
        current: ticket.status,
        options: Labels.ticketStatus.entries
            .map((e) => (e.key, e.value))
            .toList(growable: false),
      ),
    );
    if (selected != null && selected != ticket.status) await _update(status: selected);
  }

  Future<void> _pickPriority() async {
    final ticket = _bundle!.ticket;
    final selected = await showOkiSheet<String>(
      context,
      (sheetContext) => _OptionSheet(
        title: 'Приоритет',
        current: ticket.priority,
        options: Labels.priority.entries.map((e) => (e.key, e.value)).toList(growable: false),
      ),
    );
    if (selected != null && selected != ticket.priority) await _update(priority: selected);
  }

  Future<void> _pickCategory() async {
    final ticket = _bundle!.ticket;
    const categories = [
      ('general', 'Общее'),
      ('payments', 'Платежи и баланс'),
      ('listings', 'Объявления'),
      ('account', 'Аккаунт и доступ'),
      ('moderation', 'Модерация'),
      ('technical', 'Технические проблемы'),
      ('other', 'Другое'),
    ];
    final selected = await showOkiSheet<String>(
      context,
      (sheetContext) => _OptionSheet(
        title: 'Категория',
        current: ticket.category,
        options: categories,
      ),
    );
    if (selected != null && selected != ticket.category) await _update(category: selected);
  }

  Future<void> _pickAssignee() async {
    final staff = await ref.read(staffRepositoryProvider).list();
    if (!mounted) return;
    final me = ref.read(authControllerProvider).value?.user.id;
    final selected = await showOkiSheet<String>(
      context,
      (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const OkiSheetHeader(title: 'Передать обращение'),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
              children: [
                for (final StaffMember member in staff)
                  if (member.id != me)
                    ListTile(
                      leading: OkiAvatar(imageUrl: member.avatar, name: member.name, size: 36),
                      title: Text(member.name),
                      subtitle: Text(
                        '${Labels.roleOf(member.role)} · ${member.openTickets} в работе',
                      ),
                      trailing: member.isBlocked
                          ? Icon(Icons.block_rounded, size: 16, color: sheetContext.oki.error)
                          : null,
                      onTap: () => Navigator.of(sheetContext).pop(member.id),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
    if (selected != null) await _update(assignedOperatorId: selected);
  }

  Future<void> _openActions() async {
    final ticket = _bundle!.ticket;
    final me = ref.read(authControllerProvider).value;
    final permissions = ref.read(permissionCheckerProvider);
    final mine = ticket.assignedOperatorId == me?.user.id;
    final closed = ['resolved', 'closed'].contains(ticket.status);

    final action = await showOkiActionSheet(
      context,
      title: 'Действия с обращением',
      items: [
        if (!mine)
          const OkiActionItem(
            value: 'assign_me',
            label: 'Назначить на меня',
            icon: Icons.assignment_ind_outlined,
          ),
        if (!mine && permissions('tickets.transfer'))
          const OkiActionItem(
            value: 'transfer',
            label: 'Передать оператору',
            icon: Icons.swap_horiz_rounded,
          ),
        if (mine && (me?.isAdmin == true || me?.isSenior == true))
          const OkiActionItem(
            value: 'unassign',
            label: 'Снять назначение',
            icon: Icons.person_remove_outlined,
          ),
        const OkiActionItem(
          value: 'priority',
          label: 'Изменить приоритет',
          icon: Icons.flag_outlined,
        ),
        const OkiActionItem(
          value: 'status',
          label: 'Изменить статус',
          icon: Icons.swap_vert_rounded,
        ),
        const OkiActionItem(
          value: 'category',
          label: 'Изменить категорию',
          icon: Icons.category_outlined,
        ),
        const OkiActionItem(
          value: 'admin_request',
          label: 'Запрос администратору',
          icon: Icons.gavel_rounded,
        ),
        OkiActionItem(
          value: closed ? 'reopen' : 'close',
          label: closed ? 'Переоткрыть обращение' : 'Закрыть обращение',
          icon: closed ? Icons.lock_open_rounded : Icons.lock_outline_rounded,
          destructive: !closed,
        ),
      ],
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'assign_me':
        await _update(assignedOperatorId: me?.user.id);
        break;
      case 'transfer':
        await _pickAssignee();
        break;
      case 'unassign':
        await _update(clearAssignee: true);
        break;
      case 'priority':
        await _pickPriority();
        break;
      case 'status':
        await _pickStatus();
        break;
      case 'category':
        await _pickCategory();
        break;
      case 'admin_request':
        context.push('${Routes.adminRequestNew}?ticketId=${widget.ticketId}');
        break;
      case 'close':
        await _update(status: 'closed');
        break;
      case 'reopen':
        await _update(status: 'in_progress');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(authControllerProvider).value;
    final permissions = ref.watch(permissionCheckerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(_bundle?.ticket.number ?? 'Обращение'),
        actions: [
          IconButton(
            tooltip: 'Обновить',
            onPressed: () => _load(silent: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
          if (_bundle != null)
            IconButton(
              tooltip: 'Действия',
              onPressed: _openActions,
              icon: const Icon(Icons.more_vert_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: _loading
          ? const OkiLoading(message: 'Загружаем обращение…')
          : _error != null
              ? OkiErrorView(message: errorMessage(_error!), onRetry: _load)
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        OkiSpacing.lg,
                        OkiSpacing.sm,
                        OkiSpacing.lg,
                        OkiSpacing.sm,
                      ),
                      child: _HeaderCard(
                        bundle: _bundle!,
                        onOpenUser: () => context.push(Routes.user(_bundle!.ticket.user.id)),
                        onTake: _bundle!.ticket.assignedOperatorId == null
                            ? () => _update(assignedOperatorId: me?.user.id)
                            : null,
                      ),
                    ),
                    _TabSelector(
                      index: _tab,
                      labels: [
                        ('Чат', _messages.where((m) => !m.isInternal).length),
                        ('Заметки', _messages.where((m) => m.isInternal).length),
                        ('Детали', 0),
                      ],
                      onChanged: (index) => setState(() => _tab = index),
                    ),
                    Expanded(child: _buildTab(me?.user.id ?? '', permissions)),
                  ],
                ),
    );
  }

  Widget _buildTab(String currentUserId, bool Function(String) permissions) {
    if (_tab == 2) {
      return _DetailsTab(
        bundle: _bundle!,
        onOpenRequest: (id) => context.push(Routes.adminRequest(id)),
        onCreateRequest: () => context.push(
          '${Routes.adminRequestNew}?ticketId=${widget.ticketId}'
              '&userId=${_bundle!.ticket.user.id}',
        ),
        onOpenListing: (id) => context.push(Routes.listing(id)),
        onOpenUser: () => context.push(Routes.user(_bundle!.ticket.user.id)),
      );
    }

    final internal = _tab == 1;
    final list = _messages.where((m) => m.isInternal == internal).toList(growable: false);
    return Column(
      children: [
        Expanded(
          child: list.isEmpty
              ? OkiEmptyState(
                  title: internal ? 'Внутренних заметок нет' : 'Сообщений пока нет',
                  message: internal
                      ? 'Заметки видны только сотрудникам'
                      : 'Напишите первое сообщение пользователю',
                  icon: internal ? Icons.lock_outline_rounded : Icons.chat_bubble_outline_rounded,
                )
              : ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(
                    OkiSpacing.lg,
                    OkiSpacing.sm,
                    OkiSpacing.lg,
                    OkiSpacing.sm,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final message = list[list.length - 1 - index];
                    return MessageBubble(
                      message: message,
                      currentUserId: currentUserId,
                    );
                  },
                ),
        ),
        TicketComposer(
          key: ValueKey('composer-$_tab'),
          ticketId: widget.ticketId,
          quickMessages: internal ? const [] : _quick,
          allowInternal: permissions('tickets.internal_note'),
          forceInternal: internal,
          onSent: (message) {
            setState(() => _messages = [..._messages, message]);
            _load(silent: true);
          },
        ),
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.bundle, required this.onOpenUser, this.onTake});

  final TicketDetailBundle bundle;
  final VoidCallback onOpenUser;
  final VoidCallback? onTake;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final ticket = bundle.ticket;
    return OkiCard(
      padding: const EdgeInsets.all(OkiSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                ticket.number,
                style: context.texts.labelLarge?.copyWith(
                  color: c.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(width: 8),
              OkiStatusChip(ticket.displayStatus, dense: true),
              const SizedBox(width: 6),
              OkiPriorityChip(ticket.priority, dense: true),
              if (ticket.isOverdue) ...[
                const SizedBox(width: 6),
                Icon(Icons.timer_off_outlined, size: 15, color: c.error),
              ],
              const Spacer(),
              if (onTake != null)
                TextButton(
                  onPressed: onTake,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text('Взять себе'),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            ticket.subject,
            style: context.texts.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: OkiSpacing.sm),
          InkWell(
            onTap: onOpenUser,
            borderRadius: BorderRadius.circular(OkiRadii.sm),
            child: Row(
              children: [
                OkiAvatar(imageUrl: ticket.user.avatar, name: ticket.user.name, size: 30),
                const SizedBox(width: OkiSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              ticket.user.name.isEmpty ? 'Пользователь' : ticket.user.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.texts.labelLarge,
                            ),
                          ),
                          if (ticket.user.isBlocked) ...[
                            const SizedBox(width: 5),
                            OkiChip(
                              label: 'Заблокирован',
                              foreground: c.error,
                              background: c.errorBg,
                              dense: true,
                            ),
                          ],
                        ],
                      ),
                      Text(
                        ticket.user.email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.bodySmall?.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 18, color: c.muted),
              ],
            ),
          ),
          const SizedBox(height: OkiSpacing.sm),
          Wrap(
            spacing: OkiSpacing.md,
            runSpacing: 4,
            children: [
              _Fact(
                icon: Icons.support_agent_rounded,
                text: ticket.operatorName?.isNotEmpty == true
                    ? ticket.operatorName!
                    : 'Не назначено',
                color: ticket.assignedOperatorId == null ? c.warning : c.muted,
              ),
              _Fact(icon: Icons.schedule_rounded, text: formatDateTime(ticket.createdAt)),
              if (ticket.dueAt != null)
                _Fact(
                  icon: Icons.timer_outlined,
                  text: 'SLA ${formatDateTime(ticket.dueAt)}',
                  color: ticket.isOverdue ? c.error : c.muted,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: color ?? c.muted),
        const SizedBox(width: 3),
        Text(text, style: context.texts.labelSmall?.copyWith(color: color ?? c.muted)),
      ],
    );
  }
}

class _TabSelector extends StatelessWidget {
  const _TabSelector({required this.index, required this.labels, required this.onChanged});

  final int index;
  final List<(String, int)> labels;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: OkiSpacing.lg),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surfaceContainer,
        borderRadius: BorderRadius.circular(OkiRadii.md),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(i),
                borderRadius: BorderRadius.circular(OkiRadii.sm),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  decoration: BoxDecoration(
                    color: index == i ? c.card : Colors.transparent,
                    borderRadius: BorderRadius.circular(OkiRadii.sm),
                    boxShadow: index == i
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ]
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    labels[i].$2 > 0 ? '${labels[i].$1} · ${labels[i].$2}' : labels[i].$1,
                    style: context.texts.labelMedium?.copyWith(
                      color: index == i ? c.text : c.muted,
                      fontWeight: index == i ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OptionSheet extends StatelessWidget {
  const _OptionSheet({required this.title, required this.current, required this.options});

  final String title;
  final String current;
  final List<(String, String)> options;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OkiSheetHeader(title: title),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            children: [
              for (final option in options)
                ListTile(
                  title: Text(option.$2),
                  trailing: option.$1 == current
                      ? Icon(Icons.check_rounded, color: c.primary, size: 20)
                      : null,
                  onTap: () => Navigator.of(context).pop(option.$1),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailsTab extends StatelessWidget {
  const _DetailsTab({
    required this.bundle,
    required this.onOpenRequest,
    required this.onCreateRequest,
    required this.onOpenListing,
    required this.onOpenUser,
  });

  final TicketDetailBundle bundle;
  final ValueChanged<String> onOpenRequest;
  final VoidCallback onCreateRequest;
  final ValueChanged<String> onOpenListing;
  final VoidCallback onOpenUser;

  static String historyLabel(String action) => switch (action) {
        'ticket.assign' => 'Назначение оператора',
        'ticket.unassign' => 'Снятие назначения',
        'ticket.status' => 'Изменение статуса',
        'ticket.priority' => 'Изменение приоритета',
        'ticket.category' => 'Изменение категории',
        'ticket.internal_note' => 'Внутренняя заметка',
        'ticket.create_on_behalf' => 'Создание обращения',
        'admin_request.create' => 'Создан запрос администратору',
        'admin_request.approve' => 'Запрос одобрен',
        'admin_request.reject' => 'Запрос отклонён',
        'admin_request.failed' => 'Ошибка запроса',
        _ => action,
      };

  static String historySummary(Map<String, dynamic> details) {
    final parts = <String>[];
    if (details['from'] != null || details['to'] != null) {
      parts.add('${details['from'] ?? '—'} → ${details['to'] ?? '—'}');
    }
    if (details['amount'] != null) parts.add('Сумма: ${details['amount']} ₽');
    if (details['reason'] != null) parts.add('${details['reason']}');
    if (details['comment'] != null) parts.add('${details['comment']}');
    if (details['error'] != null) parts.add('Ошибка: ${details['error']}');
    if (details['target_user_id'] != null) parts.add('Пользователь: ${details['target_user_id']}');
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final stats = bundle.userStats;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        OkiSpacing.lg,
        OkiSpacing.sm,
        OkiSpacing.lg,
        OkiSpacing.xxl,
      ),
      children: [
        if (stats != null) ...[
          const OkiSectionHeader('Пользователь'),
          OkiCard(
            onTap: onOpenUser,
            padding: const EdgeInsets.all(OkiSpacing.md),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Баланс',
                        style: context.texts.bodySmall?.copyWith(color: c.muted),
                      ),
                    ),
                    Text(formatMoney(stats.balance), style: context.texts.titleMedium),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: OkiSpacing.sm,
                  runSpacing: OkiSpacing.sm,
                  children: [
                    _MiniStat(label: 'Объявления', value: '${stats.listings}'),
                    _MiniStat(label: 'Обращения', value: '${stats.tickets}'),
                    _MiniStat(label: 'Покупки', value: '${stats.purchases}'),
                    _MiniStat(label: 'Продажи', value: '${stats.sales}'),
                    _MiniStat(label: 'Жалобы', value: '${stats.complaints}'),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      'Открыть профиль пользователя',
                      style: context.texts.labelMedium?.copyWith(color: c.primary),
                    ),
                    const Spacer(),
                    Icon(Icons.chevron_right_rounded, size: 18, color: c.primary),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (bundle.listing != null) ...[
          const OkiSectionHeader('Объявление'),
          OkiCard(
            onTap: () => onOpenListing(bundle.listing!.id),
            padding: const EdgeInsets.all(OkiSpacing.md),
            child: Row(
              children: [
                Icon(Icons.sell_outlined, color: c.primary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(bundle.listing!.title, style: context.texts.titleSmall),
                      Text(
                        '${formatMoney(bundle.listing!.price)} · ${Labels.listingOf(bundle.listing!.status)}',
                        style: context.texts.bodySmall?.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 18, color: c.muted),
              ],
            ),
          ),
        ],
        OkiSectionHeader(
          'Запросы администратору (${bundle.adminRequests.length})',
          actionLabel: 'Создать',
          onAction: onCreateRequest,
        ),
        if (bundle.adminRequests.isEmpty)
          Text(
            'Запросов нет',
            style: context.texts.bodySmall?.copyWith(color: c.muted),
          )
        else
          for (final request in bundle.adminRequests) ...[
            OkiCard(
              onTap: () => onOpenRequest(request.id),
              padding: const EdgeInsets.all(OkiSpacing.md),
              margin: const EdgeInsets.only(bottom: OkiSpacing.sm),
              child: Row(
                children: [
                  Icon(Icons.gavel_rounded, size: 16, color: c.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          Labels.action(request.actionType),
                          style: context.texts.labelLarge,
                        ),
                        Text(
                          request.reason,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.texts.bodySmall?.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  OkiStatusChip(
                    request.status,
                    kind: OkiStatusKind.adminRequest,
                    dense: true,
                  ),
                ],
              ),
            ),
          ],
        const OkiSectionHeader('История действий'),
        if (bundle.history.isEmpty)
          Text(
            'Изменений ещё не было',
            style: context.texts.bodySmall?.copyWith(color: c.muted),
          )
        else
          for (final entry in bundle.history)
            Padding(
              padding: const EdgeInsets.only(bottom: OkiSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: OkiSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                historyLabel(entry.action),
                                style: context.texts.labelLarge,
                              ),
                            ),
                            Text(
                              formatDateTime(entry.createdAt),
                              style: context.texts.labelSmall?.copyWith(color: c.muted),
                            ),
                          ],
                        ),
                        if (entry.actorName != null)
                          Text(
                            '${entry.actorName} · ${Labels.roleOf(entry.actorRole ?? '')}',
                            style: context.texts.bodySmall?.copyWith(color: c.muted),
                          ),
                        if (historySummary(entry.details).isNotEmpty)
                          Text(
                            historySummary(entry.details),
                            style: context.texts.bodySmall,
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

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.surfaceLow,
        borderRadius: BorderRadius.circular(OkiRadii.sm),
      ),
      child: Text(
        '$label: $value',
        style: context.texts.labelSmall?.copyWith(color: c.muted),
      ),
    );
  }
}
