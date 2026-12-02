// Keeps the app's field list, the docs and the language files in step.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:imperial_fitness/measurements/field_def.dart';
import 'package:imperial_fitness/measurements/indicators.dart';
import 'package:imperial_fitness/measurements/session.dart';

void main() {
  final appCopy = File('assets/measurement/measurement_fields.json').readAsStringSync();
  final fields = parseFieldDefs(appCopy);
  Map<String, dynamic> lang(String code) =>
      jsonDecode(File('assets/l10n/$code.json').readAsStringSync()) as Map<String, dynamic>;

  test('app copy of measurement-fields.json matches the docs', () {
    final docs = File('../docs/assessment/measurement-fields.json').readAsStringSync();
    expect(jsonDecode(appCopy), jsonDecode(docs));
  });

  test('29 fields, in the protocol group order', () {
    expect(fields.length, 29);
    const order = ['basics', 'upper_body', 'midsection', 'lower_body', 'skinfolds'];
    final groups = fields.map((f) => order.indexOf(f.group)).toList();
    expect(groups.every((g) => g >= 0), isTrue);
    for (var i = 1; i < groups.length; i++) {
      expect(groups[i] >= groups[i - 1], isTrue, reason: fields[i].id);
    }
  });

  test('field order matches the tables in measurement-protocol.md', () {
    final protocol = File('../docs/assessment/measurement-protocol.md').readAsStringSync();
    // Each label's first table row should appear in the same order as the JSON.
    var lastIndex = -1;
    for (final f in fields.where((f) => f.group != 'skinfolds' && !f.id.startsWith('bp_'))) {
      final name = f.label.replaceAll(' (kg)', '');
      final idx = protocol.indexOf('| $name');
      expect(idx, greaterThan(lastIndex), reason: '${f.id} out of order');
      lastIndex = idx;
    }
  });

  test('English and Pidgin have the same keys', () {
    expect(lang('pcm').keys.toSet(), lang('en').keys.toSet());
  });

  test('every field has a label and "how to take it" text in both languages', () {
    for (final code in ['en', 'pcm']) {
      final text = lang(code);
      for (final f in fields) {
        expect(text['meas.field.${f.id}.label'], isNotEmpty, reason: '$code ${f.id}');
        expect(text['meas.field.${f.id}.how'], isNotEmpty, reason: '$code ${f.id}');
      }
      for (final g in fields.map((f) => f.group).toSet()) {
        expect(text['meas.group.$g'], isNotEmpty, reason: '$code $g');
      }
    }
  });

  test('no em dashes in user-facing text', () {
    for (final code in ['en', 'pcm']) {
      for (final v in lang(code).values) {
        expect((v as String).contains('—'), isFalse, reason: v);
      }
    }
  });

  group('which steps are asked', () {
    test('no callipers: no skinfold steps', () {
      final steps = stepsFor(fields,
          const FlowOptions(sex: Sex.male, hasCallipers: false, previous: null));
      expect(steps.any((f) => f.group == 'skinfolds'), isFalse);
      expect(steps.first.id, 'height');
      // 29 fields, minus 5 skinfolds, minus bp_diastolic (asked on the
      // same step as bp_systolic).
      expect(steps.length, 23);
      expect(steps.any((f) => f.id == 'bp_diastolic'), isFalse);
    });

    test('callipers: only the 3 sites for that sex', () {
      final men = stepsFor(fields,
          const FlowOptions(sex: Sex.male, hasCallipers: true, previous: null));
      expect(men.where((f) => f.group == 'skinfolds').map((f) => f.id),
          ['skinfold_chest', 'skinfold_abdomen', 'skinfold_thigh']);
      final women = stepsFor(fields,
          const FlowOptions(sex: Sex.female, hasCallipers: true, previous: null));
      expect(women.where((f) => f.group == 'skinfolds').map((f) => f.id),
          ['skinfold_thigh', 'skinfold_triceps', 'skinfold_suprailiac']);
    });

    test('later sessions skip height, wingspan and wrist once saved', () {
      final prev = MeasurementSession(
        measuredAt: DateTime(2026, 11, 1),
        unitDisplay: 'cm',
        sex: Sex.male,
        ageYears: 30,
        values: {'height': 175, 'wingspan': 178, 'wrist.left': 17, 'wrist.right': 17},
      );
      final steps = stepsFor(fields,
          FlowOptions(sex: Sex.male, hasCallipers: false, previous: prev));
      final ids = steps.map((f) => f.id).toSet();
      expect(ids.containsAll(['height', 'wingspan', 'wrist']), isFalse);

      final now = MeasurementSession(
          measuredAt: DateTime(2026, 12, 1), unitDisplay: 'cm', sex: Sex.male, ageYears: 30);
      carryForwardFirstAssessment(fields, now, prev);
      expect(now.value('height'), 175);
    });
  });
}
