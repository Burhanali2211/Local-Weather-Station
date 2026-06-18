import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import '../history/sensor_history_providers.dart';

class CsvExportService {
  CsvExportService(this.ref);
  final Ref ref;

  Future<String?> exportHistory() async {
    try {
      final repo = ref.read(sensorHistoryRepositoryProvider);
      final data = await repo.getRecent(1000); // Export up to last 1000 readings

      if (data.isEmpty) return null;

      final buffer = StringBuffer();
      buffer.writeln('timestamp,temperature,humidity,pressure,co2,pm25');
      
      for (final reading in data) {
        buffer.writeln(
          '${reading.timestamp},${reading.indoorTemperature},${reading.indoorHumidity},${reading.pressure},${reading.co2},${reading.pm25}'
        );
      }

      final dir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dir.path, 'sensor_export_${DateTime.now().millisecondsSinceEpoch}.csv'));
      await file.writeAsString(buffer.toString());

      return file.path;
    } catch (e) {
      return null;
    }
  }
}

final csvExportServiceProvider = Provider<CsvExportService>((ref) {
  return CsvExportService(ref);
});
