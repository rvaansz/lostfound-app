class PagedResult<T> {
  const PagedResult({
    required this.items,
    required this.currentPage,
    required this.lastPage,
  });

  final List<T> items;
  final int currentPage;
  final int lastPage;

  bool get hasMore => currentPage < lastPage;
}

/// Membaca respons berhalaman dari API: { data: [...], meta: {...} }.
PagedResult<T> parsePaged<T>(
  dynamic json,
  T Function(Map<String, dynamic> json) fromJson,
) {
  final map = json as Map<String, dynamic>;
  final meta = map['meta'] as Map<String, dynamic>;

  return PagedResult(
    items: (map['data'] as List)
        .map((e) => fromJson(e as Map<String, dynamic>))
        .toList(),
    currentPage: meta['current_page'] as int,
    lastPage: meta['last_page'] as int,
  );
}
