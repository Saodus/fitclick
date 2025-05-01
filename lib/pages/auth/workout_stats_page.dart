import 'package:fitclick/main.dart';
import 'package:fitclick/views/workout_stats_view.dart';
import 'package:flutter/material.dart';

/// WorkoutStatsPage is a widget that displays the workout statistics for a specific exercise (using the [WorkoutStatsView]).
/// It fetches the workout data from the Supabase database and displays it in a list.
/// The page also provides a delete option for each workout entry.
class WorkoutStatsPage extends StatefulWidget {
  final String exercice;

  const WorkoutStatsPage({super.key, required this.exercice});

  @override
  State<WorkoutStatsPage> createState() => _WorkoutStatsPageState();
}

/// The state class for [WorkoutStatsPage].
class _WorkoutStatsPageState extends State<WorkoutStatsPage> {
  List<dynamic> workoutStats = [];
  @override
  void initState() {
    super.initState();
    _loadWorkoutStats();
  }

  Future<void> _loadWorkoutStats() async {
    final formattedExercice =
        widget.exercice[0].toUpperCase() + widget.exercice.substring(1);
    final workoutTypeResult =
        await supabase
            .from('WorkoutType')
            .select('id')
            .eq('title', formattedExercice)
            .single();

    final workoutTypeId = workoutTypeResult['id'];

    final response = await supabase
        .from('Reps')
        .select('*, workoutType(title)')
        .eq('workoutType', workoutTypeId);

    setState(() {
      workoutStats = response;
    });
  }

  Future<void> _deleteHandler(int id) async {
    try {
      await supabase.from('Reps').delete().eq('id', id);
      await _loadWorkoutStats();
    } catch (e) {
      print('Error deleting workout: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return WorkoutStatsView(exercice: widget.exercice, sessions: workoutStats, deleteHandler: _deleteHandler);
  }
}
