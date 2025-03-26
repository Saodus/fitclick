import 'package:fitclick/pages/auth/home_page.dart';
import 'package:flutter/material.dart';
import 'package:fitclick/views/login_view.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/main.dart';
import 'package:fitclick/pages/register_page.dart';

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
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => HomePage()),
          (route) => false,
        );
      },
      onRegisterPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => RegistrationPage()),
        );
      },
    );
  }
}
