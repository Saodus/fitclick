import 'package:flutter/material.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/models/user_model.dart';
import 'package:fitclick/pages/auth/auth_checker_page.dart';

class UserView extends StatefulWidget {
  final UserModel? user;
  final AuthController authController;
  final VoidCallback onSignOut;

  const UserView({
    super.key,
    required this.user,
    required this.authController,
    required this.onSignOut,
  });

  @override
  _UserViewState createState() => _UserViewState();
}

class _UserViewState extends State<UserView> {
  bool isSigningOut = false;
  DateTime? lastSignOutAttempt;
  bool _mounted = true;

  @override
  void dispose() {
    _mounted = false;
    super.dispose();
  }

  Future<void> _handleSignOut(BuildContext context) async {
    if (!_mounted) return;

    // Prevent multiple rapid logout attempts
    final now = DateTime.now();
    if (isSigningOut || 
        (lastSignOutAttempt != null && 
         now.difference(lastSignOutAttempt!) < Duration(seconds: 2))) {
      return;
    }

    setState(() {
      isSigningOut = true;
      lastSignOutAttempt = now;
    });

    try {
      await widget.authController.signOut();
      if (_mounted) {
        widget.onSignOut();
      }
    } catch (e) {
      if (_mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error signing out: $e')),
        );
      }
    } finally {
      if (_mounted) {
        setState(() {
          isSigningOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: isSigningOut ? null : () => _handleSignOut(context),
          )
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isSigningOut)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                Text(
                  'Email: ${widget.user?.email ?? 'Not available'}',
                  style: TextStyle(fontSize: 18),
                ),
                SizedBox(height: 16),
                Text(
                  'User ID: ${widget.user?.id ?? 'Not available'}',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
