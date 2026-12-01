import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/models/item_filter.dart';
import 'package:lostfound/core/formatters.dart';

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

class ItemService {
  ItemService(this._api);

  final ApiClient _api;

  Future<PagedResult<Item>> fetchItems({
    required String type,
    String search = '',
    ItemFilter filter = const ItemFilter(),
    int page = 1,
  }) async {
    final query = <String, String>{
      'type': type,
      'page': '$page',
      if (search.isNotEmpty) 'search': search,
      ...filter.toQuery(),
    };

    final json = await _api.get('/items', query: query) as Map<String, dynamic>;
    final meta = json['meta'] as Map<String, dynamic>;

    return PagedResult(
      items: (json['data'] as List)
          .map((e) => Item.fromJson(e as Map<String, dynamic>))
          .toList(),
      currentPage: meta['current_page'] as int,
      lastPage: meta['last_page'] as int,
    );
  }

  Future<Item> createItem({
    required String type,
    required String name,
    required String description,
    required int categoryId,
    required int locationId,
    required DateTime eventDate,
    String? eventTime,
    String? photoPath,
  }) async {
    final json = await _api.postMultipart(
      '/items',
      fields: {
        'type': type,
        'name': name,
        'description': description,
        'category_id': '$categoryId',
        'location_id': '$locationId',
        'event_date': formatApiDate(eventDate),
        if (eventTime != null) 'event_time': eventTime,
      },
      filePaths: {if (photoPath != null) 'photo': photoPath},
    ) as Map<String, dynamic>;

    return Item.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<Item> fetchItem(int id) async {
    final json = await _api.get('/items/$id') as Map<String, dynamic>;
    return Item.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<List<ItemCategory>> fetchCategories() async {
    final json = await _api.get('/categories') as Map<String, dynamic>;
    return (json['data'] as List)
        .map((e) => ItemCategory.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Location>> fetchLocations() async {
    final json = await _api.get('/locations') as Map<String, dynamic>;
    return (json['data'] as List)
        .map((e) => Location.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
