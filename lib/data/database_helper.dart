import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/task.dart';
import 'task_repository.dart';

class DatabaseHelper implements TaskRepository {
  DatabaseHelper._();

  static final instance = DatabaseHelper._();
  static const _databaseName = 'todo_database.db';
  static const _table = 'tasks';

  Future<Database>? _opening;

  Future<Database> get _database => _opening ??= _open();

  Future<Database> _open() async {
    try {
      final directory = await getDatabasesPath();
      return await openDatabase(
        path.join(directory, _databaseName),
        version: 2,
        onCreate: (db, _) => db.execute('''
          CREATE TABLE tasks (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            description TEXT NOT NULL DEFAULT '',
            progress REAL NOT NULL,
            startDate TEXT NOT NULL,
            endDate TEXT NOT NULL,
            priority TEXT NOT NULL,
            status TEXT NOT NULL
          )
        '''),
        onUpgrade: (db, oldVersion, _) async {
          if (oldVersion < 2) {
            await db.execute(
              "ALTER TABLE tasks ADD COLUMN description TEXT NOT NULL DEFAULT ''",
            );
          }
        },
      );
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  @override
  Future<List<Task>> getTasks() async {
    final db = await _database;
    final rows = await db.query(_table);
    return rows.map(Task.fromMap).toList();
  }

  @override
  Future<void> insertTask(Task task) async {
    final db = await _database;
    await db.insert(_table, task.toMap());
  }

  @override
  Future<void> insertTasks(List<Task> tasks) async {
    final db = await _database;
    final batch = db.batch();
    for (final task in tasks) {
      batch.insert(_table, task.toMap());
    }
    await batch.commit(noResult: true);
  }

  @override
  Future<void> updateTask(Task task) async {
    final db = await _database;
    final updated = await db.update(
      _table,
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
    if (updated == 0) throw StateError('Task no longer exists');
  }

  @override
  Future<void> deleteTask(String id) async {
    final db = await _database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
