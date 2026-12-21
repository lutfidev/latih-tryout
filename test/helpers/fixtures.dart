import 'package:latih_tryout/data/models/models.dart';

/// Aturan contoh untuk test. Angkanya sengaja kecil dan bukan aturan SKD
/// asli: test tidak boleh bergantung pada angka di config server.
const rulesJson = <String, dynamic>{
  'duration_minutes': 12,
  'warning_seconds': 60,
  'answer_grace_seconds': 3,
  'option_labels': ['A', 'B', 'C'],
  'total_questions': 7,
  'total_max_score': 31,
  'subtests': [
    {
      'key': 'twk',
      'code': 'TWK',
      'name': 'Tes Wawasan Kebangsaan',
      'description': 'Materi TWK.',
      'question_count': 2,
      'scoring': 'correct_answer',
      'correct_points': 4,
      'wrong_points': 0,
      'min_points': null,
      'max_points': null,
      'max_score': 8,
      'passing_grade': 5,
    },
    {
      'key': 'tiu',
      'code': 'TIU',
      'name': 'Tes Intelegensia Umum',
      'description': null,
      'question_count': 2,
      'scoring': 'correct_answer',
      'correct_points': 4,
      'wrong_points': 0,
      'max_score': 8,
      'passing_grade': 6,
    },
    {
      'key': 'tkp',
      'code': 'TKP',
      'name': 'Tes Karakteristik Pribadi',
      'description': 'Materi TKP.',
      'question_count': 3,
      'scoring': 'weighted',
      'correct_points': null,
      'wrong_points': null,
      'min_points': 2,
      'max_points': 5,
      'max_score': 15,
      'passing_grade': 9,
    },
  ],
};

final rules = SkdRules.fromJson(rulesJson);

const userJson = <String, dynamic>{
  'id': 7,
  'name': 'Rizky Pratama Nugroho',
  'email': 'rizky@example.test',
  'participant_number': 'SIM-26-0418-0731',
  'birth_date': '2001-03-14',
};

final user = User.fromJson(userJson);

Map<String, dynamic> sessionJson({
  String id = '01JFAKESESSION0000000000000',
  int sequence = 1,
  String status = 'in_progress',
  bool withPanel = false,
}) => {
  'id': id,
  'sequence': sequence,
  'status': status,
  'finish_reason': status == 'finished' ? 'submitted' : null,
  'started_at': '2026-12-01T02:30:00+00:00',
  'deadline_at': '2026-12-01T02:42:00+00:00',
  'finished_at': status == 'finished' ? '2026-12-01T02:40:00+00:00' : null,
  'server_time': '2026-12-01T02:31:00.123+00:00',
  'remaining_seconds': status == 'finished' ? 0 : 660,
  'duration_seconds_used': status == 'finished' ? 600 : null,
  'total_score': status == 'finished' ? 20 : null,
  'passed': status == 'finished' ? true : null,
  'rules': rulesJson,
  if (withPanel)
    'counts': {'total': 7, 'answered': 1, 'doubtful': 1, 'empty': 6},
  if (withPanel)
    'questions': [
      {'number': 1, 'subtest': 'twk', 'answered': true, 'doubtful': true},
      {'number': 2, 'subtest': 'twk', 'answered': false, 'doubtful': false},
    ],
};

ExamSession session({
  String status = 'in_progress',
  int sequence = 1,
  String id = '01JFAKESESSION0000000000000',
}) => ExamSession.fromJson(
  sessionJson(status: status, sequence: sequence, id: id),
);

Paginated<ExamSession> page(List<ExamSession> sessions) => Paginated(
  data: sessions,
  meta: PaginationMeta(
    currentPage: 1,
    lastPage: 1,
    perPage: 20,
    total: sessions.length,
  ),
);
