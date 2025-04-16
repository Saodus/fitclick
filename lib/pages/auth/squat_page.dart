import 'package:fitclick/controllers/squat_controller.dart';
import 'package:fitclick/pages/auth/score_counter_page.dart';
import 'package:fitclick/controllers/pushup_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class SquatPage extends StatefulWidget {
  final int cycle;
  final int reps;
  final int steps;

  const SquatPage({super.key, required this.cycle, required this.reps, required this.steps});

  @override
  State<SquatPage> createState() => _SquatPageState();
}

class _SquatPageState extends State<SquatPage> {
  final SquatController _controller = SquatController();

  void processImage(InputImage inputImage) async {
    await _controller.processImage(inputImage);
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScoreCounterPage(
      title: "Squats",
      score: _controller.squats,
      processImage: processImage,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}