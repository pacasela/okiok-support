import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/urls.dart';
import '../../../../core/widgets/oki_image.dart';
import '../../../../core/widgets/oki_sheet.dart';
import '../../../chat/data/chat_models.dart';
import '../../../chat/data/chat_providers.dart';

class MessageBubble extends ConsumerWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.currentUserId,
    this.showSender = true,
  });

  final ChatMessage message;
  final String currentUserId;
  final bool showSender;

  bool get _mine => message.senderId == currentUserId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oki;
    if (message.isInternal) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(OkiSpacing.md),
        decoration: BoxDecoration(
          color: c.warningBg,
          borderRadius: BorderRadius.circular(OkiRadii.md),
          border: Border.all(color: c.warning.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lock_outline_rounded, size: 13, color: c.warning),
                const SizedBox(width: 4),
                Text(
                  'Внутренняя заметка',
                  style: context.texts.labelSmall?.copyWith(
                    color: c.warning,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Text(
                  formatDateTime(message.createdAt),
                  style: context.texts.labelSmall?.copyWith(color: c.warning, fontSize: 10),
                ),
              ],
            ),
            if (showSender && message.senderName.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                message.senderName,
                style: context.texts.labelSmall?.copyWith(color: c.muted),
              ),
            ],
            const SizedBox(height: 6),
            if (message.body.isNotEmpty)
              SelectableText(
                message.body,
                style: context.texts.bodyMedium?.copyWith(color: c.text),
              ),
            for (final attachment in message.attachments) ...[
              const SizedBox(height: 6),
              AttachmentView(attachment: attachment),
            ],
          ],
        ),
      );
    }

    final bubbleColor = _mine ? c.primaryContainer : c.card;
    final textColor = _mine ? c.onPrimaryContainer : c.text;
    return Align(
      alignment: _mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.84,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 7),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(OkiRadii.md),
              topRight: const Radius.circular(OkiRadii.md),
              bottomLeft: Radius.circular(_mine ? OkiRadii.md : 3),
              bottomRight: Radius.circular(_mine ? 3 : OkiRadii.md),
            ),
            border: _mine ? null : Border.all(color: c.outline.withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!_mine && showSender && message.senderName.isNotEmpty) ...[
                Row(
                  children: [
                    OkiAvatar(
                      imageUrl: message.senderAvatar,
                      name: message.senderName,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        message.isStaff ? '${message.senderName} · поддержка' : message.senderName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.labelSmall?.copyWith(
                          color: c.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
              ],
              if (message.body.isNotEmpty)
                SelectableText(
                  message.body,
                  style: context.texts.bodyMedium?.copyWith(color: textColor),
                ),
              for (final attachment in message.attachments) ...[
                const SizedBox(height: 6),
                AttachmentView(attachment: attachment),
              ],
              const SizedBox(height: 3),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatTime(message.createdAt),
                    style: context.texts.labelSmall?.copyWith(
                      color: textColor.withValues(alpha: 0.6),
                      fontSize: 10,
                    ),
                  ),
                  if (_mine) ...[
                    const SizedBox(width: 4),
                    Icon(
                      message.readAt != null ? Icons.done_all_rounded : Icons.done_rounded,
                      size: 12,
                      color: message.readAt != null
                          ? c.success
                          : textColor.withValues(alpha: 0.6),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AttachmentView extends ConsumerWidget {
  const AttachmentView({super.key, required this.attachment});

  final Attachment attachment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.oki;
    if (attachment.isImage) {
      if (attachment.isPrivate) {
        return _PrivateImage(attachment: attachment);
      }
      return OkiImage(
        attachment.filePath,
        height: 170,
        width: double.infinity,
        borderRadius: BorderRadius.circular(OkiRadii.sm),
      );
    }

    final icon = attachment.mimeType.contains('pdf')
        ? Icons.picture_as_pdf_outlined
        : attachment.mimeType.startsWith('audio')
            ? Icons.audiotrack_rounded
            : attachment.mimeType.startsWith('video')
                ? Icons.videocam_outlined
                : Icons.insert_drive_file_outlined;

    return InkWell(
      onTap: () async {
        if (attachment.isPrivate) {
          await showOkiSheet<void>(
            context,
            (sheetContext) => Padding(
              padding: const EdgeInsets.all(OkiSpacing.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock_outline_rounded, size: 34, color: sheetContext.oki.warning),
                  const SizedBox(height: OkiSpacing.md),
                  Text(attachment.fileName, style: sheetContext.texts.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Служебное вложение доступно только сотрудникам через защищённый API. '
                    'Откройте его в веб-панели CMS или скачайте с авторизацией.',
                    textAlign: TextAlign.center,
                    style: sheetContext.texts.bodySmall,
                  ),
                ],
              ),
            ),
          );
          return;
        }
        final url = resolveMediaUrl(attachment.filePath);
        final uri = Uri.tryParse(url);
        if (uri != null && await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
      borderRadius: BorderRadius.circular(OkiRadii.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: c.surfaceLow,
          borderRadius: BorderRadius.circular(OkiRadii.sm),
          border: Border.all(color: c.outline.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: c.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    attachment.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.labelMedium,
                  ),
                  Text(
                    [
                      if (attachment.size > 0) humanFileSize(attachment.size),
                      if (attachment.isPrivate) 'служебное',
                    ].join(' · '),
                    style: context.texts.labelSmall?.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
            Icon(
              attachment.isPrivate ? Icons.lock_outline_rounded : Icons.open_in_new_rounded,
              size: 15,
              color: c.muted,
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivateImage extends ConsumerWidget {
  const _PrivateImage({required this.attachment});

  final Attachment attachment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncBytes = ref.watch(privateAttachmentProvider(attachment.id));
    return ClipRRect(
      borderRadius: BorderRadius.circular(OkiRadii.sm),
      child: asyncBytes.when(
        loading: () => Container(
          height: 150,
          width: double.infinity,
          color: context.oki.surfaceContainer,
          child: const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))),
        ),
        error: (_, _) => Container(
          padding: const EdgeInsets.all(10),
          color: context.oki.errorBg,
          child: Text('Не удалось загрузить вложение', style: context.texts.bodySmall),
        ),
        data: (Uint8List bytes) => Image.memory(bytes, fit: BoxFit.cover),
      ),
    );
  }
}
