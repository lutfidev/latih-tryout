import 'dart:ui' show Size;

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latih_tryout/core/api/api_exception.dart';
import 'package:latih_tryout/features/auth/bloc/auth_bloc.dart';
import 'package:latih_tryout/features/landing/landing_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump.dart';

void main() {
  late MockSkdRepository skd;
  late MockAuthBloc auth;

  setUp(() {
    skd = MockSkdRepository();
    auth = MockAuthBloc();
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: const AuthState.unauthenticated(),
    );
  });

  testWidgets('angka di Landing berasal dari /skd/rules', (tester) async {
    when(() => skd.rules()).thenAnswer((_) async => rules);
    await pumpScreen(tester, const LandingScreen(), auth: auth, skd: skd);

    expect(
      find.text(
        'Kerjakan ${rules.totalQuestions} soal TWK, TIU, dan TKP dalam ${rules.durationMinutes} menit, '
        'lalu lihat nilai per subtes dan pembahasan setiap soal.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('TKP · ${rules.subtests.last.questionCount} soal'),
      findsOneWidget,
    );
    expect(find.text('Soal 5–${rules.totalQuestions}'), findsOneWidget);
    expect(find.text('${rules.subtests.last.passingGrade}'), findsOneWidget);
    expect(find.text('Kerjakan ${rules.totalQuestions} soal'), findsOneWidget);
    expect(
      find.textContaining(
        'Total maksimal ${rules.totalMaxScore}.',
        findRichText: true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('tombol Mulai Simulasi membuka Persiapan', (tester) async {
    when(() => skd.rules()).thenAnswer((_) async => rules);
    await pumpScreen(tester, const LandingScreen(), auth: auth, skd: skd);
    await tester.tap(find.text('Mulai Simulasi').first);
    await tester.pumpAndSettle();
    expect(find.text('rute /persiapan'), findsOneWidget);
  });

  testWidgets('error memuat aturan bisa dicoba lagi', (tester) async {
    var calls = 0;
    when(() => skd.rules()).thenAnswer((_) async {
      calls++;
      if (calls == 1) throw const ApiException.network();
      return rules;
    });
    await pumpScreen(tester, const LandingScreen(), auth: auth, skd: skd);
    expect(find.textContaining('Tidak dapat terhubung'), findsOneWidget);
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan Simulasi SKD'), findsOneWidget);
  });

  testWidgets('menu: Masuk saat belum login', (tester) async {
    when(() => skd.rules()).thenAnswer((_) async => rules);
    await pumpScreen(tester, const LandingScreen(), auth: auth, skd: skd);
    await tester.tap(find.bySemanticsLabel('Buka menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('rute /masuk'), findsOneWidget);
  });

  testWidgets('tablet 834: tombol menu menempel di kanan, grid dua kolom', (
    tester,
  ) async {
    when(() => skd.rules()).thenAnswer((_) async => rules);
    await pumpScreen(
      tester,
      const LandingScreen(),
      auth: auth,
      skd: skd,
      size: const Size(834, 2400),
    );
    expect(tester.getTopRight(find.bySemanticsLabel('Buka menu')).dx, 834 - 32);
    final twk = tester.getTopLeft(
      find.text('TWK · ${rules.subtests[0].questionCount} soal'),
    );
    final tiu = tester.getTopLeft(
      find.text('TIU · ${rules.subtests[1].questionCount} soal'),
    );
    expect(tiu.dy, twk.dy);
    expect(tiu.dx, greaterThan(twk.dx));
  });
}
