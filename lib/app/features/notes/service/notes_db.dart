import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:mawsueat/app/core/database/db_helper.dart';
import '../model/note_model.dart';

class NotesDatabase {
  static sqflite.Database? _db;

  static Future<sqflite.Database> get database async {
    if (_db != null) return _db!;
    final dbFactory = DBHelper.dbFactory;
    final String dbPath;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      dbPath = await dbFactory.getDatabasesPath();
    } else {
      dbPath = await sqflite.getDatabasesPath();
    }
    final dir = Directory(dbPath);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final path = join(dbPath, 'notes.sqlite');
    _db = await dbFactory.openDatabase(
      path,
      options: sqflite.OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await _createTables(db);
        },
      ),
    );
    return _db!;
  }

  static Future<void> _createTables(sqflite.Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT 'general',
        color_index INTEGER NOT NULL DEFAULT 0,
        is_pinned INTEGER NOT NULL DEFAULT 0,
        is_completed INTEGER NOT NULL DEFAULT 0,
        has_reminder INTEGER NOT NULL DEFAULT 0,
        reminder_at TEXT,
        repeat_mode TEXT NOT NULL DEFAULT 'none',
        notification_id INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  static Future<List<NoteModel>> getAllNotes() async {
    final db = await database;
    final rows = await db.query(
      'notes',
      orderBy: 'is_pinned DESC, is_completed ASC, updated_at DESC',
    );
    return rows.map(NoteModel.fromMap).toList();
  }

  static Future<int> insertNote(NoteModel note) async {
    final db = await database;
    return db.insert('notes', note.toMap());
  }

  static Future<int> updateNote(NoteModel note) async {
    if (note.id == null) return 0;
    final db = await database;
    return db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  static Future<int> deleteNote(int id) async {
    final db = await database;
    return db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }
}
