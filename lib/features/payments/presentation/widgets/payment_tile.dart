import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/oki_card.dart';
import '../../../../core/widgets/oki_chips.dart';
import '../../data/payment_models.dart';

class PaymentTile extends StatelessWidget {
  const PaymentTile({super.key, required this.payment, this.onTap, this.showUser = true});

  final Payment payment;
  final VoidCallback? onTap;
  final bool showUser;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return OkiCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OkiSpacing.md),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: c.circle,
              borderRadius: BorderRadius.circular(OkiRadii.sm),
            ),
            child: Icon(Icons.receipt_long_outlined, size: 18, color: c.primary),
          ),
          const SizedBox(width: OkiSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        formatMoney(payment.amount),
                        style: context.texts.titleSmall,
                      ),
                    ),
                    OkiStatusChip(
                      payment.status,
                      kind: OkiStatusKind.payment,
                      dense: true,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    if (showUser && payment.userName != null) payment.userName!,
                    payment.description ?? payment.type ?? 'Платёж',
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.bodySmall?.copyWith(color: c.muted),
                ),
                Text(
                  '${formatDateTime(payment.createdAt)} · ${payment.id.substring(0, payment.id.length.clamp(0, 8))}',
                  style: context.texts.labelSmall?.copyWith(color: c.muted, fontSize: 10),
                ),
              ],
            ),
          ),
          if (onTap != null) Icon(Icons.chevron_right_rounded, size: 18, color: c.muted),
        ],
      ),
    );
  }
}
