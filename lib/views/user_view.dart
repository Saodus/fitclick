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
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (isSigningOut)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CircularProgressIndicator(),
                    ),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: user?.email ??'Email',
                      hintText: user?.email ?? 'Enter your email',
                    ),
                    style: TextStyle(fontSize: 18),
                  ),
                  SizedBox(height: 32),
                  Container(
                    width: double.infinity,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            onUpdateEmail();
                          },
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(200, 45),
                          ),
                          child: Text('Update Email'),
                        ),
                        SizedBox(height: 16),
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
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(200, 45),
                          ),
                          child: Text('Update Password'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
