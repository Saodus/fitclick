import 'package:flutter/material.dart';
import 'package:fitclick/views/user_view.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/models/user_model.dart';
import 'package:fitclick/main.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// UserPage is a widget that displays the user's profile information and allows
/// the user to update their email and password. It also provides a sign-out button.
class UserPage extends StatefulWidget {
  const UserPage({super.key});

  @override
  State<UserPage> createState() => _UserPageState();
}

/// The state class for [UserPage].
class _UserPageState extends State<UserPage> {
  late final AuthController _authController;
  UserModel? _user;
  bool _isLoading = true;
  bool _isSigningOut = false;
  DateTime? _lastSignOutAttempt;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();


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

  Future<void> _handleSignOut() async {
    final now = DateTime.now();
    if (_isSigningOut || 
        (_lastSignOutAttempt != null && 
         now.difference(_lastSignOutAttempt!) < Duration(seconds: 2))) {
      return;
    }

    setState(() {
      _isSigningOut = true;
      _lastSignOutAttempt = now;
    });

    try {
      await _authController.signOut();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(
            '${AppLocalizations.of(context)!.errorSigningOut}: $e'
          )),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSigningOut = false;
        });
      }
    }
  }

  Future<void> _updateEmail() async {
    if (_emailController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.pleaseEnterEmail)),
      );
      return;
    }
    
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegExp.hasMatch(_emailController.text.trim())) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.pleaseEnterValidEmail)),
      );
      return;
    }
    
    try {
      await _authController.updateEmail(_emailController.text.trim());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.emailUpdated)),
      );
      _emailController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          '${AppLocalizations.of(context)!.errorUpdatingEmail}: $e'
        )),
      );
    }
  }

  Future<void> _updatePassword() async {
    try {
      await _authController.updatePassword(_passwordController.text, _confirmPasswordController.text);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.passwordUpdated)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          '${AppLocalizations.of(context)!.errorUpdatingPassword}: $e'
        )),
      );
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
      isSigningOut: _isSigningOut,
      onSignOut: _handleSignOut, 
      emailController: _emailController, 
      passwordController: _passwordController,
      confirmPasswordController: _confirmPasswordController,
      onUpdateEmail: _updateEmail,
      onUpdatePassword: _updatePassword,
    );
  }
}