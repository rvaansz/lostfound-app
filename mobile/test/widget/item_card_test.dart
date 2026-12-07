import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lostfound/models/item.dart';
import 'package:lostfound/widgets/item_card.dart';

import '../helpers/fixtures.dart';

/// Kartu dirancang untuk lebar layar ponsel, jadi dibatasi saat diuji.
Widget wrapCard(Widget card) => wrapApp(SizedBox(width: 360, child: card));

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('ItemCard', () {
    testWidgets('menampilkan nama, jenis, kategori, lokasi, tanggal, dan status', (tester) async {
      final item = Item.fromJson(itemJson());

      await tester.pumpWidget(wrapCard(ItemCard(item: item, onTap: () {})));

      expect(find.text('Dompet hitam'), findsOneWidget);
      expect(find.text('Ditemukan'), findsOneWidget);
      expect(find.text('Dompet'), findsOneWidget);
      expect(find.text('Perpustakaan'), findsOneWidget);
      expect(find.text('25 Nov 2026'), findsOneWidget);
      expect(find.text('Terbuka'), findsOneWidget);
    });

    testWidgets('memanggil onTap saat kartu diketuk', (tester) async {
      var taps = 0;
      final item = Item.fromJson(itemJson());

      await tester.pumpWidget(wrapCard(ItemCard(item: item, onTap: () => taps++)));
      await tester.tap(find.byType(ItemCard));

      expect(taps, 1);
    });

    testWidgets('menampilkan widget tambahan jika diberikan', (tester) async {
      final item = Item.fromJson(itemJson());

      await tester.pumpWidget(
        wrapCard(
          ItemCard(item: item, onTap: () {}, extra: const Text('2 klaim menunggu')),
        ),
      );

      expect(find.text('2 klaim menunggu'), findsOneWidget);
    });

    testWidgets('tanpa foto menampilkan ikon pengganti', (tester) async {
      final item = Item.fromJson(itemJson());

      await tester.pumpWidget(wrapCard(ItemCard(item: item, onTap: () {})));

      expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    });

    testWidgets('tanpa foto tidak membuat Hero meskipun heroTag diberikan', (tester) async {
      final item = Item.fromJson(itemJson());

      await tester.pumpWidget(
        wrapCard(ItemCard(item: item, onTap: () {}, heroTag: 'tes-${item.id}')),
      );

      expect(find.byType(Hero), findsNothing);
    });

    testWidgets('kategori yang tidak ada tidak menampilkan chip dan lokasi menjadi strip', (tester) async {
      final json = itemJson()
        ..remove('category')
        ..remove('location');
      final item = Item.fromJson(json);

      await tester.pumpWidget(wrapCard(ItemCard(item: item, onTap: () {})));

      expect(find.text('Dompet'), findsNothing);
      expect(find.text('-'), findsOneWidget);
    });
  });
}
