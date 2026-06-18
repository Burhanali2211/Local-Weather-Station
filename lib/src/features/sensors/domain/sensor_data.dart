class SensorData {
  const SensorData({
    required this.indoorTemperature,
    required this.indoorHumidity,
    required this.pressure,
    required this.co2,
    required this.pm25,
    required this.timestamp,
  });

  final double indoorTemperature;
  final double indoorHumidity;
  final double pressure;
  final double co2;
  final double pm25;
  final String timestamp;

  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      indoorTemperature: (json['indoor_temperature'] as num).toDouble(),
      indoorHumidity: (json['indoor_humidity'] as num).toDouble(),
      pressure: (json['pressure'] as num).toDouble(),
      co2: (json['co2'] as num).toDouble(),
      pm25: (json['pm25'] as num).toDouble(),
      timestamp: json['timestamp'] as String? ?? '',
    );
  }

  SensorData copyWith({
    double? indoorTemperature,
    double? indoorHumidity,
    double? pressure,
    double? co2,
    double? pm25,
    String? timestamp,
  }) {
    return SensorData(
      indoorTemperature: indoorTemperature ?? this.indoorTemperature,
      indoorHumidity: indoorHumidity ?? this.indoorHumidity,
      pressure: pressure ?? this.pressure,
      co2: co2 ?? this.co2,
      pm25: pm25 ?? this.pm25,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SensorData &&
          indoorTemperature == other.indoorTemperature &&
          indoorHumidity == other.indoorHumidity &&
          pressure == other.pressure &&
          co2 == other.co2 &&
          pm25 == other.pm25 &&
          timestamp == other.timestamp;

  @override
  int get hashCode => Object.hash(
        indoorTemperature,
        indoorHumidity,
        pressure,
        co2,
        pm25,
        timestamp,
      );
}
