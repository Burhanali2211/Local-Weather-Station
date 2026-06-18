enum AlertLevel { normal, warning, critical }

class SensorAlert {
  const SensorAlert({
    required this.field,
    required this.level,
    required this.message,
    required this.value,
  });

  final String field;
  final AlertLevel level;
  final String message;
  final double value;
}
