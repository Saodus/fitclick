import 'dart:async';

import 'package:fitclick/pages/register_page.dart';
import 'package:fitclick/pages/login_page.dart';
import 'package:fitclick/pages/auth/user_page.dart';
import 'package:fitclick/pages/auth/home_page.dart';
import 'package:flutter/material.dart';
import 'package:supabase_auth_ui/supabase_auth_ui.dart';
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

  // This widget is the root of your application.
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
          builder: (context) => AuthChecker(),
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
      default:
        return MaterialPageRoute(
          builder: (context) => AuthChecker()
        );
    }
  }
}

class AuthChecker extends StatefulWidget {
  @override
  _AuthCheckerState createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  bool _isLoading = true;
  bool _isAuthenticated = false;
  late final StreamSubscription<AuthState> _authSubscription;
  @override
  void initState(){
    super.initState();
    _checkAuthStatus();

    _authSubscription = supabase.auth.onAuthStateChange.listen((event) {
      _checkAuthStatus();
    });
  }

  Future<void> _checkAuthStatus() async {
    try {
      final session = supabase.auth.currentSession;
      setState(() {
        _isAuthenticated = session != null;
      });
    } catch (e) {
      print('Error checking auth status: $e');
      setState(() {
        _isAuthenticated = false;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    return _isAuthenticated ? UserPage() : LoginPage();
  }
}