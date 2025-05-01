import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:fitclick/controllers/camera_controller.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// ScoreCounterView is the view that is displayed when the user does his repetitions (exercises).
/// It shows the score, the exercise name, and a button to save the score.
/// It also has a camera view that can be toggled on and off.
class ScoreCounterView extends StatefulWidget {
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
  _ScoreCounterViewState createState() => _ScoreCounterViewState();
}

/// The state class for [ScoreCounterView].
class _ScoreCounterViewState extends State<ScoreCounterView> {
  bool _cameraVisible = false;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title.toLowerCase() == 'crunches'
              ? loc.exercise_abdominal
              : widget.title.toLowerCase() == 'pushups'
              ? loc.exercise_pushups
              : loc.exercise_squats,
        ),
        actions: [
          IconButton(
            icon: Icon(
              _cameraVisible ? Icons.visibility_off : Icons.visibility,
            ),
            onPressed: () {
              setState(() {
                _cameraVisible = !_cameraVisible;
              });
            },
          ),
        ],
      ),
      body:
          widget.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: Theme.of(context).scaffoldBackgroundColor),

                  if (widget.cameras.isNotEmpty && widget.firstCamera != null)
                    AnimatedOpacity(
                      opacity: _cameraVisible ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 300),
                      child: CameraControllerWidget(
                        camera: widget.firstCamera!,
                        onImage: widget.onProcessImage,
                      ),
                    ),

                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.title.toLowerCase() == 'crunches'
                              ? loc.exercise_abdominal
                              : widget.title.toLowerCase() == 'pushups'
                              ? loc.exercise_pushups
                              : loc.exercise_squats,
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          '${widget.score}',
                          style: const TextStyle(
                            fontSize: 72,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextButton.icon(
                          icon: const Icon(Icons.save),
                          label: Text(loc.saveScore),
                          onPressed: widget.onSavePressed,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
    );
  }
}
