import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/sensor_providers.dart';
import 'sensor_sparkline.dart';

class PressureChart extends ConsumerWidget {
  const PressureChart({super.key, this.deviceId = 'default'});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(sensorHistoryBufferProvider(deviceId));
    return SensorSparkline(
      readings: history.map((s) => s.pressure).toList(),
      color: Colors.purpleAccent,
    );
  }
}
