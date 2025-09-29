# firebase_auth_riverpod_hive

A new Flutter project.

# Data Model & Hive Setup

[x] 1. Data Model & Hive Setup
```
import 'package:hive/hive.dart';

part 'user_model.g.dart'; // This will be generated

@HiveType(typeId: 0) // Unique ID for the Hive type
class UserModel {
  @HiveField(0)
  final String uid;
  @HiveField(1)
  final String email;
  @HiveField(2)
  final String displayName;

  UserModel({required this.uid, required this.email, this.displayName = ''});
}

```
[x] 2. user_model.dart
```
import 'package:hive/hive.dart';

part 'user_model.g.dart'; // This will be generated

@HiveType(typeId: 0) // Unique ID for the Hive type
class UserModel {
  @HiveField(0)
  final String uid;
  @HiveField(1)
  final String email;
  @HiveField(2)
  final String displayName;

  UserModel({required this.uid, required this.email, this.displayName = ''});
}

```
[x] 3. hive setup

[x] Generate Adapter
```
flutter packages pub run build_runner build

```
[]Register Adapter and Open Box: 

```
import 'package:hive_flutter/hive_flutter.dart';
import 'package:your_app_name/models/user_model.dart'; // Import your model

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await Hive.initFlutter();
  Hive.registerAdapter(UserModelAdapter()); // Register the adapter
  await Hive.openBox<UserModel>('userBox'); // Open the box
  runApp(ProviderScope(child: MyApp()));
}

```
# Firebase connection and register ios, andriod
1. login firebase and create project
2. connect project vascode to firebase 
```
flutterfire configure
```
3. choose project

# Authentication Service (Firebase & Hive)
[] Auth Service (auth_service.dart): 
```
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:your_app_name/models/user_model.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final String _userBoxName = 'userBox';

  // Check connectivity status
  Future<bool> isConnected() async {
    final connectivityResult = await (Connectivity().checkConnectivity());
    return connectivityResult != ConnectivityResult.none;
  }

  // Register a new user
  Future<UserModel?> registerWithEmailAndPassword(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      final user = result.user;
      if (user != null) {
        final userModel = UserModel(uid: user.uid, email: user.email!);
        await cacheUser(userModel); // Cache the user data
        return userModel;
      }
      return null;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  // Sign in with email and password
  Future<UserModel?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(email: email, password: password);
      final user = result.user;

      if (user != null) {
        final userModel = UserModel(uid: user.uid, email: user.email!);
        await cacheUser(userModel); // Update cache on sign-in
        return userModel;
      }
      return null;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    await clearCachedUser();
  }

  // Cache user data to Hive
  Future<void> cacheUser(UserModel user) async {
    final box = Hive.box<UserModel>(_userBoxName);
    await box.put('currentUser', user); // Use a key to identify the user
  }

  // Get cached user data
  UserModel? getCachedUser() {
    final box = Hive.box<UserModel>(_userBoxName);
    return box.get('currentUser');
  }

  // Clear cached user data
  Future<void> clearCachedUser() async {
    final box = Hive.box<UserModel>(_userBoxName);
    await box.delete('currentUser');
  }

  //Handle login
   Future<UserModel?> handleSignIn(String email, String password) async {
      if (await isConnected()) {
        // Online: Sign in with Firebase
        return await signInWithEmailAndPassword(email, password);
      } else {
        // Offline: Get user from Hive and check credentials (simplified for example)
        final cachedUser = getCachedUser();
        if (cachedUser != null && cachedUser.email == email) { //Basic check for example
          // In real app hash password and store it locally
          return cachedUser;
        } else {
          return null; // Invalid credentials
        }
      }
    }
}

```
# Riverpod State Management
[]Auth State Provider (auth_state.dart):
```
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:your_app_name/models/user_model.dart';
import 'package:your_app_name/services/auth_service.dart';

final authStateProvider = StateNotifierProvider<AuthStateNotifier, UserModel?>((ref) {
  return AuthStateNotifier(ref.read(authServiceProvider));
});

class AuthStateNotifier extends StateNotifier<UserModel?> {
  final AuthService _authService;

  AuthStateNotifier(this._authService) : super(null) {
    // Load cached user on app start
    loadCachedUser();
  }

  Future<void> register(String email, String password) async {
    final user = await _authService.registerWithEmailAndPassword(email, password);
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

```

#  UI Components (Example)
login screen
```
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:your_app_name/providers/auth_state.dart';

class LoginScreen extends ConsumerWidget {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            ElevatedButton(
              onPressed: () {
                ref
                    .read(authStateProvider.notifier)
                    .signIn(_emailController.text, _passwordController.text);
              },
              child: Text('Login'),
            ),
            // Display error messages using Consumer
            Consumer<StateController<UserModel?>>(
              builder: (context, authState, child) {
                if (authState.state == null) {
                  return SizedBox.shrink();
                } else {
                  return Text(
                    'Login Successful',
                    style: TextStyle(color: Colors.green),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

```