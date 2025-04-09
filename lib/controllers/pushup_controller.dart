import 'dart:math';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PushupController {
  int pushups = 0;
  bool _isProcessing = false;
  bool _isDownPosition = false; // Indique si la position basse est confirmée

  // Compteurs pour filtrer le bruit sur plusieurs frames
  int _consecutiveBottomFrames = 0;
  int _consecutiveTopFrames = 0;
  final int _requiredConsecutiveFrames = 3; // Nombre minimal de frames consécutives pour valider la position

  // Seuils en radians
  // _extendedThreshold : seuil pour la position haute (bras tendus)
  // _bentThreshold : seuil pour la position basse (bras pliés)
  final double _extendedThreshold = 2.5; // Par exemple ~143° en radians
  final double _bentThreshold = 1.5; // Par exemple ~86° en radians

  final PoseDetector poseDetector = PoseDetector(
    options: PoseDetectorOptions(),
  );

  // Calculate the angle between three points (landmarks)
  // using the cosine rule.
  // The angle is calculated in radians.
  // first is Shoulder, vertex is Elbow, second is Wrist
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
            pose.landmarks.containsKey(PoseLandmarkType.leftElbow) &&
            pose.landmarks.containsKey(PoseLandmarkType.leftWrist) &&
            pose.landmarks.containsKey(PoseLandmarkType.rightShoulder) &&
            pose.landmarks.containsKey(PoseLandmarkType.rightElbow) &&
            pose.landmarks.containsKey(PoseLandmarkType.rightWrist)) {

          final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder]!;
          final leftElbow = pose.landmarks[PoseLandmarkType.leftElbow]!;
          final leftWrist = pose.landmarks[PoseLandmarkType.leftWrist]!;
          final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder]!;
          final rightElbow = pose.landmarks[PoseLandmarkType.rightElbow]!;
          final rightWrist = pose.landmarks[PoseLandmarkType.rightWrist]!;

          final leftAngle = _calculateAngle(leftShoulder, leftElbow, leftWrist);
          final rightAngle = _calculateAngle(rightShoulder, rightElbow, rightWrist);

          print('Angle coude gauche: ${leftAngle.toStringAsFixed(2)} rad, Angle coude droit: ${rightAngle.toStringAsFixed(2)} rad');

          bool isBottomPosition = (leftAngle < _bentThreshold && rightAngle < _bentThreshold);
          bool isTopPosition = (leftAngle > _extendedThreshold && rightAngle > _extendedThreshold);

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
            print('Position basse confirmée.');
          }

          if (_isDownPosition && _consecutiveTopFrames >= _requiredConsecutiveFrames) {
            _isDownPosition = false;
            pushups++;
            print('Pompe détectée ! Total: $pushups');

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

  /// Libère les ressources en fermant le poseDetector
  void dispose() {
    poseDetector.close();
  }
}
