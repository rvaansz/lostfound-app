import 'package:flutter_test/flutter_test.dart';
import 'package:lostfound/models/claim.dart';

import '../helpers/fixtures.dart';

void main() {
  group('Claim.fromJson', () {
    test('membaca klaim yang menunggu verifikasi', () {
      final claim = Claim.fromJson(claimJson());

      expect(claim.id, 7);
      expect(claim.status, 'pending');
      expect(claim.proofDescription, contains('KTM'));
      expect(claim.claimant?.name, 'Sari');
      expect(claim.item?.name, 'Dompet hitam');
      expect(claim.verifiedAt, isNull);
      expect(claim.contact, isNull);
    });

    test('membaca kontak pada klaim yang disetujui', () {
      final claim = Claim.fromJson(
        claimJson(
          status: 'approved',
          contact: {'name': 'Budi', 'phone': '081234567890'},
        ),
      );

      expect(claim.status, 'approved');
      expect(claim.contact?.name, 'Budi');
      expect(claim.contact?.phone, '081234567890');
    });

    test('nomor HP pada kontak boleh kosong', () {
      final claim = Claim.fromJson(
        claimJson(status: 'approved', contact: {'name': 'Budi', 'phone': null}),
      );

      expect(claim.contact?.phone, isNull);
    });

    test('membaca alasan penolakan dan waktu verifikasi', () {
      final json = claimJson(status: 'rejected', verifierNote: 'Ciri tidak sesuai')
        ..['verified_at'] = '2026-11-26T05:00:00.000000Z';
      final claim = Claim.fromJson(json);

      expect(claim.verifierNote, 'Ciri tidak sesuai');
      expect(claim.verifiedAt, DateTime.utc(2026, 11, 26, 5).toLocal());
    });
  });
}
