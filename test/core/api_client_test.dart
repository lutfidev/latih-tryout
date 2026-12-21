import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latih_tryout/core/api/api_client.dart';
import 'package:latih_tryout/core/api/api_exception.dart';
import 'package:latih_tryout/core/config/app_config.dart';
import 'package:latih_tryout/core/storage/token_storage.dart';
import 'package:latih_tryout/data/repositories/auth_repository.dart';
import 'package:latih_tryout/data/repositories/exam_session_repository.dart';

import '../helpers/fixtures.dart';

/// Adapter palsu: mencatat request dan menjawab dengan [handler].
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody json(int status, Object body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: ['application/json'],
  },
);

void main() {
  late MemoryTokenStorage tokens;

  ({ApiClient api, FakeAdapter adapter}) build(
    ResponseBody Function(RequestOptions o) handler,
  ) {
    final adapter = FakeAdapter(handler);
    final dio = Dio()..httpClientAdapter = adapter;
    final api = ApiClient(
      baseUrl: 'http://api.test/api/v1',
      tokenStorage: tokens,
      dio: dio,
    );
    return (api: api, adapter: adapter);
  }

  setUp(() => tokens = MemoryTokenStorage());

  test('normalizeBaseUrl membuang garis miring di akhir', () {
    expect(
      AppConfig.normalizeBaseUrl(' http://a.test/api/v1// '),
      'http://a.test/api/v1',
    );
  });

  test('menambahkan header Bearer bila token tersimpan', () async {
    tokens.token = '1|abc';
    final c = build((_) => json(200, {'data': userJson}));
    await c.api.get('/auth/me');
    final req = c.adapter.requests.single;
    expect(req.headers['Authorization'], 'Bearer 1|abc');
    expect(req.headers['Accept'], 'application/json');
    expect(req.uri.toString(), 'http://api.test/api/v1/auth/me');
  });

  test('tanpa token tidak ada header Authorization', () async {
    final c = build((_) => json(200, {'data': rulesJson}));
    await c.api.get('/skd/rules');
    expect(
      c.adapter.requests.single.headers.containsKey('Authorization'),
      isFalse,
    );
  });

  test('error alur ujian dipetakan ke ApiException dengan code', () async {
    final c = build(
      (_) => json(422, {
        'message': 'Bank soal belum cukup.',
        'code': 'not_enough_questions',
        'details': {
          'missing': {'tkp': 2},
        },
      }),
    );
    final repo = ExamSessionRepository(c.api);
    await expectLater(
      repo.start(),
      throwsA(
        isA<ApiException>()
            .having((e) => e.code, 'code', 'not_enough_questions')
            .having((e) => e.statusCode, 'status', 422)
            .having((e) => e.details['missing'], 'details', {'tkp': 2}),
      ),
    );
  });

  test('error validasi 422 dipetakan per field', () async {
    final c = build(
      (_) => json(422, {
        'message': 'Email wajib diisi.',
        'errors': {
          'email': ['Email wajib diisi.'],
        },
      }),
    );
    try {
      await c.api.post('/auth/token', body: {});
      fail('harus melempar');
    } on ApiException catch (e) {
      expect(e.isValidation, isTrue);
      expect(e.fieldError('email'), 'Email wajib diisi.');
      expect(e.fieldError('password'), isNull);
    }
  });

  test('401 untuk request bertoken memanggil onUnauthenticated', () async {
    tokens.token = '1|lama';
    var called = 0;
    final c = build((_) => json(401, {'message': 'Unauthenticated.'}));
    c.api.onUnauthenticated = () => called++;
    await expectLater(c.api.get('/auth/me'), throwsA(isA<ApiException>()));
    expect(called, 1);
  });

  test('tanpa respons menjadi error jaringan', () async {
    final dio = Dio()
      ..httpClientAdapter = FakeAdapter(
        (o) => throw DioException.connectionError(
          requestOptions: o,
          reason: 'offline',
        ),
      );
    final api = ApiClient(
      baseUrl: 'http://api.test',
      tokenStorage: tokens,
      dio: dio,
    );
    await expectLater(
      api.get('/skd/rules'),
      throwsA(
        isA<ApiException>().having((e) => e.isNetwork, 'isNetwork', true),
      ),
    );
  });

  test(
    'POST /exam-sessions membedakan sesi baru (201) dan lanjutan (200)',
    () async {
      var status = 201;
      final c = build((_) => json(status, {'data': sessionJson()}));
      final repo = ExamSessionRepository(c.api);
      expect((await repo.start()).created, isTrue);
      status = 200;
      expect((await repo.start()).created, isFalse);
    },
  );

  test('PUT answer hanya mengirim field yang diisi', () async {
    final c = build(
      (_) => json(200, {
        'data': {
          'number': 1,
          'subtest': 'twk',
          'body': 'x',
          'options': <Object>[],
          'answer': null,
          'doubtful': true,
        },
      }),
    );
    final repo = ExamSessionRepository(c.api);
    await repo.answer('S1', 1, doubtful: true);
    await repo.answer('S1', 1, clearAnswer: true);
    expect(c.adapter.requests[0].data, {'doubtful': true});
    expect(c.adapter.requests[1].data, {'answer': null});
  });

  test('login menyimpan token dari /auth/token dengan device_name', () async {
    final c = build((_) => json(201, {'user': userJson, 'token': '5|baru'}));
    final repo = AuthRepository(api: c.api, tokens: tokens, deviceName: 'Test');
    final u = await repo.login(
      email: 'rizky@example.test',
      password: 'rahasia',
    );
    expect(u, user);
    expect(tokens.token, '5|baru');
    expect(c.adapter.requests.single.data, {
      'email': 'rizky@example.test',
      'password': 'rahasia',
      'device_name': 'Test',
    });
  });

  test('logout menghapus token lokal walau server gagal', () async {
    tokens.token = '5|baru';
    final c = build((_) => json(500, {'message': 'Server error'}));
    final repo = AuthRepository(api: c.api, tokens: tokens, deviceName: 'Test');
    await expectLater(repo.logout(), throwsA(isA<ApiException>()));
    expect(tokens.token, isNull);
  });
}
