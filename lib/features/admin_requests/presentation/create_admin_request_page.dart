import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/oki_button.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_fields.dart';
import '../../tickets/data/ticket_models.dart';
import '../../tickets/data/tickets_providers.dart';
import '../../users/data/user_models.dart';
import '../../users/presentation/widgets/user_picker.dart';
import '../data/admin_requests_providers.dart';

class CreateAdminRequestPage extends ConsumerStatefulWidget {
  const CreateAdminRequestPage({super.key});

  @override
  ConsumerState<CreateAdminRequestPage> createState() => _CreateAdminRequestPageState();
}

class _CreateAdminRequestPageState extends ConsumerState<CreateAdminRequestPage> {
  final _reason = TextEditingController();
  final _amount = TextEditingController();
  final _paymentId = TextEditingController();

  String _action = 'refund_payment';
  UserSearchResult? _targetUser;
  String? _ticketId;
  String? _initialUserId;
  Ticket? _ticket;
  final String _idempotencyKey = _newKey();
  bool _saving = false;
  bool _routeRead = false;

  static String _newKey() =>
      '${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routeRead) return;
    _routeRead = true;
    final params = GoRouterState.of(context).uri.queryParameters;
    _ticketId = params['ticketId'];
    _initialUserId = params['userId'];
    _paymentId.text = params['paymentId'] ?? '';
    if (_ticketId != null) _loadTicket(_ticketId!);
  }

  Future<void> _loadTicket(String id) async {
    try {
      final bundle = await ref.read(ticketsRepositoryProvider).detail(id);
      if (mounted) setState(() => _ticket = bundle.ticket);
    } catch (_) {
      // The request can still be created; the server revalidates the ticket.
    }
  }

  @override
  void dispose() {
    _reason.dispose();
    _amount.dispose();
    _paymentId.dispose();
    super.dispose();
  }

  bool get _needsPayment => ['refund_payment', 'payment_status_change'].contains(_action);
  bool get _needsUser => ['balance_credit', 'balance_debit', 'unblock_account'].contains(_action);
  bool get _needsAmount => ['balance_credit', 'balance_debit'].contains(_action);

  Future<void> _submit() async {
    if (_ticketId == null) {
      showOkiToast(context, 'Запрос должен быть привязан к обращению', error: true);
      return;
    }
    if (_reason.text.trim().length < 5) {
      showOkiToast(context, 'Опишите причину (минимум 5 символов)', error: true);
      return;
    }
    if (_needsPayment && _paymentId.text.trim().isEmpty) {
      showOkiToast(context, 'Укажите ID платежа', error: true);
      return;
    }
    if (_needsUser && _targetUser == null) {
      showOkiToast(context, 'Выберите пользователя', error: true);
      return;
    }
    final amount = _needsAmount ? double.tryParse(_amount.text.replaceAll(',', '.')) : null;
    if (_needsAmount && (amount == null || amount <= 0)) {
      showOkiToast(context, 'Укажите корректную сумму', error: true);
      return;
    }

    setState(() => _saving = true);
    try {
      final request = await ref.read(adminRequestsRepositoryProvider).create(
            ticketId: _ticketId!,
            actionType: _action,
            reason: _reason.text.trim(),
            targetUserId: _needsUser ? _targetUser?.id : null,
            paymentId: _needsPayment ? _paymentId.text.trim() : null,
            amount: amount,
            params: {
              if (_action == 'payment_status_change') 'new_status': 'refunded',
            },
            idempotencyKey: _idempotencyKey,
          );
      if (!mounted) return;
      context.pushReplacement(Routes.adminRequest(request.id));
    } catch (error) {
      if (mounted) {
        showOkiToast(context, errorMessage(error), error: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Scaffold(
      appBar: AppBar(title: const Text('Запрос администратору')),
      body: ListView(
        padding: const EdgeInsets.all(OkiSpacing.lg),
        children: [
          if (_ticket != null)
            OkiCard(
              padding: const EdgeInsets.all(OkiSpacing.md),
              child: Row(
                children: [
                  Icon(Icons.confirmation_number_outlined, size: 18, color: c.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_ticket!.number, style: context.texts.labelLarge),
                        Text(
                          _ticket!.subject,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.texts.bodySmall?.copyWith(color: c.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else if (_ticketId == null)
            OkiCard(
              padding: const EdgeInsets.all(OkiSpacing.md),
              color: c.warningBg,
              borderColor: c.warning,
              child: Text(
                'Запрос создаётся из карточки обращения: откройте тикет и выберите «Запрос администратору».',
                style: context.texts.bodySmall?.copyWith(color: c.warning),
              ),
            ),
          const SizedBox(height: OkiSpacing.lg),
          OkiLabeledField(
            label: 'Тип действия',
            child: DropdownButtonFormField<String>(
              initialValue: _action,
              isExpanded: true,
              items: const [
                DropdownMenuItem(value: 'refund_payment', child: Text('Возврат платежа')),
                DropdownMenuItem(
                  value: 'payment_status_change',
                  child: Text('Изменить статус платежа (возврат)'),
                ),
                DropdownMenuItem(value: 'balance_credit', child: Text('Начислить на баланс')),
                DropdownMenuItem(value: 'balance_debit', child: Text('Списать с баланса')),
                DropdownMenuItem(value: 'unblock_account', child: Text('Разблокировать аккаунт')),
                DropdownMenuItem(value: 'other', child: Text('Другое действие')),
              ],
              onChanged: (value) => setState(() => _action = value ?? 'refund_payment'),
            ),
          ),
          const SizedBox(height: OkiSpacing.md),
          if (_needsPayment) ...[
            OkiLabeledField(
              label: 'ID платежа',
              hint: 'Идентификатор из карточки платежа',
              child: TextField(
                controller: _paymentId,
                decoration: const InputDecoration(
                  hintText: 'Например, 3f2a9c1b-…',
                  prefixIcon: Icon(Icons.receipt_long_outlined),
                ),
              ),
            ),
            const SizedBox(height: OkiSpacing.md),
          ],
          if (_needsUser) ...[
            UserPicker(
              initialUserId: _initialUserId,
              onSelected: (user) => _targetUser = user,
            ),
            const SizedBox(height: OkiSpacing.md),
          ],
          if (_needsAmount) ...[
            OkiLabeledField(
              label: 'Сумма, ₽',
              child: TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  hintText: '0.00',
                  prefixIcon: Icon(Icons.currency_ruble_rounded),
                ),
              ),
            ),
            const SizedBox(height: OkiSpacing.md),
          ],
          OkiLabeledField(
            label: 'Причина запроса',
            hint: 'Будет видна администратору и сохранена в истории обращения',
            child: TextField(
              controller: _reason,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Почему требуется действие администратора?',
              ),
            ),
          ),
          const SizedBox(height: OkiSpacing.lg),
          OkiCard(
            padding: const EdgeInsets.all(OkiSpacing.md),
            color: c.infoBg,
            borderColor: c.info.withValues(alpha: 0.4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, size: 17, color: c.info),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Денежные операции выполняет только администратор после проверки. '
                    'Запрос защищён от повторного выполнения и фиксируется в журнале аудита.',
                    style: context.texts.bodySmall?.copyWith(color: c.info),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: OkiSpacing.xl),
          OkiButton(
            label: 'Отправить запрос',
            icon: Icons.gavel_rounded,
            loading: _saving,
            onPressed: _saving ? null : _submit,
          ),
          const SizedBox(height: OkiSpacing.xxl),
        ],
      ),
    );
  }
}
