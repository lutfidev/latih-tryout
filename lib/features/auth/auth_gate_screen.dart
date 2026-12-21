import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import '../../widgets/state_views.dart';
import 'bloc/auth_bloc.dart';

/// Ditampilkan saat token sedang diperiksa (atau server tidak terjangkau)
/// sebelum membuka layar yang butuh login.
class AuthGateScreen extends StatelessWidget {
  const AuthGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: state.status == AuthStatus.failure
                ? ErrorView(
                    message:
                        state.message ?? 'Tidak dapat terhubung ke server.',
                    onRetry: () =>
                        context.read<AuthBloc>().add(const AuthStarted()),
                  )
                : const LoadingView(),
          ),
        ),
      ),
    );
  }
}
