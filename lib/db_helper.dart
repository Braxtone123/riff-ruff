import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'parcel_tracking.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE parcels(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tracking_number TEXT,
            sender TEXT,
            receiver TEXT,
            status TEXT,
            location TEXT,
            created_at TEXT
          )
        ''');
      },
    );
  }

  // Insert a parcel
  static Future<int> insertParcel(Map<String, dynamic> parcel) async {
    final db = await database;
    return await db.insert('parcels', parcel);
  }

  // Get all parcels
  static Future<List<Map<String, dynamic>>> getParcels() async {
    final db = await database;
    return await db.query('parcels', orderBy: 'id DESC');
  }

  // Update a parcel
  static Future<int> updateParcel(int id, Map<String, dynamic> parcel) async {
    final db = await database;
    return await db.update('parcels', parcel, where: 'id = ?', whereArgs: [id]);
  }

  // Delete a parcel
  static Future<int> deleteParcel(int id) async {
    final db = await database;
    return await db.delete('parcels', where: 'id = ?', whereArgs: [id]);
  }
}