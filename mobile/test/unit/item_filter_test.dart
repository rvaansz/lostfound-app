import 'package:flutter_test/flutter_test.dart';
import 'package:lostfound/models/item_filter.dart';

void main() {
  group('ItemFilter.toQuery', () {
    test('bawaan hanya mengirim status active', () {
      expect(const ItemFilter().toQuery(), {'status': 'active'});
    });

    test('status all tidak dikirim ke API', () {
      expect(const ItemFilter(status: 'all').toQuery(), isEmpty);
    });

    test('semua filter masuk ke query dengan format tanggal API', () {
      final filter = ItemFilter(
        categoryId: 2,
        locationId: 3,
        status: 'open',
        dateFrom: DateTime(2026, 11, 1),
        dateTo: DateTime(2026, 11, 30),
      );

      expect(filter.toQuery(), {
        'category_id': '2',
        'location_id': '3',
        'status': 'open',
        'date_from': '2026-11-01',
        'date_to': '2026-11-30',
      });
    });
  });

  group('ItemFilter.activeCount', () {
    test('filter bawaan dihitung nol', () {
      expect(const ItemFilter().activeCount, 0);
    });

    test('status selain bawaan dihitung satu', () {
      expect(const ItemFilter(status: 'completed').activeCount, 1);
      expect(const ItemFilter(status: 'all').activeCount, 1);
    });

    test('rentang tanggal dihitung satu', () {
      final filter = ItemFilter(
        dateFrom: DateTime(2026, 11, 1),
        dateTo: DateTime(2026, 11, 30),
      );

      expect(filter.activeCount, 1);
    });

    test('kategori, lokasi, status, dan tanggal dihitung terpisah', () {
      final filter = ItemFilter(
        categoryId: 1,
        locationId: 1,
        status: 'open',
        dateFrom: DateTime(2026, 11, 1),
        dateTo: DateTime(2026, 11, 30),
      );

      expect(filter.activeCount, 4);
    });
  });
}
