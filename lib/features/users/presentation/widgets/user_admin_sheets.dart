import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/oki_button.dart';
import '../../../../core/widgets/oki_card.dart';
import '../../../../core/widgets/oki_feedback.dart';
import '../../../../core/widgets/oki_fields.dart';
import '../../../../core/widgets/oki_sheet.dart';
import '../../data/user_models.dart';

class BalanceChange {
  const BalanceChange({
    required this.amount,
    required this.direction,
    required this.comment,
  });

  final double amount;

  /// `topup` (начислить) or `withdrawal` (списать).
  final String direction;
  final String comment;
}

/// Administrator balance correction. Returns a [BalanceChange] on submit.
class UserBalanceSheet extends StatefulWidget {
  const UserBalanceSheet({super.key, required this.user});

  final UserProfile user;

  @override
  State<UserBalanceSheet> createState() => _UserBalanceSheetState();
}

class _UserBalanceSheetState extends State<UserBalanceSheet> {
  final _amount = TextEditingController();
  final _comment = TextEditingController();
  String _direction = 'topup';
  String? _error;
  bool _submitted = false;

  @override
  void dispose() {
    _amount.dispose();
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    if (_submitted) return;
    final amount = double.tryParse(_amount.text.trim().replaceAll(',', '.'));
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Укажите сумму больше нуля');
      return;
    }
    if (_direction == 'withdrawal' && amount > (widget.user.balance ?? 0)) {
      setState(() => _error = 'Сумма больше баланса пользователя');
      return;
    }
    setState(() => _submitted = true);
    Navigator.of(context).pop(
      BalanceChange(
        amount: amount,
        direction: _direction,
        comment: _comment.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OkiSheetHeader(
          title: 'Изменить баланс',
          subtitle: widget.user.name.isEmpty ? widget.user.email : widget.user.name,
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              OkiCard(
                padding: const EdgeInsets.all(OkiSpacing.md),
                child: Row(
                  children: [
                    Icon(Icons.account_balance_wallet_outlined, size: 18, color: c.primary),
                    const SizedBox(width: 8),
                    Text('Текущий баланс', style: context.texts.bodySmall),
                    const Spacer(),
                    Text(formatMoney(widget.user.balance), style: context.texts.titleMedium),
                  ],
                ),
              ),
              const SizedBox(height: OkiSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OkiFilterChip(
                      label: 'Начислить',
                      selected: _direction == 'topup',
                      onTap: () => setState(() {
                        _direction = 'topup';
                        _error = null;
                      }),
                    ),
                  ),
                  const SizedBox(width: OkiSpacing.sm),
                  Expanded(
                    child: OkiFilterChip(
                      label: 'Списать',
                      selected: _direction == 'withdrawal',
                      color: c.error,
                      onTap: () => setState(() {
                        _direction = 'withdrawal';
                        _error = null;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: OkiSpacing.md),
              OkiLabeledField(
                label: 'Сумма, ₽',
                child: TextField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    hintText: '0.00',
                    prefixIcon: const Icon(Icons.currency_ruble_rounded),
                    errorText: _error,
                  ),
                ),
              ),
              const SizedBox(height: OkiSpacing.md),
              OkiLabeledField(
                label: 'Комментарий',
                hint: 'Пользователь увидит его в уведомлении',
                child: TextField(
                  controller: _comment,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(hintText: 'Основание корректировки'),
                ),
              ),
              const SizedBox(height: OkiSpacing.md),
              OkiCard(
                padding: const EdgeInsets.all(OkiSpacing.md),
                color: c.warningBg,
                borderColor: c.warning.withValues(alpha: 0.4),
                child: Text(
                  'Операция выполняется через финансовый механизм OkiOk, фиксируется в журнале аудита, '
                  'а пользователь получает уведомление.',
                  style: context.texts.bodySmall?.copyWith(color: c.warning),
                ),
              ),
              const SizedBox(height: OkiSpacing.lg),
              OkiButton(
                label: 'Применить',
                icon: Icons.account_balance_wallet_outlined,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class UserEdit {
  const UserEdit({this.name, this.email, this.phone, this.businessName});

  final String? name;
  final String? email;
  final String? phone;
  final String? businessName;

  bool get isEmpty => name == null && email == null && phone == null && businessName == null;
}

/// Administrator edit of the user's profile fields.
class UserEditSheet extends StatefulWidget {
  const UserEditSheet({super.key, required this.user});

  final UserProfile user;

  @override
  State<UserEditSheet> createState() => _UserEditSheetState();
}

class _UserEditSheetState extends State<UserEditSheet> {
  late final _name = TextEditingController(text: widget.user.name);
  late final _email = TextEditingController(text: widget.user.email);
  late final _phone = TextEditingController(text: widget.user.phone ?? '');
  late final _business = TextEditingController(text: widget.user.businessName ?? '');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _business.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    final email = _email.text.trim();
    if (name.isEmpty) {
      showOkiToast(context, 'Имя не может быть пустым', error: true);
      return;
    }
    if (!email.contains('@')) {
      showOkiToast(context, 'Некорректный email', error: true);
      return;
    }
    Navigator.of(context).pop(
      UserEdit(
        name: name != widget.user.name ? name : null,
        email: email.toLowerCase() != widget.user.email.toLowerCase() ? email : null,
        phone: _phone.text.trim() != (widget.user.phone ?? '') ? _phone.text.trim() : null,
        businessName: _business.text.trim() != (widget.user.businessName ?? '')
            ? _business.text.trim()
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const OkiSheetHeader(
          title: 'Профиль пользователя',
          subtitle: 'Изменения фиксируются в журнале аудита',
        ),
        Flexible(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              OkiLabeledField(
                label: 'Имя',
                child: TextField(controller: _name, maxLength: 120),
              ),
              OkiLabeledField(
                label: 'Email (логин)',
                hint: 'Меняйте осторожно: это идентификатор входа.',
                child: TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
              const SizedBox(height: OkiSpacing.sm),
              OkiLabeledField(
                label: 'Телефон',
                child: TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                ),
              ),
              const SizedBox(height: OkiSpacing.sm),
              OkiLabeledField(
                label: 'Название бизнеса',
                child: TextField(controller: _business, maxLength: 200),
              ),
              const SizedBox(height: OkiSpacing.sm),
              Text(
                'ID ${widget.user.id} · создан ${formatDate(widget.user.createdAt)}',
                style: context.texts.labelSmall?.copyWith(color: c.muted),
              ),
              const SizedBox(height: OkiSpacing.lg),
              OkiButton(
                label: 'Сохранить',
                icon: Icons.save_rounded,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
