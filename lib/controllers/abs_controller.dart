import 'dart:math';
import 'package:fitclick/controllers/exercice_controller.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// This class implements the ExerciseController interface for the Abs exercise.
/// It uses the Google ML Kit Pose Detection to analyze the user's pose
/// and count the number of repetitions.
class AbsController implements ExerciseController {
  @override
  int count = 0;
  bool _isProcessing = false;
  bool _isDownPosition = false; 

  int _consecutiveBottomFrames = 0;
  int _consecutiveTopFrames = 0;
  final int _requiredConsecutiveFrames = 3;

  final double _extendedThreshold = 2.3;
  final double _bentThreshold = 1.8; 

  final double tolerance = 12 * pi / 180;

  final PoseDetector poseDetector = PoseDetector(
    options: PoseDetectorOptions(),
  );

  // Calculate the angle between three points (landmarks)
  // using the cosine rule.
  // The angle is calculated in radians.
  double _calculateAngle(PoseLandmark first, PoseLandmark vertex, PoseLandmark second) {
    final dx1 = first.x - vertex.x;
    final dy1 = first.y - vertex.y;
    final dx2 = second.x - vertex.x;
    final dy2 = second.y - vertex.y;
    final dot = dx1 * dx2 + dy1 * dy2;
    final norm1 = sqrt(dx1 * dx1 + dy1 * dy1);
    final norm2 = sqrt(dx2 * dx2 + dy2 * dy2);
    if (norm1 == 0 || norm2 == 0) return 0.0;
    double cosineAngle = dot / (norm1 * norm2);
    cosineAngle = cosineAngle.clamp(-1.0, 1.0);
    return acos(cosineAngle);
  }
  
  Future<void> processImage(InputImage inputImage) async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      final poses = await poseDetector.processImage(inputImage);
      if (poses.isNotEmpty) {
        final pose = poses[0];

        if (pose.landmarks.containsKey(PoseLandmarkType.leftShoulder) &&
            pose.landmarks.containsKey(PoseLandmarkType.leftHip) &&
            pose.landmarks.containsKey(PoseLandmarkType.leftKnee) &&
            pose.landmarks.containsKey(PoseLandmarkType.rightShoulder) &&
            pose.landmarks.containsKey(PoseLandmarkType.rightHip) &&
            pose.landmarks.containsKey(PoseLandmarkType.rightKnee)) {

          final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder]!;
          final leftHip = pose.landmarks[PoseLandmarkType.leftHip]!;
          final leftKnee = pose.landmarks[PoseLandmarkType.leftKnee]!;
          final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder]!;
          final rightHip = pose.landmarks[PoseLandmarkType.rightHip]!;
          final rightKnee = pose.landmarks[PoseLandmarkType.rightKnee]!;

          final leftAngle = _calculateAngle(leftShoulder, leftHip, leftKnee);
          final rightAngle = _calculateAngle(rightShoulder, rightHip, rightKnee);

          bool isBottomPosition = (leftAngle > (_extendedThreshold - tolerance) &&
                                   leftAngle < (_extendedThreshold + tolerance) &&
                                   rightAngle > (_extendedThreshold - tolerance) &&
                                   rightAngle < (_extendedThreshold + tolerance));

          bool isTopPosition = (leftAngle > (_bentThreshold - tolerance) &&
                                leftAngle < (_bentThreshold + tolerance) &&
                                rightAngle > (_bentThreshold - tolerance) &&
                                rightAngle < (_bentThreshold + tolerance));

          if (isBottomPosition) {
            _consecutiveBottomFrames++;
          } else {
            _consecutiveBottomFrames = 0;
          }

          if (isTopPosition) {
            _consecutiveTopFrames++;
          } else {
            _consecutiveTopFrames = 0;
          }

          if (_consecutiveBottomFrames >= _requiredConsecutiveFrames && !_isDownPosition) {
            _isDownPosition = true;
          }

          if (_isDownPosition && _consecutiveTopFrames >= _requiredConsecutiveFrames) {
            _isDownPosition = false;
            count++;

            _consecutiveBottomFrames = 0;
            _consecutiveTopFrames = 0;
          }
        }
      }
    } catch (e) {
      print('Erreur lors du traitement de l\'image: $e');
    } finally {
      _isProcessing = false;
    }
  }

  void dispose() {
    poseDetector.close();
  }
}
