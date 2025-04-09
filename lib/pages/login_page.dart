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
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    return LoginView(
      emailController: emailController,
      passwordController: passwordController,
      onLoginPressed: () async {
        try {
          await authController.signIn(
            email: emailController.text,
            password: passwordController.text,
          );
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => HomePage()),
            (route) => false,
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Login error: ${e.toString()}')),
          );
        }
      },
      onRegisterPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => RegistrationPage()),
        );
      },
    );
  }
}
