import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/providers/auth_provider.dart';
import 'package:lostfound/screens/auth/register_screen.dart';
import 'package:provider/provider.dart';

import '../helpers/fixtures.dart';

Future<int Function()> pumpRegister(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  var calls = 0;
  final storage = FakeTokenStorage();
  final api = ApiClient(
    storage,
    client: MockClient((_) async {
      calls++;
      return jsonResponse({'user': userJson(), 'token': 't'}, 201);
    }),
  );

  await tester.pumpWidget(
    ChangeNotifierProvider<AuthProvider>.value(
      value: AuthProvider(api, storage),
      child: const MaterialApp(home: RegisterScreen()),
    ),
  );

  return () => calls;
}

void main() {
  // Urutan kolom: 0 nama, 1 NIM, 2 email, 3 nomor HP, 4 password, 5 konfirmasi.
  group('RegisterScreen', () {
    testWidgets('kolom wajib yang kosong menampilkan pesan validasi', (tester) async {
      final calls = await pumpRegister(tester);

      await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
      await tester.pump();

      expect(find.text('Nama wajib diisi'), findsOneWidget);
      expect(find.text('Masukkan email yang valid'), findsOneWidget);
      expect(find.text('Masukkan nomor HP yang valid'), findsOneWidget);
      expect(find.text('Minimal 8 karakter'), findsOneWidget);
      expect(calls(), 0);
    });

    testWidgets('konfirmasi password yang berbeda ditolak', (tester) async {
      final calls = await pumpRegister(tester);
      final fields = find.byType(TextFormField);

      await tester.enterText(fields.at(0), 'Budi');
      await tester.enterText(fields.at(2), 'budi@mail.com');
      await tester.enterText(fields.at(3), '081234567890');
      await tester.enterText(fields.at(4), 'rahasia123');
      await tester.enterText(fields.at(5), 'berbeda123');
      await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
      await tester.pump();

      expect(find.text('Password tidak sama'), findsOneWidget);
      expect(calls(), 0);
    });

    testWidgets('nomor HP berisi huruf ditolak', (tester) async {
      final calls = await pumpRegister(tester);
      final fields = find.byType(TextFormField);

      await tester.enterText(fields.at(0), 'Budi');
      await tester.enterText(fields.at(2), 'budi@mail.com');
      await tester.enterText(fields.at(3), '08abc');
      await tester.enterText(fields.at(4), 'rahasia123');
      await tester.enterText(fields.at(5), 'rahasia123');
      await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
      await tester.pump();

      expect(find.text('Masukkan nomor HP yang valid'), findsOneWidget);
      expect(calls(), 0);
    });
  });
}
