import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/providers/auth_provider.dart';

import '../helpers/fixtures.dart';

const _expired = 'Sesi Anda telah berakhir. Silakan masuk lagi.';

({AuthProvider auth, ApiClient api, FakeTokenStorage storage}) build(
  Future<http.Response> Function(http.Request request) handler, {
  String? token,
}) {
  final storage = FakeTokenStorage(token);
  final api = ApiClient(storage, client: MockClient(handler));
  return (auth: AuthProvider(api, storage), api: api, storage: storage);
}

void main() {
  group('login', () {
    test('berhasil menyimpan token dan mengubah status', () async {
      late http.Request captured;
      final t = build((request) async {
        captured = request;
        return jsonResponse({'message': 'Login berhasil', 'user': userJson(), 'token': '1|abc'});
      });

      final ok = await t.auth.login('budi@mail.com', 'rahasia123');

      expect(ok, isTrue);
      expect(captured.url.path, '/api/login');
      expect(jsonDecode(captured.body), {'email': 'budi@mail.com', 'password': 'rahasia123'});
      expect(t.auth.status, AuthStatus.authenticated);
      expect(t.auth.user?.name, 'Budi');
      expect(t.storage.token, '1|abc');
      expect(t.auth.isLoading, isFalse);
    });

    test('gagal menyimpan pesan error dan tidak menyimpan token', () async {
      final t = build(
        (_) async => jsonResponse({'message': 'Email atau password salah'}, 401),
      );

      final ok = await t.auth.login('budi@mail.com', 'salah');

      expect(ok, isFalse);
      expect(t.auth.errorMessage, 'Email atau password salah');
      expect(t.auth.status, isNot(AuthStatus.authenticated));
      expect(t.storage.token, isNull);
      expect(t.auth.isLoading, isFalse);
    });
  });

  group('register', () {
    test('NIM kosong tidak dikirim ke server', () async {
      late http.Request captured;
      final t = build((request) async {
        captured = request;
        return jsonResponse({'user': userJson(), 'token': 't'}, 201);
      });

      await t.auth.register(
        name: 'Budi',
        email: 'budi@mail.com',
        phone: '081234567890',
        password: 'rahasia123',
        nim: '',
      );

      final body = jsonDecode(captured.body) as Map<String, dynamic>;
      expect(body.containsKey('nim'), isFalse);
      expect(body['phone'], '081234567890');
    });

    test('NIM yang diisi ikut dikirim', () async {
      late http.Request captured;
      final t = build((request) async {
        captured = request;
        return jsonResponse({'user': userJson(), 'token': 't'}, 201);
      });

      await t.auth.register(
        name: 'Budi',
        email: 'budi@mail.com',
        phone: '081234567890',
        password: 'rahasia123',
        nim: '24010001',
      );

      expect(jsonDecode(captured.body)['nim'], '24010001');
      expect(t.auth.status, AuthStatus.authenticated);
    });
  });

  group('init', () {
    test('tanpa token langsung belum login dan tidak memanggil API', () async {
      var calls = 0;
      final t = build((_) async {
        calls++;
        return jsonResponse({});
      });

      await t.auth.init();

      expect(t.auth.status, AuthStatus.unauthenticated);
      expect(calls, 0);
    });

    test('dengan token yang valid memuat profil dan status login', () async {
      final t = build(
        (_) async => jsonResponse({'user': userJson()}),
        token: 'valid',
      );

      await t.auth.init();

      expect(t.auth.status, AuthStatus.authenticated);
      expect(t.auth.user?.email, 'budi@mail.com');
    });

    test('dengan token kedaluwarsa menghapus token dan memberi pesan', () async {
      final t = build(
        (_) async => jsonResponse({'message': 'Unauthenticated.'}, 401),
        token: 'kedaluwarsa',
      );

      await t.auth.init();

      expect(t.auth.status, AuthStatus.unauthenticated);
      expect(t.storage.token, isNull);
      expect(t.auth.takeNotice(), _expired);
      expect(t.auth.takeNotice(), isNull, reason: 'pesan hanya dibaca satu kali');
    });
  });

  group('sesi berakhir saat sedang login', () {
    test('401 pada request berikutnya mengeluarkan pengguna', () async {
      final t = build((request) async {
        if (request.url.path == '/api/login') {
          return jsonResponse({'user': userJson(), 'token': '1|abc'});
        }
        return jsonResponse({'message': 'Unauthenticated.'}, 401);
      });

      await t.auth.login('budi@mail.com', 'rahasia123');
      expect(t.auth.status, AuthStatus.authenticated);

      await expectLater(t.api.get('/items'), throwsA(isA<ApiException>()));
      await Future<void>.delayed(Duration.zero);

      expect(t.auth.status, AuthStatus.unauthenticated);
      expect(t.auth.user, isNull);
      expect(t.storage.token, isNull);
      expect(t.auth.takeNotice(), _expired);
    });
  });

  group('logout', () {
    test('menghapus token dan data pengguna', () async {
      final t = build((request) async {
        if (request.url.path == '/api/login') {
          return jsonResponse({'user': userJson(), 'token': '1|abc'});
        }
        return jsonResponse({'message': 'Logout berhasil'});
      });

      await t.auth.login('budi@mail.com', 'rahasia123');
      await t.auth.logout();

      expect(t.auth.status, AuthStatus.unauthenticated);
      expect(t.auth.user, isNull);
      expect(t.storage.token, isNull);
    });

    test('tetap keluar dan tanpa pesan sesi berakhir walau server menjawab 401', () async {
      final t = build((request) async {
        if (request.url.path == '/api/login') {
          return jsonResponse({'user': userJson(), 'token': '1|abc'});
        }
        return jsonResponse({'message': 'Unauthenticated.'}, 401);
      });

      await t.auth.login('budi@mail.com', 'rahasia123');
      await t.auth.logout();
      await Future<void>.delayed(Duration.zero);

      expect(t.auth.status, AuthStatus.unauthenticated);
      expect(t.storage.token, isNull);
      expect(t.auth.takeNotice(), isNull);
    });
  });
}
