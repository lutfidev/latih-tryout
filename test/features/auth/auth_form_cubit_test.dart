import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latih_tryout/core/api/api_exception.dart';
import 'package:latih_tryout/features/auth/bloc/auth_form_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repo;

  setUp(() => repo = MockAuthRepository());

  blocTest<LoginCubit, AuthFormState>(
    'login berhasil (email dirapikan)',
    setUp: () => when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => user),
    build: () => LoginCubit(repo),
    act: (c) => c.submit(email: ' rizky@example.test ', password: 'rahasia'),
    expect: () => [
      const AuthFormState(status: FormStatus.submitting),
      AuthFormState(status: FormStatus.success, user: user),
    ],
    verify: (_) => verify(
      () => repo.login(email: 'rizky@example.test', password: 'rahasia'),
    ).called(1),
  );

  blocTest<LoginCubit, AuthFormState>(
    'error validasi tampil per field',
    setUp: () =>
        when(
          () => repo.login(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        ).thenThrow(
          const ApiException(
            statusCode: 422,
            message: 'Email atau kata sandi salah.',
            errors: {
              'email': ['Email atau kata sandi salah.'],
            },
          ),
        ),
    build: () => LoginCubit(repo),
    act: (c) => c.submit(email: 'a@b.test', password: 'x'),
    skip: 1,
    expect: () => [
      isA<AuthFormState>()
          .having((s) => s.status, 'status', FormStatus.failure)
          .having(
            (s) => s.error('email'),
            'email',
            'Email atau kata sandi salah.',
          )
          .having((s) => s.message, 'message', isNull),
    ],
  );

  blocTest<LoginCubit, AuthFormState>(
    'error jaringan tampil sebagai pesan umum',
    setUp: () => when(
      () => repo.login(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(const ApiException.network()),
    build: () => LoginCubit(repo),
    act: (c) => c.submit(email: 'a@b.test', password: 'x'),
    skip: 1,
    expect: () => [
      isA<AuthFormState>().having(
        (s) => s.message,
        'message',
        contains('Tidak dapat terhubung'),
      ),
    ],
  );

  blocTest<RegisterCubit, AuthFormState>(
    'daftar mengirim semua field',
    setUp: () => when(
      () => repo.register(
        name: any(named: 'name'),
        email: any(named: 'email'),
        password: any(named: 'password'),
        passwordConfirmation: any(named: 'passwordConfirmation'),
      ),
    ).thenAnswer((_) async => user),
    build: () => RegisterCubit(repo),
    act: (c) => c.submit(
      name: ' Rizky ',
      email: 'rizky@example.test',
      password: 'rahasia1',
      passwordConfirmation: 'rahasia1',
    ),
    expect: () => [
      const AuthFormState(status: FormStatus.submitting),
      AuthFormState(status: FormStatus.success, user: user),
    ],
    verify: (_) => verify(
      () => repo.register(
        name: 'Rizky',
        email: 'rizky@example.test',
        password: 'rahasia1',
        passwordConfirmation: 'rahasia1',
      ),
    ).called(1),
  );
}
