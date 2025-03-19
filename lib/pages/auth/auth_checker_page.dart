import 'package:flutter/material.dart';
import 'package:fitclick/views/auth_checker_view.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/main.dart';

class AuthCheckerPage extends StatelessWidget {
  const AuthCheckerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = AuthController(supabase: supabase);
    return AuthCheckerView(authController: authController);
  }
}