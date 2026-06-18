import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class SensorSparkline extends StatelessWidget {
  const SensorSparkline({
    super.key,
    required this.readings,
    required this.color,
  });

  final List<double> readings;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (readings.length < 2) {
      return SizedBox(
        height: 60,
        child: Center(
          child: Text(
            '—',
            style: TextStyle(color: color.withValues(alpha: 0.3), fontSize: 18),
          ),
        ),
      );
    }

    final spots = readings
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();

    final minY = readings.reduce((a, b) => a < b ? a : b);
    final maxY = readings.reduce((a, b) => a > b ? a : b);
    final range = maxY - minY;
    final pad = range < 0.001 ? 1.0 : range * 0.15;

    return SizedBox(
      height: 60,
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.35,
              color: color,
              barWidth: 1.5,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: color.withValues(alpha: 0.12),
              ),
            ),
          ],
          minY: minY - pad,
          maxY: maxY + pad,
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
        ),
      ),
    );
  }
}
