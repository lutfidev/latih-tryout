import 'package:equatable/equatable.dart';

import 'json.dart';

enum Scoring {
  /// Satu kunci benar (TWK, TIU).
  correctAnswer,

  /// Tiap pilihan berbobot, tidak ada salah (TKP).
  weighted;

  static Scoring parse(String value) => switch (value) {
    'correct_answer' => Scoring.correctAnswer,
    'weighted' => Scoring.weighted,
    _ => throw FormatException('scoring tidak dikenal: $value'),
  };
}

/// Skema `SkdRules` (dari `config/skd.php`, atau salinan di sesi).
///
/// Angka aturan SKD hanya datang dari sini, tidak pernah ditulis di kode.
class SkdRules extends Equatable {
  const SkdRules({
    required this.durationMinutes,
    required this.warningSeconds,
    required this.answerGraceSeconds,
    required this.optionLabels,
    required this.totalQuestions,
    required this.totalMaxScore,
    required this.subtests,
  });

  final int durationMinutes;
  final int warningSeconds;
  final int answerGraceSeconds;
  final List<String> optionLabels;
  final int totalQuestions;
  final int totalMaxScore;

  /// Urutan subtes = urutan soal dalam sesi.
  final List<SkdSubtestRules> subtests;

  factory SkdRules.fromJson(Json json) => SkdRules(
    durationMinutes: (json['duration_minutes'] as num).toInt(),
    warningSeconds: (json['warning_seconds'] as num).toInt(),
    answerGraceSeconds: (json['answer_grace_seconds'] as num).toInt(),
    optionLabels: (json['option_labels'] as List).cast<String>(),
    totalQuestions: (json['total_questions'] as num).toInt(),
    totalMaxScore: (json['total_max_score'] as num).toInt(),
    subtests: asList(json['subtests'], SkdSubtestRules.fromJson),
  );

  @override
  List<Object?> get props => [
    durationMinutes,
    warningSeconds,
    answerGraceSeconds,
    optionLabels,
    totalQuestions,
    totalMaxScore,
    subtests,
  ];
}

/// Skema `SkdSubtestRules`.
class SkdSubtestRules extends Equatable {
  const SkdSubtestRules({
    required this.key,
    required this.code,
    required this.name,
    required this.questionCount,
    required this.scoring,
    required this.maxScore,
    required this.passingGrade,
    this.description,
    this.correctPoints,
    this.wrongPoints,
    this.minPoints,
    this.maxPoints,
  });

  final String key;
  final String code;
  final String name;
  final String? description;
  final int questionCount;
  final Scoring scoring;
  final int? correctPoints;
  final int? wrongPoints;
  final int? minPoints;
  final int? maxPoints;
  final int maxScore;
  final int passingGrade;

  factory SkdSubtestRules.fromJson(Json json) => SkdSubtestRules(
    key: json['key'] as String,
    code: json['code'] as String,
    name: json['name'] as String,
    description: json['description'] as String?,
    questionCount: (json['question_count'] as num).toInt(),
    scoring: Scoring.parse(json['scoring'] as String),
    correctPoints: asIntOrNull(json['correct_points']),
    wrongPoints: asIntOrNull(json['wrong_points']),
    minPoints: asIntOrNull(json['min_points']),
    maxPoints: asIntOrNull(json['max_points']),
    maxScore: (json['max_score'] as num).toInt(),
    passingGrade: (json['passing_grade'] as num).toInt(),
  );

  @override
  List<Object?> get props => [
    key,
    code,
    name,
    description,
    questionCount,
    scoring,
    correctPoints,
    wrongPoints,
    minPoints,
    maxPoints,
    maxScore,
    passingGrade,
  ];
}
