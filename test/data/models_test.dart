import 'package:flutter_test/flutter_test.dart';
import 'package:latih_tryout/data/models/models.dart';

import '../helpers/fixtures.dart';

void main() {
  test('SkdRules dibaca dari JSON openapi', () {
    expect(rules.durationMinutes, rulesJson['duration_minutes']);
    expect(rules.optionLabels, ['A', 'B', 'C']);
    expect(rules.subtests.map((s) => s.key), ['twk', 'tiu', 'tkp']);
    expect(rules.subtests.first.scoring, Scoring.correctAnswer);
    expect(rules.subtests.last.scoring, Scoring.weighted);
    expect(rules.subtests.last.minPoints, 2);
    expect(rules.subtests[1].description, isNull);
  });

  test('User membaca participant_number dan birth_date', () {
    expect(user.participantNumber, 'SIM-26-0418-0731');
    expect(user.birthDate, '2001-03-14');
    expect(User.fromJson({...userJson, 'birth_date': null}).birthDate, isNull);
  });

  test('AuthResponse dengan dan tanpa token', () {
    expect(
      AuthResponse.fromJson({'user': userJson, 'token': '1|abc'}).token,
      '1|abc',
    );
    expect(AuthResponse.fromJson({'user': userJson}).token, isNull);
  });

  test('ExamSession berjalan dengan panel nomor soal', () {
    final s = ExamSession.fromJson(sessionJson(withPanel: true));
    expect(s.isInProgress, isTrue);
    expect(s.finishReason, isNull);
    expect(s.serverTime.millisecond, 123);
    expect(s.counts!.doubtful, 1);
    expect(s.questions!.first.doubtful, isTrue);
    expect(s.rules, rules);
  });

  test('ExamSession selesai', () {
    final s = session(status: 'finished');
    expect(s.status, ExamSessionStatus.finished);
    expect(s.finishReason, FinishReason.submitted);
    expect(s.totalScore, 20);
    expect(s.questions, isNull);
  });

  test('ExamQuestion, ExamResult, dan ReviewItem', () {
    final q = ExamQuestion.fromJson({
      'number': 3,
      'subtest': 'tiu',
      'topic': null,
      'body': 'Soal',
      'options': [
        {'label': 'A', 'body': 'Satu'},
      ],
      'answer': 'A',
      'doubtful': false,
      'answered_at': '2026-12-01T02:35:00+00:00',
    });
    expect(q.options.single.label, 'A');
    expect(q.answeredAt, isNotNull);

    final r = ExamResult.fromJson({
      'total_score': 20,
      'total_max_score': 31,
      'passed': false,
      'answered': 5,
      'total_questions': 7,
      'subtests': [
        {
          'key': 'tkp',
          'code': 'TKP',
          'name': 'TKP',
          'scoring': 'weighted',
          'score': 8,
          'max_score': 15,
          'passing_grade': 9,
          'passed': false,
          'question_count': 3,
          'answered': 2,
          'empty': 1,
          'correct': null,
          'wrong': null,
          'average_points': 4,
        },
      ],
    });
    expect(r.subtests.single.averagePoints, 4.0);
    expect(r.subtests.single.correct, isNull);

    final item = ReviewItem.fromJson({
      'number': 1,
      'subtest': 'twk',
      'topic': 'Pancasila',
      'body': 'Soal',
      'explanation': 'Karena ...',
      'answer': null,
      'doubtful': true,
      'status': 'empty',
      'score': 0,
      'max_points': 4,
      'options': [
        {'label': 'A', 'body': 'Satu', 'is_correct': true, 'weight': null},
      ],
    });
    expect(item.status, ReviewStatus.empty);
    expect(item.options.single.isCorrect, isTrue);
  });

  test('Paginated membaca meta tambahan', () {
    final p = Paginated.fromJson({
      'data': [sessionJson()],
      'links': {'next': null},
      'meta': {
        'current_page': 1,
        'last_page': 2,
        'per_page': 20,
        'total': 21,
        'weighted_subtests': ['tkp'],
      },
    }, ExamSession.fromJson);
    expect(p.data, hasLength(1));
    expect(p.hasNext, isTrue);
    expect(p.extra['weighted_subtests'], ['tkp']);
  });
}
