import 'package:flutter/material.dart';
import 'package:fitclick/views/user_view.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/models/user_model.dart';
import 'package:fitclick/main.dart';
import 'package:fitclick/pages/login_page.dart';

class UserPage extends StatefulWidget {
  const UserPage({super.key});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  late final AuthController _authController;
  UserModel? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _authController = AuthController(supabase: supabase);
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = await _authController.getCurrentUser();
      if (mounted) {
        setState(() {
          _user = user;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading user data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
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

    return UserView(
      user: _user,
      authController: _authController,
      onSignOut: () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => LoginPage()),
          (route) => false,
        );
      },
    );
  }
}