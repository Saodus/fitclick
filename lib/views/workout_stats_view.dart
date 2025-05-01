import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

/// WorkoutStatsView is the view that displays the statistics of a workout session.
/// It shows a line chart of the number of repetitions over the last 7 days
/// and a list of all workout sessions with their details.
/// It also provides a button to delete a workout session.
/// The chart and the list are updated dynamically based on the data provided.
class WorkoutStatsView extends StatefulWidget {
  final String exercice;
  final List<dynamic> sessions;
  final Future<void> Function(int id) deleteHandler;

  const WorkoutStatsView({
    super.key,
    required this.exercice,
    required this.sessions,
    required this.deleteHandler,
  });

  @override
  State<WorkoutStatsView> createState() => _WorkoutStatsViewState();
}

/// The state class for [WorkoutStatsView].
class _WorkoutStatsViewState extends State<WorkoutStatsView> {
  Map<String, int> _groupedByDay = {};

  // This method groups the sessions by date and sums the number of repetitions for each date.
  void _groupSessionsByDate() {
    Map<String, int> result = {};
    final dateFormatter = DateFormat('yyyy-MM-dd');
    for (var session in widget.sessions) {
      final startedAtStr = session['startedAt'] as String?;
      if (startedAtStr == null) continue;
      final date = dateFormatter.format(DateTime.parse(startedAtStr));
      final reps = (session['numberOfReps'] as int?) ?? 0;
      result[date] = (result[date] ?? 0) + reps;
    }

    setState(() {
      _groupedByDay = result;
    });
  }

  // This method generates the spots for the line chart based on the grouped sessions.
  List<FlSpot> get _spots {
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(Duration(days: 6));

    final filteredEntries =
        _groupedByDay.entries.where((entry) {
            final date = DateTime.parse(entry.key);
            return date.isAfter(
                  sevenDaysAgo.subtract(const Duration(days: 1)),
                ) &&
                date.isBefore(now);
          }).toList()
          ..sort((a, b) => a.key.compareTo(b.key));

    return List.generate(filteredEntries.length, (index) {
      return FlSpot(index.toDouble(), filteredEntries[index].value.toDouble());
    });
  }

  // This method generates the x-axis labels for the line chart based on the grouped sessions.
  List<String> get _xLabels {
    final now = DateTime.now();
    final sevenDaysAgo = now.subtract(Duration(days: 6));

    final filteredKeys =
        _groupedByDay.keys.where((key) {
            final date = DateTime.parse(key);
            return date.isAfter(
                  sevenDaysAgo.subtract(const Duration(days: 1)),
                ) &&
                date.isBefore(now);
          }).toList()
          ..sort();

    return filteredKeys.map((dateStr) {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM').format(date);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    _groupSessionsByDate();
    final loc = AppLocalizations.of(context)!;
    // Sort the sessions by startedAt date
    final sortedSessions =
        widget.sessions
            .where((s) => s['startedAt'] != null && s['endedAt'] != null)
            .toList()
          ..sort(
            (a, b) => DateTime.parse(
              b['startedAt'],
            ).compareTo(DateTime.parse(a['startedAt'])),
          );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${widget.exercice == 'abs'
              ? loc.exercise_abdominal
              : widget.exercice == 'pushups'
              ? loc.exercise_pushups
              : loc.exercise_squats} ${loc.stats}',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child:
            _groupedByDay.isEmpty
                ? Center(child: Text(loc.no_data))
                : Column(
                  children: [
                    SizedBox(
                      height: 300,
                      child: LineChart(
                        LineChartData(
                          lineTouchData: LineTouchData(
                            handleBuiltInTouches: true,
                            touchTooltipData: LineTouchTooltipData(
                              fitInsideVertically: true,
                              fitInsideHorizontally: true,
                              tooltipRoundedRadius: 8,
                              getTooltipItems: (touchedSpots) {
                                return touchedSpots.map((touchedSpot) {
                                  return LineTooltipItem(
                                    '${_xLabels[touchedSpot.x.toInt()]}\n${touchedSpot.y.toInt()} reps',
                                    const TextStyle(color: Colors.white),
                                  );
                                }).toList();
                              },
                            ),
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              isCurved: true,
                              spots: _spots,
                              barWidth: 3,
                              color: Colors.blue,
                              belowBarData: BarAreaData(show: false),
                              dotData: FlDotData(show: true),
                            ),
                          ],
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 1,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index >= 0 && index < _xLabels.length) {
                                    return Text(
                                      _xLabels[index],
                                      style: TextStyle(fontSize: 10),
                                    );
                                  }
                                  return const SizedBox.shrink();
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 32,
                                interval: 10,
                              ),
                            ),
                            topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          gridData: FlGridData(show: true),
                          borderData: FlBorderData(show: true),
                          minX: 0,
                          maxX: (_spots.length - 1).toDouble(),
                          minY: 0,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: sortedSessions.length,
                        itemBuilder: (context, index) {
                          // The itemBuilder function is called for each item in the list
                          // and returns a widget to display that item.
                          // Here, we are creating a Card widget for each session
                          // with the session details.
                          final session = sortedSessions[index];
                          final startedAt = DateTime.parse(
                            session['startedAt'],
                          );
                          final endedAt = DateTime.parse(session['endedAt']);
                          final duration = endedAt.difference(startedAt);
                          final formattedDate = DateFormat(
                            'dd/MM/yyyy',
                          ).format(startedAt);
                          final reps = session['numberOfReps'] ?? 0;

                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ListTile(
                              title: Text('${loc.date} : $formattedDate'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${loc.reps} : $reps'),
                                  Text(
                                    '${loc.duration} : ${duration.inMinutes} ${loc.minutes} ${duration.inSeconds % 60} ${loc.seconds}',
                                  ),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  final id = session['id'] as int;
                                  widget.deleteHandler(id);
                                },
                                tooltip: 'Supprimer',
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
      ),
    );
  }
}
