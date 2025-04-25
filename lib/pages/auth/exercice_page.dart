import 'package:fitclick/controllers/exercice_controller.dart';
import 'package:fitclick/pages/auth/score_counter_page.dart';
import 'package:fitclick/controllers/pushup_controller.dart';
import 'package:fitclick/controllers/squat_controller.dart';
import 'package:fitclick/controllers/abs_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class ExercicePage extends StatefulWidget {
  final int cycle;
  final int reps;
  final int steps;
  final String exercice;

  const ExercicePage({super.key, required this.exercice, required this.cycle, required this.reps, required this.steps});

  @override
  State<ExercicePage> createState() => _ExercicePageState();
}

class _ExercicePageState extends State<ExercicePage> {
  late final ExerciseController _controller;
  @override
  void initState() {
    super.initState();
    if (widget.exercice == "abs")
    {
      _controller = AbsController();
    } 
    else if (widget.exercice == "squats")
    {
      _controller = SquatController();
    }
    else if (widget.exercice == "pushups")
    {
      _controller = PushupController();
    }
  }
  

  void processImage(InputImage inputImage) async {
    await _controller.processImage(inputImage);
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScoreCounterPage(
      title: widget.exercice,
      score: _controller.count,
      processImage: processImage,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}