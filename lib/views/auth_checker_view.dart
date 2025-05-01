import 'package:flutter/material.dart';
import 'package:fitclick/pages/login_page.dart';
import 'package:fitclick/pages/auth/home_page.dart';

/// AuthCheckerView is the view that displays the authentication status of the user.
class AuthCheckerView extends StatelessWidget {
  final bool isLoading;
  final bool isAuthenticated;

  const AuthCheckerView({
    super.key,
    required this.isLoading,
    required this.isAuthenticated,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return AnimatedSwitcher(
      duration: Duration(milliseconds: 300),
      child: isAuthenticated ? HomePage() : LoginPage(),
    );
  }
}