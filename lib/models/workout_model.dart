/// The WorkoutModel class, which represents a workout entry
/// with its properties such as id, userId, workoutTypeId, numberOfReps,
/// and createdAt timestamp.
class WorkoutModel {
  final int? id;
  final String userId;
  final int workoutTypeId;
  final int numberOfReps;
  final DateTime createdAt;

  WorkoutModel({
    this.id,
    required this.userId,
    required this.workoutTypeId,
    required this.numberOfReps,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
  
  factory WorkoutModel.fromJson(Map<String, dynamic> json) {
    return WorkoutModel(
      id: json['id'],
      userId: json['userId'],
      workoutTypeId: json['workoutType'],
      numberOfReps: json['numberOfReps'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'workoutType': workoutTypeId,
      'numberOfReps': numberOfReps,
      'created_at': createdAt.toIso8601String(),
    };
  }
}