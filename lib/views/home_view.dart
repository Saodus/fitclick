import 'package:flutter/material.dart';
import 'package:fitclick/controllers/auth_controller.dart';

class HomeView extends StatelessWidget {
  final AuthController authController;
  final VoidCallback onUserProfilePressed;
  final VoidCallback onWorkoutsPressed;

  const HomeView({
    super.key,
    required this.authController,
    required this.onUserProfilePressed,
    required this.onWorkoutsPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('FitClick Home'),
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: onUserProfilePressed,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Welcome to FitClick!',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              Text(
                'Your fitness journey starts here.',
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 40),
              ElevatedButton(
                onPressed: onWorkoutsPressed,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: Text('My Workouts', style: TextStyle(fontSize: 16)),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  // Add start workout functionality here
                },
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: Text('Start Workout', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}