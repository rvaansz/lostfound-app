import 'package:flutter/material.dart';
import 'package:lostfound/models/claim.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/providers/history_provider.dart';
import 'package:lostfound/screens/claims/claim_detail_screen.dart';
import 'package:lostfound/screens/items/item_detail_screen.dart';
import 'package:lostfound/widgets/claim_card.dart';
import 'package:lostfound/widgets/item_card.dart';
import 'package:lostfound/widgets/paged_list_view.dart';
import 'package:lostfound/widgets/status_chips.dart';
import 'package:provider/provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Future<void> _openItem(BuildContext context, Item item) async {
    final history = context.read<HistoryProvider>();
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)));
    history.refreshAll();
  }

  Future<void> _openClaim(BuildContext context, Claim claim) async {
    final history = context.read<HistoryProvider>();
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ClaimDetailScreen(claim: claim)));
    history.claims.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final history = context.read<HistoryProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Riwayat'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Laporan Saya'),
              Tab(text: 'Klaim Saya'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            PagedListView<Item>(
              controller: history.items,
              emptyText: 'Anda belum membuat laporan',
              itemBuilder: (context, item) => ItemCard(
                item: item,
                onTap: () => _openItem(context, item),
                extra: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    TypeChip(type: item.type),
                    if ((item.pendingClaimsCount ?? 0) > 0)
                      LabelChip(
                        label: '${item.pendingClaimsCount} klaim menunggu',
                        color: Colors.deepOrange,
                      ),
                  ],
                ),
              ),
            ),
            PagedListView<Claim>(
              controller: history.claims,
              emptyText: 'Anda belum mengajukan klaim',
              itemBuilder: (context, claim) => ClaimCard(
                claim: claim,
                onTap: () => _openClaim(context, claim),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
