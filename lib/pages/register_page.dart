import 'package:fitclick/pages/auth/home_page.dart';
import 'package:flutter/material.dart';
import 'package:fitclick/views/register_view.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/main.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
