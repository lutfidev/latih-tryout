import 'package:equatable/equatable.dart';

import 'json.dart';
import 'skd_rules.dart';

enum ExamSessionStatus {
  inProgress,
  finished;

  static ExamSessionStatus parse(String value) => switch (value) {
    'in_progress' => ExamSessionStatus.inProgress,
    'finished' => ExamSessionStatus.finished,
    _ => throw FormatException('status sesi tidak dikenal: $value'),
  };

  String get apiValue => switch (this) {
    ExamSessionStatus.inProgress => 'in_progress',
    ExamSessionStatus.finished => 'finished',
  };
}

enum FinishReason {
  submitted,
  timeout;

  static FinishReason? parse(Object? value) => switch (value) {
    'submitted' => FinishReason.submitted,
    'timeout' => FinishReason.timeout,
    _ => null,
  };
}

/// Skema `ExamSession`.
class ExamSession extends Equatable {
  const ExamSession({
    required this.id,
    required this.sequence,
    required this.status,
    required this.startedAt,
    required this.deadlineAt,
    required this.serverTime,
    required this.remainingSeconds,
    required this.rules,
    this.finishReason,
    this.finishedAt,
    this.durationSecondsUsed,
    this.totalScore,
    this.passed,
    this.counts,
    this.questions,
  });

  /// ULID.
  final String id;

  /// Nomor sesi milik peserta ("Sesi 2").
  final int sequence;
  final ExamSessionStatus status;
  final FinishReason? finishReason;
  final DateTime startedAt;
  final DateTime deadlineAt;
  final DateTime? finishedAt;

  /// Jam server saat respons dibuat (milidetik). Timer klien menghitung
  /// selisihnya dengan jam perangkat, lalu menghitung mundur ke [deadlineAt].
  final DateTime serverTime;
  final int remainingSeconds;
  final int? durationSecondsUsed;
  final int? totalScore;
  final bool? passed;

  /// Salinan aturan saat sesi dimulai.
  final SkdRules rules;
  final SessionCounts? counts;

  /// Panel nomor soal (tidak ada di daftar riwayat).
  final List<PanelQuestion>? questions;

  bool get isInProgress => status == ExamSessionStatus.inProgress;

  factory ExamSession.fromJson(Json json) => ExamSession(
    id: json['id'] as String,
    sequence: (json['sequence'] as num).toInt(),
    status: ExamSessionStatus.parse(json['status'] as String),
    finishReason: FinishReason.parse(json['finish_reason']),
    startedAt: parseDate(json['started_at']),
    deadlineAt: parseDate(json['deadline_at']),
    finishedAt: parseDateOrNull(json['finished_at']),
    serverTime: parseDate(json['server_time']),
    remainingSeconds: (json['remaining_seconds'] as num).toInt(),
    durationSecondsUsed: asIntOrNull(json['duration_seconds_used']),
    totalScore: asIntOrNull(json['total_score']),
    passed: json['passed'] as bool?,
    rules: SkdRules.fromJson(asJson(json['rules'])),
    counts: json['counts'] == null
        ? null
        : SessionCounts.fromJson(asJson(json['counts'])),
    questions: json['questions'] == null
        ? null
        : asList(json['questions'], PanelQuestion.fromJson),
  );

  @override
  List<Object?> get props => [
    id,
    sequence,
    status,
    finishReason,
    startedAt,
    deadlineAt,
    finishedAt,
    serverTime,
    remainingSeconds,
    durationSecondsUsed,
    totalScore,
    passed,
    rules,
    counts,
    questions,
  ];
}

class SessionCounts extends Equatable {
  const SessionCounts({
    required this.total,
    required this.answered,
    required this.doubtful,
    required this.empty,
  });

  final int total;
  final int answered;
  final int doubtful;
  final int empty;

  factory SessionCounts.fromJson(Json json) => SessionCounts(
    total: (json['total'] as num).toInt(),
    answered: (json['answered'] as num).toInt(),
    doubtful: (json['doubtful'] as num).toInt(),
    empty: (json['empty'] as num).toInt(),
  );

  @override
  List<Object?> get props => [total, answered, doubtful, empty];
}

/// Satu kotak di panel nomor soal.
class PanelQuestion extends Equatable {
  const PanelQuestion({
    required this.number,
    required this.subtest,
    required this.answered,
    required this.doubtful,
  });

  final int number;
  final String subtest;
  final bool answered;
  final bool doubtful;

  factory PanelQuestion.fromJson(Json json) => PanelQuestion(
    number: (json['number'] as num).toInt(),
    subtest: json['subtest'] as String,
    answered: json['answered'] as bool,
    doubtful: json['doubtful'] as bool,
  );

  @override
  List<Object?> get props => [number, subtest, answered, doubtful];
}
