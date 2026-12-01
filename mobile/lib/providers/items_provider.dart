import 'package:flutter/foundation.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/models/item_filter.dart';
import 'package:lostfound/services/item_service.dart';

class ItemsProvider extends ChangeNotifier {
  ItemsProvider(this._service);

  final ItemService _service;

  String type = 'lost';
  String query = '';
  ItemFilter filter = const ItemFilter();

  List<Item> items = [];
  bool isLoading = false;
  bool isLoadingMore = false;
  bool loadMoreFailed = false;
  String? error;

  int _page = 0;
  bool _hasMore = true;

  // Penanda permintaan terbaru, supaya respons lama yang datang terlambat diabaikan.
  int _requestId = 0;

  Future<void> setType(String value) async {
    if (value == type) return;
    type = value;
    await refresh(clear: true);
  }

  /// Pindah ke jenis tertentu dan muat ulang.
  Future<void> switchTo(String value) async {
    type = value;
    await refresh(clear: true);
  }

  Future<void> setQuery(String value) async {
    final trimmed = value.trim();
    if (trimmed == query) return;
    query = trimmed;
    await refresh(clear: true);
  }

  Future<void> applyFilter(ItemFilter value) async {
    filter = value;
    await refresh(clear: true);
  }

  Future<void> refresh({bool clear = false}) async {
    final id = ++_requestId;
    if (clear) items = [];
    isLoading = true;
    isLoadingMore = false;
    loadMoreFailed = false;
    error = null;
    notifyListeners();

    try {
      final result = await _service.fetchItems(
        type: type,
        search: query,
        filter: filter,
        page: 1,
      );
      if (id != _requestId) return;

      items = result.items;
      _page = result.currentPage;
      _hasMore = result.hasMore;
    } on ApiException catch (e) {
      if (id != _requestId) return;

      items = [];
      error = e.message;
    }

    isLoading = false;
    notifyListeners();
  }

  Future<void> loadMore({bool retry = false}) async {
    if (isLoading || isLoadingMore || !_hasMore) return;
    if (loadMoreFailed && !retry) return;

    final id = _requestId;
    isLoadingMore = true;
    loadMoreFailed = false;
    notifyListeners();

    try {
      final result = await _service.fetchItems(
        type: type,
        search: query,
        filter: filter,
        page: _page + 1,
      );
      if (id != _requestId) return;

      items = [...items, ...result.items];
      _page = result.currentPage;
      _hasMore = result.hasMore;
    } on ApiException {
      if (id != _requestId) return;

      loadMoreFailed = true;
    }

    isLoadingMore = false;
    notifyListeners();
  }
}
