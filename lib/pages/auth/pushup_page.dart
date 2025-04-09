import 'package:fitclick/pages/auth/score_counter_page.dart';
import 'package:fitclick/controllers/pushup_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PushupPage extends StatefulWidget {
  final int cycle;
  final int reps;
  final int steps;

  const PushupPage({super.key, required this.cycle, required this.reps, required this.steps});

  @override
  State<PushupPage> createState() => _PushupPageState();
}

class _PushupPageState extends State<PushupPage> {
  final PushupController _controller = PushupController();

  void processImage(InputImage inputImage) async {
    await _controller.processImage(inputImage);
    if (mounted) {
      setState(() {});
    }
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