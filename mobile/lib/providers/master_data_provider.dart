import 'package:flutter/foundation.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/services/item_service.dart';

class MasterDataProvider extends ChangeNotifier {
  MasterDataProvider(this._service);

  final ItemService _service;

  List<ItemCategory> categories = [];
  List<Location> locations = [];
  bool isLoaded = false;
  bool loadFailed = false;
  bool _loading = false;

  Future<void> load() async {
    if (isLoaded || _loading) return;
    _loading = true;

    try {
      categories = await _service.fetchCategories();
      locations = await _service.fetchLocations();
      isLoaded = true;
      loadFailed = false;
    } on ApiException {
      loadFailed = true;
    }

    _loading = false;
    notifyListeners();
  }

  Future<void> retry() async {
    loadFailed = false;
    notifyListeners();
    await load();
  }
}
