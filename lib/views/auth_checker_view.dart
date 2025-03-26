import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fitclick/pages/login_page.dart';
import 'package:fitclick/pages/auth/home_page.dart';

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
  void initState() {
    super.initState();
    _checkAuthStatus();

    // Add a small delay before subscribing to auth changes to prevent race conditions
    Future.delayed(Duration(milliseconds: 100), () {
      if (!mounted) return;
      _authSubscription = widget.authController.onAuthStateChange.listen((event) {
        if (!mounted) return;
        setState(() {
          _isAuthenticated = event.session != null;
          _isLoading = false;
        });
      });
    });
  }

  Future<void> _checkAuthStatus() async {
    if (!mounted) return;
    
    try {
      final isAuth = await widget.authController.isAuthenticated();
      if (!mounted) return;
      
      setState(() {
        _isAuthenticated = isAuth;
        _isLoading = false;
      });
    } catch (e) {
      print('Error checking auth status: $e');
      if (!mounted) return;
      
      setState(() {
        _isAuthenticated = false;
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
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return AnimatedSwitcher(
      duration: Duration(milliseconds: 300),
      child: _isAuthenticated ? HomePage() : LoginPage(),
    );
  }
}