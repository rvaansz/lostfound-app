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
  ApiClient(this._tokenStorage, {http.Client? client})
    : _http = client ?? http.Client();

  final TokenStorage _tokenStorage;
  final http.Client _http;

  /// Dipanggil saat server menjawab 401 untuk request yang membawa token.
  void Function()? onUnauthorized;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send((headers) => _http.get(_uri(path, query), headers: headers));

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) => _send(
    (headers) =>
        _http.post(_uri(path), headers: headers, body: jsonEncode(body ?? {})),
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

    final streamed = await _http.send(request);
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

    final map = body is Map<String, dynamic> ? body : null;
    throw ApiException(
      response.statusCode,
      _messageFor(response.statusCode, map),
    );
  }

  String _messageFor(int status, Map<String, dynamic>? body) {
    if (status == 404) return 'Data tidak ditemukan.';
    if (status == 429) {
      return 'Terlalu banyak percobaan. Coba lagi beberapa saat lagi.';
    }
    if (status >= 500) return 'Terjadi kesalahan di server. Coba lagi nanti.';

    // Kesalahan validasi (422): tampilkan pesan pertama.
    final errors = body?['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
    }

    final message = body?['message'];
    if (status == 401 && message == 'Unauthenticated.') {
      return 'Sesi Anda telah berakhir. Silakan masuk lagi.';
    }
    if (message is String && message.isNotEmpty) return message;

    return 'Terjadi kesalahan ($status).';
  }
}
