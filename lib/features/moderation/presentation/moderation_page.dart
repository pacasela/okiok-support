import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/labels.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_chips.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_fields.dart';
import '../../../core/widgets/oki_sheet.dart';
import '../data/moderation_models.dart';
import '../data/moderation_providers.dart';

class ModerationPage extends ConsumerStatefulWidget {
  const ModerationPage({super.key});

  @override
  ConsumerState<ModerationPage> createState() => _ModerationPageState();
}

class _ModerationPageState extends ConsumerState<ModerationPage> {
  int _tab = 0;
  String _status = 'open';
  bool _loading = true;
  Object? _error;
  List<Complaint> _complaints = const [];
  List<ReviewComplaint> _reviewComplaints = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(moderationRepositoryProvider);
      final complaints = await repo.complaints(status: _status);
      final reviews = await repo.reviewComplaints(
        status: _status == 'open' ? 'new' : '',
      );
      if (!mounted) return;
      setState(() {
        _complaints = complaints;
        _reviewComplaints = reviews;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  List<OkiActionItem> _actionsFor(Complaint complaint) {
    final common = [
      const OkiActionItem(
        value: 'dismiss',
        label: 'Отклонить жалобу',
        icon: Icons.close_rounded,
      ),
    ];
    return switch (complaint.targetType) {
      'user' => [
          ...common,
          const OkiActionItem(
            value: 'warn',
            label: 'Предупредить пользователя',
            icon: Icons.info_outline_rounded,
          ),
          const OkiActionItem(
            value: 'ban',
            label: 'Заблокировать пользователя',
            icon: Icons.block_rounded,
            destructive: true,
          ),
        ],
      'listing' || 'product' => [
          ...common,
          const OkiActionItem(
            value: 'block_listing',
            label: 'Заблокировать объявление',
            icon: Icons.visibility_off_outlined,
            destructive: true,
          ),
          const OkiActionItem(
            value: 'delete_listing',
            label: 'Удалить объявление',
            icon: Icons.delete_outline_rounded,
            destructive: true,
          ),
        ],
      'store' => [
          ...common,
          const OkiActionItem(
            value: 'block_store',
            label: 'Заблокировать магазин',
            icon: Icons.storefront_outlined,
            destructive: true,
          ),
        ],
      'message' => [
          ...common,
          const OkiActionItem(
            value: 'delete_message',
            label: 'Удалить сообщение',
            icon: Icons.delete_outline_rounded,
            destructive: true,
          ),
        ],
      'story' => [
          ...common,
          const OkiActionItem(
            value: 'hide_story',
            label: 'Скрыть сторис',
            icon: Icons.visibility_off_outlined,
            destructive: true,
          ),
        ],
      'review' => [
          ...common,
          const OkiActionItem(
            value: 'hide_review',
            label: 'Скрыть отзыв',
            icon: Icons.visibility_off_outlined,
          ),
          const OkiActionItem(
            value: 'block_review',
            label: 'Заблокировать отзыв',
            icon: Icons.block_rounded,
            destructive: true,
          ),
        ],
      _ => common,
    };
  }

  Future<void> _openComplaint(Complaint complaint) async {
    final canAct = ref.read(permissionCheckerProvider)('moderation.act');
    if (!canAct || complaint.status != 'open') {
      await showOkiSheet<void>(
        context,
        (sheetContext) => _ComplaintDetailsSheet(
          complaint: complaint,
          actions: const [],
          onAction: (_) {},
        ),
      );
      return;
    }
    final action = await showOkiSheet<String>(
      context,
      (sheetContext) => _ComplaintDetailsSheet(
        complaint: complaint,
        actions: _actionsFor(complaint),
        onAction: (value) => Navigator.of(sheetContext).pop(value),
      ),
    );
    if (action == null || !mounted) return;

    final comment = await showOkiPrompt(
      context,
      title: 'Комментарий модератора',
      hint: 'Что сделано и почему',
      required: ['ban', 'block_listing', 'delete_listing', 'block_store', 'delete_message', 'hide_story', 'block_review']
          .contains(action),
      confirmLabel: 'Применить',
    );
    if (comment == null || !mounted) return;
    try {
      await ref.read(moderationRepositoryProvider).resolveComplaint(
            complaint.id,
            action: action,
            comment: comment,
          );
      if (mounted) showOkiToast(context, 'Жалоба обработана');
      await _load();
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    }
  }

  Future<void> _openReviewComplaint(ReviewComplaint complaint) async {
    final canAct = ref.read(permissionCheckerProvider)('moderation.act');
    final decision = await showOkiActionSheet(
      context,
      title: 'Жалоба на отзыв',
      items: [
        if (canAct && ['new', 'reviewing'].contains(complaint.status)) ...[
          const OkiActionItem(value: 'keep', label: 'Оставить отзыв', icon: Icons.check_rounded),
          const OkiActionItem(
            value: 'hide',
            label: 'Скрыть отзыв',
            icon: Icons.visibility_off_outlined,
          ),
          const OkiActionItem(
            value: 'delete',
            label: 'Удалить отзыв',
            icon: Icons.delete_outline_rounded,
            destructive: true,
          ),
        ] else
          const OkiActionItem(value: 'none', label: 'Закрыть', icon: Icons.close_rounded),
      ],
    );
    if (decision == null || decision == 'none' || !mounted) return;
    try {
      await ref.read(moderationRepositoryProvider).resolveReviewComplaint(
            complaint.id,
            decision: decision,
          );
      if (mounted) showOkiToast(context, 'Решение сохранено');
      await _load();
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canView = ref.watch(permissionCheckerProvider)('moderation.view');
    if (!canView) {
      return Scaffold(
        appBar: AppBar(title: const Text('Модерация')),
        body: const OkiEmptyState(
          title: 'Нет доступа',
          message: 'Раздел доступен сотрудникам поддержки',
          icon: Icons.lock_outline_rounded,
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Модерация'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded)),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: OkiSpacing.lg),
            child: Row(
              children: [
                Expanded(
                  child: OkiFilterChip(
                    label: 'Жалобы на контент',
                    selected: _tab == 0,
                    onTap: () => setState(() => _tab = 0),
                  ),
                ),
                const SizedBox(width: OkiSpacing.sm),
                Expanded(
                  child: OkiFilterChip(
                    label: 'Жалобы на отзывы',
                    selected: _tab == 1,
                    onTap: () => setState(() => _tab = 1),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: OkiSpacing.sm),
          OkiFilterRow(
            children: [
              for (final option in const [('open', 'Открытые'), ('resolved', 'Обработанные'), ('', 'Все')])
                OkiFilterChip(
                  label: option.$2,
                  selected: _status == option.$1,
                  onTap: () {
                    setState(() => _status = option.$1);
                    _load();
                  },
                ),
            ],
          ),
          const SizedBox(height: OkiSpacing.sm),
          Expanded(
            child: _loading
                ? const OkiSkeletonList()
                : _error != null
                    ? OkiErrorView(message: errorMessage(_error!), onRetry: _load)
                    : _tab == 0
                        ? _complaintsList()
                        : _reviewComplaintsList(),
          ),
        ],
      ),
    );
  }

  Widget _complaintsList() {
    final c = context.oki;
    if (_complaints.isEmpty) {
      return const OkiEmptyState(title: 'Жалоб нет', icon: Icons.shield_outlined);
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        OkiSpacing.lg,
        0,
        OkiSpacing.lg,
        OkiSpacing.xxl,
      ),
      itemCount: _complaints.length,
      separatorBuilder: (_, _) => const SizedBox(height: OkiSpacing.sm),
      itemBuilder: (_, index) {
        final complaint = _complaints[index];
        return OkiCard(
          onTap: () => _openComplaint(complaint),
          padding: const EdgeInsets.all(OkiSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  OkiChip(
                    label: _targetTypeLabel(complaint.targetType),
                    foreground: c.primary,
                    background: c.circle,
                    dense: true,
                  ),
                  const Spacer(),
                  OkiStatusChip(
                    complaint.status,
                    kind: OkiStatusKind.complaint,
                    dense: true,
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                complaint.reason,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.texts.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                [
                  if (complaint.targetName != null) complaint.targetName!,
                  if (complaint.reporterName != null) 'от ${complaint.reporterName}',
                  formatDateTime(complaint.createdAt),
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.texts.bodySmall?.copyWith(color: c.muted),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _reviewComplaintsList() {
    final c = context.oki;
    if (_reviewComplaints.isEmpty) {
      return const OkiEmptyState(title: 'Жалоб на отзывы нет', icon: Icons.star_outline_rounded);
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        OkiSpacing.lg,
        0,
        OkiSpacing.lg,
        OkiSpacing.xxl,
      ),
      itemCount: _reviewComplaints.length,
      separatorBuilder: (_, _) => const SizedBox(height: OkiSpacing.sm),
      itemBuilder: (_, index) {
        final complaint = _reviewComplaints[index];
        return OkiCard(
          onTap: () => _openReviewComplaint(complaint),
          padding: const EdgeInsets.all(OkiSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.star_outline_rounded, size: 15, color: c.warning),
                  const SizedBox(width: 4),
                  Text(
                    complaint.targetName ?? 'Отзыв',
                    style: context.texts.labelLarge,
                  ),
                  const Spacer(),
                  OkiStatusChip(
                    complaint.status,
                    kind: OkiStatusKind.complaint,
                    dense: true,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                complaint.reason,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.texts.bodySmall,
              ),
              if (complaint.reviewComment != null)
                Text(
                  '«${complaint.reviewComment}»',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.bodySmall?.copyWith(
                    color: c.muted,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              const SizedBox(height: 3),
              Text(
                '${complaint.reporterName ?? ''} · ${formatDateTime(complaint.createdAt)}',
                style: context.texts.labelSmall?.copyWith(color: c.muted),
              ),
            ],
          ),
        );
      },
    );
  }

  String _targetTypeLabel(String? type) => switch (type) {
        'user' => 'Пользователь',
        'listing' || 'product' => 'Объявление',
        'store' => 'Магазин',
        'message' => 'Сообщение',
        'story' => 'Сторис',
        'review' => 'Отзыв',
        'conversation' => 'Обращение',
        _ => 'Контент',
      };
}

class _ComplaintDetailsSheet extends StatelessWidget {
  const _ComplaintDetailsSheet({
    required this.complaint,
    required this.actions,
    required this.onAction,
  });

  final Complaint complaint;
  final List<OkiActionItem> actions;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const OkiSheetHeader(title: 'Жалоба'),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              OkiCard(
                padding: const EdgeInsets.symmetric(horizontal: OkiSpacing.md),
                child: Column(
                  children: [
                    OkiDetailRow('Причина', complaint.reason),
                    OkiDetailRow('Тип цели', complaint.targetType ?? '—'),
                    OkiDetailRow('Цель', complaint.targetName ?? complaint.targetListingTitle ?? '—'),
                    OkiDetailRow('Автор жалобы', complaint.reporterName ?? complaint.reporterEmail ?? '—'),
                    OkiDetailRow('Статус', Labels.complaintOf(complaint.status)),
                    OkiDetailRow('Создана', formatDateTime(complaint.createdAt)),
                    if (complaint.moderatorComment != null)
                      OkiDetailRow('Решение', complaint.moderatorComment!),
                  ],
                ),
              ),
              if (complaint.reason.isNotEmpty) ...[
                const SizedBox(height: OkiSpacing.md),
                Text('Текст жалобы', style: context.texts.titleSmall),
                const SizedBox(height: 4),
                Text(complaint.reason, style: context.texts.bodyMedium),
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: OkiSpacing.lg),
                for (final action in actions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: action.destructive
                          ? FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: c.error,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => onAction(action.value),
                              icon: Icon(action.icon ?? Icons.bolt_rounded, size: 18),
                              label: Text(action.label),
                            )
                          : OutlinedButton.icon(
                              onPressed: () => onAction(action.value),
                              icon: Icon(action.icon ?? Icons.bolt_rounded, size: 18),
                              label: Text(action.label),
                            ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
