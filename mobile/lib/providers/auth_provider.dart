import 'package:flutter/foundation.dart';
import 'package:lostfound/core/api_client.dart';
import 'package:lostfound/core/token_storage.dart';
import 'package:lostfound/models/user.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._api, this._tokenStorage) {
    _api.onUnauthorized = _handleUnauthorized;
  }

  final ApiClient _api;
  final TokenStorage _tokenStorage;

  static const _expiredMessage =
      'Sesi Anda telah berakhir. Silakan masuk lagi.';

  AuthStatus status = AuthStatus.unknown;
  User? user;
  bool isLoading = false;
  String? errorMessage;
  String? _notice;
  bool _loggingOut = false;

  /// Pesan satu kali untuk layar login (dibaca lalu dihapus).
  String? takeNotice() {
    final notice = _notice;
    _notice = null;
    return notice;
  }

  Future<void> _handleUnauthorized() async {
    if (_loggingOut || status != AuthStatus.authenticated) return;

    await _tokenStorage.clear();
    user = null;
    status = AuthStatus.unauthenticated;
    _notice = _expiredMessage;
    notifyListeners();
  }

  /// Dipanggil saat aplikasi dibuka: cek token yang tersimpan.
  Future<void> init() async {
    final token = await _tokenStorage.read();
    if (token == null) {
      status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    try {
      final data = await _api.get('/me') as Map<String, dynamic>;
      user = User.fromJson(data['user'] as Map<String, dynamic>);
      status = AuthStatus.authenticated;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await _tokenStorage.clear();
        _notice = _expiredMessage;
      }
      status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) =>
      _authenticate('/login', {'email': email, 'password': password});

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? nim,
  }) => _authenticate('/register', {
    'name': name,
    'email': email,
    'phone': phone,
    'password': password,
    if (nim != null && nim.isNotEmpty) 'nim': nim,
  });

  Future<bool> _authenticate(String path, Map<String, dynamic> body) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await _api.post(path, body: body) as Map<String, dynamic>;
      await _tokenStorage.save(data['token'] as String);
      user = User.fromJson(data['user'] as Map<String, dynamic>);
      status = AuthStatus.authenticated;
      return true;
    } on ApiException catch (e) {
      errorMessage = e.message;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _loggingOut = true;
    try {
      await _api.post('/logout');
    } on ApiException {
      // Tetap keluar di sisi aplikasi walau server tidak terjangkau.
    }
    await _tokenStorage.clear();
    user = null;
    status = AuthStatus.unauthenticated;
    _loggingOut = false;
    notifyListeners();
  }
}
