import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lostfound/core/api_client.dart';

import '../helpers/fixtures.dart';

ApiClient buildClient(MockClient mock, {String? token}) =>
    ApiClient(FakeTokenStorage(token), client: mock);

/// Menjalankan request yang dijawab [status] dan mengembalikan error-nya.
Future<ApiException> errorFor(
  int status,
  Object body, {
  String? token,
}) async {
  final client = buildClient(
    MockClient((_) async => jsonResponse(body, status)),
    token: token,
  );

  try {
    await client.get('/apa-saja');
  } on ApiException catch (e) {
    return e;
  }
  fail('ApiException seharusnya dilempar');
}

void main() {
  group('permintaan', () {
    test('mengirim header Accept dan Authorization saat ada token', () async {
      late http.Request captured;
      final client = buildClient(
        MockClient((request) async {
          captured = request;
          return jsonResponse({'ok': true});
        }),
        token: 'abc123',
      );

      await client.get('/me');

      expect(captured.url.path, '/api/me');
      expect(captured.headers['Accept'], 'application/json');
      expect(captured.headers['Authorization'], 'Bearer abc123');
    });

    test('tidak mengirim Authorization saat belum login', () async {
      late http.Request captured;
      final client = buildClient(
        MockClient((request) async {
          captured = request;
          return jsonResponse({'ok': true});
        }),
      );

      await client.get('/categories');

      expect(captured.headers.containsKey('Authorization'), isFalse);
    });

    test('query diteruskan ke URL', () async {
      late http.Request captured;
      final client = buildClient(
        MockClient((request) async {
          captured = request;
          return jsonResponse({'data': []});
        }),
      );

      await client.get('/items', query: {'type': 'lost', 'page': '2'});

      expect(captured.url.queryParameters, {'type': 'lost', 'page': '2'});
    });

    test('post mengirim body JSON', () async {
      late http.Request captured;
      final client = buildClient(
        MockClient((request) async {
          captured = request;
          return jsonResponse({'ok': true});
        }),
      );

      await client.post('/login', body: {'email': 'budi@mail.com'});

      expect(captured.headers['Content-Type'], contains('application/json'));
      expect(jsonDecode(captured.body), {'email': 'budi@mail.com'});
    });

    test('postMultipart mengirim multipart, bukan JSON', () async {
      late http.Request captured;
      final client = buildClient(
        MockClient((request) async {
          captured = request;
          return jsonResponse({'data': {}}, 201);
        }),
      );

      await client.postMultipart('/items', fields: {'name': 'Dompet'});

      expect(captured.headers['content-type'], startsWith('multipart/form-data'));
      expect(captured.body, contains('name="name"'));
      expect(captured.body, contains('Dompet'));
    });

    test('mengembalikan hasil JSON pada respons sukses', () async {
      final client = buildClient(
        MockClient((_) async => jsonResponse({'user': userJson()})),
      );

      final result = await client.get('/me') as Map<String, dynamic>;

      expect(result['user']['name'], 'Budi');
    });
  });

  group('pesan error', () {
    test('404 diterjemahkan', () async {
      final error = await errorFor(404, {'message': 'No query results for model'});

      expect(error.statusCode, 404);
      expect(error.message, 'Data tidak ditemukan.');
    });

    test('429 diterjemahkan', () async {
      final error = await errorFor(429, {'message': 'Too Many Attempts.'});

      expect(error.message, 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.');
    });

    test('500 diterjemahkan', () async {
      final error = await errorFor(500, {'message': 'Server Error'});

      expect(error.message, 'Terjadi kesalahan di server. Coba lagi nanti.');
    });

    test('422 menampilkan pesan validasi pertama', () async {
      final error = await errorFor(422, {
        'message': 'Email sudah digunakan. (and 1 more error)',
        'errors': {
          'email': ['Email sudah digunakan.'],
          'password': ['Password minimal 8 karakter.'],
        },
      });

      expect(error.statusCode, 422);
      expect(error.message, 'Email sudah digunakan.');
    });

    test('pesan dari aturan aplikasi dipakai apa adanya', () async {
      final error = await errorFor(
        422,
        {'message': 'Anda sudah mengajukan klaim untuk barang ini'},
      );

      expect(error.message, 'Anda sudah mengajukan klaim untuk barang ini');
    });

    test('401 saat login memakai pesan dari server', () async {
      final error = await errorFor(401, {'message': 'Email atau password salah'});

      expect(error.message, 'Email atau password salah');
    });

    test('401 Unauthenticated diterjemahkan', () async {
      final error = await errorFor(401, {'message': 'Unauthenticated.'}, token: 'x');

      expect(error.message, 'Sesi Anda telah berakhir. Silakan masuk lagi.');
    });

    test('respons non-JSON memakai pesan umum dengan kode status', () async {
      final client = buildClient(
        MockClient((_) async => http.Response('<html>error</html>', 400)),
      );

      await expectLater(
        client.get('/apa-saja'),
        throwsA(
          isA<ApiException>().having((e) => e.message, 'message', 'Terjadi kesalahan (400).'),
        ),
      );
    });

    test('gagal terhubung menghasilkan ApiException berkode 0', () async {
      final client = buildClient(
        MockClient((_) async => throw const SocketException('tidak ada koneksi')),
      );

      await expectLater(
        client.get('/apa-saja'),
        throwsA(
          isA<ApiException>()
              .having((e) => e.statusCode, 'statusCode', 0)
              .having((e) => e.message, 'message', contains('Tidak dapat terhubung')),
        ),
      );
    });
  });

  group('onUnauthorized', () {
    test('dipanggil saat 401 pada request yang membawa token', () async {
      var calls = 0;
      final client = buildClient(
        MockClient((_) async => jsonResponse({'message': 'Unauthenticated.'}, 401)),
        token: 'kedaluwarsa',
      )..onUnauthorized = () => calls++;

      await expectLater(client.get('/me'), throwsA(isA<ApiException>()));

      expect(calls, 1);
    });

    test('tidak dipanggil saat 401 tanpa token (misalnya login gagal)', () async {
      var calls = 0;
      final client = buildClient(
        MockClient((_) async => jsonResponse({'message': 'Email atau password salah'}, 401)),
      )..onUnauthorized = () => calls++;

      await expectLater(client.post('/login'), throwsA(isA<ApiException>()));

      expect(calls, 0);
    });

    test('tidak dipanggil untuk error selain 401', () async {
      var calls = 0;
      final client = buildClient(
        MockClient((_) async => jsonResponse({'message': 'Dilarang'}, 403)),
        token: 'valid',
      )..onUnauthorized = () => calls++;

      await expectLater(client.get('/items/1/claims'), throwsA(isA<ApiException>()));

      expect(calls, 0);
    });
  });
}
