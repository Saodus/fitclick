import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// Abstract class for exercise controllers.
abstract class ExerciseController {
  int get count;

  Future<void> processImage(InputImage inputImage);

  void dispose();
}