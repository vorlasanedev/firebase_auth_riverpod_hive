import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth_riverpod_hive/providers/auth_state_provider.dart';

class RegisterScreen extends ConsumerWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final _formKey = GlobalKey<FormState>(); // Key for the Form widget
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          // Wrap the Column with a Form widget
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                // Use TextFormField for validation
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an email address.';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email address.';
                  }
                  return null;
                },
              ),
              TextFormField(
                // Use TextFormField for validation
                controller: passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a password.';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters.';
                  }
                  return null;
                },
              ),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // Validate the form
                    ref
                        .read(authStateProvider.notifier)
                        .register(
                          emailController.text,
                          passwordController.text,
                        );
                  }
                },
                child: const Text('Register'),
              ),
              // Display registration status (success/error)
              Consumer(
                builder: (context, ref, child) {
                  final authState = ref.watch(authStateProvider);

                  if (authState != null) {
                    return const Text(
                      'Registration Successful!',
                      style: TextStyle(color: Colors.green),
                    );
                  } else {
                    return const SizedBox.shrink(); // Or display loading/error
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
