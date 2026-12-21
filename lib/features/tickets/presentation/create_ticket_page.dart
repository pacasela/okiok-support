import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/oki_button.dart';
import '../../../core/widgets/oki_card.dart';
import '../../../core/widgets/oki_feedback.dart';
import '../../../core/widgets/oki_fields.dart';
import '../../tickets/data/tickets_providers.dart';
import '../../users/data/user_models.dart';
import '../../users/presentation/widgets/user_picker.dart';

class CreateTicketPage extends ConsumerStatefulWidget {
  const CreateTicketPage({super.key});

  @override
  ConsumerState<CreateTicketPage> createState() => _CreateTicketPageState();
}

class _CreateTicketPageState extends ConsumerState<CreateTicketPage> {
  final _formKey = GlobalKey<FormState>();
  final _subject = TextEditingController();
  final _message = TextEditingController();
  UserSearchResult? _user;
  String? _initialUserId;
  bool _routeRead = false;
  String _category = 'general';
  String _priority = 'normal';
  bool _sendToUser = true;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routeRead) return;
    _routeRead = true;
    final state = GoRouterState.of(context);
    final extra = state.extra;
    if (extra is UserSearchResult) _user = extra;
    _initialUserId = state.uri.queryParameters['userId'];
  }

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_user == null) {
      showOkiToast(context, 'Выберите пользователя', error: true);
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final ticket = await ref.read(ticketsRepositoryProvider).create(
            userId: _user!.id,
            subject: _subject.text.trim(),
            category: _category,
            priority: _priority,
            message: _message.text.trim(),
            sendToUser: _sendToUser,
          );
      if (!mounted) return;
      context.pushReplacement(Routes.ticket(ticket.id));
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Scaffold(
      appBar: AppBar(title: const Text('Новое обращение')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(OkiSpacing.lg),
          children: [
            UserPicker(
              initialUser: _user,
              initialUserId: _initialUserId,
              onSelected: (user) => _user = user,
            ),
            const SizedBox(height: OkiSpacing.lg),
            OkiLabeledField(
              label: 'Тема обращения',
              child: TextFormField(
                controller: _subject,
                maxLength: 200,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Кратко опишите проблему'),
                validator: (value) =>
                    (value ?? '').trim().isEmpty ? 'Укажите тему' : null,
              ),
            ),
            const SizedBox(height: OkiSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: OkiLabeledField(
                    label: 'Категория',
                    child: DropdownButtonFormField<String>(
                      initialValue: _category,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(value: 'general', child: Text('Общее')),
                        DropdownMenuItem(value: 'payments', child: Text('Платежи')),
                        DropdownMenuItem(value: 'listings', child: Text('Объявления')),
                        DropdownMenuItem(value: 'account', child: Text('Аккаунт')),
                        DropdownMenuItem(value: 'moderation', child: Text('Модерация')),
                        DropdownMenuItem(value: 'technical', child: Text('Техническая')),
                        DropdownMenuItem(value: 'other', child: Text('Другое')),
                      ],
                      onChanged: (value) => setState(() => _category = value ?? 'general'),
                    ),
                  ),
                ),
                const SizedBox(width: OkiSpacing.md),
                Expanded(
                  child: OkiLabeledField(
                    label: 'Приоритет',
                    child: DropdownButtonFormField<String>(
                      initialValue: _priority,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(value: 'low', child: Text('Низкий')),
                        DropdownMenuItem(value: 'normal', child: Text('Обычный')),
                        DropdownMenuItem(value: 'high', child: Text('Высокий')),
                        DropdownMenuItem(value: 'urgent', child: Text('Критический')),
                      ],
                      onChanged: (value) => setState(() => _priority = value ?? 'normal'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: OkiSpacing.md),
            OkiLabeledField(
              label: 'Сообщение',
              hint: _sendToUser
                  ? 'Будет отправлено пользователю в чат обращения'
                  : 'Будет сохранено как внутренняя заметка',
              child: TextFormField(
                controller: _message,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Опишите суть обращения…'),
              ),
            ),
            const SizedBox(height: OkiSpacing.md),
            OkiCard(
              padding: const EdgeInsets.symmetric(horizontal: OkiSpacing.sm),
              child: SwitchListTile(
                value: _sendToUser,
                onChanged: (value) => setState(() => _sendToUser = value),
                title: const Text('Отправить пользователю'),
                subtitle: Text(
                  _sendToUser
                      ? 'Пользователь получит уведомление и увидит сообщение'
                      : 'Сообщение увидят только сотрудники',
                  style: context.texts.bodySmall?.copyWith(color: c.muted),
                ),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(height: OkiSpacing.xl),
            OkiButton(
              label: 'Создать обращение',
              icon: Icons.add_comment_outlined,
              loading: _saving,
              onPressed: _saving ? null : _submit,
            ),
            const SizedBox(height: OkiSpacing.xxl),
          ],
        ),
      ),
    );
  }
}
