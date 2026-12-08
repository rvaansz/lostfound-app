import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lostfound/models/claim.dart';
import 'package:lostfound/widgets/claim_card.dart';

import '../helpers/fixtures.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  Future<void> pumpCard(WidgetTester tester, Claim claim, {VoidCallback? onTap}) {
    return tester.pumpWidget(wrapApp(ClaimCard(claim: claim, onTap: onTap ?? () {})));
  }

  group('ClaimCard', () {
    testWidgets('klaim menunggu menampilkan nama barang dan petunjuk', (tester) async {
      await pumpCard(tester, Claim.fromJson(claimJson()));

      expect(find.text('Dompet hitam'), findsOneWidget);
      expect(find.text('Menunggu verifikasi'), findsOneWidget);
      expect(find.text('Menunggu verifikasi penemu.'), findsOneWidget);
    });

    testWidgets('klaim disetujui mengarahkan ke kontak penemu', (tester) async {
      final claim = Claim.fromJson(
        claimJson(status: 'approved', contact: {'name': 'Budi', 'phone': '0812'}),
      );

      await pumpCard(tester, claim);

      expect(find.text('Disetujui'), findsOneWidget);
      expect(
        find.text('Klaim disetujui. Ketuk untuk melihat kontak penemu.'),
        findsOneWidget,
      );
    });

    testWidgets('klaim ditolak menampilkan alasan dari penemu', (tester) async {
      final claim = Claim.fromJson(
        claimJson(status: 'rejected', verifierNote: 'Ciri tidak sesuai'),
      );

      await pumpCard(tester, claim);

      expect(find.text('Ditolak'), findsOneWidget);
      expect(find.text('Alasan: Ciri tidak sesuai'), findsOneWidget);
    });

    testWidgets('klaim ditolak tanpa alasan menampilkan pesan umum', (tester) async {
      await pumpCard(tester, Claim.fromJson(claimJson(status: 'rejected')));

      expect(find.text('Klaim ditolak.'), findsOneWidget);
    });

    testWidgets('memanggil onTap saat diketuk', (tester) async {
      var taps = 0;

      await pumpCard(tester, Claim.fromJson(claimJson()), onTap: () => taps++);
      await tester.tap(find.byType(ClaimCard));

      expect(taps, 1);
    });
  });
}
