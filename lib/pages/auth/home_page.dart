import 'package:flutter/material.dart';
import 'package:fitclick/views/home_view.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/main.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = AuthController(supabase: supabase);

    return HomeView(
      authController: authController,
      onUserProfilePressed: () {
        Navigator.of(context).pushNamed('/user');
      },
      onWorkoutsPressed: () {
        Navigator.of(context).pushNamed('/workouts');
      },
    );
  }
}