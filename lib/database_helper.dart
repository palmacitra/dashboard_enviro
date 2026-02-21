
import 'package:sqflite/sqflite.dart';

import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('enviro.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE sensor_data (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp TEXT NOT NULL,
        lokasi TEXT NOT NULL,
        pm25 REAL NOT NULL,
        pm10 REAL NOT NULL,
        co REAL NOT NULL,
        co2 REAL NOT NULL,
        suhu REAL NOT NULL,
        kelembaban REAL NOT NULL
      )
    ''');
  }

  Future<int> insertData(Map<String, dynamic> data) async {
    final db = await instance.database;
    return await db.insert('sensor_data', data);
  }

  Future<List<Map<String, dynamic>>> getAllData() async {
    final db = await instance.database;
    return await db.query('sensor_data', orderBy: 'timestamp DESC', limit: 100);
  }

  Future<List<Map<String, dynamic>>> getDataByLokasi(String lokasi) async {
    final db = await instance.database;
    return await db.query('sensor_data', where: 'lokasi = ?', whereArgs: [lokasi], orderBy: 'timestamp DESC', limit: 100);
  }

  Future<void> deleteAll() async {
    final db = await instance.database;
    await db.delete('sensor_data');
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
