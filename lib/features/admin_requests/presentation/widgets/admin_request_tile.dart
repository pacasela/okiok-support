import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/labels.dart';
import '../../../../core/widgets/oki_card.dart';
import '../../../../core/widgets/oki_chips.dart';
import '../../data/admin_request_models.dart';

class AdminRequestTile extends StatelessWidget {
  const AdminRequestTile({super.key, required this.request, this.onTap});

  final AdminRequest request;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return OkiCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OkiSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.gavel_rounded, size: 15, color: c.warning),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  Labels.action(request.actionType),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.titleSmall,
                ),
              ),
              OkiStatusChip(
                request.status,
                kind: OkiStatusKind.adminRequest,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            request.reason,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.texts.bodySmall?.copyWith(color: c.muted),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              if (request.amount != null) ...[
                Text(
                  formatMoney(request.amount),
                  style: context.texts.labelLarge?.copyWith(color: c.primary),
                ),
                const SizedBox(width: 8),
              ],
              Icon(Icons.confirmation_number_outlined, size: 12, color: c.muted),
              const SizedBox(width: 2),
              Text(
                request.ticketNumber,
                style: context.texts.labelSmall?.copyWith(color: c.muted),
              ),
              const Spacer(),
              Text(
                timeAgo(request.createdAt),
                style: context.texts.labelSmall?.copyWith(color: c.muted, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
