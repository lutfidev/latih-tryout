import '../../core/api/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../models/json.dart';
import '../models/user.dart';

/// Auth dengan token Sanctum (`POST /auth/token`), disimpan di [TokenStorage].
class AuthRepository {
  AuthRepository({
    required this._api,
    required this._tokens,
    required this.deviceName,
  });

  final ApiClient _api;
  final TokenStorage _tokens;

  /// Dikirim sebagai `device_name`, nama token di server.
  final String deviceName;

  Future<bool> hasToken() async => (await _tokens.read())?.isNotEmpty ?? false;

  /// `POST /auth/token`.
  Future<User> login({required String email, required String password}) async {
    final body = await _api.post(
      '/auth/token',
      body: {'email': email, 'password': password, 'device_name': deviceName},
    );
    return _storeAuth(body);
  }

  /// `POST /auth/register` dengan `device_name` (respons berisi token).
  Future<User> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final body = await _api.post(
      '/auth/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'device_name': deviceName,
      },
    );
    return _storeAuth(body);
  }

  /// `GET /auth/me`.
  Future<User> me() async =>
      User.fromJson(unwrapData(await _api.get('/auth/me')));

  /// `POST /auth/logout`, lalu hapus token lokal (juga bila request gagal).
  Future<void> logout() async {
    try {
      await _api.post('/auth/logout');
    } finally {
      await _tokens.delete();
    }
  }

  Future<void> clearToken() => _tokens.delete();

  Future<User> _storeAuth(dynamic body) async {
    final auth = AuthResponse.fromJson(asJson(body));
    final token = auth.token;
    if (token == null || token.isEmpty) {
      throw StateError('Server tidak mengirim token.');
    }
    await _tokens.write(token);
    return auth.user;
  }
}
