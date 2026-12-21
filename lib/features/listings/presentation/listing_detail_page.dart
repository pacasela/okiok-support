import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/routing/route_paths.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/oki_button.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_chips.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_image.dart';
import '../../../core/widgets/oki_sheet.dart';
import '../data/listing_models.dart';
import '../data/listings_providers.dart';
import 'widgets/listing_edit_sheet.dart';

class ListingDetailPage extends ConsumerStatefulWidget {
  const ListingDetailPage({super.key, required this.listingId});

  final String listingId;

  @override
  ConsumerState<ListingDetailPage> createState() => _ListingDetailPageState();
}

class _ListingDetailPageState extends ConsumerState<ListingDetailPage> {
  int _imageIndex = 0;

  Future<void> _setStatus(String status, {bool requireReason = false}) async {
    var reason = '';
    if (requireReason) {
      final value = await showOkiPrompt(
        context,
        title: 'Причина изменения статуса',
        hint: 'Опишите причину для владельца объявления',
        required: true,
        confirmLabel: 'Применить',
      );
      if (value == null) return;
      reason = value;
    }
    try {
      await ref
          .read(listingsRepositoryProvider)
          .setStatus(widget.listingId, status: status, reason: reason);
      ref.invalidate(listingDetailProvider(widget.listingId));
      if (mounted) {
        showOkiToast(context, 'Статус объявления обновлён: ${Labels.listingOf(status)}');
      }
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    }
  }

  Future<void> _delete() async {
    final reason = await showOkiPrompt(
      context,
      title: 'Удалить объявление',
      hint: 'Укажите причину удаления',
      helper: 'Причина и уведомление об удалении сразу уйдут владельцу объявления.',
      required: true,
      confirmLabel: 'Удалить',
      destructive: true,
    );
    if (reason == null || !mounted) return;
    try {
      await ref.read(listingsRepositoryProvider).delete(widget.listingId, reason: reason);
      if (mounted) {
        showOkiToast(context, 'Объявление удалено, владелец уведомлён');
        context.pop();
      }
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    }
  }

