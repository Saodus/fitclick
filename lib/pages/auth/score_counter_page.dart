import 'dart:io';
import 'package:camera/camera.dart';
import 'package:fitclick/views/score_counter_view.dart';
import 'package:fitclick/main.dart';
import 'package:fitclick/pages/auth/home_page.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:permission_handler/permission_handler.dart';

class ScoreCounterPage extends StatefulWidget {
  final String title;
  final int score;
  final Function(InputImage) processImage;

  const ScoreCounterPage({
    super.key, 
    required this.title, 
    required this.score, 
    required this.processImage
  });

  @override
  State<ScoreCounterPage> createState() => _ScoreCounterPageState();
}

class _ScoreCounterPageState extends State<ScoreCounterPage> {
  List<CameraDescription> cameras = [];
  bool _isLoading = true;
  CameraDescription? firstCamera;
  late DateTime now;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    now = DateTime.now();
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

  Future<void> _handleSave() async {
    try {
      await supabase.from('Reps').insert({
        'workoutType': widget.title == 'Abs' ? 1 : widget.title == 'Pushups' ? 2 : 3,
        'numberOfReps': widget.score,
        'userId': supabase.auth.currentUser?.id,
        'startedAt': now.toUtc().toIso8601String(),
      });
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      print('Erreur lors de l\'enregistrement du score...');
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
      onSavePressed: _handleSave,
    );
  }
}