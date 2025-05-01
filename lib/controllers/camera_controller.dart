import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'dart:io';


/// A widget that uses the camera to capture images and process them using ML Kit.
/// It initializes the camera, starts the image stream, and converts the camera images
/// to InputImage format required by ML Kit.
class CameraControllerWidget extends StatefulWidget {
  final CameraDescription camera;
  final Function(InputImage) onImage;

  const CameraControllerWidget({super.key, required this.camera, required this.onImage});

  @override
  _CameraControllerState createState() => _CameraControllerState();
}

/// The state class for [CameraControllerWidget].
class _CameraControllerState extends State<CameraControllerWidget> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.medium, // Using medium resolution might help with compatibility
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid 
          ? ImageFormatGroup.nv21  // Use NV21 format for Android
          : ImageFormatGroup.bgra8888, // Use BGRA format for iOS
    );
    _initializeControllerFuture = _controller.initialize().then((_) {
      if (!mounted) return;
        _controller.startImageStream((image) {
          _processImageStream(image);
        });
    });
  }

  void _processImageStream(CameraImage image) {
    try {
      final inputImage = _convertCameraImageToInputImage(image);
      if (inputImage != null) {
        widget.onImage(inputImage);
      }
    } catch (e) {
      print('Error converting image: $e');
    }
  }

  // Convert CameraImage to InputImage (as ML Kit requires InputImage)
  InputImage? _convertCameraImageToInputImage(CameraImage cameraImage) {
    final rotation = InputImageRotationValue.fromRawValue(widget.camera.sensorOrientation);
    if (rotation == null) return null;
    
    // Handle Android YUV format
    if (Platform.isAndroid) {
      final format = InputImageFormatValue.fromRawValue(cameraImage.format.raw);
      if (format == null || 
         (format != InputImageFormat.nv21 && 
          format != InputImageFormat.yuv420)) {
        return null;
      }
          
      final bytes = _concatenatePlanes(cameraImage.planes);
      final width = cameraImage.width;
      final height = cameraImage.height;
          
      final metadata = InputImageMetadata(
        size: Size(width.toDouble(), height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: cameraImage.planes[0].bytesPerRow,
      );
      
      return InputImage.fromBytes(bytes: bytes, metadata: metadata);
    } 
    // Handle iOS BGRA format
    else if (Platform.isIOS) {
      return InputImage.fromBytes(
        bytes: cameraImage.planes[0].bytes,
        metadata: InputImageMetadata(
          size: Size(cameraImage.width.toDouble(), cameraImage.height.toDouble()),
          rotation: rotation,
          format: InputImageFormat.bgra8888,
          bytesPerRow: cameraImage.planes[0].bytesPerRow,
        ),
      );
    }
    
    return null;
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final allBytes = WriteBuffer();
    for (final plane in planes) {
      allBytes.putUint8List(plane.bytes);
    }
    return allBytes.done().buffer.asUint8List();
  }

  @override
  void dispose() {
    // Check if controller is initialized and has active stream before stopping
    if (_controller.value.isInitialized) {
      try {
        if (_controller.value.isStreamingImages) {
          stopImageStream();
        } else {
          _controller.dispose();
        }
      } catch (e) {
        print('Error during camera disposal: $e');
        _controller.dispose();
      }
    }
    super.dispose();
  }

  Future<void> stopImageStream() async {
    if (_controller.value.isStreamingImages) {
      await _controller.stopImageStream();
    }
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