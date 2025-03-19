import 'package:flutter/material.dart';
import 'package:fitclick/controllers/auth_controller.dart';

class LoginView extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final AuthController authController;
  final Function(String) onError;
  final VoidCallback onSuccess;
  final VoidCallback onRegisterPressed;

  LoginView({
    super.key,
    required this.authController,
    required this.onError,
    required this.onSuccess,
    required this.onRegisterPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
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
                  await authController.signIn(
                    email: emailController.text,
                    password: passwordController.text,
                  );
                  onSuccess();
                } catch (e) {
                  onError(e.toString());
                }
              },
              child: Text('Login'),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRegisterPressed,
              child: Text('Register'),
            ),
          ],
        ),
      ),
    );
  }
}