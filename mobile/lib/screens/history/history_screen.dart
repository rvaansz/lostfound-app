import 'package:flutter/material.dart';
import 'package:lostfound/models/claim.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/providers/history_provider.dart';
import 'package:lostfound/screens/claims/claim_detail_screen.dart';
import 'package:lostfound/screens/items/item_detail_screen.dart';
import 'package:lostfound/widgets/claim_card.dart';
import 'package:lostfound/widgets/item_card.dart';
import 'package:lostfound/widgets/paged_list_view.dart';
import 'package:lostfound/widgets/shimmer.dart';
import 'package:lostfound/widgets/status_chips.dart';
import 'package:provider/provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _openItem(BuildContext context, Item item) async {
    final history = context.read<HistoryProvider>();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ItemDetailScreen(item: item, heroTag: 'hist-${item.id}'),
      ),
    );
    history.refreshAll();
  }

  Future<void> _openClaim(BuildContext context, Claim claim) async {
    final history = context.read<HistoryProvider>();
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ClaimDetailScreen(claim: claim)),
    );
    history.claims.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final history = context.read<HistoryProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Riwayat',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withAlpha(140),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    labelColor: scheme.onPrimary,
                    unselectedLabelColor: scheme.onSurfaceVariant,
                    labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                    tabs: const [
                      Tab(text: 'Laporan Saya', height: 44),
                      Tab(text: 'Klaim Saya', height: 44),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: TabBarView(
                  children: [
                    PagedListView<Item>(
                      controller: history.items,
                      emptyText: 'Anda belum membuat laporan',
                      itemKey: (item) => item.id,
                      skeletonBuilder: (_) => const ItemCardSkeleton(),
                      itemBuilder: (context, item) => ItemCard(
                        item: item,
                        heroTag: 'hist-${item.id}',
                        onTap: () => _openItem(context, item),
                        extra: (item.pendingClaimsCount ?? 0) > 0
                            ? LabelChip(
                                label: '${item.pendingClaimsCount} klaim menunggu',
                                color: Colors.deepOrange,
                                icon: Icons.notifications_active_outlined,
                              )
                            : null,
                      ),
                    ),
                    PagedListView<Claim>(
                      controller: history.claims,
                      emptyText: 'Anda belum mengajukan klaim',
                      itemKey: (claim) => claim.id,
                      skeletonBuilder: (_) => const ClaimCardSkeleton(),
                      itemBuilder: (context, claim) => ClaimCard(
                        claim: claim,
                        onTap: () => _openClaim(context, claim),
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
