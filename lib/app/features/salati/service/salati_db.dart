import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:mawsueat/app/core/database/db_helper.dart';
import '../model/salati_prayer_key.dart';
import '../model/qadha_models.dart';

class SalatiDatabase {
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
    final path = join(dbPath, 'salati.sqlite');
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
      CREATE TABLE IF NOT EXISTS prayer_settings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL UNIQUE,
        marja_id INTEGER NOT NULL DEFAULT 1,
        has_completed_qadha_setup INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL,
        sync_status INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS daily_prayers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        prayer_date TEXT NOT NULL,
        prayer_key TEXT NOT NULL,
        status TEXT NOT NULL,
        prayed_at TEXT,
        updated_at TEXT NOT NULL,
        sync_status INTEGER NOT NULL DEFAULT 0,
        UNIQUE(user_id, prayer_date, prayer_key)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS qadha_balances (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        prayer_key TEXT NOT NULL,
        initial_count INTEGER NOT NULL DEFAULT 0,
        completed_count INTEGER NOT NULL DEFAULT 0,
        remaining_count INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL,
        sync_status INTEGER NOT NULL DEFAULT 0,
        UNIQUE(user_id, prayer_key)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS qadha_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        client_op_id TEXT NOT NULL UNIQUE,
        user_id TEXT NOT NULL,
        prayer_key TEXT NOT NULL,
        count INTEGER NOT NULL,
        record_date TEXT NOT NULL,
        note TEXT,
        is_correction INTEGER NOT NULL DEFAULT 0,
        parent_record_id INTEGER,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        sync_status INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS qadha_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL UNIQUE,
        daily_target INTEGER NOT NULL DEFAULT 5,
        per_prayer_targets_json TEXT NOT NULL,
        active_weekdays_json TEXT NOT NULL,
        weekly_target INTEGER NOT NULL DEFAULT 35,
        monthly_target INTEGER NOT NULL DEFAULT 150,
        is_active INTEGER NOT NULL DEFAULT 1,
        updated_at TEXT NOT NULL,
        sync_status INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS prayer_notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id TEXT NOT NULL,
        prayer_key TEXT NOT NULL,
        enabled INTEGER NOT NULL DEFAULT 1,
        reminder_after_minutes INTEGER NOT NULL DEFAULT 15,
        sound_mode TEXT NOT NULL DEFAULT 'adhan',
        updated_at TEXT NOT NULL,
        sync_status INTEGER NOT NULL DEFAULT 0,
        UNIQUE(user_id, prayer_key)
      )
    ''');
  }

  // --- Settings ---
  static Future<SalatiSettings> getOrCreateSettings(String userId) async {
    final db = await database;
    final rows = await db.query(
      'prayer_settings',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return SalatiSettings.fromMap(rows.first);
    }
    final now = DateTime.now().toIso8601String();
    final initial = SalatiSettings(userId: userId, updatedAt: now);
    final id = await db.insert('prayer_settings', initial.toMap());
    return initial.copyWith(id: id);
  }

  static Future<void> upsertSettings(SalatiSettings settings) async {
    final db = await database;
    await db.insert(
      'prayer_settings',
      settings.toMap(),
      conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
    );
  }

  // --- Daily Prayers ---
  static Future<List<DailyPrayerRecord>> getDailyPrayersForDate(
    String userId,
    String dateStr,
  ) async {
    final db = await database;
    final rows = await db.query(
      'daily_prayers',
      where: 'user_id = ? AND prayer_date = ?',
      whereArgs: [userId, dateStr],
    );
    return rows.map(DailyPrayerRecord.fromMap).toList();
  }

  static Future<List<DailyPrayerRecord>> getDailyPrayersInRange(
    String userId,
    String startDate,
    String endDate,
  ) async {
    final db = await database;
    final rows = await db.query(
      'daily_prayers',
      where: 'user_id = ? AND prayer_date >= ? AND prayer_date <= ?',
      whereArgs: [userId, startDate, endDate],
      orderBy: 'prayer_date DESC',
    );
    return rows.map(DailyPrayerRecord.fromMap).toList();
  }

  static Future<void> upsertDailyPrayer(DailyPrayerRecord record) async {
    final db = await database;
    await db.insert(
      'daily_prayers',
      record.toMap(),
      conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
    );
  }

  // --- Qadha Balances ---
  static Future<List<QadhaBalance>> getOrInitQadhaBalances(String userId) async {
    final db = await database;
    final rows = await db.query(
      'qadha_balances',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    if (rows.length == SalatiPrayerKey.values.length) {
      final list = rows.map(QadhaBalance.fromMap).toList();
      list.sort((a, b) => a.prayerKey.index.compareTo(b.prayerKey.index));
      return list;
    }

    final now = DateTime.now().toIso8601String();
    final existingKeys = rows.map((r) => r['prayer_key'] as String).toSet();
    for (final key in SalatiPrayerKey.values) {
      if (!existingKeys.contains(key.key)) {
        await db.insert(
          'qadha_balances',
          QadhaBalance(
            userId: userId,
            prayerKey: key,
            initialCount: 0,
            completedCount: 0,
            remainingCount: 0,
            updatedAt: now,
          ).toMap(),
          conflictAlgorithm: sqflite.ConflictAlgorithm.ignore,
        );
      }
    }

    final refreshed = await db.query(
      'qadha_balances',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    final list = refreshed.map(QadhaBalance.fromMap).toList();
    list.sort((a, b) => a.prayerKey.index.compareTo(b.prayerKey.index));
    return list;
  }

  static Future<void> upsertQadhaBalance(QadhaBalance balance) async {
    final db = await database;
    await db.insert(
      'qadha_balances',
      balance.toMap(),
      conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
    );
  }

  // --- Qadha Records ---
  static Future<int> insertQadhaRecord(QadhaRecord record) async {
    final db = await database;
    return await db.insert(
      'qadha_records',
      record.toMap(),
      conflictAlgorithm: sqflite.ConflictAlgorithm.ignore,
    );
  }

  static Future<List<QadhaRecord>> getQadhaRecords(
    String userId, {
    int limit = 200,
  }) async {
    final db = await database;
    final rows = await db.query(
      'qadha_records',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(QadhaRecord.fromMap).toList();
  }

  static Future<List<QadhaRecord>> getQadhaRecordsInRange(
    String userId,
    String startDate,
    String endDate,
  ) async {
    final db = await database;
    final rows = await db.query(
      'qadha_records',
      where: 'user_id = ? AND record_date >= ? AND record_date <= ?',
      whereArgs: [userId, startDate, endDate],
      orderBy: 'record_date DESC, created_at DESC',
    );
    return rows.map(QadhaRecord.fromMap).toList();
  }

  // --- Qadha Plan ---
  static Future<QadhaPlan> getOrCreateQadhaPlan(String userId) async {
    final db = await database;
    final rows = await db.query(
      'qadha_plans',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      return QadhaPlan.fromMap(rows.first);
    }
    final now = DateTime.now().toIso8601String();
    final initial = QadhaPlan(userId: userId, updatedAt: now);
    final id = await db.insert('qadha_plans', initial.toMap());
    return initial.copyWith(id: id);
  }

  static Future<void> upsertQadhaPlan(QadhaPlan plan) async {
    final db = await database;
    await db.insert(
      'qadha_plans',
      plan.toMap(),
      conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
    );
  }

  // --- Prayer Notifications ---
  static Future<List<PrayerNotificationConfig>> getOrInitNotifications(
    String userId,
  ) async {
    final db = await database;
    final rows = await db.query(
      'prayer_notifications',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    if (rows.length == SalatiPrayerKey.values.length) {
      final list = rows.map(PrayerNotificationConfig.fromMap).toList();
      list.sort((a, b) => a.prayerKey.index.compareTo(b.prayerKey.index));
      return list;
    }

    final now = DateTime.now().toIso8601String();
    final existing = rows.map((r) => r['prayer_key'] as String).toSet();
    for (final key in SalatiPrayerKey.values) {
      if (!existing.contains(key.key)) {
        await db.insert(
          'prayer_notifications',
          PrayerNotificationConfig(
            userId: userId,
            prayerKey: key,
            updatedAt: now,
          ).toMap(),
          conflictAlgorithm: sqflite.ConflictAlgorithm.ignore,
        );
      }
    }

    final refreshed = await db.query(
      'prayer_notifications',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    final list = refreshed.map(PrayerNotificationConfig.fromMap).toList();
    list.sort((a, b) => a.prayerKey.index.compareTo(b.prayerKey.index));
    return list;
  }

  static Future<void> upsertNotificationConfig(
    PrayerNotificationConfig config,
  ) async {
    final db = await database;
    await db.insert(
      'prayer_notifications',
      config.toMap(),
      conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
    );
  }

  // --- Sync Helpers ---
  static Future<List<Map<String, dynamic>>> getUnsyncedRows(
    String table,
    String userId,
  ) async {
    final db = await database;
    return await db.query(
      table,
      where: 'user_id = ? AND sync_status = 0',
      whereArgs: [userId],
    );
  }

  static Future<void> markRowSynced(String table, int id) async {
    final db = await database;
    await db.update(
      table,
      {'sync_status': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
