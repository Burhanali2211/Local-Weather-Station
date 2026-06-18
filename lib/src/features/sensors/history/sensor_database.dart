import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class SensorDatabase {
  SensorDatabase._();
  static final SensorDatabase instance = SensorDatabase._();

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'sensor_history.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE sensor_history (
          id        INTEGER PRIMARY KEY AUTOINCREMENT,
          timestamp TEXT    UNIQUE NOT NULL,
          temperature REAL  NOT NULL,
          humidity  REAL    NOT NULL,
          pressure  REAL    NOT NULL,
          co2       REAL    NOT NULL,
          pm25      REAL    NOT NULL
        )
      '''),
    );
  }
}
