import '../domain/sensor_data.dart';
import 'alert_model.dart';

class AlertService {
  AlertService._();

  static List<SensorAlert> evaluate(SensorData data) => [
        ..._temperature(data.indoorTemperature),
        ..._humidity(data.indoorHumidity),
        ..._co2(data.co2),
        ..._pm25(data.pm25),
      ];

  static List<SensorAlert> _temperature(double v) {
    if (v > 40) {
      return [
        SensorAlert(
          field: 'Temperature',
          level: AlertLevel.critical,
          message: 'Temperature critically high: ${v.toStringAsFixed(1)}°C',
          value: v,
        )
      ];
    }
    if (v > 35) {
      return [
        SensorAlert(
          field: 'Temperature',
          level: AlertLevel.warning,
          message: 'Temperature high: ${v.toStringAsFixed(1)}°C',
          value: v,
        )
      ];
    }
    return [];
  }

  static List<SensorAlert> _humidity(double v) {
    if (v > 95) {
      return [
        SensorAlert(
          field: 'Humidity',
          level: AlertLevel.critical,
          message: 'Humidity critically high: ${v.toStringAsFixed(0)}%',
          value: v,
        )
      ];
    }
    if (v > 90) {
      return [
        SensorAlert(
          field: 'Humidity',
          level: AlertLevel.warning,
          message: 'Humidity high: ${v.toStringAsFixed(0)}%',
          value: v,
        )
      ];
    }
    return [];
  }

  static List<SensorAlert> _co2(double v) {
    if (v > 2000) {
      return [
        SensorAlert(
          field: 'CO₂',
          level: AlertLevel.critical,
          message: 'CO₂ critically high: ${v.toStringAsFixed(0)} ppm',
          value: v,
        )
      ];
    }
    if (v > 1000) {
      return [
        SensorAlert(
          field: 'CO₂',
          level: AlertLevel.warning,
          message: 'CO₂ elevated: ${v.toStringAsFixed(0)} ppm',
          value: v,
        )
      ];
    }
    return [];
  }

  static List<SensorAlert> _pm25(double v) {
    if (v > 75) {
      return [
        SensorAlert(
          field: 'PM2.5',
          level: AlertLevel.critical,
          message: 'PM2.5 critically high: ${v.toStringAsFixed(1)} µg/m³',
          value: v,
        )
      ];
    }
    if (v > 35) {
      return [
        SensorAlert(
          field: 'PM2.5',
          level: AlertLevel.warning,
          message: 'PM2.5 elevated: ${v.toStringAsFixed(1)} µg/m³',
          value: v,
        )
      ];
    }
    return [];
  }
}
