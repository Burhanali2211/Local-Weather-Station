import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/sensor_providers.dart';
import 'sensor_sparkline.dart';

class Pm25Chart extends ConsumerWidget {
  const Pm25Chart({super.key, this.deviceId = 'default'});

  final String deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(sensorHistoryBufferProvider(deviceId));
    return SensorSparkline(
      readings: history.map((s) => s.pm25).toList(),
      color: Colors.amberAccent,
    );
  }
}
