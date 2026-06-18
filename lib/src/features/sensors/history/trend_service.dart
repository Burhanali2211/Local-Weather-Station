import '../domain/sensor_data.dart';

class FieldTrend {
  const FieldTrend({
    required this.todayAvg,
    required this.weekAvg,
    required this.min,
    required this.max,
  });

  final double todayAvg;
  final double weekAvg;
  final double min;
  final double max;
}

class TrendData {
  const TrendData({
    required this.temperature,
    required this.humidity,
    required this.co2,
    required this.pm25,
  });

  final FieldTrend temperature;
  final FieldTrend humidity;
  final FieldTrend co2;
  final FieldTrend pm25;
}

class TrendService {
  TrendService._();

  static TrendData compute({
    required List<SensorData> today,
    required List<SensorData> week,
  }) {
    return TrendData(
      temperature: _field(
        today: today.map((s) => s.indoorTemperature).toList(),
        week: week.map((s) => s.indoorTemperature).toList(),
      ),
      humidity: _field(
        today: today.map((s) => s.indoorHumidity).toList(),
        week: week.map((s) => s.indoorHumidity).toList(),
      ),
      co2: _field(
        today: today.map((s) => s.co2).toList(),
        week: week.map((s) => s.co2).toList(),
      ),
      pm25: _field(
        today: today.map((s) => s.pm25).toList(),
        week: week.map((s) => s.pm25).toList(),
      ),
    );
  }

  static FieldTrend _field({
    required List<double> today,
    required List<double> week,
  }) {
    final all = [...today, ...week];
    if (all.isEmpty) {
      return const FieldTrend(todayAvg: 0, weekAvg: 0, min: 0, max: 0);
    }
    return FieldTrend(
      todayAvg: today.isEmpty ? 0.0 : today.reduce((a, b) => a + b) / today.length,
      weekAvg: week.isEmpty ? 0.0 : week.reduce((a, b) => a + b) / week.length,
      min: all.reduce((a, b) => a < b ? a : b),
      max: all.reduce((a, b) => a > b ? a : b),
    );
  }
}
