import 'package:flutter_test/flutter_test.dart';
import 'package:lostfound/widgets/status_chips.dart';

import '../helpers/fixtures.dart';

void main() {
  group('StatusChip', () {
    testWidgets('menampilkan label sesuai status laporan', (tester) async {
      const labels = {
        'open': 'Terbuka',
        'in_verification': 'Dalam verifikasi',
        'completed': 'Selesai',
      };

      for (final entry in labels.entries) {
        await tester.pumpWidget(wrapApp(StatusChip(status: entry.key)));
        expect(find.text(entry.value), findsOneWidget, reason: entry.key);
      }
    });

    testWidgets('status yang tidak dikenal ditampilkan apa adanya', (tester) async {
      await tester.pumpWidget(wrapApp(const StatusChip(status: 'lainnya')));

      expect(find.text('lainnya'), findsOneWidget);
    });
  });

  group('ClaimStatusChip', () {
    testWidgets('menampilkan label sesuai status klaim', (tester) async {
      const labels = {
        'pending': 'Menunggu verifikasi',
        'approved': 'Disetujui',
        'rejected': 'Ditolak',
      };

      for (final entry in labels.entries) {
        await tester.pumpWidget(wrapApp(ClaimStatusChip(status: entry.key)));
        expect(find.text(entry.value), findsOneWidget, reason: entry.key);
      }
    });
  });

  group('TypeChip', () {
    testWidgets('membedakan laporan kehilangan dan penemuan', (tester) async {
      await tester.pumpWidget(wrapApp(const TypeChip(type: 'lost')));
      expect(find.text('Hilang'), findsOneWidget);

      await tester.pumpWidget(wrapApp(const TypeChip(type: 'found')));
      expect(find.text('Ditemukan'), findsOneWidget);
    });
  });
}
