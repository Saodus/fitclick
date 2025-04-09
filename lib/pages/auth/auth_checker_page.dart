import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fitclick/views/auth_checker_view.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/main.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthCheckerPage extends StatefulWidget {
  const AuthCheckerPage({super.key});

  @override
  State<AuthCheckerPage> createState() => _AuthCheckerPageState();
}

class _AuthCheckerPageState extends State<AuthCheckerPage> {
  final AuthController _authController = AuthController(supabase: supabase);
  bool _isLoading = true;
  bool _isAuthenticated = false;
  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();

    Future.delayed(Duration(milliseconds: 100), () {
      if (!mounted) return;
      _authSubscription = _authController.onAuthStateChange.listen((event) {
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
      final isAuth = await _authController.isAuthenticated();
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
    return AuthCheckerView(
      isLoading: _isLoading,
      isAuthenticated: _isAuthenticated,
    );
  }
}