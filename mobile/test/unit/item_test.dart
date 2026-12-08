import 'package:flutter_test/flutter_test.dart';
import 'package:lostfound/models/item.dart';

import '../helpers/fixtures.dart';

void main() {
  group('Item.fromJson', () {
    test('membaca semua field', () {
      final item = Item.fromJson(
        itemJson(photoUrl: 'http://localhost/storage/a.jpg', pendingClaimsCount: 2),
      );

      expect(item.id, 1);
      expect(item.name, 'Dompet hitam');
      expect(item.description, 'Ditemukan di meja baca');
      expect(item.photoUrl, 'http://localhost/storage/a.jpg');
      expect(item.eventDate, DateTime(2026, 11, 25));
      expect(item.status, 'open');
      expect(item.category?.name, 'Dompet');
      expect(item.location?.name, 'Perpustakaan');
      expect(item.reporter?.name, 'Budi');
      expect(item.pendingClaimsCount, 2);
    });

    test('event_time hanya diambil jam dan menitnya', () {
      expect(Item.fromJson(itemJson(eventTime: '14:30:00')).eventTime, '14:30');
      expect(Item.fromJson(itemJson(eventTime: '14:30')).eventTime, '14:30');
      expect(Item.fromJson(itemJson(eventTime: null)).eventTime, isNull);
    });

    test('foto dan relasi yang tidak dimuat bernilai null', () {
      final json = itemJson()
        ..remove('category')
        ..remove('location')
        ..remove('reporter');
      final item = Item.fromJson(json);

      expect(item.photoUrl, isNull);
      expect(item.category, isNull);
      expect(item.location, isNull);
      expect(item.reporter, isNull);
      expect(item.pendingClaimsCount, isNull);
    });

    test('created_at dikonversi ke waktu lokal', () {
      final item = Item.fromJson(itemJson());

      expect(item.createdAt.isUtc, isFalse);
      expect(item.createdAt, DateTime.utc(2026, 11, 26, 3, 15).toLocal());
    });

    test('isLost dan isFound mengikuti jenis laporan', () {
      final lost = Item.fromJson(itemJson(type: 'lost'));
      final found = Item.fromJson(itemJson(type: 'found'));

      expect(lost.isLost, isTrue);
      expect(lost.isFound, isFalse);
      expect(found.isFound, isTrue);
      expect(found.isLost, isFalse);
    });
  });
}
