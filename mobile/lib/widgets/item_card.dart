import 'package:flutter/material.dart';
import 'package:lostfound/core/formatters.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/widgets/item_photo.dart';
import 'package:lostfound/widgets/status_chips.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({
    super.key,
    required this.item,
    required this.onTap,
    this.extra,
    this.heroTag,
  });

  final Item item;
  final VoidCallback onTap;

  /// Widget tambahan di baris label (misalnya jumlah klaim yang menunggu).
  final Widget? extra;

  /// Jika diisi, foto beranimasi mulus menuju layar detail. Harus unik per layar.
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget photo = ItemPhoto(url: item.photoUrl);
    if (heroTag != null && item.photoUrl != null) {
      photo = Hero(tag: heroTag!, child: photo);
    }

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: scheme.outlineVariant.withAlpha(110)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(aspectRatio: 16 / 9, child: photo),
                Positioned(top: 12, left: 12, child: TypeChip(type: item.type)),
                Positioned(
                  top: 12,
                  right: 12,
                  child: StatusChip(status: item.status),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.place_outlined,
                        size: 16,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.location?.name ?? '-',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.event_outlined,
                        size: 16,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        formatDate(item.eventDate),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  if (item.category != null || extra != null) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (item.category != null)
                          LabelChip(
                            label: item.category!.name,
                            color: Colors.indigo,
                            icon: Icons.sell_outlined,
                          ),
                        ?extra,
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
