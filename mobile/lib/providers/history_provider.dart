import 'package:lostfound/core/paged_controller.dart';
import 'package:lostfound/models/claim.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/services/claim_service.dart';
import 'package:lostfound/services/item_service.dart';

/// Riwayat milik pengguna yang sedang login: laporan dan klaim.
class HistoryProvider {
  HistoryProvider(ItemService itemService, ClaimService claimService)
    : items = PagedController<Item>(
        (page) => itemService.fetchMyItems(page: page),
      ),
      claims = PagedController<Claim>(
        (page) => claimService.fetchMine(page: page),
      );

  final PagedController<Item> items;
  final PagedController<Claim> claims;

  Future<void> refreshAll() async {
    await Future.wait([items.refresh(), claims.refresh()]);
  }

  void reset() {
    items.reset();
    claims.reset();
  }

  void dispose() {
    items.dispose();
    claims.dispose();
  }
}
