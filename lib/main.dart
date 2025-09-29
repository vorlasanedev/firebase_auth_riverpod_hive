import 'package:firebase_auth_riverpod_hive/firebase_options.dart';
import 'package:firebase_auth_riverpod_hive/models/user_model.dart';
import 'package:firebase_auth_riverpod_hive/screen/login_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // print("Firebase initialization error: $e");
    // Handle the error appropriately (e.g., display an error message)
  }
  await Hive.initFlutter();
  Hive.registerAdapter(UserModelAdapter());
  await Hive.openBox<UserModel>('userBox');

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Your App Title',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LoginScreen(), // Set LoginScreen as the initial screen
    );
  }
}
