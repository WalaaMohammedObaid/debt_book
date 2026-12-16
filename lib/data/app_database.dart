import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static Future<Database> open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      join(dir, 'debt_book.db'),
      version: 1,
      // ضروري في SQLite لتفعيل الحذف المتسلسل
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE people(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE transactions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            person_id INTEGER NOT NULL REFERENCES people(id) ON DELETE CASCADE,
            type TEXT NOT NULL,
            amount INTEGER NOT NULL,
            note TEXT NOT NULL,
            date INTEGER NOT NULL
          )''');
      },
    );
  }
}
