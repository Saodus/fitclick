import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fitclick/pages/login_page.dart';
import 'package:fitclick/pages/auth/user_page.dart';

class AuthCheckerView extends StatefulWidget {
  final AuthController authController;

  const AuthCheckerView({
    super.key,
    required this.authController,
  });
  
  @override
  _AuthCheckerViewState createState() => _AuthCheckerViewState();
}

class _AuthCheckerViewState extends State<AuthCheckerView> {
  bool _isLoading = true;
  bool _isAuthenticated = false;
  late final StreamSubscription<AuthState> _authSubscription;
  
  @override
  void initState(){
    super.initState();
    _checkAuthStatus();

    _authSubscription = widget.authController.onAuthStateChange.listen((event) {
      _checkAuthStatus();
    });
  }

  Future<void> _checkAuthStatus() async {
    try {
      final isAuth = await widget.authController.isAuthenticated();
      setState(() {
        _isAuthenticated = isAuth;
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