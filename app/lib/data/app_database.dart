// The one SQLite file the app keeps on the phone (works with no internet).
//
// Version history:
//   1: measurement_sessions (Log measurements screen)
//   2: bp_checks (blood pressure checks, three readings each)
//
// When you add a table, raise [_version] and add a step to [_upgrade] so
// phones that already have the app keep their data.

import 'package:sqflite/sqflite.dart';

const _version = 2;

Database? _db;

Future<Database> openAppDatabase() async {
  if (_db != null) return _db!;
  final dir = await getDatabasesPath();
  _db = await openDatabase(
    '$dir/imperial_fitness.db',
    version: _version,
    onCreate: (db, version) async {
      await _createMeasurementSessions(db);
      await _createBpChecks(db);
    },
    onUpgrade: _upgrade,
  );
  return _db!;
}

Future<void> _upgrade(Database db, int oldVersion, int newVersion) async {
  if (oldVersion < 2) await _createBpChecks(db);
}

Future<void> _createMeasurementSessions(Database db) => db.execute('''
  CREATE TABLE measurement_sessions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    measured_at TEXT NOT NULL,
    data TEXT NOT NULL
  )
''');

Future<void> _createBpChecks(Database db) => db.execute('''
  CREATE TABLE bp_checks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    measured_at TEXT NOT NULL,
    data TEXT NOT NULL
  )
''');
