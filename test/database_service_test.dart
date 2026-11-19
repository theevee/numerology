import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:numerology/models/numerology_models.dart';
import 'package:numerology/services/database_service.dart';
import 'package:numerology/nimit/services/nimit_store.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  tearDownAll(() async {
    await DatabaseService.instance.close();
  });

  group('DatabaseService SQLite operations', () {
    test('initializes and returns default seeded profile', () async {
      final profiles = await DatabaseService.instance.getProfiles();
      expect(profiles.isNotEmpty, isTrue);
      expect(profiles.first.fullName, equals('Alexander Hamilton'));

      final active = await DatabaseService.instance.getActiveProfile();
      expect(active.id, equals('default_1'));
    });

    test('saves and updates profile', () async {
      final newProfile = NumerologyProfile(
        id: 'test_user_2',
        fullName: 'Grace Hopper',
        birthDate: DateTime(1906, 12, 9),
        createdAt: DateTime.now(),
      );

      await DatabaseService.instance.saveProfile(newProfile);

      final active = await DatabaseService.instance.getActiveProfile();
      expect(active.id, equals('test_user_2'));
      expect(active.fullName, equals('Grace Hopper'));

      final all = await DatabaseService.instance.getProfiles();
      expect(all.length, greaterThanOrEqualTo(2));
    });

    test('stores and clears birth time', () async {
      final withTime = NumerologyProfile(
        id: 'test_time',
        fullName: 'Ada Lovelace',
        birthDate: DateTime(1815, 12, 10),
        createdAt: DateTime.now(),
        birthMinutes: 13 * 60 + 45,
      );
      await DatabaseService.instance.saveProfile(withTime);
      var active = await DatabaseService.instance.getActiveProfile();
      expect(active.birthMinutes, 825);
      expect(active.birthHour, 13);
      expect(active.birthTimeLabel, '13:45');

      await DatabaseService.instance.saveProfile(
        NumerologyProfile(
          id: 'test_time',
          fullName: 'Ada Lovelace',
          birthDate: DateTime(1815, 12, 10),
          createdAt: withTime.createdAt,
        ),
      );
      active = await DatabaseService.instance.getActiveProfile();
      expect(active.birthMinutes, isNull);
      await DatabaseService.instance.deleteProfile('test_time');
    });

    test('stores gender', () async {
      for (final male in [true, false]) {
        await DatabaseService.instance.saveProfile(
          NumerologyProfile(
            id: 'test_gender',
            fullName: 'Ada Lovelace',
            birthDate: DateTime(1815, 12, 10),
            createdAt: DateTime.now(),
            isMale: male,
          ),
        );
        final active = await DatabaseService.instance.getActiveProfile();
        expect(active.isMale, male);
        expect(active.genderLabel, male ? 'Male' : 'Female');
      }
      final kept = (await DatabaseService.instance.getActiveProfile())
          .withGender(true);
      expect(kept.fullName, 'Ada Lovelace');
      expect(kept.isMale, isTrue);
      await DatabaseService.instance.deleteProfile('test_gender');
    });

    test('stores birth time zone, defaulting to UTC+7', () async {
      await DatabaseService.instance.saveProfile(
        NumerologyProfile(
          id: 'test_zone',
          fullName: 'Ada Lovelace',
          birthDate: DateTime(1815, 12, 10),
          createdAt: DateTime.now(),
          utcOffsetMinutes: 330,
        ),
      );
      var active = await DatabaseService.instance.getActiveProfile();
      expect(active.utcOffsetMinutes, 330);
      expect(active.utcOffsetLabel, 'UTC+5:30');
      expect(active.withGender(true).utcOffsetMinutes, 330);

      await DatabaseService.instance.saveProfile(
        NumerologyProfile(
          id: 'test_zone',
          fullName: 'Ada Lovelace',
          birthDate: DateTime(1815, 12, 10),
          createdAt: DateTime.now(),
        ),
      );
      active = await DatabaseService.instance.getActiveProfile();
      expect(active.utcOffsetMinutes, isNull);
      expect(active.utcOffsetLabel, 'UTC+7');
      expect(NumerologyProfile.formatUtcOffset(-300), 'UTC−5');
      await DatabaseService.instance.deleteProfile('test_zone');
    });

    test('journal entries keep the reading they reflect on', () async {
      await NimitStore.saveJournal(
        body: 'Start small.',
        refTitle: 'I Ching · 3. Difficulty at the Beginning',
        prompt: 'Write down one small action.',
      );
      final e = (await NimitStore.journal()).first;
      expect(e.refTitle, 'I Ching · 3. Difficulty at the Beginning');
      expect(e.prompt, 'Write down one small action.');
      await NimitStore.saveJournal(id: e.id, body: 'Start smaller.');
      final edited = (await NimitStore.journal()).first;
      expect(edited.body, 'Start smaller.');
      expect(edited.refTitle, e.refTitle);
      await NimitStore.deleteJournal(e.id);
    });

    test('switches active profile', () async {
      await DatabaseService.instance.setActiveProfileId('default_1');
      final active = await DatabaseService.instance.getActiveProfile();
      expect(active.id, equals('default_1'));
    });

    test('deletes profile', () async {
      await DatabaseService.instance.deleteProfile('test_user_2');
      final all = await DatabaseService.instance.getProfiles();
      expect(all.any((p) => p.id == 'test_user_2'), isFalse);
    });

    test('returns database file path', () async {
      final path = await DatabaseService.instance.getDatabaseFilePath();
      expect(path.endsWith('numerology.db'), isTrue);
    });
  });

  test('upgrades a version 4 database without losing data', () async {
    await DatabaseService.instance.close();
    final path = await DatabaseService.instance.getDatabaseFilePath();
    await databaseFactory.deleteDatabase(path);
    final old = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 4,
        onCreate: (db, _) async {
          await db.execute(
            'CREATE TABLE profiles (id TEXT PRIMARY KEY, full_name TEXT NOT NULL, '
            'birth_date TEXT NOT NULL, birth_time INTEGER, is_male INTEGER, '
            'created_at TEXT NOT NULL, is_active INTEGER NOT NULL DEFAULT 0)',
          );
          await db.execute(
            'CREATE TABLE app_settings (key TEXT PRIMARY KEY, value TEXT)',
          );
          await db.execute(
            'CREATE TABLE readings (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'kind TEXT NOT NULL, title TEXT NOT NULL, summary TEXT NOT NULL, '
            'payload TEXT, saved INTEGER NOT NULL DEFAULT 0, created_at TEXT NOT NULL)',
          );
          await db.execute(
            'CREATE TABLE journal (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'body TEXT NOT NULL, mood TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL)',
          );
          final now = DateTime.now().toIso8601String();
          await db.insert('profiles', {
            'id': 'old',
            'full_name': 'Old Friend',
            'birth_date': DateTime(1990, 5, 5).toIso8601String(),
            'birth_time': 600,
            'created_at': now,
            'is_active': 1,
          });
          await db.insert('journal', {
            'body': 'Old entry',
            'created_at': now,
            'updated_at': now,
          });
        },
      ),
    );
    await old.close();

    final p = (await DatabaseService.instance.getProfiles()).single;
    expect(p.fullName, 'Old Friend');
    expect(p.birthMinutes, 600);
    expect(p.utcOffsetMinutes, isNull);
    expect(p.utcOffsetLabel, 'UTC+7');
    final entry = (await NimitStore.journal()).single;
    expect(entry.body, 'Old entry');
    expect(entry.refTitle, isNull);
  });
}
