import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/api/api_client.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/exam_session_repository.dart';
import 'data/repositories/skd_repository.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'routing/router.dart';

/// Akar aplikasi: repository dan [AuthBloc] disediakan untuk semua layar.
class LatihTryoutApp extends StatefulWidget {
  const LatihTryoutApp({
    super.key,
    required this.api,
    required this.authRepository,
    required this.skdRepository,
    required this.examSessionRepository,
  });

  final ApiClient api;
  final AuthRepository authRepository;
  final SkdRepository skdRepository;
  final ExamSessionRepository examSessionRepository;

  @override
  State<LatihTryoutApp> createState() => _LatihTryoutAppState();
}

class _LatihTryoutAppState extends State<LatihTryoutApp> {
  late final AuthBloc _auth = AuthBloc(widget.authRepository)
    ..add(const AuthStarted());
  late final GoRouter _router = buildRouter(_auth);

  @override
  void initState() {
    super.initState();
    widget.api.onUnauthenticated = () => _auth.add(const AuthSessionExpired());
  }

  @override
  void dispose() {
    _router.dispose();
    _auth.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: widget.authRepository),
        RepositoryProvider.value(value: widget.skdRepository),
        RepositoryProvider.value(value: widget.examSessionRepository),
      ],
      child: BlocProvider.value(
        value: _auth,
        child: MaterialApp.router(
          title: 'Latih Tryout',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          routerConfig: _router,
          locale: const Locale('id'),
          supportedLocales: const [Locale('id')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
        ),
      ),
    );
  }
}
