import 'package:open_weather_example_flutter/src/features/sensors/domain/sensor_data.dart';

class DeviceSensorUpdate {
  const DeviceSensorUpdate({
    required this.deviceId,
    required this.data,
  });

  final String deviceId;
  final SensorData data;
}
