// Saves blood pressure checks on the phone, in the same SQLite file as the
// measurement sessions (see lib/data/app_database.dart).
//
// Checks come from two places: the "Check blood pressure" screen, and the
// blood pressure step of "Log measurements". Both are kept here, so the
// "see a doctor" rule can look back over every check.

import 'dart:convert';

import '../data/app_database.dart';
import 'blood_pressure.dart';

abstract class BpStore {
  /// Every check, oldest first.
  Future<List<BpCheck>> all();
  Future<int> save(BpCheck check);
}

class SqliteBpStore implements BpStore {
  @override
  Future<List<BpCheck>> all() async {
    final db = await openAppDatabase();
    final rows = await db.query('bp_checks', orderBy: 'measured_at ASC');
    return rows
        .map(
          (r) => BpCheck.fromJson(
            jsonDecode(r['data'] as String) as Map<String, dynamic>,
            id: r['id'] as int,
          ),
        )
        .toList();
  }

  @override
  Future<int> save(BpCheck check) async {
    final db = await openAppDatabase();
    final id = await db.insert('bp_checks', {
      'measured_at': check.measuredAt.toIso8601String(),
      'data': jsonEncode(check.toJson()),
    });
    check.id = id;
    return id;
  }
}

/// Keeps checks in memory only. Used in tests and in the browser preview.
class InMemoryBpStore implements BpStore {
  final List<BpCheck> _checks = [];

  @override
  Future<List<BpCheck>> all() async =>
      List.of(_checks)..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));

  @override
  Future<int> save(BpCheck check) async {
    check.id = _checks.length + 1;
    _checks.add(check);
    return check.id!;
  }
}
