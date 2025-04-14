import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:fitclick/controllers/camera_controller.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';

class ScoreCounterView extends StatelessWidget {
  final String title;
  final int score;
  final bool isLoading;
  final List<CameraDescription> cameras;
  final CameraDescription? firstCamera;
  final Function(InputImage) onProcessImage;
  final VoidCallback onSavePressed;

  const ScoreCounterView({
    super.key,
    required this.title,
    required this.score,
    required this.isLoading,
    required this.cameras,
    this.firstCamera,
    required this.onProcessImage,
    required this.onSavePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: isLoading
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : Stack(
          fit: StackFit.expand,
          children: [
            Container(
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
            if (cameras.isNotEmpty && firstCamera != null) Opacity(
              opacity: 1,
              child: SizedBox(
                width: 1,
                height: 1,
                child: CameraControllerWidget(
                  camera: firstCamera!,
                  onImage: onProcessImage,
                ),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '$score',
                    style: const TextStyle(
                      fontSize: 72,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Save score'),
                    onPressed: onSavePressed,
                  ),
                ],
              ),
            ),
          ],
        ),
    );
  }
}