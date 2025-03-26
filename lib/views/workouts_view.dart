import 'package:flutter/material.dart';
import 'package:fitclick/models/workout_model.dart';
import 'package:fitclick/controllers/auth_controller.dart';

class WorkoutsView extends StatefulWidget {
  final AuthController authController;

  const WorkoutsView({
    super.key,
    required this.authController,
  });

  @override
  _WorkoutsViewState createState() => _WorkoutsViewState();
}

class _WorkoutsViewState extends State<WorkoutsView> {
  List<WorkoutModel> workouts = [];
  bool isLoading = false;
  
  @override
  void initState() {
    super.initState();
    // Load workouts in a real app
    // loadWorkouts();
  }
  
  // Future<void> loadWorkouts() async {
  //   // Implementation would go here to fetch workouts from backend
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Exercises'),
      ),
      body: isLoading 
        ? Center(child: CircularProgressIndicator())
        : workouts.isEmpty 
          ? _buildEmptyState() 
          : _buildWorkoutsList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, size: 80, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            'No workouts yet',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Start your fitness journey here!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutsList() {
    return ListView.builder(
      itemCount: workouts.length,
      itemBuilder: (context, index) {
        final workout = workouts[index];
        return Card(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: Icon(Icons.fitness_center),
            title: Text(workout.workoutType),
            subtitle: Text('${workout.numberOfReps} reps • ${_formatDate(workout.date)}'),
            trailing: Icon(Icons.chevron_right),
            onTap: () {
              // View workout details
            },
          ),
        );
      },
    );
  }
  
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}