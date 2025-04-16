import 'dart:ffi';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:fitclick/models/user_model.dart';

class UserView extends StatelessWidget {
  final UserModel? user;
  final bool isSigningOut;
  final VoidCallback onSignOut;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final VoidCallback onUpdateEmail;
  final VoidCallback onUpdatePassword;


  const UserView({
    super.key,
    required this.user,
    required this.isSigningOut,
    required this.onSignOut,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.onUpdateEmail,
    required this.onUpdatePassword,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: isSigningOut ? null : onSignOut,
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
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    hintText: user?.email ?? 'Enter your email',
                  ),
                  style: TextStyle(fontSize: 18),
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    onUpdateEmail();
                  },
                  child: Text('Update Email'),
                ),
                ElevatedButton(
                  onPressed: () {
                    // show a dialog to change password
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text('Change Password'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TextField(
                                controller: passwordController,
                                decoration: InputDecoration(labelText: 'New Password'),
                                obscureText: true,
                              ),
                              TextField(
                                controller: confirmPasswordController,
                                decoration: InputDecoration(labelText: 'Confirm Password'),
                                obscureText: true,
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                onUpdatePassword();
                                Navigator.of(context).pop();
                              },
                              child: Text('Update'),
                            ),
                          ],
                        );
                      },
                    );
                  }, 
                  child: Text('Update Password'),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
