// Reads assets/measurement/measurement_fields.json, which is an exact copy of
// docs/assessment/measurement-fields.json. A test checks the two files stay
// the same, so edit the docs copy first and then copy it across.
//
// The order of "fields" in that file is the order of
// docs/assessment/measurement-protocol.md, and the screen asks for readings
// in exactly that order.

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// How many sides a site has: one (waist), left and right (bicep), or
/// right side only (skinfolds).
enum Sides { one, leftRight, right }

/// How often a reading is taken.
enum Frequency { firstAssessment, everyAssessment }

class FieldDef {
  const FieldDef({
    required this.id,
    required this.label,
    required this.unit,
    required this.sides,
    required this.group,
    required this.frequency,
    required this.optional,
  });

  final String id;

  /// English label from the JSON. The screen shows the translated label
  /// from the language files instead; this one is a fallback.
  final String label;

  /// Storage unit: cm, kg, bpm, mmHg or mm.
  final String unit;
  final Sides sides;
  final String group;
  final Frequency frequency;
  final bool optional;

  /// Tape measurements are stored in cm and can be shown in inches.
  bool get isLength => unit == 'cm';

  /// Tape and calliper sites are read twice, as the protocol asks.
  bool get takesTwoReadings => unit == 'cm' || unit == 'mm';

  /// Keys used to store each side's value, for example "bicep_relaxed.left".
  List<String> get valueKeys {
    switch (sides) {
      case Sides.one:
      case Sides.right:
        return [id];
      case Sides.leftRight:
        return ['$id.left', '$id.right'];
    }
  }

  factory FieldDef.fromJson(Map<String, dynamic> json) {
    return FieldDef(
      id: json['id'] as String,
      label: json['label'] as String,
      unit: json['unit'] as String,
      sides: _parseSides(json['sides'] as String),
      group: json['group'] as String,
      frequency: json['frequency'] == 'first_assessment'
          ? Frequency.firstAssessment
          : Frequency.everyAssessment,
      optional: json['optional'] == true,
    );
  }

  static Sides _parseSides(String raw) {
    switch (raw) {
      case 'left_right':
        return Sides.leftRight;
      case 'right':
        return Sides.right;
      default:
        return Sides.one;
    }
  }
}

/// Turns the JSON text into a list of fields, keeping the file's order.
List<FieldDef> parseFieldDefs(String jsonText) {
  final data = jsonDecode(jsonText) as Map<String, dynamic>;
  final fields = data['fields'] as List<dynamic>;
  return fields
      .map((f) => FieldDef.fromJson(f as Map<String, dynamic>))
      .toList(growable: false);
}

const fieldsAssetPath = 'assets/measurement/measurement_fields.json';

Future<List<FieldDef>> loadFieldDefs() async {
  final text = await rootBundle.loadString(fieldsAssetPath);
  return parseFieldDefs(text);
}
