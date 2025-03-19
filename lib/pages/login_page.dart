import 'package:flutter/material.dart';
import 'package:fitclick/views/login_view.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/main.dart';

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = AuthController(supabase: supabase);

    return LoginView(
      authController: authController,
      onError: (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login error: $error')),
        );
      },
      onSuccess: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('User logged in successfully')),
        );
        Navigator.of(context).pushReplacementNamed('/user');
      },
      onRegisterPressed: () {
        Navigator.of(context).pushNamed('/register');
      },
    );
  }
}
