import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/oki_card.dart';
import '../../../../core/widgets/oki_chips.dart';
import '../../data/ticket_models.dart';

/// Compact ticket row used by the queue, dashboard and user profile.
class TicketTile extends StatelessWidget {
  const TicketTile({super.key, required this.ticket, this.onTap, this.showUser = true});

  final Ticket ticket;
  final VoidCallback? onTap;
  final bool showUser;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    final last = ticket.lastMessage;
    return OkiCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OkiSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                ticket.number,
                style: context.texts.labelMedium?.copyWith(
                  color: c.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(width: 8),
              OkiStatusChip(ticket.displayStatus, dense: true),
              if (ticket.priority == 'high' || ticket.priority == 'urgent') ...[
                const SizedBox(width: 6),
                OkiPriorityChip(ticket.priority, dense: true),
              ],
              if (ticket.isOverdue) ...[
                const SizedBox(width: 6),
                Icon(Icons.timer_off_outlined, size: 14, color: c.error),
              ],
              const Spacer(),
              Text(
                timeAgo(ticket.createdAt),
                style: context.texts.labelSmall?.copyWith(color: c.muted, fontSize: 10.5),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            ticket.subject,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.texts.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (showUser) ...[
            const SizedBox(height: 3),
            Row(
              children: [
                Icon(Icons.person_outline_rounded, size: 13, color: c.muted),
                const SizedBox(width: 3),
                Flexible(
                  child: Text(
                    '${ticket.user.name.isEmpty ? 'Пользователь' : ticket.user.name} · ${ticket.user.email}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.texts.bodySmall?.copyWith(color: c.muted),
                  ),
                ),
              ],
            ),
          ],
          if (last != null) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: c.surfaceLow,
                borderRadius: BorderRadius.circular(OkiRadii.sm),
              ),
              child: Row(
                children: [
                  if (last.isInternal) ...[
                    Icon(Icons.lock_outline_rounded, size: 12, color: c.warning),
                    const SizedBox(width: 4),
                    Text(
                      'Заметка: ',
                      style: context.texts.labelSmall?.copyWith(color: c.warning),
                    ),
                  ] else if (last.senderType == 'admin') ...[
                    Icon(Icons.support_agent_rounded, size: 12, color: c.primary),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Text(
                      last.body.isEmpty ? 'Вложение' : last.body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.texts.bodySmall?.copyWith(color: c.muted),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                ticket.assignedOperatorId == null
                    ? Icons.person_search_outlined
                    : Icons.support_agent_rounded,
                size: 13,
                color: ticket.assignedOperatorId == null ? c.warning : c.primary,
              ),
              const SizedBox(width: 3),
              Expanded(
                child: Text(
                  ticket.operatorName?.isNotEmpty == true
                      ? ticket.operatorName!
                      : (ticket.assignedOperatorId == null ? 'Не назначено' : 'Оператор'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.labelSmall?.copyWith(
                    color: ticket.assignedOperatorId == null ? c.warning : c.muted,
                  ),
                ),
              ),
              if (ticket.pendingAdminRequests > 0) ...[
                Icon(Icons.gavel_rounded, size: 13, color: c.warning),
                const SizedBox(width: 2),
                Text(
                  '${ticket.pendingAdminRequests}',
                  style: context.texts.labelSmall?.copyWith(color: c.warning),
                ),
                const SizedBox(width: 8),
              ],
              if (ticket.unreadCount > 0) OkiBadge(ticket.unreadCount),
            ],
          ),
        ],
      ),
    );
  }
}
