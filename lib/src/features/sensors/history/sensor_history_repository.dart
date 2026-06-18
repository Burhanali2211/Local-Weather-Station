import 'package:sqflite/sqflite.dart';

import '../domain/sensor_data.dart';
import 'sensor_database.dart';

class SensorHistoryRepository {
  Future<void> insertReading(SensorData data) async {
    if (data.timestamp.isEmpty) return;
    final db = await SensorDatabase.instance.database;
    await db.insert(
      'sensor_history',
      {
        'timestamp': data.timestamp,
        'temperature': data.indoorTemperature,
        'humidity': data.indoorHumidity,
        'pressure': data.pressure,
        'co2': data.co2,
        'pm25': data.pm25,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<List<SensorData>> getRecent([int limit = 100]) async {
    final db = await SensorDatabase.instance.database;
    final rows = await db.query(
      'sensor_history',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return rows.map(_fromRow).toList();
  }

  Future<List<SensorData>> getToday() async {
    final db = await SensorDatabase.instance.database;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).toIso8601String();
    final end =
        DateTime(now.year, now.month, now.day, 23, 59, 59).toIso8601String();
    final rows = await db.query(
      'sensor_history',
      where: 'timestamp >= ? AND timestamp <= ?',
      whereArgs: [start, end],
      orderBy: 'timestamp ASC',
    );
    return rows.map(_fromRow).toList();
  }

  Future<List<SensorData>> getWeek() async {
    final db = await SensorDatabase.instance.database;
    final weekAgo = DateTime.now()
        .subtract(const Duration(days: 7))
        .toIso8601String();
    final rows = await db.query(
      'sensor_history',
      where: 'timestamp >= ?',
      whereArgs: [weekAgo],
      orderBy: 'timestamp ASC',
    );
    return rows.map(_fromRow).toList();
  }

  static SensorData _fromRow(Map<String, Object?> row) => SensorData(
        indoorTemperature: (row['temperature'] as num).toDouble(),
        indoorHumidity: (row['humidity'] as num).toDouble(),
        pressure: (row['pressure'] as num).toDouble(),
        co2: (row['co2'] as num).toDouble(),
        pm25: (row['pm25'] as num).toDouble(),
        timestamp: row['timestamp'] as String,
      );
}
