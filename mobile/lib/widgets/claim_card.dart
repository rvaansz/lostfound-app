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
    'rejected' =>
      (claim.verifierNote != null && claim.verifierNote!.isNotEmpty)
          ? 'Alasan: ${claim.verifierNote}'
          : 'Klaim ditolak.',
    _ => '',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = claim.item;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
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
                      borderRadius: BorderRadius.circular(8),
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
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          '${item?.category?.name ?? '-'} • ${item?.location?.name ?? '-'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                        Text(
                          'Diajukan ${formatDate(claim.createdAt)}',
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        ClaimStatusChip(status: claim.status),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(_hint),
            ],
          ),
        ),
      ),
    );
  }
}
