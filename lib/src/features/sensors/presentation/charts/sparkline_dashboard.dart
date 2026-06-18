import 'package:flutter/material.dart';
import 'co2_chart.dart';
import 'humidity_chart.dart';
import 'pm25_chart.dart';
import 'pressure_chart.dart';
import 'temperature_chart.dart';

class SparklineDashboard extends StatelessWidget {
  const SparklineDashboard({super.key, this.deviceId = 'default'});

  final String deviceId;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Live Trends',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 17,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 16),
          _buildChartRow('Temperature', TemperatureChart(deviceId: deviceId)),
          _buildChartRow('Humidity', HumidityChart(deviceId: deviceId)),
          _buildChartRow('Pressure', PressureChart(deviceId: deviceId)),
          _buildChartRow('CO₂', Co2Chart(deviceId: deviceId)),
          _buildChartRow('PM2.5', Pm25Chart(deviceId: deviceId)),
        ],
      ),
    );
  }

  Widget _buildChartRow(String label, Widget chart) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.55),
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: chart,
          ),
        ],
      ),
    );
  }
}
