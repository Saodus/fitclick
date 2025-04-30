import 'package:fitclick/main.dart';
import 'package:fitclick/views/workout_stats_view.dart';
import 'package:flutter/material.dart';

class WorkoutStatsPage extends StatefulWidget {
  final String exercice;

  const WorkoutStatsPage({super.key, required this.exercice});

  @override
  State<WorkoutStatsPage> createState() => _WorkoutStatsPageState();
}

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
    final response = await supabase.from('Reps').delete().eq('id', id);
    if (response.error == null) {
      setState(() {
        workoutStats.removeWhere((element) => element['id'] == id);
      });
    } else {
      print('Error deleting workout: ${response.error!.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return WorkoutStatsView(exercice: widget.exercice, sessions: workoutStats, deleteHandler: _deleteHandler);
  }
}
