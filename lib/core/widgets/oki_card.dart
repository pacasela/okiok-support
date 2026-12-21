import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Base surface used across the app: flat, bordered, compact corners.
class OkiCard extends StatelessWidget {
  const OkiCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(OkiSpacing.lg),
    this.onTap,
    this.color,
    this.borderColor,
    this.radius = OkiRadii.lg,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final borderRadius = BorderRadius.circular(radius);
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Material(
        color: color ?? c.card,
        borderRadius: borderRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              border: Border.all(color: borderColor ?? c.outline.withValues(alpha: 0.5)),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Small section label with optional trailing action.
class OkiSectionHeader extends StatelessWidget {
  const OkiSectionHeader(
    this.title, {
    super.key,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.fromLTRB(0, OkiSpacing.md, 0, OkiSpacing.sm),
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: context.texts.titleMedium?.copyWith(color: c.text),
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 6),
              ),
              child: Text(actionLabel!),
            ),
        ],
      ),
    );
  }
}

/// Compact metric tile (dashboard / profile counters).
class OkiMetric extends StatelessWidget {
  const OkiMetric({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.color,
    this.caption,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData? icon;
  final Color? color;
  final String? caption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final accent = color ?? c.primary;
    return OkiCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OkiSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: accent),
                const SizedBox(width: 5),
              ],
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.labelSmall?.copyWith(color: c.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: OkiSpacing.sm),
          Text(
            value,
            style: context.texts.headlineSmall?.copyWith(
              color: accent,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 2),
            Text(
              caption!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.texts.bodySmall?.copyWith(fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}

/// Key/value row used in detail cards.
class OkiDetailRow extends StatelessWidget {
  const OkiDetailRow(
    this.label,
    this.value, {
    super.key,
    this.valueColor,
    this.trailing,
    this.monospace = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final Widget? trailing;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(label, style: context.texts.bodySmall?.copyWith(color: c.muted)),
          ),
          Expanded(
            child: Text(
              value,
              style: context.texts.bodyMedium?.copyWith(
                color: valueColor ?? c.text,
                fontFeatures: monospace ? const [FontFeature.tabularFigures()] : null,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Generic tappable list tile with leading icon, title, subtitle and trailing.
class OkiListTile extends StatelessWidget {
  const OkiListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.dense = false,
    this.titleColor,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool dense;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(OkiRadii.md),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: OkiSpacing.md,
          vertical: dense ? OkiSpacing.sm : OkiSpacing.md,
        ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: OkiSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: titleColor ?? c.text,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.bodySmall?.copyWith(color: c.muted),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: OkiSpacing.sm),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
