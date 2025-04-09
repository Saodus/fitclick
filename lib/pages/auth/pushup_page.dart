import 'package:fitclick/pages/auth/score_counter.page.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PushupPage extends StatefulWidget {
  const PushupPage({super.key});

  @override
  State<PushupPage> createState() => _PushupPageState();
}

class _PushupPageState extends State<PushupPage> {
  int pushups = 0;
  bool isPosDetected = false;
  bool _isProcessing = false;
  final PoseDetector poseDetector = PoseDetector(options: PoseDetectorOptions());
  void processImage(InputImage inputImage) async {
    if (_isProcessing) return;
    _isProcessing = true;
    
    try {
      final pose = await poseDetector.processImage(inputImage);
      
      if (mounted) {
        if (pose.isNotEmpty) {
          if (!isPosDetected) {
            setState(() {
              pushups += 1;
              isPosDetected = true;
            });
            print('Pushup détecté! Total: $pushups'); 
            for (var entry in pose[0].landmarks.entries) {
              final landmarkType = entry.key;
              final landmark = entry.value;
              print('Landmark $landmarkType: x=${landmark.x}, y=${landmark.y}');
            }
          }
        } else {
          if (isPosDetected) {
            setState(() {
              isPosDetected = false;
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
      title: "Pushups",
      score: pushups,
      processImage: processImage,
    );
  }

  @override
  void dispose() {
    poseDetector.close();
    super.dispose();
  }
}