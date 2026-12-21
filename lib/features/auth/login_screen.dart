import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';

import '../../widgets/widgets.dart';
import 'auth_layout.dart';
import 'bloc/auth_bloc.dart';
import 'bloc/auth_form_cubit.dart';

/// Layar Masuk (`/masuk?next=`).
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, this.next});

  final String? next;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(context.read()),
      child: _LoginForm(next: next),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm({this.next});

  final String? next;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() => context.read<LoginCubit>().submit(
    email: _email.text,
    password: _password.text,
  );

  @override
  Widget build(BuildContext context) {
    final expired = context.select((AuthBloc b) => b.state.message);
    return BlocConsumer<LoginCubit, AuthFormState>(
      listenWhen: (a, b) => b.status == FormStatus.success,
      listener: (context, state) =>
          context.read<AuthBloc>().add(AuthLoggedIn(state.user!)),
      builder: (context, state) => AuthLayout(
        title: 'Masuk',
        subtitle:
            'Masuk untuk memulai simulasi dan melihat riwayat nilai Anda.',
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.message != null ||
                  (expired != null && state.status == FormStatus.idle)) ...[
                AppAlert.text(
                  state.message ?? expired!,
                  tone: AppAlertTone.danger,
                ),
                const SizedBox(height: 20),
              ],
              AppTextField(
                label: 'Email',
                controller: _email,
                error: state.error('email'),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: 20),
              AppTextField(
                label: 'Kata sandi',
                controller: _password,
                error: state.error('password'),
                obscureText: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: state.submitting ? 'Memproses…' : 'Masuk',
                size: AppButtonSize.lg,
                fullWidth: true,
                loading: state.submitting,
                onPressed: _submit,
              ),
              const SizedBox(height: 20),
              AuthSwitchLink(
                question: 'Belum punya akun?',
                action: 'Daftar',
                onTap: () => context.go(
                  Uri(
                    path: '/daftar',
                    queryParameters: _nextQuery(widget.next),
                  ).toString(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Map<String, String>? _nextQuery(String? next) =>
    next == null ? null : {'next': next};
