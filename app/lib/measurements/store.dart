// Saves measurement sessions on the phone so the app works with no internet.
//
// Uses SQLite through the free sqflite package. Each session is one row; the
// readings are kept as JSON text so new fields can be added to
// measurement-fields.json without changing the table.

import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../data/app_database.dart';
import 'session.dart';

abstract class MeasurementStore {
  Future<MeasurementSession?> latest();
  Future<List<MeasurementSession>> all();
  Future<int> save(MeasurementSession session);
}

class SqliteMeasurementStore implements MeasurementStore {
  Future<Database> _open() => openAppDatabase();

  @override
  Future<MeasurementSession?> latest() async {
    final rows = await (await _open()).query(
      'measurement_sessions',
      orderBy: 'measured_at DESC',
      limit: 1,
    );
    return rows.isEmpty ? null : _fromRow(rows.first);
  }

  @override
  Future<List<MeasurementSession>> all() async {
    final rows = await (await _open())
        .query('measurement_sessions', orderBy: 'measured_at ASC');
    return rows.map(_fromRow).toList();
  }

  @override
  Future<int> save(MeasurementSession session) async {
    final id = await (await _open()).insert('measurement_sessions', {
      'measured_at': session.measuredAt.toIso8601String(),
      'data': session.encode(),
    });
    session.id = id;
    return id;
  }

  MeasurementSession _fromRow(Map<String, Object?> row) =>
      MeasurementSession.fromJson(
        jsonDecode(row['data'] as String) as Map<String, dynamic>,
        id: row['id'] as int,
      );
}

/// Keeps sessions in memory only. Used in tests and in the browser preview.
class InMemoryMeasurementStore implements MeasurementStore {
  final List<MeasurementSession> _sessions = [];

  @override
  Future<MeasurementSession?> latest() async =>
      _sessions.isEmpty ? null : _sessions.last;

  @override
  Future<List<MeasurementSession>> all() async => List.of(_sessions);

  @override
  Future<int> save(MeasurementSession session) async {
    session.id = _sessions.length + 1;
    _sessions.add(session);
    return session.id!;
  }
}
