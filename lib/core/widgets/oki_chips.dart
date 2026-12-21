import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../utils/labels.dart';

typedef _Tone = ({Color fg, Color bg});

_Tone _ticketTone(BuildContext context, String status) {
  final c = context.oki;
  return switch (status) {
    'new' => (fg: c.primary, bg: c.circle),
    'open' => (fg: c.info, bg: c.infoBg),
    'in_progress' => (fg: c.warning, bg: c.warningBg),
    'waiting_user' || 'answered' => (fg: c.accent, bg: c.circle),
    'waiting_admin' => (fg: c.warning, bg: c.warningBg),
    'resolved' => (fg: c.success, bg: c.successBg),
    'closed' => (fg: c.muted, bg: c.surfaceContainer),
    _ => (fg: c.muted, bg: c.surfaceContainer),
  };
}

_Tone _genericTone(BuildContext context, String status) {
  final c = context.oki;
  return switch (status) {
    'pending' || 'executing' || 'open' || 'reviewing' || 'new' => (
        fg: c.warning,
        bg: c.warningBg,
      ),
    'executed' || 'approved' || 'resolved' || 'paid' || 'active' || 'boosted' ||
    'completed' || 'dismissed' =>
      (fg: c.success, bg: c.successBg),
    'rejected' || 'failed' || 'blocked' || 'canceled' || 'deleted' => (
        fg: c.error,
        bg: c.errorBg,
      ),
    'refunded' || 'hidden' => (fg: c.info, bg: c.infoBg),
    _ => (fg: c.muted, bg: c.surfaceContainer),
  };
}

class OkiChip extends StatelessWidget {
  const OkiChip({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    this.icon,
    this.dense = false,
  });

  final String label;
  final Color foreground;
  final Color background;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 7 : 9,
        vertical: dense ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(OkiRadii.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 11 : 13, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: context.texts.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
              fontSize: dense ? 10.5 : 11.5,
            ),
          ),
        ],
      ),
    );
  }
}

class OkiStatusChip extends StatelessWidget {
  const OkiStatusChip(
    this.status, {
    super.key,
    this.label,
    this.dense = false,
    this.kind = OkiStatusKind.ticket,
  });

  final String status;
  final String? label;
  final bool dense;
  final OkiStatusKind kind;

  @override
  Widget build(BuildContext context) {
    final tone = kind == OkiStatusKind.ticket
        ? _ticketTone(context, status)
        : _genericTone(context, status);
    final text = label ??
        switch (kind) {
          OkiStatusKind.ticket => Labels.ticket(status),
          OkiStatusKind.adminRequest => Labels.request(status),
          OkiStatusKind.payment => Labels.paymentOf(status),
          OkiStatusKind.listing => Labels.listingOf(status),
          OkiStatusKind.complaint => Labels.complaintOf(status),
          OkiStatusKind.generic => status,
        };
    return OkiChip(label: text, foreground: tone.fg, background: tone.bg, dense: dense);
  }
}

enum OkiStatusKind { ticket, adminRequest, payment, listing, complaint, generic }

class OkiPriorityChip extends StatelessWidget {
  const OkiPriorityChip(this.priority, {super.key, this.dense = false});

  final String priority;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final (fg, bg) = switch (priority) {
      'urgent' => (c.error, c.errorBg),
      'high' => (c.warning, c.warningBg),
      'low' => (c.muted, c.surfaceContainer),
      _ => (c.info, c.infoBg),
    };
    return OkiChip(
      label: Labels.priorityOf(priority),
      foreground: fg,
      background: bg,
      dense: dense,
      icon: priority == 'urgent'
          ? Icons.priority_high_rounded
          : priority == 'high'
              ? Icons.flag_rounded
              : null,
    );
  }
}

/// Small numeric counter bubble.
class OkiBadge extends StatelessWidget {
  const OkiBadge(this.count, {super.key, this.color});

  final int count;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final c = context.oki;
    final bg = color ?? c.primary;
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)),
      alignment: Alignment.center,
      child: Text(
        count > 99 ? '99+' : '$count',
        style: TextStyle(
          color: c.brightness == Brightness.light ? Colors.white : const Color(0xFF0F1B2B),
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}
