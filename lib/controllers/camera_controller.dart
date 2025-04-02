import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';

class CameraControllerWidget extends StatefulWidget {
  final CameraDescription camera;
  final Function(InputImage) onImage;

  const CameraControllerWidget({super.key, required this.camera, required this.onImage});

  @override
  _CameraControllerState createState() => _CameraControllerState();
}

class _CameraControllerState extends State<CameraControllerWidget> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.yuv420,
    );
    _initializeControllerFuture = _controller.initialize().then((_) {
      if (!mounted) return;
        _controller.startImageStream((image) {
        // To convert the CameraImage to InputImage, we looked at https://github.com/flutter-ml/google_ml_kit_flutter/blob/master/packages/example/lib/vision_detector_views/camera_view.dart
        // and used ChatGPT
        
        // Combine all the plane bytes into one list
        final WriteBuffer allBytes = WriteBuffer();
        for (final plane in image.planes) {
          allBytes.putUint8List(plane.bytes);
        }
        final bytes = allBytes.done().buffer.asUint8List();

        // Get the image size
        final Size imageSize = Size(image.width.toDouble(), image.height.toDouble());

        // Define the image rotation
        final InputImageRotation imageRotation = InputImageRotation.rotation0deg;

        // Determine the image format
        final InputImageFormat imageFormat = InputImageFormat.yuv420;

        // Create the InputImage
        final inputImage = InputImage.fromBytes(
          bytes: bytes,
          metadata: InputImageMetadata(
            size: imageSize,
            rotation: imageRotation,
            format: imageFormat,
            bytesPerRow: image.planes[0].bytesPerRow,
          ),
        );
        widget.onImage(inputImage);
      });
    });
  }

  @override
  void dispose() {
    _controller.stopImageStream().then((_) {
      _controller.dispose();
    }).catchError((e) {
      _controller.dispose();
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initializeControllerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return CameraPreview(_controller);
        } else {
          return Center(child: CircularProgressIndicator());
        }
      },
    );
  }
}