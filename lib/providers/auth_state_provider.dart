import 'package:firebase_auth_riverpod_hive/models/user_model.dart';
import 'package:firebase_auth_riverpod_hive/service/auth_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authStateProvider = StateNotifierProvider<AuthStateNotifier, UserModel?>((
  ref,
) {
  return AuthStateNotifier(ref.read(authServiceProvider));
});

class AuthStateNotifier extends StateNotifier<UserModel?> {
  final AuthService _authService;

  AuthStateNotifier(this._authService) : super(null) {
    // Load cached user on app start
    loadCachedUser();
  }

  Future<void> register(String email, String password) async {
    final user = await _authService.registerWithEmailAndPassword(
      email,
      password,
    );
    if (user != null) {
      state = user;
    }
  }

  Future<void> signIn(String email, String password) async {
    final user = await _authService.handleSignIn(email, password);
    if (user != null) {
      state = user;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    state = null;
  }

  Future<void> loadCachedUser() async {
    state = _authService.getCachedUser();
  }
}
