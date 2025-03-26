
class WorkoutModel {

  String id;
  String userId;
  String workoutType;
  int numberOfReps;
  DateTime date;


  WorkoutModel({
    required this.id,
    required this.userId,
    required this.workoutType,
    required this.numberOfReps,
    required this.date,
  });
  
  factory WorkoutModel.fromJson(Map<String, dynamic> json) {
    return WorkoutModel(
      id: json['id'],
      userId: json['userId'],
      workoutType: json['workoutType'],
      numberOfReps: json['numberOfReps'],
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'workoutType': workoutType,
      'numberOfReps': numberOfReps,
      'date': date.toIso8601String(),
    };
  }

}