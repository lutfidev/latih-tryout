/// Error dari API dengan bentuk `{"message", "code?", "details?"}` atau
/// error validasi `{"message", "errors": {field: [pesan]}}`.
///
/// Klien bercabang berdasarkan [code] (stabil), bukan teks [message].
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.code,
    this.details = const {},
    this.errors = const {},
  });

  /// Tidak ada respons (offline, timeout, server mati).
  const ApiException.network([
    this.message =
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
  ]) : statusCode = null,
       code = null,
       details = const {},
       errors = const {};

  final int? statusCode;
  final String message;

  /// Contoh: `not_enough_questions`, `session_finished`, `session_in_progress`.
  final String? code;
  final Map<String, dynamic> details;

  /// Error validasi per field (HTTP 422).
  final Map<String, List<String>> errors;

  bool get isNetwork => statusCode == null;
  bool get isUnauthenticated => statusCode == 401;
  bool get isValidation => statusCode == 422 && errors.isNotEmpty;

  /// Pesan pertama untuk satu field, atau null.
  String? fieldError(String field) {
    final list = errors[field];
    return list == null || list.isEmpty ? null : list.first;
  }

  factory ApiException.fromResponse(int statusCode, Object? body) {
    final map = body is Map
        ? body.cast<String, dynamic>()
        : const <String, dynamic>{};
    final rawErrors = map['errors'];
    final errors = <String, List<String>>{};
    if (rawErrors is Map) {
      rawErrors.forEach((key, value) {
        if (value is List) {
          errors[key.toString()] = value.map((e) => e.toString()).toList();
        }
      });
    }
    final details = map['details'];
    return ApiException(
      statusCode: statusCode,
      message: (map['message'] as String?)?.trim().isNotEmpty == true
          ? map['message'] as String
          : _fallbackMessage(statusCode),
      code: map['code'] as String?,
      details: details is Map ? details.cast<String, dynamic>() : const {},
      errors: errors,
    );
  }

  static String _fallbackMessage(int status) => switch (status) {
    401 => 'Sesi masuk Anda berakhir. Silakan masuk lagi.',
    404 => 'Data tidak ditemukan.',
    429 => 'Terlalu banyak percobaan. Coba lagi sebentar lagi.',
    >= 500 => 'Terjadi gangguan di server. Coba lagi nanti.',
    _ => 'Permintaan gagal (HTTP $status).',
  };

  @override
  String toString() => 'ApiException($statusCode, $code, $message)';
}
