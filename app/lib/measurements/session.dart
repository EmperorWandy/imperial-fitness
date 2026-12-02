// One "Log measurements" session: the date, the user's choices and every
// final value, stored in cm, kg, bpm, mmHg or mm.

import 'dart:convert';

import 'field_def.dart';
import 'indicators.dart';

/// Field ids for blood pressure. Both are filled from one three-reading
/// check (see lib/heart/blood_pressure.dart).
const bpSystolicId = 'bp_systolic';
const bpDiastolicId = 'bp_diastolic';

class MeasurementSession {
  MeasurementSession({
    this.id,
    required this.measuredAt,
    required this.unitDisplay,
    required this.sex,
    required this.ageYears,
    this.conditionsNote,
    Map<String, double>? values,
  }) : values = values ?? {};

  /// Database row id, null until saved.
  int? id;
  DateTime measuredAt;

  /// "cm" or "in": how lengths are shown. Storage is always cm.
  String unitDisplay;
  Sex sex;
  int ageYears;
  String? conditionsNote;

  /// Final values keyed by field id, or "id.left" / "id.right".
  final Map<String, double> values;

  bool get showsInches => unitDisplay == 'in';

  double? value(String key) => values[key];

  Map<String, dynamic> toJson() => {
        'measured_at': measuredAt.toIso8601String(),
        'unit_display': unitDisplay,
        'sex': sex.name,
        'age_years': ageYears,
        'conditions_note': conditionsNote,
        'values': values,
      };

  factory MeasurementSession.fromJson(Map<String, dynamic> json, {int? id}) {
    final raw = (json['values'] as Map<String, dynamic>? ?? {});
    return MeasurementSession(
      id: id,
      measuredAt: DateTime.parse(json['measured_at'] as String),
      unitDisplay: json['unit_display'] as String? ?? 'cm',
      sex: json['sex'] == 'female' ? Sex.female : Sex.male,
      ageYears: (json['age_years'] as num?)?.toInt() ?? 30,
      conditionsNote: json['conditions_note'] as String?,
      values: raw.map((k, v) => MapEntry(k, (v as num).toDouble())),
    );
  }

  String encode() => jsonEncode(toJson());
}

/// Settings that decide which steps the user sees.
class FlowOptions {
  const FlowOptions({
    required this.sex,
    required this.hasCallipers,
    required this.previous,
  });

  final Sex sex;
  final bool hasCallipers;

  /// The last saved session, if any. "First assessment" fields (height,
  /// wingspan, wrist) are only asked again when there is no earlier value.
  final MeasurementSession? previous;
}

/// Works out which fields to ask for, in protocol order.
///
/// * Skinfolds only appear when the user has callipers, and only the three
///   sites used for their sex (see indicators.md, section 6).
/// * First-assessment fields are skipped once they have a saved value.
/// * Blood pressure is one step: the top and bottom numbers of all three
///   readings are typed together on the "bp_systolic" step, so there is no
///   separate "bp_diastolic" step.
List<FieldDef> stepsFor(List<FieldDef> all, FlowOptions options) {
  final skinfolds = skinfoldSitesFor(options.sex).toSet();
  return all.where((f) {
    if (f.id == bpDiastolicId) return false;
    if (f.group == 'skinfolds') {
      return options.hasCallipers && skinfolds.contains(f.id);
    }
    if (f.frequency == Frequency.firstAssessment && options.previous != null) {
      final hasOld = f.valueKeys.every((k) => options.previous!.value(k) != null);
      return !hasOld;
    }
    return true;
  }).toList(growable: false);
}

/// Copies first-assessment values (such as height) from the previous
/// session into the new one, so indicators can still be worked out.
void carryForwardFirstAssessment(
  List<FieldDef> all,
  MeasurementSession current,
  MeasurementSession? previous,
) {
  if (previous == null) return;
  for (final f in all.where((f) => f.frequency == Frequency.firstAssessment)) {
    for (final key in f.valueKeys) {
      final old = previous.value(key);
      if (old != null && current.value(key) == null) current.values[key] = old;
    }
  }
}
