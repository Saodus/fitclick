import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PushupController {
  int pushups = 0;
  bool isPosDetected = false;
  bool _isProcessing = false;
  final PoseDetector poseDetector = PoseDetector(options: PoseDetectorOptions());

  Future<void> processImage(InputImage inputImage) async {
    if (_isProcessing) return;
    _isProcessing = true;
    
    try {
      final pose = await poseDetector.processImage(inputImage);
      
      if (pose.isNotEmpty) {
        if (!isPosDetected) {
          pushups += 1;
          isPosDetected = true;
          print('Pushup détecté! Total: $pushups'); 
          for (var entry in pose[0].landmarks.entries) {
            final landmarkType = entry.key;
            final landmark = entry.value;
            print('Landmark $landmarkType: x=${landmark.x}, y=${landmark.y}');
          }
        }
      } else {
        if (isPosDetected) {
          isPosDetected = false;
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