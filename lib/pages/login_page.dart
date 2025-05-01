import 'package:flutter/material.dart';
import 'package:fitclick/views/login_view.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/main.dart';
import 'package:fitclick/pages/register_page.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// LoginPage is a widget that displays the login form and handles user authentication.
/// It uses the AuthController to manage authentication state and perform login actions.
/// It also provides feedback to the user upon successful login or errors.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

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
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(
              '${AppLocalizations.of(context)!.loginError}: ${e.toString()}'
            )),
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
