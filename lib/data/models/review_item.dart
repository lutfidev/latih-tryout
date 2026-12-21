import 'package:equatable/equatable.dart';

import 'json.dart';

enum ReviewStatus {
  correct,
  wrong,
  empty,
  answered,

  /// Hanya sebagai filter `status=doubtful`, tidak pernah dikirim sebagai status soal.
  doubtful;

  static ReviewStatus parse(String value) =>
      ReviewStatus.values.firstWhere((s) => s.name == value);
}

/// Skema `ReviewItem`: soal dengan kunci/bobot dan pembahasan (setelah selesai).
class ReviewItem extends Equatable {
  const ReviewItem({
    required this.number,
    required this.subtest,
    required this.body,
    required this.doubtful,
    required this.status,
    required this.score,
    required this.maxPoints,
    required this.options,
    this.topic,
    this.explanation,
    this.answer,
  });

  final int number;
  final String subtest;
  final String? topic;
  final String body;
  final String? explanation;
  final String? answer;
  final bool doubtful;
  final ReviewStatus status;
  final int score;
  final int maxPoints;
  final List<ReviewOption> options;

  factory ReviewItem.fromJson(Json json) => ReviewItem(
    number: (json['number'] as num).toInt(),
    subtest: json['subtest'] as String,
    topic: json['topic'] as String?,
    body: json['body'] as String,
    explanation: json['explanation'] as String?,
    answer: json['answer'] as String?,
    doubtful: json['doubtful'] as bool,
    status: ReviewStatus.parse(json['status'] as String),
    score: (json['score'] as num).toInt(),
    maxPoints: (json['max_points'] as num).toInt(),
    options: asList(json['options'], ReviewOption.fromJson),
  );

  @override
  List<Object?> get props => [
    number,
    subtest,
    topic,
    body,
    explanation,
    answer,
    doubtful,
    status,
    score,
    maxPoints,
    options,
  ];
}

class ReviewOption extends Equatable {
  const ReviewOption({
    required this.label,
    required this.body,
    this.isCorrect,
    this.weight,
  });

  final String label;
  final String body;

  /// Hanya subtes berkunci.
  final bool? isCorrect;

  /// Hanya subtes berbobot.
  final int? weight;

  factory ReviewOption.fromJson(Json json) => ReviewOption(
    label: json['label'] as String,
    body: json['body'] as String,
    isCorrect: json['is_correct'] as bool?,
    weight: asIntOrNull(json['weight']),
  );

  @override
  List<Object?> get props => [label, body, isCorrect, weight];
}
