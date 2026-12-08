import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lostfound/core/formatters.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  group('formatters', () {
    test('formatApiDate memberi nol di depan bulan dan hari', () {
      expect(formatApiDate(DateTime(2026, 3, 5)), '2026-03-05');
      expect(formatApiDate(DateTime(2026, 11, 25)), '2026-11-25');
    });

    test('formatDate memakai nama bulan bahasa Indonesia', () {
      expect(formatDate(DateTime(2026, 11, 25)), '25 Nov 2026');
      expect(formatDate(DateTime(2026, 12, 1)), '1 Des 2026');
    });

    test('formatDateTime menyertakan jam dan menit 24 jam', () {
      expect(formatDateTime(DateTime(2026, 11, 25, 14, 30)), '25 Nov 2026, 14:30');
      expect(formatDateTime(DateTime(2026, 11, 25, 9, 5)), '25 Nov 2026, 09:05');
    });
  });
}
