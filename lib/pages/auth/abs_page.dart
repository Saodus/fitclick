import 'package:fitclick/pages/auth/score_counter_page.dart';
import 'package:fitclick/controllers/abs_controller.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class AbsPage extends StatefulWidget {
  final int cycle;
  final int reps;
  final int steps;

  const AbsPage({super.key, required this.cycle, required this.reps, required this.steps});

  @override
  State<AbsPage> createState() => _AbsPageState();
}

class _AbsPageState extends State<AbsPage> {
  final AbsController _controller = AbsController();

  void processImage(InputImage inputImage) async {
    await _controller.processImage(inputImage);
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScoreCounterPage(
      title: 'abs', 
      score: _controller.abs,
      processImage: processImage,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}