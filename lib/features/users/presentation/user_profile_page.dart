import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/routing/route_paths.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_chips.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_fields.dart';
import '../../../core/widgets/oki_image.dart';
import '../../../core/widgets/oki_sheet.dart';
import '../../listings/presentation/widgets/listing_tile.dart';
import '../../payments/presentation/widgets/payment_tile.dart';
import '../../tickets/presentation/widgets/ticket_tile.dart';
import '../data/user_models.dart';
import '../data/users_providers.dart';
import 'widgets/user_admin_sheets.dart';

class UserProfilePage extends ConsumerStatefulWidget {
  const UserProfilePage({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends ConsumerState<UserProfilePage> {
  int _tab = 0;

  Future<void> _toggleBlock(UserProfile user) async {
    final repo = ref.read(usersRepositoryProvider);
    try {
      if (user.isBlocked) {
        final ok = await showOkiConfirm(
          context,
          title: 'Разблокировать пользователя?',
          message: '${user.name} сможет снова войти в аккаунт.',
          confirmLabel: 'Разблокировать',
        );
        if (!ok) return;
        await repo.setBlocked(user.id, blocked: false);
      } else {
        final reason = await showOkiPrompt(
          context,
          title: 'Заблокировать пользователя',
          hint: 'Причина блокировки',
          helper: 'Пользователь увидит причину в уведомлении.',
          required: true,
          confirmLabel: 'Заблокировать',
        );
        if (reason == null) return;
        await repo.setBlocked(user.id, blocked: true, reason: reason);
      }
      ref.invalidate(userOverviewProvider(widget.userId));
      if (mounted) showOkiToast(context, user.isBlocked ? 'Пользователь разблокирован' : 'Пользователь заблокирован');
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    }
  }

  Future<void> _adjustBalance(UserProfile user) async {
    final change = await showOkiSheet<BalanceChange>(
      context,
      (_) => UserBalanceSheet(user: user),
    );
    if (change == null || !mounted) return;
    final confirmed = await showOkiConfirm(
      context,
      title: 'Подтвердите операцию',
      message:
          '${change.direction == 'topup' ? 'Начислить' : 'Списать'} ${formatMoney(change.amount)} '
          'пользователю ${user.name.isEmpty ? user.email : user.name}?',
      confirmLabel: 'Выполнить',
      destructive: change.direction == 'withdrawal',
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(usersRepositoryProvider).adjustBalance(
            user.id,
            amount: change.amount,
            direction: change.direction,
            comment: change.comment,
          );
      ref.invalidate(userOverviewProvider(widget.userId));
      ref.invalidate(userFinanceProvider(widget.userId));
      if (mounted) showOkiToast(context, 'Баланс обновлён');
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    }
  }

  Future<void> _editUser(UserProfile user) async {
    final edit = await showOkiSheet<UserEdit>(
      context,
      (_) => UserEditSheet(user: user),
    );
    if (edit == null || edit.isEmpty || !mounted) return;
    try {
      await ref.read(usersRepositoryProvider).updateUser(
            user.id,
            name: edit.name,
            email: edit.email,
            phone: edit.phone,
            businessName: edit.businessName,
          );
      ref.invalidate(userOverviewProvider(widget.userId));
      if (mounted) showOkiToast(context, 'Профиль обновлён');
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final overview = ref.watch(userOverviewProvider(widget.userId));
    final permissions = ref.watch(permissionCheckerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль пользователя'),
        actions: [
          IconButton(
            tooltip: 'Обновить',
            onPressed: () => ref.invalidate(userOverviewProvider(widget.userId)),
            icon: const Icon(Icons.refresh_rounded),
          ),
          if (permissions('users.message'))
            IconButton(
              tooltip: 'Написать пользователю',
              onPressed: () => context.push('${Routes.ticketNew}?userId=${widget.userId}'),
              icon: const Icon(Icons.chat_bubble_outline_rounded),
            ),
          if (permissions('users.ban'))
            IconButton(
              tooltip: overview.value?.user.isBlocked == true ? 'Разблокировать' : 'Заблокировать',
              onPressed: overview.value == null ? null : () => _toggleBlock(overview.value!.user),
              icon: Icon(
                overview.value?.user.isBlocked == true
                    ? Icons.lock_open_rounded
                    : Icons.block_rounded,
              ),
            ),
          if (permissions('payments.manual') || permissions('users.manage'))
            PopupMenuButton<String>(
              tooltip: 'Действия',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) {
                final user = overview.value?.user;
                if (user == null) return;
                if (value == 'balance') _adjustBalance(user);
                if (value == 'edit') _editUser(user);
              },
              itemBuilder: (_) => [
                if (permissions('payments.manual'))
                  const PopupMenuItem(
                    value: 'balance',
                    child: Row(
                      children: [
                        Icon(Icons.account_balance_wallet_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Изменить баланс'),
                      ],
                    ),
                  ),
                if (permissions('users.manage'))
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Изменить профиль'),
                      ],
                    ),
                  ),
              ],
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: overview.when(
        loading: () => const OkiLoading(message: 'Загружаем профиль…'),
        error: (error, _) => OkiErrorView(
          message: errorMessage(error),
          onRetry: () => ref.invalidate(userOverviewProvider(widget.userId)),
        ),
        data: (data) => Column(
          children: [
            _UserHeader(overview: data),
            OkiFilterRow(
              children: [
                for (final item in const [
                  (0, 'Обзор'),
                  (1, 'Финансы'),
                  (2, 'Обращения'),
                  (3, 'Объявления'),
                  (4, 'Действия'),
                ])
                  OkiFilterChip(
                    label: item.$2,
                    selected: _tab == item.$1,
                    onTap: () => setState(() => _tab = item.$1),
                  ),
              ],
            ),
            const SizedBox(height: OkiSpacing.sm),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  _OverviewTab(
                    overview: data,
                    onOpenTicket: (id) => context.push(Routes.ticket(id)),
                    onOpenListing: (id) => context.push(Routes.listing(id)),
                    onOpenRequest: (id) => context.push(Routes.adminRequest(id)),
                  ),
                  _FinanceTab(userId: widget.userId),
                  _TicketsTab(userId: widget.userId),
                  _ListingsTab(userId: widget.userId),
                  _ActionsTab(entries: data.staffActions),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserHeader extends StatelessWidget {
  const _UserHeader({required this.overview});

  final UserOverview overview;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final user = overview.user;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OkiSpacing.lg,
        OkiSpacing.sm,
        OkiSpacing.lg,
        OkiSpacing.md,
      ),
      child: OkiCard(
        padding: const EdgeInsets.all(OkiSpacing.md),
        child: Column(
          children: [
            Row(
              children: [
                OkiAvatar(imageUrl: user.avatar, name: user.name, size: 48),
                const SizedBox(width: OkiSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              user.name.isEmpty ? user.email : user.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.texts.titleMedium,
                            ),
                          ),
                          const SizedBox(width: 6),
                          OkiStatusChip(
                            user.role,
                            label: Labels.roleOf(user.role),
                            kind: OkiStatusKind.generic,
                            dense: true,
                          ),
                          if (user.isBlocked) ...[
                            const SizedBox(width: 4),
                            OkiChip(
                              label: 'Заблокирован',
                              foreground: c.error,
                              background: c.errorBg,
                              dense: true,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${user.email}${user.phone != null ? ' · ${user.phone}' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.bodySmall?.copyWith(color: c.muted),
                      ),
                      Text(
                        'ID ${user.id} · с ${formatDate(user.createdAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.labelSmall?.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: OkiSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _BalanceChip(
                    label: 'Баланс',
                    value: formatMoney(user.balance),
                    accent: c.primary,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _BalanceChip(
                    label: 'В холде',
                    value: formatMoney(user.heldAmount),
                    accent: c.warning,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _BalanceChip(
                    label: 'Бонусы',
                    value: formatMoney(user.bonusBalance),
                    accent: c.info,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceChip extends StatelessWidget {
  const _BalanceChip({required this.label, required this.value, required this.accent});

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: c.surfaceLow,
        borderRadius: BorderRadius.circular(OkiRadii.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.texts.labelSmall?.copyWith(color: c.muted, fontSize: 9.5)),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.texts.labelLarge?.copyWith(color: accent, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.overview,
    required this.onOpenTicket,
    required this.onOpenListing,
    required this.onOpenRequest,
  });

  final UserOverview overview;
  final ValueChanged<String> onOpenTicket;
  final ValueChanged<String> onOpenListing;
  final ValueChanged<String> onOpenRequest;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final counts = overview.counts;
    return ListView(
      padding: const EdgeInsets.fromLTRB(OkiSpacing.lg, 0, OkiSpacing.lg, OkiSpacing.xxl),
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth - OkiSpacing.sm) / 2;
            final metrics = [
              ('Объявления', '${counts.listingsTotal}', Icons.sell_outlined),
              ('Обращения', '${counts.ticketsTotal}', Icons.support_agent_rounded),
              ('Покупки', '${counts.purchases}', Icons.shopping_bag_outlined),
              ('Продажи', '${counts.sales}', Icons.storefront_outlined),
              ('Отзывы', '${counts.reviewsReceived}', Icons.star_outline_rounded),
              ('Жалобы', '${counts.complaintsOpen}', Icons.report_outlined),
              ('Активные сессии', '${counts.activeSessions}', Icons.devices_rounded),
              ('Платежи', formatMoney(counts.paymentsTotal, compact: true), Icons.payments_outlined),
            ];
            return Wrap(
              spacing: OkiSpacing.sm,
              runSpacing: OkiSpacing.sm,
              children: [
                for (final metric in metrics)
                  SizedBox(
                    width: width,
                    child: OkiMetric(
                      label: metric.$1,
                      value: metric.$2,
                      icon: metric.$3,
                    ),
                  ),
              ],
            );
          },
        ),
        if (overview.companies.isNotEmpty) ...[
          const OkiSectionHeader('Магазины и компании'),
          for (final company in overview.companies)
            OkiCard(
              margin: const EdgeInsets.only(bottom: OkiSpacing.sm),
              padding: const EdgeInsets.all(OkiSpacing.md),
              child: Row(
                children: [
                  Icon(Icons.storefront_outlined, size: 18, color: c.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(company.name, style: context.texts.titleSmall),
                        Text(
                          '${company.slug} · ${company.isActive ? 'активен' : 'отключён'}${company.isVerified ? ' · проверен' : ''}',
                          style: context.texts.bodySmall?.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  OkiStatusChip(
                    company.status,
                    kind: OkiStatusKind.generic,
                    dense: true,
                  ),
                ],
              ),
            ),
        ],
        const OkiSectionHeader('Последние платежи'),
        if (overview.recentPayments.isEmpty)
          _muted(context, 'Платежей нет')
        else
          for (final payment in overview.recentPayments)
            Padding(
              padding: const EdgeInsets.only(bottom: OkiSpacing.sm),
              child: PaymentTile(payment: payment, showUser: false),
            ),
        const OkiSectionHeader('Обращения'),
        if (overview.recentTickets.isEmpty)
          _muted(context, 'Обращений нет')
        else
          for (final ticket in overview.recentTickets)
            OkiCard(
              margin: const EdgeInsets.only(bottom: OkiSpacing.sm),
              padding: const EdgeInsets.all(OkiSpacing.md),
              onTap: () => onOpenTicket(ticket.id),
              child: Row(
                children: [
                  Icon(Icons.support_agent_rounded, size: 16, color: c.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${ticket.number} · ${ticket.subject}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.texts.labelLarge,
                        ),
                        Text(
                          '${formatDateTime(ticket.createdAt)}${ticket.operatorName != null ? ' · ${ticket.operatorName}' : ''}',
                          style: context.texts.bodySmall?.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                  OkiStatusChip(ticket.status, kind: OkiStatusKind.ticket, dense: true),
                ],
              ),
            ),
        if (overview.recentListings.isNotEmpty) ...[
          const OkiSectionHeader('Объявления'),
          for (final listing in overview.recentListings)
            Padding(
              padding: const EdgeInsets.only(bottom: OkiSpacing.sm),
              child: ListingTile(
                id: listing.id,
                title: listing.title,
                status: listing.status,
                price: listing.price,
                cover: listing.cover,
                city: listing.city,
                views: listing.viewsCount,
                createdAt: listing.createdAt,
                onTap: () => onOpenListing(listing.id),
              ),
            ),
        ],
        if (overview.recentAdminRequests.isNotEmpty) ...[
          const OkiSectionHeader('Запросы администратору'),
          for (final request in overview.recentAdminRequests)
            OkiCard(
              margin: const EdgeInsets.only(bottom: OkiSpacing.sm),
              padding: const EdgeInsets.all(OkiSpacing.md),
              onTap: () => onOpenRequest(request.id),
              child: Row(
                children: [
                  Icon(Icons.gavel_rounded, size: 16, color: c.warning),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${Labels.action(request.actionType)} · ${request.reason}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.labelLarge,
                    ),
                  ),
                  OkiStatusChip(request.status, kind: OkiStatusKind.adminRequest, dense: true),
                ],
              ),
            ),
        ],
      ],
    );
  }

  Widget _muted(BuildContext context, String text) =>
      Text(text, style: context.texts.bodySmall?.copyWith(color: context.oki.muted));
}

class _FinanceTab extends ConsumerWidget {
  const _FinanceTab({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finance = ref.watch(userFinanceProvider(userId));
    final c = context.oki;
    return finance.when(
      loading: () => const OkiLoading(),
      error: (error, _) => OkiErrorView(
        message: errorMessage(error),
        onRetry: () => ref.invalidate(userFinanceProvider(userId)),
      ),
      data: (data) => ListView(
        padding: const EdgeInsets.fromLTRB(OkiSpacing.lg, 0, OkiSpacing.lg, OkiSpacing.xxl),
        children: [
          OkiCard(
            padding: const EdgeInsets.all(OkiSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: _BalanceChip(
                    label: 'Баланс',
                    value: formatMoney(data.user.balance),
                    accent: c.primary,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _BalanceChip(
                    label: 'В холде',
                    value: formatMoney(data.user.heldAmount),
                    accent: c.warning,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _BalanceChip(
                    label: 'Бонусы',
                    value: formatMoney(data.user.bonusBalance),
                    accent: c.info,
                  ),
                ),
              ],
            ),
          ),
          const OkiSectionHeader('История платежей'),
          if (data.payments.isEmpty)
            Text('Платежей нет', style: context.texts.bodySmall?.copyWith(color: c.muted))
          else
            for (final payment in data.payments)
              Padding(
                padding: const EdgeInsets.only(bottom: OkiSpacing.sm),
                child: PaymentTile(payment: payment, showUser: false),
              ),
          const OkiSectionHeader('Операции по балансу'),
          if (data.ledger.isEmpty)
            Text('Операций нет', style: context.texts.bodySmall?.copyWith(color: c.muted))
          else
            OkiCard(
              padding: const EdgeInsets.symmetric(horizontal: OkiSpacing.md, vertical: 4),
              child: Column(
                children: [
                  for (final entry in data.ledger)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        entry.type == 'topup' || entry.type == 'earning'
                            ? Icons.add_circle_outline_rounded
                            : Icons.remove_circle_outline_rounded,
                        size: 17,
                        color: entry.type == 'topup' || entry.type == 'earning'
                            ? c.success
                            : c.error,
                      ),
                      title: Text(
                        '${entry.type} · ${formatMoney(entry.amount)}',
                        style: context.texts.labelMedium,
                      ),
                      subtitle: Text(
                        '${entry.comment ?? ''}${entry.reference != null ? ' · ${entry.reference}' : ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Text(
                        formatDate(entry.createdAt),
                        style: context.texts.labelSmall?.copyWith(color: c.muted),
                      ),
                    ),
                ],
              ),
            ),
          if (data.serviceOrders.isNotEmpty) ...[
            const OkiSectionHeader('Платные услуги'),
            for (final service in data.serviceOrders)
              OkiCard(
                margin: const EdgeInsets.only(bottom: OkiSpacing.sm),
                padding: const EdgeInsets.all(OkiSpacing.md),
                child: Row(
                  children: [
                    Icon(Icons.workspace_premium_outlined, size: 16, color: c.warning),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(service.serviceName ?? 'Услуга', style: context.texts.labelLarge),
                          Text(
                            [
                              if (service.listingTitle != null) service.listingTitle!,
                              'до ${formatDate(service.expiresAt)}',
                            ].join(' · '),
                            style: context.texts.bodySmall?.copyWith(color: c.muted),
                          ),
                        ],
                      ),
                    ),
                    OkiStatusChip(service.status, kind: OkiStatusKind.generic, dense: true),
                  ],
                ),
              ),
          ],
          if (data.promoRedemptions.isNotEmpty) ...[
            const OkiSectionHeader('Промокоды'),
            for (final promo in data.promoRedemptions)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.local_offer_outlined, size: 16, color: c.primary),
                title: Text('${promo.code ?? promo.campaignName ?? 'Промокод'} · ${formatMoney(promo.amount)}'),
                trailing: Text(
                  formatDate(promo.usedAt),
                  style: context.texts.labelSmall?.copyWith(color: c.muted),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _TicketsTab extends ConsumerWidget {
  const _TicketsTab({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tickets = ref.watch(userTicketsProvider(userId));
    return tickets.when(
      loading: () => const OkiLoading(),
      error: (error, _) => OkiErrorView(
        message: errorMessage(error),
        onRetry: () => ref.invalidate(userTicketsProvider(userId)),
      ),
      data: (items) => items.isEmpty
          ? const OkiEmptyState(title: 'Обращений нет', icon: Icons.support_agent_rounded)
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                OkiSpacing.lg,
                0,
                OkiSpacing.lg,
                OkiSpacing.xxl,
              ),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: OkiSpacing.sm),
              itemBuilder: (_, index) => TicketTile(
                ticket: items[index],
                onTap: () => context.push(Routes.ticket(items[index].id)),
              ),
            ),
    );
  }
}

class _ListingsTab extends ConsumerWidget {
  const _ListingsTab({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listings = ref.watch(userListingsProvider(userId));
    return listings.when(
      loading: () => const OkiLoading(),
      error: (error, _) => OkiErrorView(
        message: errorMessage(error),
        onRetry: () => ref.invalidate(userListingsProvider(userId)),
      ),
      data: (items) => items.isEmpty
          ? const OkiEmptyState(title: 'Объявлений нет', icon: Icons.sell_outlined)
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                OkiSpacing.lg,
                0,
                OkiSpacing.lg,
                OkiSpacing.xxl,
              ),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: OkiSpacing.sm),
              itemBuilder: (_, index) {
                final item = items[index];
                return ListingTile(
                  id: item.id,
                  title: item.title,
                  status: item.status,
                  price: item.price,
                  cover: item.cover,
                  city: item.city,
                  views: item.viewsCount,
                  createdAt: item.createdAt,
                  onTap: () => context.push(Routes.listing(item.id)),
                );
              },
            ),
    );
  }
}

class _ActionsTab extends StatelessWidget {
  const _ActionsTab({required this.entries});

  final List<StaffActionEntry> entries;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    if (entries.isEmpty) {
      return const OkiEmptyState(
        title: 'Действий не было',
        message: 'Здесь появятся действия сотрудников с этим аккаунтом',
        icon: Icons.history_rounded,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(OkiSpacing.lg, 0, OkiSpacing.lg, OkiSpacing.xxl),
      itemCount: entries.length,
      separatorBuilder: (_, _) => const SizedBox(height: OkiSpacing.sm),
      itemBuilder: (_, index) {
        final entry = entries[index];
        return OkiCard(
          padding: const EdgeInsets.all(OkiSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(entry.action, style: context.texts.labelLarge),
                  ),
                  Text(
                    formatDateTime(entry.createdAt),
                    style: context.texts.labelSmall?.copyWith(color: c.muted),
                  ),
                ],
              ),
              if (entry.actorName != null)
                Text(
                  entry.actorName!,
                  style: context.texts.bodySmall?.copyWith(color: c.muted),
                ),
              if (entry.details.isNotEmpty)
                Text(
                  entry.details.entries
                      .where((e) => e.value != null)
                      .map((e) => '${e.key}: ${e.value}')
                      .join(' · '),
                  style: context.texts.bodySmall,
                ),
            ],
          ),
        );
      },
    );
  }
}
