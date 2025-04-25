import 'package:fitclick/views/workout_settings_view.dart';
import 'package:fitclick/pages/auth/exercice_page.dart';
import 'package:flutter/material.dart';

class WorkoutSettingsPage extends StatelessWidget {
  final String exercice;

  const WorkoutSettingsPage({super.key, required this.exercice});
  
  void startSession(BuildContext context, int cycle, int reps, int steps) {
    switch (exercice) {
      case 'abs':
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ExercicePage(exercice: "abs", cycle: cycle, reps: reps, steps: steps),
          )
        );
        break;
      case 'pushups':
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ExercicePage(exercice: "pushups", cycle: cycle, reps: reps, steps: steps)
          )
        );
        break;
      case 'squats':
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ExercicePage(exercice: "squats", cycle: cycle, reps: reps, steps: steps)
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