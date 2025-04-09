import 'package:fitclick/pages/auth/score_counter_page.dart';
import 'package:fitclick/controllers/pushup_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PushupPage extends StatefulWidget {
  const PushupPage({super.key});

  @override
  State<PushupPage> createState() => _PushupPageState();
}

class _PushupPageState extends State<PushupPage> {
  final PushupController _controller = PushupController();

  void processImage(InputImage inputImage) async {
    await _controller.processImage(inputImage);
    setState(() {}); // Update UI with new pushups count
  }

  @override
  Widget build(BuildContext context) {
    return ScoreCounterPage(
      title: "Pushups",
      score: _controller.pushups,
      processImage: processImage,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}