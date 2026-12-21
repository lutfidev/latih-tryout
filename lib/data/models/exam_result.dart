import 'package:equatable/equatable.dart';

import 'json.dart';
import 'skd_rules.dart';

/// Skema `ExamResult`.
class ExamResult extends Equatable {
  const ExamResult({
    required this.totalScore,
    required this.totalMaxScore,
    required this.passed,
    required this.answered,
    required this.totalQuestions,
    required this.subtests,
  });

  final int totalScore;
  final int totalMaxScore;

  /// Semua subtes mencapai ambang batas.
  final bool passed;
  final int answered;
  final int totalQuestions;
  final List<SubtestResult> subtests;

  factory ExamResult.fromJson(Json json) => ExamResult(
    totalScore: (json['total_score'] as num).toInt(),
    totalMaxScore: (json['total_max_score'] as num).toInt(),
    passed: json['passed'] as bool,
    answered: (json['answered'] as num).toInt(),
    totalQuestions: (json['total_questions'] as num).toInt(),
    subtests: asList(json['subtests'], SubtestResult.fromJson),
  );

  @override
  List<Object?> get props => [
    totalScore,
    totalMaxScore,
    passed,
    answered,
    totalQuestions,
    subtests,
  ];
}

/// Skema `SubtestResult`.
class SubtestResult extends Equatable {
  const SubtestResult({
    required this.key,
    required this.code,
    required this.name,
    required this.scoring,
    required this.score,
    required this.maxScore,
    required this.passingGrade,
    required this.passed,
    required this.questionCount,
    required this.answered,
    required this.empty,
    this.correct,
    this.wrong,
    this.averagePoints,
  });

  final String key;
  final String code;
  final String name;
  final Scoring scoring;
  final int score;
  final int maxScore;
  final int passingGrade;
  final bool passed;
  final int questionCount;
  final int answered;
  final int empty;

  /// Hanya subtes berkunci.
  final int? correct;
  final int? wrong;

  /// Hanya subtes berbobot.
  final double? averagePoints;

  factory SubtestResult.fromJson(Json json) => SubtestResult(
    key: json['key'] as String,
    code: json['code'] as String,
    name: json['name'] as String,
    scoring: Scoring.parse(json['scoring'] as String),
    score: (json['score'] as num).toInt(),
    maxScore: (json['max_score'] as num).toInt(),
    passingGrade: (json['passing_grade'] as num).toInt(),
    passed: json['passed'] as bool,
    questionCount: (json['question_count'] as num).toInt(),
    answered: (json['answered'] as num).toInt(),
    empty: (json['empty'] as num).toInt(),
    correct: asIntOrNull(json['correct']),
    wrong: asIntOrNull(json['wrong']),
    averagePoints: (json['average_points'] as num?)?.toDouble(),
  );

  @override
  List<Object?> get props => [
    key,
    code,
    name,
    scoring,
    score,
    maxScore,
    passingGrade,
    passed,
    questionCount,
    answered,
    empty,
    correct,
    wrong,
    averagePoints,
  ];
}
