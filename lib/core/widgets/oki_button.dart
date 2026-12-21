import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Primary action button with a built-in loading state.
class OkiButton extends StatelessWidget {
  const OkiButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.expanded = true,
    this.danger = false,
    this.outlined = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expanded;
  final bool danger;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: outlined ? c.primary : c.onPrimary,
            ),
          ),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          Icon(icon, size: 18),
          const SizedBox(width: 8),
        ],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );

    final button = outlined
        ? OutlinedButton(
            onPressed: loading ? null : onPressed,
            child: child,
          )
        : FilledButton(
            onPressed: loading ? null : onPressed,
            style: danger
                ? FilledButton.styleFrom(
                    backgroundColor: c.error,
                    foregroundColor: Colors.white,
                  )
                : null,
            child: child,
          );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Square icon action used in app bars and card headers.
class OkiIconButton extends StatelessWidget {
  const OkiIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.badge,
    this.foreground,
    this.background,
    this.size = 38,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final int? badge;
  final Color? foreground;
  final Color? background;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final button = Material(
      color: background ?? c.surfaceContainer,
      borderRadius: BorderRadius.circular(OkiRadii.md),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(OkiRadii.md),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: 19, color: foreground ?? c.text),
        ),
      ),
    );
    final withBadge = badge == null || badge! <= 0
        ? button
        : Stack(
            clipBehavior: Clip.none,
            children: [
              button,
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  constraints: const BoxConstraints(minWidth: 16),
                  height: 16,
                  decoration: BoxDecoration(
                    color: c.error,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    badge! > 99 ? '99+' : '${badge!}',
                    style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          );
    return tooltip == null ? withBadge : Tooltip(message: tooltip!, child: withBadge);
  }
}
