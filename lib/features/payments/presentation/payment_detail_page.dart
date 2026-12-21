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
import '../data/payment_models.dart';
import '../data/payments_providers.dart';

class PaymentDetailPage extends ConsumerStatefulWidget {
  const PaymentDetailPage({super.key, required this.paymentId});

  final String paymentId;

  @override
  ConsumerState<PaymentDetailPage> createState() => _PaymentDetailPageState();
}

class _PaymentDetailPageState extends ConsumerState<PaymentDetailPage> {
  PaymentDetail? _detail;
  bool _loading = true;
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
      final detail =
          await ref.read(paymentsRepositoryProvider).detail(widget.paymentId);
      if (!mounted) return;
      setState(() {
        _detail = detail;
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

  Future<void> _refund() async {
    final ok = await showOkiConfirm(
      context,
      title: 'Вернуть платёж?',
      message: 'Средства будут списаны с баланса пользователя. Операция записывается в аудит.',
      confirmLabel: 'Вернуть',
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(paymentsRepositoryProvider).refund(widget.paymentId);
      if (mounted) showOkiToast(context, 'Платёж возвращён');
      await _load();
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissions = ref.watch(permissionCheckerProvider);
    final detail = _detail;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Платёж'),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _loading
          ? const OkiLoading()
          : _error != null
              ? OkiErrorView(message: errorMessage(_error!), onRetry: _load)
              : detail == null
                  ? const SizedBox.shrink()
                  : ListView(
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
                                      formatMoney(detail.payment.amount),
                                      style: context.texts.headlineMedium?.copyWith(
                                        color: context.oki.primary,
                                      ),
                                    ),
                                  ),
                                  OkiStatusChip(
                                    detail.payment.status,
                                    kind: OkiStatusKind.payment,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                detail.payment.description ?? detail.payment.type ?? 'Платёж',
                                style: context.texts.bodyMedium,
                              ),
                              const SizedBox(height: OkiSpacing.md),
                              OkiDetailRow('ID', detail.payment.id, monospace: true),
                              OkiDetailRow('Пользователь', detail.payment.userName ?? '—'),
                              OkiDetailRow('Email', detail.payment.userEmail ?? '—'),
                              if (detail.payment.userId.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: OutlinedButton.icon(
                                    onPressed: () => context.push(Routes.user(detail.payment.userId)),
                                    icon: const Icon(Icons.person_outline_rounded, size: 17),
                                    label: const Text('Открыть профиль'),
                                  ),
                                ),
                              const SizedBox(height: OkiSpacing.sm),
                              OkiDetailRow('Создан', formatDateTime(detail.payment.createdAt)),
                              OkiDetailRow('Оплачен', formatDateTime(detail.payment.paidAt)),
                              if (detail.payment.refundedAt != null)
                                OkiDetailRow('Возвращён', formatDateTime(detail.payment.refundedAt)),
                              if (detail.payment.externalId != null)
                                OkiDetailRow('Внешний ID', detail.payment.externalId!, monospace: true),
                            ],
                          ),
                        ),
                        if (permissions('payments.manual') && detail.payment.status == 'paid') ...[
                          const SizedBox(height: OkiSpacing.md),
                          OkiButton(
                            label: 'Вернуть платёж',
                            icon: Icons.undo_rounded,
                            danger: true,
                            onPressed: _refund,
                          ),
                        ],
                        if (detail.ledger.isNotEmpty) ...[
                          const OkiSectionHeader('Проводки'),
                          OkiCard(
                            padding: const EdgeInsets.symmetric(horizontal: OkiSpacing.md),
                            child: Column(
                              children: [
                                for (final entry in detail.ledger)
                                  ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    leading: Icon(
                                      entry.type == 'topup' || entry.type == 'earning'
                                          ? Icons.add_circle_outline_rounded
                                          : Icons.remove_circle_outline_rounded,
                                      size: 17,
                                      color: entry.type == 'topup' || entry.type == 'earning'
                                          ? context.oki.success
                                          : context.oki.error,
                                    ),
                                    title: Text('${entry.type} · ${formatMoney(entry.amount)}'),
                                    subtitle: Text(
                                      '${entry.comment ?? ''}${entry.reference != null ? ' · ${entry.reference}' : ''}',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    trailing: Text(
                                      formatDate(entry.createdAt),
                                      style: context.texts.labelSmall,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                        if (detail.adminRequests.isNotEmpty) ...[
                          const OkiSectionHeader('Связанные запросы администратору'),
                          for (final request in detail.adminRequests)
                            OkiCard(
                              margin: const EdgeInsets.only(bottom: OkiSpacing.sm),
                              padding: const EdgeInsets.all(OkiSpacing.md),
                              onTap: () => context.push(Routes.adminRequest('${request['id']}')),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.gavel_rounded,
                                    size: 16,
                                    color: context.oki.warning,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${Labels.action('${request['action_type']}')} · ${request['reason'] ?? ''}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.texts.labelMedium,
                                    ),
                                  ),
                                  OkiStatusChip(
                                    '${request['status']}',
                                    kind: OkiStatusKind.adminRequest,
                                    dense: true,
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
