import 'dart:io';

import 'package:camera/camera.dart';
import 'package:fitclick/controllers/camera_controller.dart';
import 'package:fitclick/main.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:permission_handler/permission_handler.dart';

class ScoreCounterPage extends StatefulWidget {
  final String title;
  final int score;
  final Function(InputImage) processImage;

  const ScoreCounterPage({super.key, required this.title, required this.score, required this.processImage});

  @override
  State<ScoreCounterPage> createState() => _ScoreCounterPageState();
}

class _ScoreCounterPageState extends State<ScoreCounterPage> {
  bool _isProcessing = false;
  List<CameraDescription> cameras = [];
  bool _isLoading = true;
  late CameraDescription firstCamera;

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
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: _isLoading 
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : Stack(
          fit: StackFit.expand,
          children: [
            Container(
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
            if (cameras.isNotEmpty) Opacity(
              opacity: 0,
              child: SizedBox(
                width: 1,
                height: 1,
                child: CameraControllerWidget(
                  camera: firstCamera,
                  onImage: widget.processImage,
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${widget.title}',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '${widget.score}',
                    style: const TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Save score'),
                    onPressed: () async {
                      try {
                        final response = await supabase
                        .from('Reps')
                        .insert({
                          'workoutType': widget.title == 'Abs' ? 1 : widget.title == 'Pushups' ? 2 : 3,
                          'numberOfReps': widget.score,
                          'userId': supabase.auth.currentUser?.id,
                        });
                        if (mounted) {
                          Navigator.of(context).pop();
                        }
                      } catch (e) {
                        print('Erreur lors de l\'enregistrement du score...');
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
    );
  }
}