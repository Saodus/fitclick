import 'package:fitclick/pages/auth/abs_page.dart';
import 'package:fitclick/pages/auth/pushup_page.dart';
import 'package:fitclick/pages/auth/squat_page.dart';
import 'package:fitclick/views/workout_settings_view.dart';
import 'package:flutter/material.dart';

class WorkoutSettingsPage extends StatelessWidget {
  final String exercice;

  const WorkoutSettingsPage({super.key, required this.exercice});
  
  void startSession(BuildContext context, int cycle, int reps, int steps) {
    switch (exercice) {
      case 'abs':
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => AbsPage(cycle: cycle, reps: reps, steps: steps),
          )
        );
        break;
      case 'pushups':
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => PushupPage(cycle: cycle, reps: reps, steps: steps)
          )
        );
        break;
      case 'squats':
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => SquatPage(cycle: cycle, reps: reps, steps: steps)
          )
        );
        break;
      default:
        // Handle unknown exercise
    }
  }

  @override
  Widget build(BuildContext context) {

    return WorkoutSettingsView(
      exercice: exercice,
      onStart: (cycle, reps, steps) => startSession(context, cycle, reps, steps),
    );
  }
}