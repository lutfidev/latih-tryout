import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_exception.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/auth_repository.dart';

enum AuthStatus {
  /// Token sedang diperiksa ke `/auth/me`.
  unknown,
  authenticated,
  unauthenticated,

  /// Token ada tetapi server tidak bisa dihubungi.
  failure,
}

class AuthState extends Equatable {
  const AuthState._(this.status, {this.user, this.message});

  const AuthState.unknown() : this._(AuthStatus.unknown);
  const AuthState.authenticated(User user)
    : this._(AuthStatus.authenticated, user: user);
  const AuthState.unauthenticated({String? message})
    : this._(AuthStatus.unauthenticated, message: message);
  const AuthState.failure(String message)
    : this._(AuthStatus.failure, message: message);

  final AuthStatus status;
  final User? user;

  /// Contoh: "Sesi masuk Anda berakhir" atau pesan error jaringan.
  final String? message;

  @override
  List<Object?> get props => [status, user, message];
}

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Aplikasi dibuka (atau "Coba lagi"): periksa token tersimpan.
final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

/// Login/daftar berhasil; token sudah disimpan oleh repository.
final class AuthLoggedIn extends AuthEvent {
  const AuthLoggedIn(this.user);

  final User user;

  @override
  List<Object?> get props => [user];
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Server menjawab 401 untuk request bertoken.
final class AuthSessionExpired extends AuthEvent {
  const AuthSessionExpired();
}

/// Status masuk aplikasi. Bloc karena alurnya punya beberapa sumber
/// kejadian (start, login, logout, 401 dari klien API).
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._auth) : super(const AuthState.unknown()) {
    on<AuthStarted>(_onStarted);
    on<AuthLoggedIn>(
      (event, emit) => emit(AuthState.authenticated(event.user)),
    );
    on<AuthLogoutRequested>(_onLogout);
    on<AuthSessionExpired>(_onExpired);
  }

  final AuthRepository _auth;

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthState.unknown());
    if (!await _auth.hasToken()) {
      emit(const AuthState.unauthenticated());
      return;
    }
    try {
      emit(AuthState.authenticated(await _auth.me()));
    } on ApiException catch (e) {
      if (e.isUnauthenticated) {
        await _auth.clearToken();
        emit(const AuthState.unauthenticated());
      } else {
        emit(AuthState.failure(e.message));
      }
    }
  }

  Future<void> _onLogout(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _auth.logout();
    } on ApiException {
      // Token lokal tetap dihapus oleh repository.
    }
    emit(const AuthState.unauthenticated());
  }

  Future<void> _onExpired(
    AuthSessionExpired event,
    Emitter<AuthState> emit,
  ) async {
    if (state.status != AuthStatus.authenticated) return;
    await _auth.clearToken();
    emit(
      const AuthState.unauthenticated(
        message: 'Sesi masuk Anda berakhir. Silakan masuk lagi.',
      ),
    );
  }
}
