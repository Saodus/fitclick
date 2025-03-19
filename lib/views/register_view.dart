import 'package:flutter/material.dart';
import 'package:fitclick/controllers/auth_controller.dart';

class RegisterView extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final AuthController authController;
  final Function(String) onError;
  final VoidCallback onSuccess;

  RegisterView({
    super.key,
    required this.authController,
    required this.onError,
    required this.onSuccess,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(labelText: 'Email'),
            ),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                try {
                  await authController.signUp(
                    email: emailController.text,
                    password: passwordController.text,
                  );
                  onSuccess();
                } catch (e) {
                  onError(e.toString());
                }
              },
              child: Text('Register'),
            ),
          ],
        ),
      ),
    );
  }
}