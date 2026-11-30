class ApiConfig {
  /// Emulator Android memakai 10.0.2.2 untuk menjangkau localhost laptop.
  /// Untuk HP fisik, jalankan dengan:
  /// flutter run --dart-define=API_BASE_URL=http://IP-LAPTOP:8000/api
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api',
  );
}
