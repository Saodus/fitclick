import 'package:flutter/material.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:fitclick/models/user_model.dart';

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
  bool isSigningOut = false; // Variable pour indiquer si le sign-out est en cours

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('User Profile'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              setState(() {
                isSigningOut = true; // Lancer l'état de chargement
              });

              try {
                await widget.authController.signOut();
                if (mounted) {
                  widget.onSignOut();
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error signing out: $e')),
                  );
                }
              } finally {
                if (mounted) {
                  setState(() {
                    isSigningOut = false; // Arrêter l'état de chargement
                  });
                }
              }
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Email: ${widget.user?.email ?? 'Not available'}', 
              style: TextStyle(fontSize: 18)),
            SizedBox(height: 16),
            Text('User ID: ${widget.user?.id ?? 'Not available'}',
              style: TextStyle(fontSize: 16)),
            SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamed('/home');
              },
              child: Text('Go to Home'),
            ),
            if (isSigningOut) 
              Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }
}
