import 'dart:ui' show Size;

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:latih_tryout/data/repositories/exam_session_repository.dart';
import 'package:latih_tryout/features/auth/bloc/auth_bloc.dart';
import 'package:latih_tryout/features/persiapan/persiapan_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump.dart';

void main() {
  late MockSkdRepository skd;
  late MockExamSessionRepository sessions;
  late MockAuthBloc auth;

  setUpAll(() => initializeDateFormatting('id'));

  setUp(() {
    skd = MockSkdRepository();
    sessions = MockExamSessionRepository();
    auth = MockAuthBloc();
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: AuthState.authenticated(user),
    );
    when(() => skd.rules()).thenAnswer((_) async => rules);
  });

  testWidgets('data peserta dan tombol Mulai Ujian setelah persetujuan', (
    tester,
  ) async {
    when(
      () => sessions.list(),
    ).thenAnswer((_) async => page([session(status: 'finished', sequence: 1)]));
    when(() => sessions.start()).thenAnswer(
      (_) async => StartedSession(session: session(id: 'BARU'), created: true),
    );
    await pumpScreen(
      tester,
      const PersiapanScreen(),
      auth: auth,
      skd: skd,
      sessions: sessions,
    );

    expect(find.text(user.name), findsOneWidget);
    expect(find.text(user.participantNumber), findsOneWidget);
    expect(find.text('14 Maret 2001'), findsOneWidget);
    expect(find.textContaining('Sesi 2 · '), findsOneWidget);
    expect(
      find.text(
        '${rules.durationMinutes} menit · ${rules.totalQuestions} soal',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Centang persetujuan untuk mengaktifkan tombol.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Mulai Ujian'));
    await tester.pump();
    verifyNever(() => sessions.start());

    await tester.tap(find.textContaining('Saya telah membaca'));
    await tester.pumpAndSettle();
    expect(
      find.text('Centang persetujuan untuk mengaktifkan tombol.'),
      findsNothing,
    );

    await tester.tap(find.text('Mulai Ujian'));
    await tester.pumpAndSettle();
    verify(() => sessions.start()).called(1);
    expect(find.text('rute /ujian/BARU'), findsOneWidget);
  });

  testWidgets('sesi berjalan: Lanjutkan Ujian tanpa persetujuan ulang', (
    tester,
  ) async {
    when(() => sessions.list())
        .thenAnswer((_) async => page([session(sequence: 3)]));
    await pumpScreen(
      tester,
      const PersiapanScreen(),
      auth: auth,
      skd: skd,
      sessions: sessions,
    );

    expect(find.textContaining('Sesi 3', findRichText: true), findsWidgets);
    expect(find.textContaining('Saya telah membaca'), findsNothing);
    await tester.tap(find.text('Lanjutkan Ujian'));
    await tester.pumpAndSettle();
    expect(find.text('rute /ujian/${session().id}'), findsOneWidget);
  });

  testWidgets('tablet 834 menampilkan baris Jenis tes', (tester) async {
    when(() => sessions.list()).thenAnswer((_) async => page([]));
    await pumpScreen(
      tester,
      const PersiapanScreen(),
      auth: auth,
      skd: skd,
      sessions: sessions,
      size: const Size(834, 2400),
    );
    expect(find.text('Jenis tes'), findsOneWidget);
    expect(find.text(user.name), findsNWidgets(2)); // header + data peserta
  });
}
