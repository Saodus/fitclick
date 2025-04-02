import 'package:fitclick/pages/auth/score_counter.page.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class AbsPage extends StatefulWidget {
  const AbsPage({super.key});

  @override
  State<AbsPage> createState() => _AbsPageState();
}

class _AbsPageState extends State<AbsPage> {
  int abs = 0;
  bool isFaceDetected = false;
  bool _isProcessing = false;
  final FaceDetector faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableContours: true,
      enableClassification: true,
    )
  );
  
  void processImage(InputImage inputImage) async {
    if (_isProcessing) return;
    _isProcessing = true;
    
    try {
      final faces = await faceDetector.processImage(inputImage);
      
      if (mounted) {
        if (faces.isNotEmpty) {
          if (!isFaceDetected) {
            setState(() {
              abs += 1;
              isFaceDetected = true;
            });
            print('Abdo détecté! Total: $abs'); 
          }
        } else {
          if (isFaceDetected) {
            setState(() {
              isFaceDetected = false;
            });
          }
        }
      }
    } catch (e) {
      print('Erreur lors du traitement de l\'image: $e');
    } finally {
      _isProcessing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScoreCounterPage(
      title: "Abs",
      score: abs,
      processImage: processImage,
    );
  }

  @override
  void dispose() {
    faceDetector.close();
    super.dispose();
  }
}