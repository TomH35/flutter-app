import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class PlaceDatabase {
  static Database? _database;

  // Vráti otvorené pripojenie; pri prvom prístupe databázu otvorí/vytvorí.
  static Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final databasePath = await getDatabasesPath();

    _database = await openDatabase(
      path.join(databasePath, 'favorite_places.db'),
      version: 1,
      // vykoná sa iba pri prvom vytvorení databázy
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE user_places (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            image TEXT NOT NULL,
            lat REAL NOT NULL,
            lng REAL NOT NULL,
            address TEXT NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }
}
