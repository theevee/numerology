import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../services/database_service.dart';

enum ReadingKind {
  numerology,
  astrology,
  bazi,
  divination,
  compatibility,
  guidance,
}

extension ReadingKindLabel on ReadingKind {
  String get label => switch (this) {
    ReadingKind.numerology => 'Numerology Reading',
    ReadingKind.astrology => 'Astrology Reading',
    ReadingKind.bazi => 'BaZi Analysis',
    ReadingKind.divination => 'I Ching Reading',
    ReadingKind.compatibility => 'Love Compatibility',
    ReadingKind.guidance => 'Daily Guidance',
  };
}

class Reading {
  final int id;
  final ReadingKind kind;
  final String title;
  final String summary;
  final String? payload;
  final bool saved;
  final DateTime createdAt;

  const Reading({
    required this.id,
    required this.kind,
    required this.title,
    required this.summary,
    required this.payload,
    required this.saved,
    required this.createdAt,
  });

  factory Reading.fromMap(Map<String, Object?> m) => Reading(
    id: m['id'] as int,
    kind: ReadingKind.values.firstWhere(
      (k) => k.name == m['kind'],
      orElse: () => ReadingKind.numerology,
    ),
    title: m['title'] as String,
    summary: m['summary'] as String,
    payload: m['payload'] as String?,
    saved: (m['saved'] as int) == 1,
    createdAt: DateTime.parse(m['created_at'] as String),
  );
}

class JournalEntry {
  final int id;
  final String body;
  final String? mood;

  /// The reading this reflection belongs to, e.g. "I Ching · 3. Difficulty
  /// at the Beginning", and the prompt that was shown with it.
  final String? refTitle;
  final String? prompt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const JournalEntry({
    required this.id,
    required this.body,
    required this.mood,
    this.refTitle,
    this.prompt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory JournalEntry.fromMap(Map<String, Object?> m) => JournalEntry(
    id: m['id'] as int,
    body: m['body'] as String,
    mood: m['mood'] as String?,
    refTitle: m['ref_title'] as String?,
    prompt: m['prompt'] as String?,
    createdAt: DateTime.parse(m['created_at'] as String),
    updatedAt: DateTime.parse(m['updated_at'] as String),
  );
}

/// Persistence for readings, journal entries and simple app settings.
class NimitStore {
  static Future<Database> get _db => DatabaseService.instance.database;

  // ---------- Settings ----------
  static Future<String?> getSetting(String key) async {
    final rows = await (await _db).query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  static Future<void> setSetting(String key, String value) async {
    await (await _db).insert('app_settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ---------- Readings ----------
  /// Records that a reading was viewed. A reading of the same kind and title
  /// already logged today is reused rather than duplicated.
  static Future<int> logReading({
    required ReadingKind kind,
    required String title,
    required String summary,
    String? payload,
    bool dedupeToday = true,
  }) async {
    final db = await _db;
    if (dedupeToday) {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final existing = await db.query(
        'readings',
        where: 'kind = ? AND title = ? AND created_at >= ?',
        whereArgs: [kind.name, title, startOfDay.toIso8601String()],
        limit: 1,
      );
      if (existing.isNotEmpty) {
        final id = existing.first['id'] as int;
        await db.update(
          'readings',
          {'summary': summary, 'payload': payload},
          where: 'id = ?',
          whereArgs: [id],
        );
        return id;
      }
    }
    return db.insert('readings', {
      'kind': kind.name,
      'title': title,
      'summary': summary,
      'payload': payload,
      'saved': 0,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  static Future<List<Reading>> readings({
    bool savedOnly = false,
    ReadingKind? kind,
  }) async {
    final where = <String>[];
    final args = <Object>[];
    if (savedOnly) where.add('saved = 1');
    if (kind != null) {
      where.add('kind = ?');
      args.add(kind.name);
    }
    final rows = await (await _db).query(
      'readings',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'created_at DESC',
    );
    return rows.map(Reading.fromMap).toList();
  }

  static Future<void> setSaved(int id, bool saved) async {
    await (await _db).update(
      'readings',
      {'saved': saved ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<bool> isSaved(int id) async {
    final rows = await (await _db).query(
      'readings',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isNotEmpty && rows.first['saved'] == 1;
  }

  static Future<void> deleteReading(int id) async {
    await (await _db).delete('readings', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Journal ----------
  static Future<List<JournalEntry>> journal() async {
    final rows = await (await _db).query('journal', orderBy: 'created_at DESC');
    return rows.map(JournalEntry.fromMap).toList();
  }

  static Future<void> saveJournal({
    int? id,
    required String body,
    String? mood,
    String? refTitle,
    String? prompt,
  }) async {
    final db = await _db;
    final now = DateTime.now().toIso8601String();
    if (id == null) {
      await db.insert('journal', {
        'body': body,
        'mood': mood,
        'ref_title': refTitle,
        'prompt': prompt,
        'created_at': now,
        'updated_at': now,
      });
    } else {
      await db.update(
        'journal',
        {'body': body, 'mood': mood, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [id],
      );
    }
  }

  static Future<void> deleteJournal(int id) async {
    await (await _db).delete('journal', where: 'id = ?', whereArgs: [id]);
  }
}
