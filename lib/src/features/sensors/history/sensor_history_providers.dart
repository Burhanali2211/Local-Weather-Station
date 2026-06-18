import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/sensor_providers.dart';
import '../domain/sensor_data.dart';
import 'sensor_history_repository.dart';
import 'trend_service.dart';

final sensorHistoryRepositoryProvider =
    Provider<SensorHistoryRepository>((_) => SensorHistoryRepository());

/// Subscribes to the WebSocket stream and auto-saves every reading.
/// Must be watched at least once in the widget tree to activate.
final sensorAutoSaveProvider = Provider<void>((ref) {
  final repo = ref.watch(sensorHistoryRepositoryProvider);
  final service = ref.watch(sensorWebSocketServiceProvider);
  final sub = service.stream.listen((update) => repo.insertReading(update.data));
  ref.onDispose(sub.cancel);
});

final todayReadingsProvider =
    FutureProvider.autoDispose<List<SensorData>>((ref) {
  final repo = ref.watch(sensorHistoryRepositoryProvider);
  return repo.getToday();
});

final weekReadingsProvider =
    FutureProvider.autoDispose<List<SensorData>>((ref) {
  final repo = ref.watch(sensorHistoryRepositoryProvider);
  return repo.getWeek();
});

final trendDataProvider = FutureProvider.autoDispose<TrendData?>((ref) async {
  final today = await ref.watch(todayReadingsProvider.future);
  final week = await ref.watch(weekReadingsProvider.future);
  if (today.isEmpty && week.isEmpty) return null;
  return TrendService.compute(today: today, week: week);
});
