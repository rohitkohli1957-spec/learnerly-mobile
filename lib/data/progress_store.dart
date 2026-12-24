import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class ProgressStore {
  Database? _database;

  Future<void> open() async {
    final location = path.join(await getDatabasesPath(), 'learnerly.db');
    _database = await openDatabase(
      location,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE lesson_progress (lesson_id TEXT PRIMARY KEY, completed INTEGER NOT NULL, updated_at TEXT NOT NULL)',
        );
      },
    );
  }

  Future<Set<String>> completed() async {
    final rows = await _database!.query(
      'lesson_progress',
      columns: ['lesson_id'],
      where: 'completed = 1',
    );
    return rows.map((row) => row['lesson_id'] as String).toSet();
  }

  Future<void> markComplete(String id) async =>
      _database!.insert('lesson_progress', {
        'lesson_id': id,
        'completed': 1,
        'updated_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<void> close() async => _database?.close();
}
