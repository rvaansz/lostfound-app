import 'package:flutter/foundation.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/services/item_service.dart';

/// Kategori dan lokasi, dimuat sekali lalu dipakai untuk filter dan form.
class MasterDataProvider extends ChangeNotifier {
  MasterDataProvider(this._service);

  final ItemService _service;

  List<ItemCategory> categories = [];
  List<Location> locations = [];
  bool isLoaded = false;

  Future<void> load() async {
    if (isLoaded) return;

    try {
      categories = await _service.fetchCategories();
      locations = await _service.fetchLocations();
      isLoaded = true;
      notifyListeners();
    } on ApiException {
      // Dicoba lagi saat filter dibuka.
    }
  }
}
