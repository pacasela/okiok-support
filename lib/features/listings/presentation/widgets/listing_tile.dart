import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/oki_card.dart';
import '../../../../core/widgets/oki_chips.dart';
import '../../../../core/widgets/oki_image.dart';

/// Listing row shared by the admin listing queue and user profiles.
class ListingTile extends StatelessWidget {
  const ListingTile({
    super.key,
    required this.id,
    required this.title,
    required this.status,
    this.price,
    this.currency = 'RUB',
    this.cover,
    this.city,
    this.views = 0,
    this.createdAt,
    this.userName,
    this.onTap,
  });

  final String id;
  final String title;
  final String status;
  final double? price;
  final String currency;
  final String? cover;
  final String? city;
  final int views;
  final DateTime? createdAt;
  final String? userName;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.oki;
    return OkiCard(
      onTap: onTap,
      padding: const EdgeInsets.all(OkiSpacing.md),
      child: Row(
        children: [
          cover == null || cover!.isEmpty
              ? Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: c.surfaceContainer,
                    borderRadius: BorderRadius.circular(OkiRadii.sm),
                  ),
                  child: Icon(Icons.image_outlined, size: 20, color: c.muted),
                )
              : OkiImage(
                  cover!,
                  width: 46,
                  height: 46,
                  borderRadius: BorderRadius.circular(OkiRadii.sm),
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
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.texts.titleSmall,
                      ),
                    ),
                    OkiStatusChip(status, kind: OkiStatusKind.listing, dense: true),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    formatMoney(price),
                    if (city != null && city!.isNotEmpty) city!,
                    '$views ${views == 1 ? 'просмотр' : 'просмотров'}',
                    ?userName,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.texts.bodySmall?.copyWith(color: c.muted),
                ),
                if (createdAt != null)
                  Text(
                    formatDateTime(createdAt),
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
