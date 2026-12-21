import '../../core/api/api_client.dart';
import '../models/json.dart';
import '../models/models.dart';

/// Hasil `POST /exam-sessions`: [created] false bila sesi berjalan dilanjutkan (200).
class StartedSession {
  const StartedSession({required this.session, required this.created});

  final ExamSession session;
  final bool created;
}

/// Endpoint `/exam-sessions`.
class ExamSessionRepository {
  ExamSessionRepository(this._api);

  final ApiClient _api;

  /// `GET /exam-sessions` (terbaru dulu).
  Future<Paginated<ExamSession>> list({
    ExamSessionStatus? status,
    int? page,
  }) async {
    final body = await _api.get(
      '/exam-sessions',
      query: {'status': status?.apiValue, 'page': page},
    );
    return Paginated.fromJson(asJson(body), ExamSession.fromJson);
  }

  /// `POST /exam-sessions`: mulai sesi baru atau lanjutkan yang berjalan.
  Future<StartedSession> start() async {
    final res = await _api.send(() => _api.dio.post<dynamic>('/exam-sessions'));
    return StartedSession(
      session: ExamSession.fromJson(unwrapData(res.data)),
      created: res.statusCode == 201,
    );
  }

  /// `GET /exam-sessions/{id}`.
  Future<ExamSession> get(String id) async =>
      ExamSession.fromJson(unwrapData(await _api.get('/exam-sessions/$id')));

  /// `GET /exam-sessions/{id}/questions/{n}`.
  Future<ExamQuestion> question(String id, int number) async =>
      ExamQuestion.fromJson(
        unwrapData(await _api.get('/exam-sessions/$id/questions/$number')),
      );

  /// `PUT /exam-sessions/{id}/questions/{n}/answer`. Field null tidak dikirim,
  /// kecuali [clearAnswer] (mengirim `answer: null`).
  Future<ExamQuestion> answer(
    String id,
    int number, {
    String? answer,
    bool clearAnswer = false,
    bool? doubtful,
  }) async {
    final body = <String, dynamic>{
      if (answer != null || clearAnswer) 'answer': answer,
      'doubtful': ?doubtful,
    };
    return ExamQuestion.fromJson(
      unwrapData(
        await _api.put(
          '/exam-sessions/$id/questions/$number/answer',
          body: body,
        ),
      ),
    );
  }

  /// `POST /exam-sessions/{id}/finish`.
  Future<ExamSession> finish(String id) async => ExamSession.fromJson(
    unwrapData(await _api.post('/exam-sessions/$id/finish')),
  );

  /// `GET /exam-sessions/{id}/result`.
  Future<({ExamSession session, ExamResult result})> result(String id) async {
    final data = unwrapData(await _api.get('/exam-sessions/$id/result'));
    return (
      session: ExamSession.fromJson(asJson(data['session'])),
      result: ExamResult.fromJson(asJson(data['result'])),
    );
  }

  /// `GET /exam-sessions/{id}/review`.
  Future<Paginated<ReviewItem>> review(
    String id, {
    String? subtest,
    ReviewStatus? status,
    int? perPage,
    int? page,
  }) async {
    final body = await _api.get(
      '/exam-sessions/$id/review',
      query: {
        'subtest': subtest,
        'status': status?.name,
        'per_page': perPage,
        'page': page,
      },
    );
    return Paginated.fromJson(asJson(body), ReviewItem.fromJson);
  }
}
