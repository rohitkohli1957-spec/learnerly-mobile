import 'dart:convert';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/course.dart';

class ProgressStore {
  Database? _database;

  Future<void> open() async {
    final location = path.join(await getDatabasesPath(), 'learnerly.db');
    _database = await openDatabase(
      location,
      version: 4,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE lesson_progress (lesson_id TEXT PRIMARY KEY, completed INTEGER NOT NULL, updated_at TEXT NOT NULL)',
        );
        await db.execute('''CREATE TABLE user_profile (
          id INTEGER PRIMARY KEY CHECK (id = 1),
          name TEXT NOT NULL,
          email TEXT NOT NULL,
          phone TEXT NOT NULL DEFAULT '',
          goal TEXT NOT NULL DEFAULT '',
          avatar TEXT NOT NULL DEFAULT ''
        )''');
        await db.execute(
          'CREATE TABLE app_session (id INTEGER PRIMARY KEY CHECK (id = 1), user_id INTEGER NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE course_cache (course_id TEXT PRIMARY KEY, payload TEXT NOT NULL, cached_at TEXT NOT NULL)',
        );
        await db.execute('CREATE TABLE progress_sync_queue (client_event_id TEXT PRIMARY KEY, enrollment_id TEXT NOT NULL, lesson_id TEXT NOT NULL, client_version INTEGER NOT NULL, position_seconds INTEGER NOT NULL, percent_complete REAL NOT NULL, is_complete INTEGER NOT NULL, created_at TEXT NOT NULL)');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''CREATE TABLE user_profile (
            id INTEGER PRIMARY KEY CHECK (id = 1), name TEXT NOT NULL,
            email TEXT NOT NULL, phone TEXT NOT NULL DEFAULT '',
            goal TEXT NOT NULL DEFAULT '', avatar TEXT NOT NULL DEFAULT ''
          )''');
          await db.execute(
            'CREATE TABLE app_session (id INTEGER PRIMARY KEY CHECK (id = 1), user_id INTEGER NOT NULL)',
          );
        }
        if (oldVersion < 3) {
          await db.execute(
            'CREATE TABLE course_cache (course_id TEXT PRIMARY KEY, payload TEXT NOT NULL, cached_at TEXT NOT NULL)',
          );
        }
        if (oldVersion < 4) {
          await db.execute('CREATE TABLE progress_sync_queue (client_event_id TEXT PRIMARY KEY, enrollment_id TEXT NOT NULL, lesson_id TEXT NOT NULL, client_version INTEGER NOT NULL, position_seconds INTEGER NOT NULL, percent_complete REAL NOT NULL, is_complete INTEGER NOT NULL, created_at TEXT NOT NULL)');
        }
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

  Future<void> queueProgress({required String clientEventId, required String enrollmentId, required String lessonId, required int clientVersion, required int positionSeconds, required double percentComplete, required bool isComplete}) async => _database!.insert('progress_sync_queue', {'client_event_id': clientEventId, 'enrollment_id': enrollmentId, 'lesson_id': lessonId, 'client_version': clientVersion, 'position_seconds': positionSeconds, 'percent_complete': percentComplete, 'is_complete': isComplete ? 1 : 0, 'created_at': DateTime.now().toIso8601String()}, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<List<Map<String, Object?>>> queuedProgress() async => _database!.query('progress_sync_queue', orderBy: 'created_at');

  Future<void> removeQueuedProgress(String clientEventId) async => _database!.delete('progress_sync_queue', where: 'client_event_id = ?', whereArgs: [clientEventId]);

  Future<void> close() async => _database?.close();

  Future<void> cacheCourses(List<Course> courses) async {
    final db = _database!;
    await db.transaction((txn) async {
      await txn.delete('course_cache');
      for (final course in courses) {
        await txn.insert('course_cache', {
          'course_id': course.id,
          'payload': jsonEncode(course.toJson()),
          'cached_at': DateTime.now().toIso8601String(),
        });
      }
    });
  }

  Future<List<Course>> cachedCourses() async {
    final rows = await _database!.query('course_cache', orderBy: 'course_id');
    return rows
        .map((row) => Course.fromJson(jsonDecode(row['payload']! as String)))
        .toList();
  }

  Future<Map<String, Object?>?> signedInProfile() async {
    final db = _database!;
    final rows = await db.rawQuery('''SELECT p.* FROM user_profile p
      INNER JOIN app_session s ON s.user_id = p.id WHERE s.id = 1''');
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> signIn({required String name, required String email}) async {
    final db = _database!;
    await db.insert('user_profile', {
      'id': 1,
      'name': name,
      'email': email,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await db.insert('app_session', {
      'id': 1,
      'user_id': 1,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateProfile(Map<String, Object?> values) async =>
      _database!.update('user_profile', values, where: 'id = 1');

  Future<void> signOut() async =>
      _database!.delete('app_session', where: 'id = 1');
}
