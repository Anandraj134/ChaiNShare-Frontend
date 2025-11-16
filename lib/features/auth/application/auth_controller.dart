import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/auth_repository.dart';
import 'auth_state.dart';

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository) : super(AuthState.unknown()) {
    _init();
  }

  final AuthRepository _repository;

  Future<void> _init() async {
    try {
      final user = await _repository.restoreSession();
      if (user != null) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: user,
        );
      } else {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      state = AuthState(
        status: AuthStatus.failure,
        errorMessage: 'Failed to restore session',
      );
    }
  }

  Future<void> signInWithGoogle() async {
    state = state.copyWith(
      status: AuthStatus.authenticating,
      errorMessage: null,
    );

    try {
      final user = await _repository.signInWithGoogle();
      state = AuthState(
        status: AuthStatus.authenticated,
        user: user,
      );
    } catch (e) {
      state = AuthState(
        status: AuthStatus.failure,
        errorMessage: 'Sign-in failed',
      );
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> signOut() async {
    await _repository.clearSession();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>((ref) {
  final repository = ref.read(authRepositoryProvider);
  return AuthController(repository);
});
