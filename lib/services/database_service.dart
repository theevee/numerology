import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/numerology_models.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._internal();
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Enable FFI for Linux, Windows, and Flutter test environment
    if (Platform.isLinux ||
        Platform.isWindows ||
        Platform.environment.containsKey('FLUTTER_TEST')) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbDirectory = await getDatabasesPath();
    final dbPath = p.join(dbDirectory, 'numerology.db');

    return await openDatabase(
      dbPath,
      version: 5,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createNimitTables(db);
        if (oldVersion < 3) {
          await db.execute(
            'ALTER TABLE profiles ADD COLUMN birth_time INTEGER',
          );
        }
        if (oldVersion < 4) {
          await db.execute('ALTER TABLE profiles ADD COLUMN is_male INTEGER');
        }
        if (oldVersion < 5) {
          await db.execute(
            'ALTER TABLE profiles ADD COLUMN utc_offset INTEGER',
          );
          if (oldVersion >= 2) {
            await db.execute('ALTER TABLE journal ADD COLUMN ref_title TEXT');
            await db.execute('ALTER TABLE journal ADD COLUMN prompt TEXT');
          }
        }
      },
      onCreate: (db, version) async {
        await _createNimitTables(db);
        await db.execute('''
          CREATE TABLE profiles (
            id TEXT PRIMARY KEY,
            full_name TEXT NOT NULL,
            birth_date TEXT NOT NULL,
            birth_time INTEGER,
            is_male INTEGER,
            utc_offset INTEGER,
            created_at TEXT NOT NULL,
            is_active INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE app_settings (
            key TEXT PRIMARY KEY,
            value TEXT
          )
        ''');

        // Insert default starting profile
        final defaultId = 'default_1';
        final now = DateTime.now().toIso8601String();
        await db.insert('profiles', {
          'id': defaultId,
          'full_name': 'Alexander Hamilton',
          'birth_date': DateTime(1995, 1, 11).toIso8601String(),
          'created_at': now,
          'is_active': 1,
        });

        await db.insert('app_settings', {
          'key': 'active_profile_id',
          'value': defaultId,
        });
      },
    );
  }

  static Future<void> _createNimitTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS readings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kind TEXT NOT NULL,
        title TEXT NOT NULL,
        summary TEXT NOT NULL,
        payload TEXT,
        saved INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS journal (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        body TEXT NOT NULL,
        mood TEXT,
        ref_title TEXT,
        prompt TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  /// Returns the exact physical file path of the SQLite database
  Future<String> getDatabaseFilePath() async {
    final dbDirectory = await getDatabasesPath();
    return p.join(dbDirectory, 'numerology.db');
  }

  /// Fetches all saved profiles ordered by creation date descending
  Future<List<NumerologyProfile>> getProfiles() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'profiles',
      orderBy: 'created_at DESC',
    );

    if (maps.isEmpty) {
      // Re-seed if empty
      final defaultProfile = NumerologyProfile(
        id: 'default_1',
        fullName: 'Alexander Hamilton',
        birthDate: DateTime(1995, 1, 11),
        createdAt: DateTime.now(),
      );
      await saveProfile(defaultProfile);
      return [defaultProfile];
    }

    return maps.map((map) {
      return _fromRow(map);
    }).toList();
  }

  static NumerologyProfile _fromRow(Map<String, dynamic> map) =>
      NumerologyProfile(
        id: map['id'] as String,
        fullName: map['full_name'] as String,
        birthDate: DateTime.parse(map['birth_date'] as String),
        createdAt: DateTime.parse(map['created_at'] as String),
        birthMinutes: map['birth_time'] as int?,
        isMale: map['is_male'] == null ? null : map['is_male'] == 1,
        utcOffsetMinutes: map['utc_offset'] as int?,
      );

  /// Gets the currently active profile
  Future<NumerologyProfile> getActiveProfile() async {
    final db = await database;

    // First check app_settings
    final settings = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: ['active_profile_id'],
      limit: 1,
    );

    String? activeId;
    if (settings.isNotEmpty) {
      activeId = settings.first['value'] as String?;
    }

    if (activeId != null) {
      final activeList = await db.query(
        'profiles',
        where: 'id = ?',
        whereArgs: [activeId],
        limit: 1,
      );
      if (activeList.isNotEmpty) {
        final map = activeList.first;
        return _fromRow(map);
      }
    }

    // Fallback to first profile
    final all = await getProfiles();
    return all.first;
  }

  /// Sets the active profile ID
  Future<void> setActiveProfileId(String id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update('profiles', {'is_active': 0});
      await txn.update(
        'profiles',
        {'is_active': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
      await txn.insert('app_settings', {
        'key': 'active_profile_id',
        'value': id,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  /// Saves or updates a profile
  Future<void> saveProfile(NumerologyProfile profile) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('profiles', {
        'id': profile.id,
        'full_name': profile.fullName,
        'birth_date': profile.birthDate.toIso8601String(),
        'birth_time': profile.birthMinutes,
        'is_male': profile.isMale == null ? null : (profile.isMale! ? 1 : 0),
        'utc_offset': profile.utcOffsetMinutes,
        'created_at': profile.createdAt.toIso8601String(),
        'is_active': 1,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      // Set as active
      await txn.update(
        'profiles',
        {'is_active': 0},
        where: 'id != ?',
        whereArgs: [profile.id],
      );
      await txn.insert('app_settings', {
        'key': 'active_profile_id',
        'value': profile.id,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  /// Deletes a profile by id
  Future<void> deleteProfile(String id) async {
    final db = await database;
    await db.delete('profiles', where: 'id = ?', whereArgs: [id]);

    // If active profile was deleted, switch to the newest remaining profile
    final remaining = await getProfiles();
    if (remaining.isNotEmpty) {
      await setActiveProfileId(remaining.first.id);
    }
  }

  /// Closes database connection
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
