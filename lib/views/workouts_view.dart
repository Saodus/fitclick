import 'package:fitclick/pages/auth/workout_stats_page.dart';
import 'package:fitclick/pages/auth/workout_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:fitclick/models/exercise_model.dart';
import 'package:fitclick/controllers/auth_controller.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// WorkoutsView is the view that displays the list of workouts with their images and names.
class WorkoutsView extends StatefulWidget {
  final AuthController authController;
  final String type;

  const WorkoutsView({super.key, required this.authController, required this.type });

  @override
  _WorkoutsViewState createState() => _WorkoutsViewState();
}

/// The state class for [WorkoutsView].
class _WorkoutsViewState extends State<WorkoutsView> {
  final List<ExerciseModel> exercises = ExerciseModel.getDefaultExercises();
  bool isLoading = false;

  // Function to build the exercise card based on the given exercise and the card height
  Widget _buildExerciseCard(ExerciseModel exercise, double cardHeight) {
    final loc = AppLocalizations.of(context)!;
    return InkWell(
      onTap: () {
        final loc = AppLocalizations.of(context)!;
        Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => (exercise.type == 'abs' || exercise.type == 'pushups' || exercise.type == 'squats') && widget.type == loc.workouts
            ? WorkoutSettingsPage(exercice: exercise.type) 
              : (exercise.type == 'abs' || exercise.type == 'pushups' || exercise.type == 'squats') && widget.type == loc.stats
              ? WorkoutStatsPage(exercice: exercise.type)
              : throw UnimplementedError('Exercise type ${exercise.type} not implemented'),
        ),
      );
      },
      child: Card(
        elevation: 50,
        shadowColor: Colors.black,
        color: Colors.white,
        child: SizedBox(
          width: double.infinity,
          height: cardHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Image.asset(
                    exercise.imagePath,
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: Text(
                    exercise.type == 'abs'
                      ? loc.exercise_abdominal
                      : exercise.type == 'pushups'
                        ? loc.exercise_pushups
                        : loc.exercise_squats,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.left,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final availableHeight =
        MediaQuery.of(context).size.height -
        AppBar().preferredSize.height -
        MediaQuery.of(context).padding.top -
        MediaQuery.of(context).padding.bottom -
        32;
    final cardHeight = availableHeight / 4;

    return Scaffold(
      appBar: AppBar(title: Text(widget.type)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView.separated(
          itemCount: exercises.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) => _buildExerciseCard(exercises[index], cardHeight),
        ),
      ),
    );
  }
}
