/// The ExerciseModel class, which represents an exercise
/// with its properties such as id, title, imagePath, and type.
class ExerciseModel {
  final int id;
  final String title;
  final String imagePath;
  final String type;

  const ExerciseModel({
    required this.id,
    required this.title,
    required this.imagePath,
    required this.type,
  });

  factory ExerciseModel.fromJson(Map<String, dynamic> json) {
    return ExerciseModel(
      id: json['id'],
      title: json['title'],
      imagePath: json['imagePath'],
      type: json['type'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'imagePath': imagePath,
      'type': type,
    };
  }

  static List<ExerciseModel> getDefaultExercises() {
    return [
      ExerciseModel(
        id: 1,
        title: 'Abdominal Crunches',
        imagePath: 'assets/images/abdominal_crunches.png',
        type: 'abs',
      ),
      ExerciseModel(
        id: 2,
        title: 'Push-ups',
        imagePath: 'assets/images/push_ups.png',
        type: 'pushups',
      ),
      ExerciseModel(
        id: 3,
        title: 'Squats',
        imagePath: 'assets/images/squats.png',
        type: 'squats',
      ),
    ];
  }
}