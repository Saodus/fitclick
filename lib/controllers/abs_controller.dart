import 'dart:math';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class AbsController {
  int abs = 0;
  bool _isProcessing = false;
  bool _isDownPosition = false; 

  int _consecutiveBottomFrames = 0;
  int _consecutiveTopFrames = 0;
  final int _requiredConsecutiveFrames = 3;

  // Seuils en radians pour la détection des crunchs:
  // Position étendue (corps à plat) -> angle élevé au niveau de la hanche
  // Position crunchée -> angle réduit.
  // Ces valeurs sont des points de référence à calibrer expérimentalement.
  final double _extendedThreshold = 2.3 ; // Par exemple: position à plat
  final double _bentThreshold = 2;     // Par exemple: position crunchée

  // Tolérance de 10° en radians (~0.1745 rad)
  final double tolerance = 10 * pi / 180;

  final PoseDetector poseDetector = PoseDetector(
    options: PoseDetectorOptions(),
  );

  /// Calcule l'angle en radians entre deux vecteurs formés par les points:
  /// first (épaules), vertex (hanche) et second (genou).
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

        // Vérification de l'existence des landmarks nécessaires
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

          // Calcul des angles à la hanche pour chaque côté
          final leftAngle = _calculateAngle(leftShoulder, leftHip, leftKnee);
          final rightAngle = _calculateAngle(rightShoulder, rightHip, rightKnee);

          print('Angle hanche gauche: ${leftAngle.toStringAsFixed(2)} rad, Angle hanche droite: ${rightAngle.toStringAsFixed(2)} rad');

          // Pour les crunchs abdominaux :
          // Position étendue (corps à plat) : angle proche de _extendedThreshold
          bool isBottomPosition = (leftAngle > (_extendedThreshold - tolerance) &&
                                   leftAngle < (_extendedThreshold + tolerance) &&
                                   rightAngle > (_extendedThreshold - tolerance) &&
                                   rightAngle < (_extendedThreshold + tolerance));

          // Position crunchée (corps contracté) : angle proche de _bentThreshold
          bool isTopPosition = (leftAngle > (_bentThreshold - tolerance) &&
                                leftAngle < (_bentThreshold + tolerance) &&
                                rightAngle > (_bentThreshold - tolerance) &&
                                rightAngle < (_bentThreshold + tolerance));

          // Comptage des frames consécutives pour filtrer le bruit de détection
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

          // Validation stable de la position basse
          if (_consecutiveBottomFrames >= _requiredConsecutiveFrames && !_isDownPosition) {
            _isDownPosition = true;
            print('Position basse confirmée.');
          }

          // Si une position crunchée stable est détectée après une position basse, incrémenter le compteur
          if (_isDownPosition && _consecutiveTopFrames >= _requiredConsecutiveFrames) {
            _isDownPosition = false;
            abs++;
            print('Crunch détecté ! Total: $abs');

            // Réinitialisation des compteurs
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
