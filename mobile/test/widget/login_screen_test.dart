import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/providers/auth_provider.dart';
import 'package:lostfound/screens/auth/login_screen.dart';
import 'package:provider/provider.dart';

import '../helpers/fixtures.dart';

Future<({AuthProvider auth, FakeTokenStorage storage})> pumpLogin(
  WidgetTester tester,
  Future<http.Response> Function(http.Request request) handler,
) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final storage = FakeTokenStorage();
  final auth = AuthProvider(ApiClient(storage, client: MockClient(handler)), storage);

  await tester.pumpWidget(
    ChangeNotifierProvider<AuthProvider>.value(
      value: auth,
      child: const MaterialApp(home: LoginScreen()),
    ),
  );

  return (auth: auth, storage: storage);
}

Future<void> fillAndSubmit(WidgetTester tester, String email, String password) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), email);
  await tester.enterText(fields.at(1), password);
  await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
  await tester.pumpAndSettle();
}

void main() {
  group('LoginScreen', () {
    testWidgets('form kosong menampilkan pesan validasi dan tidak memanggil API', (tester) async {
      var calls = 0;
      await pumpLogin(tester, (_) async {
        calls++;
        return jsonResponse({});
      });

      await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
      await tester.pump();

      expect(find.text('Masukkan email yang valid'), findsOneWidget);
      expect(find.text('Password wajib diisi'), findsOneWidget);
      expect(calls, 0);
    });

    testWidgets('email tanpa @ ditolak', (tester) async {
      var calls = 0;
      await pumpLogin(tester, (_) async {
        calls++;
        return jsonResponse({});
      });

      await fillAndSubmit(tester, 'budi', 'rahasia123');

      expect(find.text('Masukkan email yang valid'), findsOneWidget);
      expect(calls, 0);
    });

    testWidgets('login gagal menampilkan pesan dari server', (tester) async {
      final t = await pumpLogin(
        tester,
        (_) async => jsonResponse({'message': 'Email atau password salah'}, 401),
      );

      await fillAndSubmit(tester, 'budi@mail.com', 'salah');

      expect(find.text('Email atau password salah'), findsOneWidget);
      expect(t.auth.status, isNot(AuthStatus.authenticated));
      expect(t.storage.token, isNull);
    });

    testWidgets('login berhasil menyimpan token dan mengubah status', (tester) async {
      final t = await pumpLogin(
        tester,
        (_) async => jsonResponse({'user': userJson(), 'token': '1|abc'}),
      );

      await fillAndSubmit(tester, 'budi@mail.com', 'rahasia123');

      expect(t.auth.status, AuthStatus.authenticated);
      expect(t.storage.token, '1|abc');
    });

    testWidgets('ikon mata menampilkan dan menyembunyikan password', (tester) async {
      await pumpLogin(tester, (_) async => jsonResponse({}));

      TextField passwordField() =>
          tester.widget<TextField>(find.byType(TextField).at(1));

      expect(passwordField().obscureText, isTrue);

      await tester.tap(find.byIcon(Icons.visibility));
      await tester.pump();

      expect(passwordField().obscureText, isFalse);
    });
  });
}
