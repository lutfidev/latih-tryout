import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_gate_screen.dart';
import '../features/auth/bloc/auth_bloc.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/komponen/komponen_screen.dart';
import '../features/landing/landing_screen.dart';
import '../features/persiapan/persiapan_screen.dart';
import '../features/ujian/ujian_placeholder_screen.dart';

/// Rute yang bisa dibuka tanpa login.
const _publicPaths = {'/', '/masuk', '/daftar', '/memuat', '/komponen'};
const _authPaths = {'/masuk', '/daftar', '/memuat'};

/// `next` hanya boleh path internal ("/..." tetapi bukan "//...").
String safeNext(String? next) =>
    next != null && next.startsWith('/') && !next.startsWith('//')
    ? next
    : '/persiapan';

/// Arah redirect berdasarkan status masuk. Null = tetap di [location].
@visibleForTesting
String? authRedirect(AuthState auth, Uri location) {
  final path = location.path;
  final next = location.queryParameters['next'];
  final isPublic = _publicPaths.contains(path);

  switch (auth.status) {
    case AuthStatus.unknown:
    case AuthStatus.failure:
      if (isPublic) return null;
      return Uri(
        path: '/memuat',
        queryParameters: {'next': location.toString()},
      ).toString();
    case AuthStatus.unauthenticated:
      if (path == '/memuat') {
        return Uri(
          path: '/masuk',
          queryParameters: {'next': safeNext(next)},
        ).toString();
      }
      if (isPublic) return null;
      return Uri(
        path: '/masuk',
        queryParameters: {'next': location.toString()},
      ).toString();
    case AuthStatus.authenticated:
      if (_authPaths.contains(path)) return safeNext(next);
      return null;
  }
}

GoRouter buildRouter(AuthBloc auth) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: _StreamListenable(auth.stream),
    redirect: (context, state) => authRedirect(auth.state, state.uri),
    routes: [
      GoRoute(path: '/', builder: (_, _) => const LandingScreen()),
      GoRoute(
        path: '/masuk',
        builder: (_, s) => LoginScreen(next: s.uri.queryParameters['next']),
      ),
      GoRoute(
        path: '/daftar',
        builder: (_, s) => RegisterScreen(next: s.uri.queryParameters['next']),
      ),
      GoRoute(path: '/memuat', builder: (_, _) => const AuthGateScreen()),
      GoRoute(path: '/persiapan', builder: (_, _) => const PersiapanScreen()),
      GoRoute(
        path: '/ujian/:id',
        builder: (_, s) =>
            UjianPlaceholderScreen(sessionId: s.pathParameters['id']!),
      ),
      if (kDebugMode)
        GoRoute(path: '/komponen', builder: (_, _) => const KomponenScreen()),
    ],
  );
}

class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    unawaited(_sub.cancel());
    super.dispose();
  }
}
