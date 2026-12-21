import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

Future<T?> showOkiSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: builder(context),
    ),
  );
}

class OkiSheetHeader extends StatelessWidget {
  const OkiSheetHeader({super.key, required this.title, this.subtitle, this.trailing});

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OkiSpacing.lg,
        OkiSpacing.md,
        OkiSpacing.sm,
        OkiSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.texts.titleLarge),
                if (subtitle != null)
                  Text(subtitle!, style: context.texts.bodySmall?.copyWith(color: c.muted)),
              ],
            ),
          ),
          ?trailing,
          IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: Icon(Icons.close_rounded, color: c.muted),
          ),
        ],
      ),
    );
  }
}

class OkiActionItem {
  const OkiActionItem({
    required this.value,
    required this.label,
    this.icon,
    this.destructive = false,
    this.subtitle,
  });

  final String value;
  final String label;
  final IconData? icon;
  final bool destructive;
  final String? subtitle;
}

Future<String?> showOkiActionSheet(
  BuildContext context, {
  required String title,
  required List<OkiActionItem> items,
}) {
  return showOkiSheet<String>(
    context,
    (sheetContext) {
      final c = sheetContext.oki;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          OkiSheetHeader(title: title),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: OkiSpacing.lg),
              children: [
                for (final item in items)
                  ListTile(
                    leading: item.icon == null
                        ? null
                        : Icon(
                            item.icon,
                            color: item.destructive ? c.error : c.primary,
                          ),
                    title: Text(
                      item.label,
                      style: sheetContext.texts.bodyLarge?.copyWith(
                        color: item.destructive ? c.error : c.text,
                      ),
                    ),
                    subtitle: item.subtitle == null ? null : Text(item.subtitle!),
                    onTap: () => Navigator.of(sheetContext).pop(item.value),
                  ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

Future<bool> showOkiConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Подтвердить',
  String cancelLabel = 'Отмена',
  bool destructive = false,
}) async {
  final c = context.oki;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message, style: dialogContext.texts.bodyMedium),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(backgroundColor: c.error, foregroundColor: Colors.white)
              : null,
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<String?> showOkiPrompt(
  BuildContext context, {
  required String title,
  String? hint,
  String? helper,
  String initialValue = '',
  int maxLines = 4,
  bool required = false,
  String confirmLabel = 'Отправить',
  bool destructive = false,
}) async {
  final controller = TextEditingController(text: initialValue);
  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      String? error;
      return StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                maxLines: maxLines,
                autofocus: true,
                decoration: InputDecoration(hintText: hint, errorText: error, helperText: helper),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Отмена'),
            ),
            FilledButton(
              style: destructive
                  ? FilledButton.styleFrom(
                      backgroundColor: context.oki.error,
                      foregroundColor: Colors.white,
                    )
                  : null,
              onPressed: () {
                final value = controller.text.trim();
                if (required && value.isEmpty) {
                  setState(() => error = 'Заполните поле');
                  return;
                }
                Navigator.of(dialogContext).pop(value);
              },
              child: Text(confirmLabel),
            ),
          ],
        ),
      );
    },
  );
  controller.dispose();
  return result;
}
