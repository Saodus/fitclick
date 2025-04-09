import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class AbsController {
  int abs = 0;
  bool isFaceDetected = false;
  bool _isProcessing = false;
  final FaceDetector faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: true,
      enableClassification: true,
    )
  );
  
  Future<void> processImage(InputImage inputImage) async {
    if (_isProcessing) return;
    _isProcessing = true;
    
    try {
      final faces = await faceDetector.processImage(inputImage);
      
      if (faces.isNotEmpty) {
        if (!isFaceDetected) {
          abs += 1;
          isFaceDetected = true;
          print('Abdo détecté! Total: $abs'); 
        }
      } else {
        if (isFaceDetected) {
          isFaceDetected = false;
        }
      }
    } catch (e) {
      print('Erreur lors du traitement de l\'image: $e');
    } finally {
      _isProcessing = false;
    }
  }

  void dispose() {
    faceDetector.close();
  }
}