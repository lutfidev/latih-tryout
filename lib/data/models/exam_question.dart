import 'package:equatable/equatable.dart';

import 'json.dart';

/// Skema `ExamQuestion`: soal selama ujian, tanpa kunci atau bobot.
class ExamQuestion extends Equatable {
  const ExamQuestion({
    required this.number,
    required this.subtest,
    required this.body,
    required this.options,
    required this.doubtful,
    this.topic,
    this.answer,
    this.answeredAt,
  });

  final int number;
  final String subtest;
  final String? topic;

  /// Markdown sederhana (paragraf, tabel).
  final String body;
  final List<QuestionOption> options;

  /// Label pilihan terpilih (`rules.option_labels`), atau null.
  final String? answer;
  final bool doubtful;
  final DateTime? answeredAt;

  factory ExamQuestion.fromJson(Json json) => ExamQuestion(
    number: (json['number'] as num).toInt(),
    subtest: json['subtest'] as String,
    topic: json['topic'] as String?,
    body: json['body'] as String,
    options: asList(json['options'], QuestionOption.fromJson),
    answer: json['answer'] as String?,
    doubtful: json['doubtful'] as bool,
    answeredAt: parseDateOrNull(json['answered_at']),
  );

  @override
  List<Object?> get props => [
    number,
    subtest,
    topic,
    body,
    options,
    answer,
    doubtful,
    answeredAt,
  ];
}

class QuestionOption extends Equatable {
  const QuestionOption({required this.label, required this.body});

  final String label;
  final String body;

  factory QuestionOption.fromJson(Json json) => QuestionOption(
    label: json['label'] as String,
    body: json['body'] as String,
  );

  @override
  List<Object?> get props => [label, body];
}
