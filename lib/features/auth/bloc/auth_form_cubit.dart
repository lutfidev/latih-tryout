import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/auth_repository.dart';

enum FormStatus { idle, submitting, success, failure }

/// State form Masuk/Daftar: error per field dari 422, atau pesan umum.
class AuthFormState extends Equatable {
  const AuthFormState({
    this.status = FormStatus.idle,
    this.fieldErrors = const {},
    this.message,
    this.user,
  });

  final FormStatus status;
  final Map<String, List<String>> fieldErrors;
  final String? message;
  final User? user;

  bool get submitting => status == FormStatus.submitting;

  String? error(String field) {
    final list = fieldErrors[field];
    return list == null || list.isEmpty ? null : list.first;
  }

  @override
  List<Object?> get props => [status, fieldErrors, message, user];
}

/// Dasar Cubit form auth: jalankan request, petakan error API ke state.
abstract class _AuthFormCubit extends Cubit<AuthFormState> {
  _AuthFormCubit(this.auth) : super(const AuthFormState());

  final AuthRepository auth;

  Future<void> run(Future<User> Function() request, String fallback) async {
    if (state.submitting) return;
    emit(const AuthFormState(status: FormStatus.submitting));
    try {
      final user = await request();
      emit(AuthFormState(status: FormStatus.success, user: user));
    } on ApiException catch (e) {
      emit(
        e.isValidation
            ? AuthFormState(status: FormStatus.failure, fieldErrors: e.errors)
            : AuthFormState(status: FormStatus.failure, message: e.message),
      );
    } catch (_) {
      emit(AuthFormState(status: FormStatus.failure, message: fallback));
    }
  }
}

/// Form Masuk (`POST /auth/token`).
class LoginCubit extends _AuthFormCubit {
  LoginCubit(super.auth);

  Future<void> submit({required String email, required String password}) => run(
    () => auth.login(email: email.trim(), password: password),
    'Gagal masuk. Periksa koneksi Anda.',
  );
}

/// Form Daftar (`POST /auth/register` dengan `device_name`).
class RegisterCubit extends _AuthFormCubit {
  RegisterCubit(super.auth);

  Future<void> submit({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) => run(
    () => auth.register(
      name: name.trim(),
      email: email.trim(),
      password: password,
      passwordConfirmation: passwordConfirmation,
    ),
    'Gagal mendaftar. Periksa koneksi Anda.',
  );
}
