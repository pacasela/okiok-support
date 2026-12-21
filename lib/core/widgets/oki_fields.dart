import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

class OkiSearchField extends StatelessWidget {
  const OkiSearchField({
    super.key,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.hint = 'Поиск',
    this.autofocus = false,
    this.onClear,
    this.trailing,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String hint;
  final bool autofocus;
  final VoidCallback? onClear;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      style: context.texts.bodyMedium,
      decoration: InputDecoration(
        hintText: hint,
        isDense: true,
        prefixIcon: Icon(Icons.search_rounded, size: 20, color: c.muted),
        suffixIcon: trailing ??
            (onClear != null
                ? IconButton(
                    onPressed: onClear,
                    icon: Icon(Icons.close_rounded, size: 18, color: c.muted),
                  )
                : null),
      ),
    );
  }
}

class OkiLabeledField extends StatelessWidget {
  const OkiLabeledField({super.key, required this.label, required this.child, this.hint});

  final String label;
  final Widget child;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.texts.labelMedium?.copyWith(color: c.muted),
        ),
        const SizedBox(height: 6),
        child,
        if (hint != null) ...[
          const SizedBox(height: 4),
          Text(hint!, style: context.texts.bodySmall?.copyWith(color: c.muted)),
        ],
      ],
    );
  }
}

/// Selectable filter pill used in horizontal filter rows.
class OkiFilterChip extends StatelessWidget {
  const OkiFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final accent = color ?? c.primary;
    return Material(
      color: selected ? accent : c.card,
      borderRadius: BorderRadius.circular(OkiRadii.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(OkiRadii.sm),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(OkiRadii.sm),
            border: Border.all(
              color: selected ? accent : c.outline.withValues(alpha: 0.6),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: context.texts.labelMedium?.copyWith(
                  color: selected
                      ? (c.brightness == Brightness.light ? Colors.white : c.onPrimary)
                      : c.text,
                ),
              ),
              if (count != null && count! > 0) ...[
                const SizedBox(width: 5),
                Text(
                  '$count',
                  style: context.texts.labelSmall?.copyWith(
                    color: selected
                        ? (c.brightness == Brightness.light ? Colors.white70 : c.onPrimary.withValues(alpha: 0.7))
                        : c.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontally scrollable row of filter chips.
class OkiFilterRow extends StatelessWidget {
  const OkiFilterRow({super.key, required this.children, this.padding});

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding ?? const EdgeInsets.symmetric(horizontal: OkiSpacing.lg),
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: OkiSpacing.sm),
            children[i],
          ],
        ],
      ),
    );
  }
}
