import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latih_tryout/core/api/api_exception.dart';
import 'package:latih_tryout/data/repositories/exam_session_repository.dart';
import 'package:latih_tryout/features/persiapan/bloc/persiapan_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockSkdRepository skd;
  late MockExamSessionRepository sessions;
  final now = DateTime.utc(2026, 12, 1, 2, 30);

  PersiapanBloc build() =>
      PersiapanBloc(skd: skd, sessions: sessions, clock: () => now);

  setUp(() {
    skd = MockSkdRepository();
    sessions = MockExamSessionRepository();
    when(() => skd.rules()).thenAnswer((_) async => rules);
  });

  blocTest<PersiapanBloc, PersiapanState>(
    'tanpa sesi: Sesi 1, waktu sekarang, belum setuju',
    setUp: () => when(() => sessions.list()).thenAnswer((_) async => page([])),
    build: build,
    act: (b) => b.add(const PersiapanStarted()),
    expect: () => [
      const PersiapanState(),
      PersiapanState(
        status: PersiapanStatus.ready,
        rules: rules,
        sessionTime: now,
      ),
    ],
    verify: (b) {
      expect(b.state.sequence, 1);
      expect(b.state.canStart, isFalse);
    },
  );

  blocTest<PersiapanBloc, PersiapanState>(
    'sesi terakhir selesai: nomor sesi berikutnya',
    setUp: () => when(
      () => sessions.list(),
    ).thenAnswer((_) async => page([session(status: 'finished', sequence: 3)])),
    build: build,
    act: (b) => b.add(const PersiapanStarted()),
    verify: (b) {
      expect(b.state.sequence, 4);
      expect(b.state.running, isNull);
    },
  );

  blocTest<PersiapanBloc, PersiapanState>(
    'sesi berjalan: tampil sebagai lanjutkan dengan waktu mulainya',
    setUp: () =>
        when(() => sessions.list())
            .thenAnswer((_) async => page([session(sequence: 2)])),
    build: build,
    act: (b) => b.add(const PersiapanStarted()),
    verify: (b) {
      expect(b.state.running?.sequence, 2);
      expect(b.state.sequence, 2);
      expect(b.state.sessionTime, session().startedAt);
      expect(b.state.canStart, isFalse);
    },
  );

  blocTest<PersiapanBloc, PersiapanState>(
    'gagal memuat',
    setUp: () =>
        when(() => sessions.list()).thenThrow(const ApiException.network()),
    build: build,
    act: (b) => b.add(const PersiapanStarted()),
    skip: 1,
    expect: () => [
      isA<PersiapanState>().having(
        (s) => s.status,
        'status',
        PersiapanStatus.failure,
      ),
    ],
  );

  blocTest<PersiapanBloc, PersiapanState>(
    'setuju lalu mulai ujian',
    setUp: () => when(() => sessions.start()).thenAnswer(
      (_) async => StartedSession(session: session(), created: true),
    ),
    build: build,
    seed: () => PersiapanState(
      status: PersiapanStatus.ready,
      rules: rules,
      sessionTime: now,
    ),
    act: (b) => b
      ..add(const PersiapanAgreementChanged(true))
      ..add(const PersiapanExamStartRequested()),
    expect: () => [
      PersiapanState(
        status: PersiapanStatus.ready,
        rules: rules,
        sessionTime: now,
        agreed: true,
      ),
      PersiapanState(
        status: PersiapanStatus.ready,
        rules: rules,
        sessionTime: now,
        agreed: true,
        starting: true,
      ),
      PersiapanState(
        status: PersiapanStatus.ready,
        rules: rules,
        sessionTime: now,
        agreed: true,
        startedSession: session(),
      ),
    ],
  );

  blocTest<PersiapanBloc, PersiapanState>(
    'tidak mulai tanpa persetujuan',
    build: build,
    seed: () => PersiapanState(
      status: PersiapanStatus.ready,
      rules: rules,
      sessionTime: now,
    ),
    act: (b) => b.add(const PersiapanExamStartRequested()),
    expect: () => <PersiapanState>[],
    verify: (_) => verifyNever(() => sessions.start()),
  );

  blocTest<PersiapanBloc, PersiapanState>(
    'bank soal belum cukup: pesan dari code, bukan message',
    setUp: () => when(() => sessions.start()).thenThrow(
      const ApiException(
        statusCode: 422,
        message: 'Teks apa pun',
        code: 'not_enough_questions',
      ),
    ),
    build: build,
    seed: () => PersiapanState(
      status: PersiapanStatus.ready,
      rules: rules,
      sessionTime: now,
      agreed: true,
    ),
    act: (b) => b.add(const PersiapanExamStartRequested()),
    skip: 1,
    expect: () => [
      isA<PersiapanState>()
          .having((s) => s.starting, 'starting', isFalse)
          .having(
            (s) => s.startError,
            'startError',
            'Bank soal belum cukup untuk satu sesi simulasi. Coba lagi nanti.',
          ),
    ],
  );
}
