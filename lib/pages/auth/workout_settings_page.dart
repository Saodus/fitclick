import 'package:fitclick/views/workout_settings_view.dart';
import 'package:fitclick/pages/auth/exercice_page.dart';
import 'package:flutter/material.dart';

/// WorkoutSettingsPage is a widget that allows the user to set up their workout session.
/// It takes an exercise type as a parameter and provides options to start the session
/// with specified sets, reps, and steps.
/// The page uses the WorkoutSettingsView to display the settings and handle user input.
class WorkoutSettingsPage extends StatelessWidget {
  final String exercice;

  const WorkoutSettingsPage({super.key, required this.exercice});
  
  void startSession(BuildContext context, int sets, int reps, int steps) {
    switch (exercice) {
      case 'abs':
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ExercicePage(exercice: "crunches", sets: sets, reps: reps, steps: steps),
          )
        );
        break;
      case 'pushups':
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ExercicePage(exercice: "pushups", sets: sets, reps: reps, steps: steps)
          )
        );
        break;
      case 'squats':
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ExercicePage(exercice: "squats", sets: sets, reps: reps, steps: steps)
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
      onStart: (sets, reps, steps) => startSession(context, sets, reps, steps),
    );
  }
}