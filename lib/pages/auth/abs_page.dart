import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:fitclick/controllers/camera_controller.dart';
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
    try {
      cameras = await availableCameras();
      
      if (cameras.isEmpty) {
        setState(() {
          _isLoading = false;
        });
        return;
      }

      firstCamera = cameras[1];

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