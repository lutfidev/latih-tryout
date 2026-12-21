import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'api_exception.dart';

/// Klien REST `/api/v1`. Menambahkan header `Authorization: Bearer <token>`
/// dari [TokenStorage] dan mengubah semua error menjadi [ApiException].
class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenStorage tokenStorage,
    Dio? dio,
  }) : _tokens = tokenStorage,
       dio = dio ?? Dio() {
    this.dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 30)
      ..headers = {'Accept': 'application/json', 'Accept-Language': 'id'}
      ..responseType = ResponseType.json;
    this.dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokens.read();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio dio;
  final TokenStorage _tokens;

  /// Dipanggil saat server menjawab 401 untuk request yang membawa token.
  void Function()? onUnauthenticated;

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async =>
      (await send(() => dio.get<dynamic>(path, queryParameters: _clean(query))))
          .data;

  Future<dynamic> post(String path, {Object? body}) async =>
      (await send(() => dio.post<dynamic>(path, data: body))).data;

  Future<dynamic> put(String path, {Object? body}) async =>
      (await send(() => dio.put<dynamic>(path, data: body))).data;

  /// Jalankan request dan kembalikan [Response] utuh (untuk membaca status).
  Future<Response<dynamic>> send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      return await request();
    } on DioException catch (e) {
      final res = e.response;
      if (res == null) {
        throw const ApiException.network();
      }
      final error = ApiException.fromResponse(res.statusCode ?? 0, res.data);
      if (error.isUnauthenticated &&
          e.requestOptions.headers.containsKey('Authorization')) {
        onUnauthenticated?.call();
      }
      throw error;
    }
  }

  static Map<String, dynamic>? _clean(Map<String, dynamic>? query) {
    if (query == null) return null;
    return {
      for (final entry in query.entries)
        if (entry.value != null) entry.key: entry.value,
    };
  }
}

/// Ambil objek `data` dari envelope `{"data": {...}}`.
Map<String, dynamic> unwrapData(dynamic body) {
  if (body is Map && body['data'] is Map) {
    return (body['data'] as Map).cast<String, dynamic>();
  }
  throw const ApiException(message: 'Format respons server tidak dikenali.');
}
