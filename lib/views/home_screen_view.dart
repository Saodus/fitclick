import 'package:flutter/material.dart';

class HomeScreenView extends StatelessWidget {
  final VoidCallback onProfilePressed;
  final VoidCallback onExercisePressed;

  const HomeScreenView({
    super.key,
    required this.onProfilePressed,
    required this.onExercisePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('FitClick Home'),
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: onProfilePressed,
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
                onPressed: onExercisePressed,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
                child: Text('Select exercise', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}