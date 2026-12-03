import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:lostfound/core/api_config.dart';
import 'package:lostfound/core/token_storage.dart';

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  /// 0 berarti gagal terhubung ke server.
  final int statusCode;
  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient(this._tokenStorage);

  final TokenStorage _tokenStorage;

  /// Dipanggil saat server menjawab 401 untuk request yang membawa token.
  void Function()? onUnauthorized;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send((headers) => http.get(_uri(path, query), headers: headers));

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) => _send(
    (headers) =>
        http.post(_uri(path), headers: headers, body: jsonEncode(body ?? {})),
  );

  Future<dynamic> postMultipart(
    String path, {
    required Map<String, String> fields,
    Map<String, String> filePaths = const {},
  }) => _send((headers) async {
    final request = http.MultipartRequest('POST', _uri(path))
      ..headers.addAll(headers)
      ..fields.addAll(fields);

    // Content-Type multipart (beserta boundary) diatur otomatis.
    request.headers.remove('Content-Type');

    for (final entry in filePaths.entries) {
      request.files.add(
        await http.MultipartFile.fromPath(entry.key, entry.value),
      );
    }

    final streamed = await request.send();
    return http.Response.fromStream(streamed);
  }, timeout: const Duration(seconds: 60));

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('${ApiConfig.baseUrl}$path').replace(queryParameters: query);

  Future<dynamic> _send(
    Future<http.Response> Function(Map<String, String> headers) request, {
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final token = await _tokenStorage.read();
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      'Authorization': ?(token != null ? 'Bearer $token' : null),
    };

    try {
      final response = await request(headers).timeout(timeout);
      return _handle(response);
    } on ApiException catch (e) {
      if (e.statusCode == 401 && token != null) onUnauthorized?.call();
      rethrow;
    } on TimeoutException {
      throw ApiException(0, 'Server tidak merespons. Coba lagi.');
    } on SocketException {
      throw ApiException(
        0,
        'Tidak dapat terhubung ke server. Periksa koneksi dan alamat API.',
      );
    } on http.ClientException {
      throw ApiException(
        0,
        'Tidak dapat terhubung ke server. Periksa koneksi dan alamat API.',
      );
    }
  }

  dynamic _handle(http.Response response) {
    dynamic body;
    if (response.body.isNotEmpty) {
      try {
        body = jsonDecode(response.body);
      } on FormatException {
        body = null;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }

    var message = 'Terjadi kesalahan (${response.statusCode})';
    if (body is Map<String, dynamic>) {
      message = body['message'] as String? ?? message;

      // Untuk error validasi (422), tampilkan pesan pertama dari "errors".
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) message = first.first.toString();
      }
    }
    throw ApiException(response.statusCode, message);
  }
}
