import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class WorkoutSettingsView extends StatefulWidget {
  final String exercice;
  final Function(int cycle, int reps, int steps) onStart;

  const WorkoutSettingsView({
    super.key,
    required this.exercice,
    required this.onStart,
  });

  @override
  State<WorkoutSettingsView> createState() => _WorkoutSettingsViewState();
}
class _WorkoutSettingsViewState extends State<WorkoutSettingsView> {
  int cycles = 3;
  int reps = 10;
  int steps = 5;

  int stepsIndex = 0;

  List<int> getValidSteps() {
    // Get the divisors of the number of reps
    if (reps <= 1) {
      return [1];
    }
    final divisors = List.generate(reps, (i) => i + 1)
      .where((s) => reps % s == 0 && reps != s)
      .toList();
    // If there are no divisors, return 1
    return divisors.isEmpty ? [1] : divisors;
  }

  void _onSliderChange(Function setValue, double value) {
    setState(() {
      setValue(value.toInt());
    });
    HapticFeedback.mediumImpact();
  }

  @override
  Widget build(BuildContext context) {
    List<int> validSteps = getValidSteps();
    if (!validSteps.contains(steps)) {
      steps = validSteps[0];
    }
    stepsIndex = validSteps.indexOf(steps);
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.workoutSettings),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Center(
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${AppLocalizations.of(context)!.cycles}: $cycles',
                   textAlign: TextAlign.center),
                Slider(
                value: cycles.toDouble(),
                min: 1,
                max: 10,
                divisions: 9,
                label: '$cycles',
                onChanged: (value) =>
                  _onSliderChange((v) => cycles = v, value),
                ),
                Text(
                  '${AppLocalizations.of(context)!.repsPerCycle}: $reps',
                   textAlign: TextAlign.center),
                Slider(
                value: reps.toDouble(),
                min: 1,
                max: 50,
                divisions: 49,
                label: '$reps',
                onChanged: (value) =>
                  _onSliderChange((v) => reps = v, value),
                ),
                Text(
                  '${AppLocalizations.of(context)!.stepsPerRep}: ${validSteps[stepsIndex]}',
                   textAlign: TextAlign.center),
                Slider(
                value: stepsIndex.toDouble(),
                min: 0,
                max: (validSteps.length - 1).toDouble(),
                divisions: validSteps.length > 1 ? validSteps.length - 1 : null,
                label: '${validSteps[stepsIndex]}',
                onChanged: (value) =>
                  _onSliderChange((v) => steps = validSteps[v.toInt()], value),
                ),
                ElevatedButton(
                  onPressed: () => widget.onStart(cycles, reps, steps),
                child: Text(AppLocalizations.of(context)!.startWorkout),
                ),
              ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}