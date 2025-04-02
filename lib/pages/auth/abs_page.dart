import 'dart:io';

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:fitclick/controllers/camera_controller.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';

class AbsPage extends StatefulWidget {
  const AbsPage({super.key});

  @override
  State<AbsPage> createState() => _AbsPageState();
}

class _AbsPageState extends State<AbsPage> {
  int abs = 0;
  bool isFaceDetected = false;
  bool _isProcessing = false;
  List<CameraDescription> cameras = [];
  bool _isLoading = true;
  late CameraDescription firstCamera;
  final FaceDetector faceDetector = FaceDetector(options: FaceDetectorOptions(
    enableContours: true,
    enableClassification: true,
  ));

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  @override
  void dispose() {
    faceDetector.close();
    super.dispose();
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

    // Trouve la caméra frontale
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
  
  void processImage(InputImage inputImage) async {
    // _isProcessing is used to prevent multiple calls to processImage that cause a crash
    if (_isLoading || _isProcessing) return;
    _isProcessing = true;
    try {
      // Make sure the input image has proper format
      final faces = await faceDetector.processImage(inputImage);
      if (mounted) {
        if (faces.isNotEmpty) {
          if (!isFaceDetected) {
            setState(() {
              abs += 1;
            });
            isFaceDetected = true;
          }
        } else {
          isFaceDetected = false;
        }
      }
    } catch (e) {
      print('Erreur lors du traitement de l\'image: $e');
      // Don't set isFaceDetected to false on errors to avoid counting the same face multiple times
    } finally {
      _isProcessing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Abs Page'),
      ),
      body: _isLoading 
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: cameras.isEmpty
                ? const SizedBox.shrink()
                : CameraControllerWidget(
                    camera: firstCamera,
                    onImage: processImage,
                  ),
            ),
          ),
          Center(
            child: Text(
              'Abdominaux: $abs',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }
}