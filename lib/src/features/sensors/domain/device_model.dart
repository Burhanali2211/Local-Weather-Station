import 'package:open_weather_example_flutter/src/features/sensors/application/connection_quality_service.dart';
import 'package:open_weather_example_flutter/src/features/sensors/domain/sensor_data.dart';

class DeviceModel {
  const DeviceModel({
    required this.deviceId,
    required this.deviceName,
    required this.location,
    required this.lastSeen,
    required this.connectionState,
    required this.batteryLevel,
    required this.sensorData,
  });

  final String deviceId;
  final String deviceName;
  final String location;
  final DateTime lastSeen;
  final ConnectionStatus connectionState;
  final double batteryLevel;
  final SensorData sensorData;

  DeviceModel copyWith({
    String? deviceId,
    String? deviceName,
    String? location,
    DateTime? lastSeen,
    ConnectionStatus? connectionState,
    double? batteryLevel,
    SensorData? sensorData,
  }) {
    return DeviceModel(
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      location: location ?? this.location,
      lastSeen: lastSeen ?? this.lastSeen,
      connectionState: connectionState ?? this.connectionState,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      sensorData: sensorData ?? this.sensorData,
    );
  }
}
