import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../models/heart_rate_sample.dart';

/// Line chart of the last five minutes of samples.
class HrChart extends StatelessWidget {
  final List<HeartRateSample> history;

  const HrChart({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.length < 2) {
      return SizedBox(
        height: 140,
        child: Center(
          child: Text(
            AppLocalizations.of(context).waitingForData,
            style: TextStyle(color: Theme.of(context).colorScheme.outline),
          ),
        ),
      );
    }

    final start = history.first.timestamp;
    final spots = [
      for (final sample in history)
        FlSpot(
          sample.timestamp.difference(start).inMilliseconds / 1000,
          sample.bpm.toDouble(),
        ),
    ];
    final bpmValues = history.map((s) => s.bpm);
    final minY = (bpmValues.reduce((a, b) => a < b ? a : b) - 10).toDouble();
    final maxY = (bpmValues.reduce((a, b) => a > b ? a : b) + 10).toDouble();
    final theme = Theme.of(context);

    return SizedBox(
      height: 140,
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            bottomTitles: const AxisTitles(),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                // Integer interval keeps labels whole and evenly aligned;
                // edge labels would overlap the interval ones as data moves.
                interval: ((maxY - minY) / 3).ceilToDouble().clamp(1, 100),
                minIncluded: false,
                maxIncluded: false,
                getTitlesWidget: (value, meta) => SideTitleWidget(
                  meta: meta,
                  child: Text('${value.round()}', style: theme.textTheme.bodySmall),
                ),
              ),
            ),
          ),
          gridData: const FlGridData(drawVerticalLine: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              color: const Color(0xFFF20044),
              barWidth: 2,
              dotData: const FlDotData(show: false),
              isCurved: true,
              curveSmoothness: 0.2,
              belowBarData: BarAreaData(show: true, color: const Color(0x22F20044)),
            ),
          ],
        ),
        duration: Duration.zero,
      ),
    );
  }
}
