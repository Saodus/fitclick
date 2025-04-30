import 'package:fitclick/controllers/exercice_controller.dart';
import 'package:fitclick/pages/auth/score_counter_page.dart';
import 'package:fitclick/controllers/pushup_controller.dart';
import 'package:fitclick/controllers/squat_controller.dart';
import 'package:fitclick/controllers/abs_controller.dart';
import 'package:fitclick/main.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class ExercicePage extends StatefulWidget {
  final int sets;
  final int reps;
  final int steps;
  final String exercice;

  const ExercicePage({super.key, required this.exercice, required this.sets, required this.reps, required this.steps});

  @override
  State<ExercicePage> createState() => _ExercicePageState();
}

class _ExercicePageState extends State<ExercicePage> {
  late final ExerciseController _controller;
  late final AudioPlayer _audioPlayer;
  int _previousCount = 0;
  bool _didSave = false;
  late DateTime now;
  @override
  void initState() {
    super.initState();
    now = DateTime.now();
    if (widget.exercice == "crunches")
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
    _audioPlayer = AudioPlayer();
  }
  
  void _playBeep(int count) {
    if (count % widget.reps == 0) {
      _audioPlayer.play(AssetSource('sounds/beep_low.wav'));
    } else if (count % widget.steps == 0) {
      _audioPlayer.play(AssetSource('sounds/beep_medium.wav'));
    } else {
      _audioPlayer.play(AssetSource('sounds/beep_high.wav'));
    }
  }

  void processImage(InputImage inputImage) async {
    await _controller.processImage(inputImage);
    if (mounted) {
      final newCount = _controller.count;
      if (newCount != _previousCount) {
        _playBeep(newCount);
        _previousCount = newCount;
      }
      if (newCount >= widget.sets * widget.reps && !_didSave) {
        _didSave = true;
        _save();
      }
      setState(() {});
    }
  }

  Future<void> _save() async {
    try {
      _controller.dispose();
      await supabase.from('Reps').insert({
        'workoutType': widget.exercice == 'abs' ? 1 : widget.exercice == 'pushups' ? 2 : 3,
        'numberOfReps': _controller.count,
        'userId': supabase.auth.currentUser?.id,
        'startedAt': now.toUtc().toIso8601String(),
      });
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (e) {
      print('Erreur lors de l\'enregistrement du score...');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScoreCounterPage(
      title: widget.exercice == 'abs' ? 'Abdos' : widget.exercice == 'pushups' ? 'Pompes' : 'Squats',
      score: _controller.count,
      processImage: processImage,
      save: _save,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}