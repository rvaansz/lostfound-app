import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lostfound/core/token_storage.dart';

/// Penyimpanan token di memori, pengganti flutter_secure_storage saat tes.
class FakeTokenStorage extends TokenStorage {
  FakeTokenStorage([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> save(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

/// Respons JSON palsu untuk MockClient.
http.Response jsonResponse(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Membungkus widget dengan MaterialApp agar bisa diuji.
Widget wrapApp(Widget child) => MaterialApp(
  home: Scaffold(body: Center(child: child)),
);

Map<String, dynamic> userJson({String role = 'user'}) => {
  'id': 2,
  'name': 'Budi',
  'email': 'budi@mail.com',
  'phone': '081234567890',
  'role': role,
};

Map<String, dynamic> itemJson({
  int id = 1,
  String type = 'found',
  String status = 'open',
  String? photoUrl,
  String? eventTime = '14:30:00',
  int? pendingClaimsCount,
}) => {
  'id': id,
  'type': type,
  'name': 'Dompet hitam',
  'description': 'Ditemukan di meja baca',
  'photo_url': photoUrl,
  'event_date': '2026-11-25',
  'event_time': eventTime,
  'status': status,
  'category': {'id': 1, 'name': 'Dompet'},
  'location': {'id': 1, 'name': 'Perpustakaan'},
  'reporter': {'id': 3, 'name': 'Budi'},
  'created_at': '2026-11-26T03:15:00.000000Z',
  'pending_claims_count': ?pendingClaimsCount,
};

Map<String, dynamic> claimJson({
  String status = 'pending',
  String? verifierNote,
  Map<String, dynamic>? contact,
}) => {
  'id': 7,
  'status': status,
  'proof_description': 'Di dalam dompet ada KTM atas nama saya',
  'proof_photo_url': null,
  'verifier_note': verifierNote,
  'verified_at': null,
  'created_at': '2026-11-26T04:10:00.000000Z',
  'item': itemJson(),
  'claimant': {'id': 5, 'name': 'Sari'},
  'contact': ?contact,
};
