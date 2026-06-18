import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/connection_quality_service.dart';
import '../application/sensor_providers.dart';
import '../domain/sensor_data.dart';
import 'connection_status_chip.dart';
import 'export_button.dart';
import 'sensor_card.dart';

class SensorDashboard extends ConsumerWidget {
  const SensorDashboard({super.key, this.deviceId = 'default'});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devicesAsync = ref.watch(devicesProvider);
    final device = devicesAsync.valueOrNull?[deviceId];
    final data = device?.sensorData;
    final status = device?.connectionState ?? ConnectionStatus.connecting;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                'Sensor Dashboard',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(width: 10),
              ConnectionStatusChip(status: status),
              const Spacer(),
              const ExportButton(),
            ],
          ),
          const SizedBox(height: 14),
          if (data == null)
            _buildPlaceholder(status)
          else
            _buildGrid(data),
          const SizedBox(height: 8),
          if (data != null && data.timestamp.isNotEmpty)
            Text(
              'Updated: ${_formatTimestamp(data.timestamp)}',
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ),
        ],
      ),
    );
  }


  Widget _buildGrid(SensorData data) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.6,
      children: [
        SensorCard(
          label: 'TEMPERATURE',
          value: data.indoorTemperature.toStringAsFixed(1),
          unit: '°C',
          icon: Icons.thermostat_outlined,
          iconColor: Colors.orangeAccent,
        ),
        SensorCard(
          label: 'HUMIDITY',
          value: data.indoorHumidity.toStringAsFixed(1),
          unit: '%',
          icon: Icons.water_drop_outlined,
          iconColor: Colors.lightBlueAccent,
        ),
        SensorCard(
          label: 'PRESSURE',
          value: data.pressure.toStringAsFixed(0),
          unit: 'hPa',
          icon: Icons.speed_outlined,
          iconColor: Colors.purpleAccent,
        ),
        SensorCard(
          label: 'CO₂',
          value: data.co2.toStringAsFixed(0),
          unit: 'ppm',
          icon: Icons.air_outlined,
          iconColor: Colors.tealAccent,
        ),
        SensorCard(
          label: 'PM2.5',
          value: data.pm25.toStringAsFixed(1),
          unit: 'µg/m³',
          icon: Icons.blur_on_outlined,
          iconColor: Colors.amberAccent,
        ),
      ],
    );
  }

  Widget _buildPlaceholder(ConnectionStatus status) {
    final msg = status == ConnectionStatus.connecting
        ? 'Connecting to sensors…'
        : 'Sensor data unavailable';
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Text(
          msg,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  String _formatTimestamp(String ts) {
    try {
      final dt = DateTime.parse(ts).toLocal();
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      final s = dt.second.toString().padLeft(2, '0');
      return '$h:$m:$s';
    } catch (_) {
      return ts;
    }
  }
}
