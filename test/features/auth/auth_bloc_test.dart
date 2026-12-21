import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latih_tryout/core/api/api_exception.dart';
import 'package:latih_tryout/features/auth/bloc/auth_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockAuthRepository repo;

  setUp(() {
    repo = MockAuthRepository();
    when(() => repo.clearToken()).thenAnswer((_) async {});
  });

  group('AuthStarted', () {
    blocTest<AuthBloc, AuthState>(
      'tanpa token: tidak masuk',
      setUp: () => when(() => repo.hasToken()).thenAnswer((_) async => false),
      build: () => AuthBloc(repo),
      act: (b) => b.add(const AuthStarted()),
      expect: () => [
        const AuthState.unknown(),
        const AuthState.unauthenticated(),
      ],
      verify: (_) => verifyNever(() => repo.me()),
    );

    blocTest<AuthBloc, AuthState>(
      'token valid: masuk dengan data /auth/me',
      setUp: () {
        when(() => repo.hasToken()).thenAnswer((_) async => true);
        when(() => repo.me()).thenAnswer((_) async => user);
      },
      build: () => AuthBloc(repo),
      act: (b) => b.add(const AuthStarted()),
      expect: () => [const AuthState.unknown(), AuthState.authenticated(user)],
    );

    blocTest<AuthBloc, AuthState>(
      'token kedaluwarsa (401): token dihapus',
      setUp: () {
        when(() => repo.hasToken()).thenAnswer((_) async => true);
        when(() => repo.me()).thenThrow(
          const ApiException(statusCode: 401, message: 'Unauthenticated.'),
        );
      },
      build: () => AuthBloc(repo),
      act: (b) => b.add(const AuthStarted()),
      expect: () => [
        const AuthState.unknown(),
        const AuthState.unauthenticated(),
      ],
      verify: (_) => verify(() => repo.clearToken()).called(1),
    );

    blocTest<AuthBloc, AuthState>(
      'server tidak terjangkau: failure, token tetap',
      setUp: () {
        when(() => repo.hasToken()).thenAnswer((_) async => true);
        when(() => repo.me()).thenThrow(const ApiException.network());
      },
      build: () => AuthBloc(repo),
      act: (b) => b.add(const AuthStarted()),
      expect: () => [
        const AuthState.unknown(),
        isA<AuthState>().having((s) => s.status, 'status', AuthStatus.failure),
      ],
      verify: (_) => verifyNever(() => repo.clearToken()),
    );
  });

  blocTest<AuthBloc, AuthState>(
    'AuthLoggedIn lalu logout',
    setUp: () => when(() => repo.logout()).thenAnswer((_) async {}),
    build: () => AuthBloc(repo),
    act: (b) => b
      ..add(AuthLoggedIn(user))
      ..add(const AuthLogoutRequested()),
    expect: () => [
      AuthState.authenticated(user),
      const AuthState.unauthenticated(),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    '401 saat masuk: keluar dengan pesan',
    build: () => AuthBloc(repo),
    seed: () => AuthState.authenticated(user),
    act: (b) => b.add(const AuthSessionExpired()),
    expect: () => [
      const AuthState.unauthenticated(
        message: 'Sesi masuk Anda berakhir. Silakan masuk lagi.',
      ),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    '401 saat belum masuk diabaikan',
    build: () => AuthBloc(repo),
    seed: () => const AuthState.unauthenticated(),
    act: (b) => b.add(const AuthSessionExpired()),
    expect: () => <AuthState>[],
  );
}
