import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_riverpod_hive/models/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final String _userBoxName = 'userBox';

  // Remove this method if not needed
  // Future<bool> isConnected() async {
  //   final checker = InternetConnectionCheckerPlus();
  //   return await checker.hasConnection; // returns true if connected
  // }

  // Register a new user
  Future<UserModel?> registerWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = result.user;
      if (user != null) {
        final userModel = UserModel(uid: user.uid, email: user.email!);
        await cacheUser(userModel); // Cache the user data
        return userModel;
      }
      return null;
    } catch (e) {
      print('Register error: $e');
      return null;
    }
  }

  // Sign in with email and password
  Future<UserModel?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = result.user;
      if (user != null) {
        final userModel = UserModel(uid: user.uid, email: user.email!);
        await cacheUser(userModel);
        return userModel;
      }
      return null;
    } on FirebaseException catch (e) {
      if (e.code == 'user-not-found') {
        throw AuthException('User not found');
      } else if (e.code == 'wrong-password') {
        throw AuthException('Incorrect password');
      } else {
        throw AuthException('An error occurred. Please try again.');
      }
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    await clearCachedUser();
  }

  // Cache user info locally
  Future<void> cacheUser(UserModel user) async {
    final box = Hive.box<UserModel>(_userBoxName);
    await box.put('currentUser', user);
  }

  // Retrieve cached user info
  UserModel? getCachedUser() {
    final box = Hive.box<UserModel>(_userBoxName);
    return box.get('currentUser');
  }

  // Clear cached user info
  Future<void> clearCachedUser() async {
    final box = Hive.box<UserModel>(_userBoxName);
    await box.delete('currentUser');
  }

  // Sign in handling (offline/online)
  Future<UserModel?> handleSignIn(String email, String password) async {
    // Removed connectivity check
    // Always try to sign in online or fallback to cache
    // For example purposes, here's the offline fallback:
    final cachedUser = getCachedUser();
    if (cachedUser != null && cachedUser.email == email) {
      // For real apps, verify password hash instead
      return cachedUser;
    } else {
      return null; // No valid cached user
    }
  }
}

/// Custom exception class
class AuthException implements Exception {
  final String message;
  AuthException(this.message);
  @override
  String toString() => 'AuthException: $message';
}