  Widget _buildActionBar(
    ListingDetail listing,
    bool Function(String) permissions,
    OkiColors c,
  ) {
    final status = listing.status;
    final canDelete = permissions('listings.delete');
    final children = <Widget>[];

    void addButton(Widget button) {
      if (children.isNotEmpty) children.add(const SizedBox(width: OkiSpacing.sm));
      children.add(Expanded(child: button));
    }

    if (status == 'pending') {
      addButton(
        OkiButton(
          label: 'Одобрить',
          icon: Icons.check_rounded,
          onPressed: () => _setStatus('active'),
        ),
      );
      addButton(
        OkiButton(
          label: 'Отклонить',
          outlined: true,
          onPressed: () => _setStatus('rejected', requireReason: true),
        ),
      );
    } else if (status == 'active' || status == 'boosted') {
      children.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          decoration: BoxDecoration(
            color: c.successBg,
            borderRadius: BorderRadius.circular(OkiRadii.md),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle_rounded, size: 16, color: c.success),
              const SizedBox(width: 4),
              Text(
                'Активно',
                style: context.texts.labelMedium?.copyWith(
                  color: c.success,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      );
      addButton(
        OkiButton(
          label: 'Скрыть',
          outlined: true,
          onPressed: () => _setStatus('blocked', requireReason: true),
        ),
      );
      if (canDelete) {
        addButton(
          OkiButton(label: 'Удалить', danger: true, onPressed: _delete),
        );
      }
    } else if (status == 'blocked' || status == 'rejected') {
      addButton(
        OkiButton(
          label: 'Восстановить',
          icon: Icons.restore_rounded,
          onPressed: () => _setStatus('active'),
        ),
      );
      if (canDelete) {
        addButton(
          OkiButton(label: 'Удалить', danger: true, onPressed: _delete),
        );
      }
    } else {
      addButton(
        OkiButton(
          label: 'На модерацию',
          icon: Icons.fact_check_outlined,
          onPressed: () => _setStatus('pending'),
        ),
      );
      if (canDelete) {
        addButton(
          OkiButton(label: 'Удалить', danger: true, onPressed: _delete),
        );
      }
    }

    return Row(children: children);
  }

  Future<void> _edit() async {
    final listing = ref.read(listingDetailProvider(widget.listingId)).value;
    if (listing == null) return;
    final saved = await showOkiSheet<bool>(
      context,
      (_) => ListingEditSheet(listing: listing),
    );
    if (saved == true) {
      ref.invalidate(listingDetailProvider(widget.listingId));
      if (mounted) showOkiToast(context, 'Объявление обновлено');
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(listingDetailProvider(widget.listingId));
    final permissions = ref.watch(permissionCheckerProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Объявление'),
        actions: [
          if (permissions('listings.moderate'))
            IconButton(
              tooltip: 'Редактировать',
              onPressed: _edit,
              icon: const Icon(Icons.edit_outlined),
            ),
          IconButton(
            onPressed: () => ref.invalidate(listingDetailProvider(widget.listingId)),
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: detail.when(
        loading: () => const OkiLoading(message: 'Загружаем объявление…'),
        error: (error, _) => OkiErrorView(
          message: errorMessage(error),
          onRetry: () => ref.invalidate(listingDetailProvider(widget.listingId)),
        ),
        data: (data) => _buildBody(context, data, permissions),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ListingDetail listing,
    bool Function(String) permissions,
  ) {
    final c = context.oki;
    final canModerate = permissions('listings.moderate');
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: OkiSpacing.xxl),
            children: [
              if (listing.images.isNotEmpty)
                SizedBox(
                  height: 240,
                  child: Stack(
                    children: [
                      PageView.builder(
                        itemCount: listing.images.length,
                        onPageChanged: (index) => setState(() => _imageIndex = index),
                        itemBuilder: (_, index) => OkiImage(
                          listing.images[index],
                          width: double.infinity,
                          height: 240,
                        ),
                      ),
                      if (listing.images.length > 1)
                        Positioned(
                          bottom: 8,
                          left: 0,
                          right: 0,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i < listing.images.length; i++)
                                Container(
                                  width: i == _imageIndex ? 16 : 6,
                                  height: 6,
                                  margin: const EdgeInsets.symmetric(horizontal: 2),
                                  decoration: BoxDecoration(
                                    color: i == _imageIndex ? Colors.white : Colors.white54,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                )
              else
                Container(
                  height: 120,
                  color: c.surfaceContainer,
                  child: Icon(Icons.image_outlined, size: 34, color: c.muted),
                ),
              Padding(
                padding: const EdgeInsets.all(OkiSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            listing.title,
                            style: context.texts.headlineSmall,
                          ),
                        ),
                        OkiStatusChip(listing.status, kind: OkiStatusKind.listing),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatMoney(listing.price),
                      style: context.texts.titleLarge?.copyWith(color: c.primary),
                    ),
                    const SizedBox(height: OkiSpacing.sm),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (listing.isFeatured)
                          OkiChip(label: 'VIP', foreground: c.warning, background: c.warningBg),
                        if (listing.isUrgent)
                          OkiChip(label: 'Срочно', foreground: c.error, background: c.errorBg),
                        if (listing.isHighlighted)
                          OkiChip(label: 'Выделено', foreground: c.info, background: c.infoBg),
                        OkiChip(
                          label: listing.type == 'auction' ? 'Аукцион' : 'Обычное',
                          foreground: c.muted,
                          background: c.surfaceContainer,
                        ),
                      ],
                    ),
                    const SizedBox(height: OkiSpacing.md),
                    OkiCard(
                      padding: const EdgeInsets.all(OkiSpacing.md),
                      child: Row(
                        children: [
                          OkiAvatar(name: listing.userName, size: 38),
                          const SizedBox(width: OkiSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        listing.userName ?? 'Владелец',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.texts.titleSmall,
                                      ),
                                    ),
                                    if (listing.userBlocked) ...[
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
                                Text(
                                  listing.userEmail ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.texts.bodySmall?.copyWith(color: c.muted),
                                ),
                              ],
                            ),
                          ),
                          if (listing.userId != null)
                            IconButton(
                              tooltip: 'Профиль пользователя',
                              onPressed: () => context.push(Routes.user(listing.userId!)),
                              icon: const Icon(Icons.chevron_right_rounded),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: OkiSpacing.md),
                    OkiCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: OkiSpacing.md,
                        vertical: OkiSpacing.xs,
                      ),
                      child: Column(
                        children: [
                          OkiDetailRow('Категория', listing.categoryName ?? '—'),
                          OkiDetailRow('Город', listing.city ?? '—'),
                          if (listing.district != null) OkiDetailRow('Район', listing.district!),
                          OkiDetailRow('Просмотры', '${listing.viewsCount}'),
                          OkiDetailRow('Создано', formatDateTime(listing.createdAt)),
                          OkiDetailRow('Обновлено', formatDateTime(listing.updatedAt)),
                          if (listing.condition != null)
                            OkiDetailRow('Состояние', listing.condition!),
                          if (listing.companyName != null)
                            OkiDetailRow('Магазин', listing.companyName!),
                          OkiDetailRow('ID', listing.id, monospace: true),
                        ],
                      ),
                    ),
                    if (listing.description.isNotEmpty) ...[
                      const SizedBox(height: OkiSpacing.md),
                      Text('Описание', style: context.texts.titleSmall),
                      const SizedBox(height: 4),
                      Text(listing.description, style: context.texts.bodyMedium),
                    ],
                    if (listing.moderationEvents.isNotEmpty) ...[
                      const OkiSectionHeader('История модерации'),
                      for (final event in listing.moderationEvents)
                        Padding(
                          padding: const EdgeInsets.only(bottom: OkiSpacing.sm),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                margin: const EdgeInsets.only(top: 5),
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: c.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${Labels.listingOf(event.fromStatus ?? '')} → ${Labels.listingOf(event.toStatus ?? '')}',
                                      style: context.texts.labelMedium,
                                    ),
                                    Text(
                                      '${formatDateTime(event.createdAt)}${event.actorName != null ? ' · ${event.actorName}' : ''}',
                                      style: context.texts.bodySmall?.copyWith(color: c.muted),
                                    ),
                                    if (event.reason != null && event.reason!.isNotEmpty)
                                      Text(event.reason!, style: context.texts.bodySmall),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    if (listing.complaints.isNotEmpty) ...[
                      const OkiSectionHeader('Жалобы'),
                      for (final complaint in listing.complaints)
                        OkiCard(
                          margin: const EdgeInsets.only(bottom: OkiSpacing.sm),
                          padding: const EdgeInsets.all(OkiSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      complaint.reason,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.texts.labelMedium,
                                    ),
                                  ),
                                  OkiStatusChip(
                                    complaint.status,
                                    kind: OkiStatusKind.complaint,
                                    dense: true,
                                  ),
                                ],
                              ),
                              Text(
                                formatDateTime(complaint.createdAt),
                                style: context.texts.bodySmall?.copyWith(color: c.muted),
                              ),
                              if (complaint.moderatorComment != null)
                                Text(
                                  'Решение: ${complaint.moderatorComment}',
                                  style: context.texts.bodySmall,
                                ),
                            ],
                          ),
                        ),
                    ],
                    if (listing.serviceOrders.isNotEmpty) ...[
                      const OkiSectionHeader('Платные услуги'),
                      for (final service in listing.serviceOrders)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            Icons.workspace_premium_outlined,
                            size: 17,
                            color: c.warning,
                          ),
                          title: Text(service.serviceName ?? 'Услуга'),
                          subtitle: Text('до ${formatDate(service.expiresAt)}'),
                          trailing: OkiStatusChip(
                            service.status,
                            kind: OkiStatusKind.generic,
                            dense: true,
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (canModerate)
          Container(
            decoration: BoxDecoration(
              color: c.surface,
              border: Border(top: BorderSide(color: c.outline.withValues(alpha: 0.4))),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(OkiSpacing.sm),
                child: _buildActionBar(listing, permissions, c),
              ),
            ),
          ),
      ],
    );
  }
}
