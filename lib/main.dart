import 'dart:async';

import 'package:fitclick/pages/register_page.dart';
import 'package:fitclick/pages/login_page.dart';
import 'package:fitclick/pages/auth/user_page.dart';
import 'package:fitclick/pages/auth/home_page.dart';
import 'package:fitclick/pages/auth/abs_page.dart';
import 'package:fitclick/pages/auth/auth_checker_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
    await dotenv.load(fileName: ".env");
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );
    runApp(const MyApp());
  }

final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FitClick',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: "/",
      onGenerateRoute: (settings) {
        return _handleRoute(settings);
      }
    );
  }

  Route<dynamic> _handleRoute(RouteSettings settings) {
    
    final session = supabase.auth.currentSession;
    final _isAuthenticated = session != null;

    final protectedRoutes = [
      "/home",
      "/user",
      "/abs",
    ];

    final needNoAuth = [
      "/login",
      "/register",
    ];

    if (protectedRoutes.contains(settings.name) && !_isAuthenticated) {
      return MaterialPageRoute(
        builder: (context) => LoginPage(),
      );
    }

    if (needNoAuth.contains(settings.name) && _isAuthenticated) {
      return MaterialPageRoute(
        builder: (context) => UserPage(),
      );
    }

    switch (settings.name) {
      case "/":
        return MaterialPageRoute(
          builder: (context) => AuthCheckerPage(),
        );
      case "/home":
        return MaterialPageRoute(
          builder: (context) => HomePage(),
        );
      case "/user":
        return MaterialPageRoute(
          builder: (context) => UserPage(),
        );
      case "/login":
        return MaterialPageRoute(
          builder: (context) => LoginPage(),
        );
      case "/register":
        return MaterialPageRoute(
          builder: (context) => RegistrationPage(),
        );
      case "/abs":
        return MaterialPageRoute(
          builder: (context) => AbsPage(),
        );
      default:
        return MaterialPageRoute(
          builder: (context) => AuthCheckerPage()
        );
    }
  }
}