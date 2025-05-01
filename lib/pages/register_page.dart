import 'package:fitclick/pages/auth/home_page.dart';
import 'package:flutter/material.dart';
import 'package:fitclick/views/register_view.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/main.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// RegistrationPage is a widget that displays the registration form and handles user registration.
/// It uses the AuthController to manage authentication state and perform registration actions.
/// It also provides feedback to the user upon successful registration or errors.
class RegistrationPage extends StatelessWidget {
  const RegistrationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = AuthController(supabase: supabase);
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    return RegisterView(
      emailController: emailController,
      passwordController: passwordController,
      onRegisterPressed: () async {
        try {
          await authController.signUp(
            email: emailController.text,
            password: passwordController.text,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context)!.userRegistered)),
          );
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => HomePage()),
            (route) => false,
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(
              '${AppLocalizations.of(context)!.registrationError}: ${e.toString()}'
            )),
          );
        }
      },
    );
  }
}
