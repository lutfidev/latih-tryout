import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../../../data/models/exam_session.dart';
import '../../../data/models/skd_rules.dart';
import '../../../data/repositories/exam_session_repository.dart';
import '../../../data/repositories/skd_repository.dart';

enum PersiapanStatus { loading, ready, failure }

class PersiapanState extends Equatable {
  const PersiapanState({
    this.status = PersiapanStatus.loading,
    this.rules,
    this.latest,
    this.sessionTime,
    this.agreed = false,
    this.starting = false,
    this.error,
    this.startError,
    this.startedSession,
  });

  final PersiapanStatus status;
  final SkdRules? rules;

  /// Sesi terbaru peserta (dari `GET /exam-sessions`), bila ada.
  final ExamSession? latest;

  /// Waktu sesi yang ditampilkan: mulai sesi berjalan, atau saat layar dibuka.
  final DateTime? sessionTime;
  final bool agreed;
  final bool starting;
  final String? error;
  final String? startError;

  /// Terisi setelah `POST /exam-sessions` berhasil: layar pindah ke ujian.
  final ExamSession? startedSession;

  /// Sesi yang masih berjalan: tombol menjadi "Lanjutkan Ujian".
  ExamSession? get running => latest?.isInProgress == true ? latest : null;

  /// Nomor sesi yang ditampilkan ("Sesi 2").
  int get sequence => running?.sequence ?? (latest?.sequence ?? 0) + 1;

  bool get canStart => running == null && agreed && !starting;

  PersiapanState copyWith({
    PersiapanStatus? status,
    SkdRules? rules,
    ExamSession? latest,
    DateTime? sessionTime,
    bool? agreed,
    bool? starting,
    String? error,
    String? Function()? startError,
    ExamSession? startedSession,
  }) => PersiapanState(
    status: status ?? this.status,
    rules: rules ?? this.rules,
    latest: latest ?? this.latest,
    sessionTime: sessionTime ?? this.sessionTime,
    agreed: agreed ?? this.agreed,
    starting: starting ?? this.starting,
    error: error ?? this.error,
    startError: startError != null ? startError() : this.startError,
    startedSession: startedSession ?? this.startedSession,
  );

  @override
  List<Object?> get props => [
    status,
    rules,
    latest,
    sessionTime,
    agreed,
    starting,
    error,
    startError,
    startedSession,
  ];
}

sealed class PersiapanEvent extends Equatable {
  const PersiapanEvent();

  @override
  List<Object?> get props => [];
}

/// Muat aturan SKD dan sesi terbaru.
final class PersiapanStarted extends PersiapanEvent {
  const PersiapanStarted();
}

final class PersiapanAgreementChanged extends PersiapanEvent {
  const PersiapanAgreementChanged(this.agreed);

  final bool agreed;

  @override
  List<Object?> get props => [agreed];
}

/// Tombol "Mulai Ujian".
final class PersiapanExamStartRequested extends PersiapanEvent {
  const PersiapanExamStartRequested();
}

/// Alur Persiapan: muat data, persetujuan tata tertib, lalu mulai sesi.
class PersiapanBloc extends Bloc<PersiapanEvent, PersiapanState> {
  PersiapanBloc({
    required this._skd,
    required this._sessions,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       super(const PersiapanState()) {
    on<PersiapanStarted>(_onStarted);
    on<PersiapanAgreementChanged>(
      (e, emit) => emit(state.copyWith(agreed: e.agreed)),
    );
    on<PersiapanExamStartRequested>(_onStart);
  }

  final SkdRepository _skd;
  final ExamSessionRepository _sessions;
  final DateTime Function() _clock;

  Future<void> _onStarted(
    PersiapanStarted event,
    Emitter<PersiapanState> emit,
  ) async {
    emit(const PersiapanState());
    try {
      final rulesFuture = _skd.rules();
      final pageFuture = _sessions.list();
      final rules = await rulesFuture;
      final page = await pageFuture;
      final latest = page.data.isEmpty ? null : page.data.first;
      final running = latest?.isInProgress == true ? latest : null;
      emit(
        PersiapanState(
          status: PersiapanStatus.ready,
          rules: rules,
          latest: latest,
          sessionTime: running?.startedAt ?? _clock(),
          agreed: running != null,
        ),
      );
    } on ApiException catch (e) {
      emit(PersiapanState(status: PersiapanStatus.failure, error: e.message));
    }
  }

  Future<void> _onStart(
    PersiapanExamStartRequested event,
    Emitter<PersiapanState> emit,
  ) async {
    if (!state.canStart) return;
    emit(state.copyWith(starting: true, startError: () => null));
    try {
      final started = await _sessions.start();
      emit(state.copyWith(starting: false, startedSession: started.session));
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          starting: false,
          startError: () => e.code == 'not_enough_questions'
              ? 'Bank soal belum cukup untuk satu sesi simulasi. Coba lagi nanti.'
              : e.isNetwork
              ? 'Gagal memulai ujian. Periksa koneksi Anda.'
              : e.message,
        ),
      );
    }
  }
}
