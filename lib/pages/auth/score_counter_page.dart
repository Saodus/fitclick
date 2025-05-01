import 'dart:io';
import 'package:camera/camera.dart';
import 'package:fitclick/views/score_counter_view.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:permission_handler/permission_handler.dart';

/// ScoreCounterPage is a StatefulWidget that initializes the camera and
/// processes images using the provided processImage function.
/// It also can save the results using the provided save function.
class ScoreCounterPage extends StatefulWidget {
  final String title;
  final int score;
  final Function(InputImage) processImage;
  final Future<void> Function() save;

  const ScoreCounterPage({
    super.key, 
    required this.title, 
    required this.score, 
    required this.processImage,
    required this.save
  });

  @override
  State<ScoreCounterPage> createState() => _ScoreCounterPageState();
}

/// The state class for [ScoreCounterPage].
class _ScoreCounterPageState extends State<ScoreCounterPage> {
  List<CameraDescription> cameras = [];
  bool _isLoading = true;
  CameraDescription? firstCamera;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameraPermissionStatus = await Permission.camera.request();

    if (!cameraPermissionStatus.isGranted && Platform.isAndroid) {
      print('Permission caméra refusée');
      return;
    }

    try {
      cameras = await availableCameras();

      if (cameras.isEmpty) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      firstCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first, 
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Erreur lors de l\'initialisation de la caméra: $e');
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return ScoreCounterView(
      title: widget.title,
      score: widget.score,
      isLoading: _isLoading,
      cameras: cameras,
      firstCamera: firstCamera,
      onProcessImage: widget.processImage,
      onSavePressed: widget.save,
    );
  }
}