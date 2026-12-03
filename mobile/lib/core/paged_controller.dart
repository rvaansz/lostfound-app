import 'package:flutter/foundation.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/core/paged_result.dart';

/// Mengelola daftar berhalaman: muat awal, muat ulang, dan muat halaman berikutnya.
class PagedController<T> extends ChangeNotifier {
  PagedController(this._fetch);

  final Future<PagedResult<T>> Function(int page) _fetch;

  List<T> items = [];
  bool isLoading = false;
  bool isLoadingMore = false;
  bool loadMoreFailed = false;
  bool hasLoaded = false;
  String? error;

  int _page = 0;
  bool _hasMore = true;
  int _requestId = 0;
  bool _disposed = false;

  Future<void> refresh({bool clear = false}) async {
    final id = ++_requestId;
    if (clear) items = [];
    isLoading = true;
    isLoadingMore = false;
    loadMoreFailed = false;
    error = null;
    notifyListeners();

    try {
      final result = await _fetch(1);
      if (id != _requestId) return;

      items = result.items;
      _page = result.currentPage;
      _hasMore = result.hasMore;
    } on ApiException catch (e) {
      if (id != _requestId) return;

      items = [];
      error = e.message;
    }

    hasLoaded = true;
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
      final result = await _fetch(_page + 1);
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

  /// Mengosongkan data (dipakai saat logout agar data tidak terbawa ke akun lain).
  void reset() {
    _requestId++;
    items = [];
    isLoading = false;
    isLoadingMore = false;
    loadMoreFailed = false;
    hasLoaded = false;
    error = null;
    _page = 0;
    _hasMore = true;
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
