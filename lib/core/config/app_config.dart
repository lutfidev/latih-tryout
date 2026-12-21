/// Konfigurasi build, dibaca dari `--dart-define`.
///
/// ```sh
/// flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000/api/v1
/// ```
///
/// Base URL tidak pernah ditulis di kode: tanpa `API_BASE_URL`, aplikasi
/// menampilkan layar konfigurasi.
abstract final class AppConfig {
  static const String _rawApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  /// Base URL API, contoh `https://contoh.id/api/v1` (tanpa garis miring akhir).
  static String get apiBaseUrl => normalizeBaseUrl(_rawApiBaseUrl);

  static bool get isConfigured => apiBaseUrl.isNotEmpty;

  static String normalizeBaseUrl(String value) {
    var url = value.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }
}
