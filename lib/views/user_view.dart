import 'package:flutter/material.dart';
import 'package:fitclick/models/user_model.dart';

class UserView extends StatelessWidget {
  final UserModel? user;
  final bool isSigningOut;
  final VoidCallback onSignOut;

  const UserView({
    super.key,
    required this.user,
    required this.isSigningOut,
    required this.onSignOut,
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
                Text(
                  'Email: ${user?.email ?? 'Not available'}',
                  style: TextStyle(fontSize: 18),
                ),
                SizedBox(height: 16),
                Text(
                  'User ID: ${user?.id ?? 'Not available'}',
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
