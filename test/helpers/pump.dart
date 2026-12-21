import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:latih_tryout/core/theme/app_theme.dart';
import 'package:latih_tryout/data/repositories/auth_repository.dart';
import 'package:latih_tryout/data/repositories/exam_session_repository.dart';
import 'package:latih_tryout/data/repositories/skd_repository.dart';
import 'package:latih_tryout/features/auth/bloc/auth_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'mocks.dart';

/// Pasang [screen] di `/` dengan repository tiruan dan rute lain sebagai penanda.
Future<GoRouter> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  required AuthBloc auth,
  SkdRepository? skd,
  ExamSessionRepository? sessions,
  AuthRepository? authRepository,
  Size size = const Size(390, 2400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => screen),
      for (final path in ['/persiapan', '/masuk', '/daftar', '/ujian/:id'])
        GoRoute(path: path, builder: (_, s) => Text('rute ${s.uri}')),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(
          value: authRepository ?? MockAuthRepository(),
        ),
        RepositoryProvider<SkdRepository>.value(
          value: skd ?? MockSkdRepository(),
        ),
        RepositoryProvider<ExamSessionRepository>.value(
          value: sessions ?? MockExamSessionRepository(),
        ),
      ],
      child: BlocProvider<AuthBloc>.value(
        value: auth,
        child: MaterialApp.router(theme: buildAppTheme(), routerConfig: router),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}
