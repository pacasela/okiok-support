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
import '../../../core/widgets/oki_sheet.dart';
import '../data/admin_request_models.dart';
import '../data/admin_requests_providers.dart';

class AdminRequestDetailPage extends ConsumerStatefulWidget {
  const AdminRequestDetailPage({super.key, required this.requestId});

  final String requestId;

  @override
  ConsumerState<AdminRequestDetailPage> createState() => _AdminRequestDetailPageState();
}

class _AdminRequestDetailPageState extends ConsumerState<AdminRequestDetailPage> {
  AdminRequest? _request;
  bool _loading = true;
  bool _reviewing = false;
  Object? _error;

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
      final request =
          await ref.read(adminRequestsRepositoryProvider).detail(widget.requestId);
      if (!mounted) return;
      setState(() {
        _request = request;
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

  Future<void> _approve() async {
    final comment = await showOkiPrompt(
      context,
      title: 'Одобрить запрос',
      hint: 'Комментарий (необязательно)',
      confirmLabel: 'Одобрить и выполнить',
    );
    if (comment == null || !mounted) return;
    await _review(() => ref.read(adminRequestsRepositoryProvider).approve(
          widget.requestId,
          comment: comment,
        ));
  }

  Future<void> _reject() async {
    final comment = await showOkiPrompt(
      context,
      title: 'Отклонить запрос',
      hint: 'Причина отклонения (обязательно)',
      required: true,
      confirmLabel: 'Отклонить',
    );
    if (comment == null || !mounted) return;
    await _review(() => ref.read(adminRequestsRepositoryProvider).reject(
          widget.requestId,
          comment: comment,
        ));
  }

  Future<void> _review(Future<AdminRequest> Function() action) async {
    setState(() => _reviewing = true);
    try {
      await action();
      if (!mounted) return;
      showOkiToast(context, 'Запрос обработан');
      await _load();
      ref.invalidate(pendingAdminRequestsCountProvider);
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    } finally {
      if (mounted) setState(() => _reviewing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissions = ref.watch(permissionCheckerProvider);
    final request = _request;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Запрос администратору'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh_rounded)),
          const SizedBox(width: 4),
        ],
      ),
      body: _loading
          ? const OkiLoading()
          : _error != null
              ? OkiErrorView(message: errorMessage(_error!), onRetry: _load)
              : request == null
                  ? const SizedBox.shrink()
                  : _buildBody(request, permissions),
    );
  }

  Widget _buildBody(AdminRequest request, bool Function(String) permissions) {
    final c = context.oki;
    final canReview = permissions('admin_requests.review') && request.canReview;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(OkiSpacing.lg),
            children: [
              OkiCard(
                padding: const EdgeInsets.all(OkiSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            request.actionLabel,
                            style: context.texts.titleLarge,
                          ),
                        ),
                        OkiStatusChip(
                          request.status,
                          kind: OkiStatusKind.adminRequest,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (request.amount != null)
                      Text(
                        formatMoney(request.amount),
                        style: context.texts.headlineSmall?.copyWith(color: c.primary),
                      ),
                    const SizedBox(height: 6),
                    Text(request.reason, style: context.texts.bodyMedium),
                  ],
                ),
              ),
              const OkiSectionHeader('Данные запроса'),
              OkiCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: OkiSpacing.md,
                  vertical: OkiSpacing.xs,
                ),
                child: Column(
                  children: [
                    OkiDetailRow(
                      'Обращение',
                      request.ticketNumber,
                      trailing: IconButton(
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.open_in_new_rounded, size: 16),
                        onPressed: () => context.push(Routes.ticket(request.ticketId)),
                      ),
                    ),
                    if (request.ticketSubject != null)
                      OkiDetailRow('Тема', request.ticketSubject!),
                    if (request.targetUserId != null)
                      OkiDetailRow(
                        'Пользователь',
                        request.targetUserName ?? request.targetUserId!,
                        trailing: IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.person_outline_rounded, size: 17),
                          onPressed: () => context.push(Routes.user(request.targetUserId!)),
                        ),
                      ),
                    if (request.paymentId != null)
                      OkiDetailRow(
                        'Платёж',
                        '${formatMoney(request.paymentAmount)} · ${Labels.paymentOf(request.paymentStatus ?? '')}',
                        trailing: IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.receipt_long_outlined, size: 17),
                          onPressed: () => context.push(Routes.payment(request.paymentId!)),
                        ),
                      ),
                    if (request.direction != null)
                      OkiDetailRow(
                        'Направление',
                        request.direction == 'credit' ? 'Начисление' : 'Списание',
                      ),
                    OkiDetailRow('Инициатор', request.requesterName ?? request.requestedBy),
                    if (request.requesterRole != null)
                      OkiDetailRow('Роль', Labels.roleOf(request.requesterRole!)),
                    OkiDetailRow('Создан', formatDateTime(request.createdAt)),
                    OkiDetailRow('Рассмотрен', formatDateTime(request.reviewedAt)),
                    if (request.reviewerName != null)
                      OkiDetailRow('Рассмотрел', request.reviewerName!),
                    if (request.reviewComment != null)
                      OkiDetailRow('Комментарий', request.reviewComment!),
                    OkiDetailRow('Выполнен', formatDateTime(request.executedAt)),
                    OkiDetailRow('ID', request.id, monospace: true),
                  ],
                ),
              ),
              if (request.executionResult.isNotEmpty) ...[
                const OkiSectionHeader('Результат выполнения'),
                OkiCard(
                  padding: const EdgeInsets.all(OkiSpacing.md),
                  color: request.status == 'failed' ? c.errorBg : c.successBg,
                  borderColor: request.status == 'failed' ? c.error : c.success,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      OkiStatusChip(
                        request.status,
                        kind: OkiStatusKind.adminRequest,
                        dense: true,
                      ),
                      const SizedBox(height: 6),
                      for (final entry in request.executionResult.entries)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '${entry.key}: ${entry.value}',
                            style: context.texts.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: OkiSpacing.lg),
              if (!canReview)
                Text(
                  request.status == 'pending'
                      ? 'Ожидает решения администратора'
                      : 'Запрос уже обработан',
                  style: context.texts.bodySmall?.copyWith(color: c.muted),
                ),
            ],
          ),
        ),
        if (canReview)
          Container(
            decoration: BoxDecoration(
              color: c.surface,
              border: Border(top: BorderSide(color: c.outline.withValues(alpha: 0.4))),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(OkiSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: OkiButton(
                        label: 'Отклонить',
                        icon: Icons.close_rounded,
                        outlined: true,
                        onPressed: _reviewing ? null : _reject,
                      ),
                    ),
                    const SizedBox(width: OkiSpacing.md),
                    Expanded(
                      child: OkiButton(
                        label: 'Одобрить',
                        icon: Icons.check_rounded,
                        loading: _reviewing,
                        onPressed: _reviewing ? null : _approve,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
