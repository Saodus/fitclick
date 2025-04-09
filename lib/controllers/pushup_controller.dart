import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'dart:math' as math;

class PushupController {
  int pushups = 0;
  bool isPosDetected = false;
  bool _isProcessing = false;
  final PoseDetector poseDetector = PoseDetector(
    options: PoseDetectorOptions(),
  );

  double _calculateAngle(PoseLandmark point1, PoseLandmark point2, PoseLandmark point3) {
    double angle = math.atan2(point3.y - point2.y, point3.x - point2.x) -
                  math.atan2(point1.y - point2.y, point1.x - point2.x);
    
    // Convertir en degrés et normaliser entre 0 et 180
    angle = angle * 180 / math.pi;
    if (angle < 0) {
      angle += 360;
    }
    return angle > 180 ? 360 - angle : angle;
  }

  Future<void> processImage(InputImage inputImage) async {
    if (_isProcessing) return;
    _isProcessing = true;

    try {
      final pose = await poseDetector.processImage(inputImage);
      if (pose.isNotEmpty) {
          var leftShoulder = pose[0].landmarks[PoseLandmarkType.leftShoulder]!;
          var rightShoulder = pose[0].landmarks[PoseLandmarkType.rightShoulder]!;
          var leftWrist = pose[0].landmarks[PoseLandmarkType.leftWrist]!;
          var rightWrist = pose[0].landmarks[PoseLandmarkType.rightWrist]!;
          var leftElbow = pose[0].landmarks[PoseLandmarkType.leftElbow]!;
          var rightElbow = pose[0].landmarks[PoseLandmarkType.rightElbow]!;

          // Calculer les angles des deux coudes
          double leftArmAngle = _calculateAngle(leftShoulder, leftElbow, leftWrist);
          double rightArmAngle = _calculateAngle(rightShoulder, rightElbow, rightWrist);

          // Position basse: angle du coude autour de 90 degrés ou moins
          if ((leftArmAngle <= 100 || rightArmAngle <= 100) && !isPosDetected) {
            isPosDetected = true;
            pushups += 1;
            print('push-up détecté! Total: $pushups');
            print('Angles - Gauche: $leftArmAngle°, Droite: $rightArmAngle°');
          } 
          // Position haute: angle du coude proche de 180 degrés
          else if (isPosDetected && (leftArmAngle >= 160 || rightArmAngle >= 160)) {
            isPosDetected = false;
            print('Retour position haute détecté');
            print('Angles - Gauche: $leftArmAngle°, Droite: $rightArmAngle°');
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
