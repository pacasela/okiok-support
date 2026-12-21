import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/oki_feedback.dart';
import '../../../../core/widgets/oki_sheet.dart';
import '../../../chat/data/chat_models.dart';
import '../../../tickets/data/tickets_providers.dart';

class TicketComposer extends ConsumerStatefulWidget {
  const TicketComposer({
    super.key,
    required this.ticketId,
    required this.onSent,
    this.quickMessages = const [],
    this.allowInternal = true,
    this.forceInternal = false,
  });

  final String ticketId;
  final ValueChanged<ChatMessage> onSent;
  final List<QuickMessage> quickMessages;
  final bool allowInternal;
  final bool forceInternal;

  @override
  ConsumerState<TicketComposer> createState() => _TicketComposerState();
}

class _TicketComposerState extends ConsumerState<TicketComposer> {
  final _text = TextEditingController();
  late bool _internal = widget.forceInternal;
  bool _sending = false;
  String? _attachmentPath;
  String? _attachmentName;

  @override
  void didUpdateWidget(covariant TicketComposer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.forceInternal && !_internal) _internal = true;
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickAttachment() async {
    final choice = await showOkiActionSheet(
      context,
      title: 'Прикрепить',
      items: const [
        OkiActionItem(value: 'image', label: 'Фото', icon: Icons.image_outlined),
        OkiActionItem(value: 'file', label: 'Файл', icon: Icons.attach_file_rounded),
      ],
    );
    if (!mounted || choice == null) return;
    if (choice == 'image') {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 82,
      );
      if (picked != null && mounted) {
        setState(() {
          _attachmentPath = picked.path;
          _attachmentName = picked.name;
        });
      }
    } else if (choice == 'file') {
      final files = await FilePicker.pickFiles();
      final file = files.isEmpty ? null : files.first;
      if (file?.path != null && mounted) {
        setState(() {
          _attachmentPath = file!.path;
          _attachmentName = file.name;
        });
      }
    }
  }

  Future<void> _pickQuickReply() async {
    final selected = await showOkiSheet<QuickMessage>(
      context,
      (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const OkiSheetHeader(title: 'Шаблоны ответов'),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: widget.quickMessages.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, index) {
                final item = widget.quickMessages[index];
                return OkiSheetTemplate(
                  title: item.title,
                  text: item.text,
                  onTap: () => Navigator.of(sheetContext).pop(item),
                );
              },
            ),
          ),
        ],
      ),
    );
    if (selected != null && mounted) {
      _text.text = selected.text;
      _text.selection = TextSelection.collapsed(offset: _text.text.length);
    }
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if ((text.isEmpty && _attachmentPath == null) || _sending) return;
    setState(() => _sending = true);
    try {
      final repo = ref.read(ticketsRepositoryProvider);
      final message = _internal
          ? await repo.addInternalNote(
              widget.ticketId,
              body: text,
              filePath: _attachmentPath,
              fileName: _attachmentName,
            )
          : await repo.sendMessage(
              widget.ticketId,
              body: text,
              filePath: _attachmentPath,
              fileName: _attachmentName,
            );
      if (!mounted) return;
      _text.clear();
      setState(() {
        _attachmentPath = null;
        _attachmentName = null;
      });
      widget.onSent(message);
    } catch (error) {
      if (mounted) showOkiToast(context, errorMessage(error), error: true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.outline.withValues(alpha: 0.4))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_attachmentPath != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: c.surfaceLow,
                    borderRadius: BorderRadius.circular(OkiRadii.sm),
                    border: Border.all(color: c.outline.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.attach_file_rounded, size: 15, color: c.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _attachmentName ?? 'Файл',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.texts.labelSmall,
                        ),
                      ),
                      InkWell(
                        onTap: () => setState(() {
                          _attachmentPath = null;
                          _attachmentName = null;
                        }),
                        child: Icon(Icons.close_rounded, size: 15, color: c.muted),
                      ),
                    ],
                  ),
                ),
              if (widget.allowInternal)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      _ModeChip(
                        label: 'Ответ пользователю',
                        icon: Icons.chat_bubble_outline_rounded,
                        selected: !_internal,
                        onTap: widget.forceInternal
                            ? null
                            : () => setState(() => _internal = false),
                      ),
                      const SizedBox(width: 6),
                      _ModeChip(
                        label: 'Внутренняя заметка',
                        icon: Icons.lock_outline_rounded,
                        selected: _internal,
                        color: c.warning,
                        onTap: () => setState(() => _internal = true),
                      ),
                    ],
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: _sending ? null : _pickAttachment,
                    icon: Icon(Icons.attach_file_rounded, color: c.muted),
                    tooltip: 'Прикрепить',
                  ),
                  if (widget.quickMessages.isNotEmpty)
                    IconButton(
                      onPressed: _sending ? null : _pickQuickReply,
                      icon: Icon(Icons.bolt_rounded, color: c.muted),
                      tooltip: 'Шаблоны ответов',
                    ),
                  Expanded(
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 5,
                      enabled: !_sending,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: _internal
                            ? 'Заметка для сотрудников…'
                            : 'Сообщение пользователю…',
                        isDense: true,
                        fillColor: _internal ? c.warningBg : c.card,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    icon: _sending
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: c.onPrimary),
                          )
                        : const Icon(Icons.send_rounded, size: 18),
                    tooltip: 'Отправить',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    this.onTap,
    this.color,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final accent = color ?? c.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? accent : c.outline.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: selected ? accent : c.muted),
            const SizedBox(width: 4),
            Text(
              label,
              style: context.texts.labelSmall?.copyWith(
                color: selected ? accent : c.muted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Simple template row used in the quick-replies sheet.
class OkiSheetTemplate extends StatelessWidget {
  const OkiSheetTemplate({
    super.key,
    required this.title,
    required this.text,
    required this.onTap,
  });

  final String title;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OkiRadii.md),
      child: Container(
        padding: const EdgeInsets.all(OkiSpacing.md),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(OkiRadii.md),
          border: Border.all(color: c.outline.withValues(alpha: 0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.texts.titleSmall),
            const SizedBox(height: 2),
            Text(
              text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.texts.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
