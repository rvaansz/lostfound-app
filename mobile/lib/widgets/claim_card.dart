import 'package:flutter/material.dart';
import 'package:lostfound/core/formatters.dart';
import 'package:lostfound/models/claim.dart';
import 'package:lostfound/widgets/item_photo.dart';
import 'package:lostfound/widgets/status_chips.dart';

class ClaimCard extends StatelessWidget {
  const ClaimCard({super.key, required this.claim, required this.onTap});

  final Claim claim;
  final VoidCallback onTap;

  String get _hint => switch (claim.status) {
        'pending' => 'Menunggu verifikasi penemu.',
        'approved' => 'Klaim disetujui. Ketuk untuk melihat kontak penemu.',
        'rejected' => (claim.verifierNote != null && claim.verifierNote!.isNotEmpty)
            ? 'Alasan: ${claim.verifierNote}'
            : 'Klaim ditolak.',
        _ => '',
      };

  (MaterialColor, IconData) get _hintStyle => switch (claim.status) {
        'approved' => (Colors.green, Icons.check_circle_outline_rounded),
        'rejected' => (Colors.red, Icons.info_outline_rounded),
        _ => (Colors.orange, Icons.hourglass_empty_rounded),
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final item = claim.item;
    final (hintColor, hintIcon) = _hintStyle;
    final (hintBackground, hintForeground) = tintFor(context, hintColor);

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
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: ItemPhoto(url: item?.photoUrl),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item?.name ?? 'Barang',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${item?.category?.name ?? '-'} • ${item?.location?.name ?? '-'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          'Diajukan ${formatDate(claim.createdAt)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClaimStatusChip(status: claim.status),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: hintBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(hintIcon, size: 18, color: hintForeground),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _hint,
                        style: TextStyle(color: hintForeground, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
