import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latih_tryout/core/api/api_exception.dart';
import 'package:latih_tryout/features/auth/bloc/auth_bloc.dart';
import 'package:latih_tryout/features/auth/login_screen.dart';
import 'package:latih_tryout/features/auth/register_screen.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump.dart';

void main() {
  late MockAuthRepository repo;
  late MockAuthBloc auth;

  setUpAll(() => registerFallbackValue(const AuthStarted()));

  setUp(() {
    repo = MockAuthRepository();
    auth = MockAuthBloc();
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: const AuthState.unauthenticated(),
    );
  });

  testWidgets('login berhasil mengirim AuthLoggedIn', (tester) async {
    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => user);
    await pumpScreen(
      tester,
      const LoginScreen(),
      auth: auth,
      authRepository: repo,
    );

    await tester.enterText(
      find.bySemanticsLabel('Email'),
      'rizky@example.test',
    );
    await tester.enterText(find.bySemanticsLabel('Kata sandi'), 'rahasia');
    await tester.tap(find.text('Masuk').last);
    await tester.pumpAndSettle();

    verify(() => repo.login(email: 'rizky@example.test', password: 'rahasia'))
        .called(1);
    verify(() => auth.add(AuthLoggedIn(user))).called(1);
  });

  testWidgets('error validasi tampil di bawah field', (tester) async {
    when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(
      const ApiException(
        statusCode: 422,
        message: 'x',
        errors: {
          'email': ['Email atau kata sandi salah.'],
        },
      ),
    );
    await pumpScreen(
      tester,
      const LoginScreen(),
      auth: auth,
      authRepository: repo,
    );
    await tester.tap(find.text('Masuk').last);
    await tester.pumpAndSettle();
    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
  });

  testWidgets('Daftar menampilkan petunjuk kata sandi dan tautan Masuk', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const RegisterScreen(next: '/persiapan'),
      auth: auth,
      authRepository: repo,
    );
    expect(find.text('Minimal 8 karakter.'), findsOneWidget);
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('rute /masuk?next=%2Fpersiapan'), findsOneWidget);
  });
}
