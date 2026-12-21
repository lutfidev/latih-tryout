import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';

import '../../widgets/widgets.dart';
import 'auth_layout.dart';
import 'bloc/auth_bloc.dart';
import 'bloc/auth_form_cubit.dart';

/// Layar Daftar (`/daftar?next=`).
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key, this.next});

  final String? next;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegisterCubit(context.read()),
      child: _RegisterForm(next: next),
    );
  }
}

class _RegisterForm extends StatefulWidget {
  const _RegisterForm({this.next});

  final String? next;

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirmation]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() => context.read<RegisterCubit>().submit(
    name: _name.text,
    email: _email.text,
    password: _password.text,
    passwordConfirmation: _confirmation.text,
  );

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, AuthFormState>(
      listenWhen: (a, b) => b.status == FormStatus.success,
      listener: (context, state) =>
          context.read<AuthBloc>().add(AuthLoggedIn(state.user!)),
      builder: (context, state) => AuthLayout(
        title: 'Daftar',
        subtitle:
            'Buat akun peserta untuk menyimpan sesi dan nilai simulasi Anda.',
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (state.message != null) ...[
                AppAlert.text(state.message!, tone: AppAlertTone.danger),
                const SizedBox(height: 20),
              ],
              AppTextField(
                label: 'Nama lengkap',
                controller: _name,
                error: state.error('name'),
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
              ),
              const SizedBox(height: 20),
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
                hint: 'Minimal 8 karakter.',
                obscureText: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
              ),
              const SizedBox(height: 20),
              AppTextField(
                label: 'Ulangi kata sandi',
                controller: _confirmation,
                error: state.error('password_confirmation'),
                obscureText: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: state.submitting ? 'Memproses…' : 'Daftar',
                size: AppButtonSize.lg,
                fullWidth: true,
                loading: state.submitting,
                onPressed: _submit,
              ),
              const SizedBox(height: 20),
              AuthSwitchLink(
                question: 'Sudah punya akun?',
                action: 'Masuk',
                onTap: () => context.go(
                  Uri(
                    path: '/masuk',
                    queryParameters: widget.next == null
                        ? null
                        : {'next': widget.next!},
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
