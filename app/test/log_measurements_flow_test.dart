// Walks through the whole "Log measurements" screen like a user would, then
// checks the results screen.

import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imperial_fitness/heart/bp_store.dart';
import 'package:imperial_fitness/l10n/strings.dart';
import 'package:imperial_fitness/main.dart';
import 'package:imperial_fitness/measurements/field_def.dart';
import 'package:imperial_fitness/measurements/indicators.dart';
import 'package:imperial_fitness/measurements/results.dart';
import 'package:imperial_fitness/measurements/session.dart';
import 'package:imperial_fitness/measurements/store.dart';

// Sample readings for a made-up male user (cm, kg, bpm, mmHg).
const sample = <String, double>{
  'height': 175,
  'weight': 82,
  'resting_heart_rate': 68,
  'bp_systolic': 128,
  'bp_diastolic': 82,
  'wingspan': 180,
  'neck': 39,
  'shoulders': 118,
  'chest_around': 101,
  'chest_across': 24,
  'back': 105,
  'trapezius': 15,
  'bicep_relaxed.left': 32,
  'bicep_relaxed.right': 34, // 2 cm gap: should be flagged
  'bicep_flexed.left': 35,
  'bicep_flexed.right': 35.5,
  'forearm.left': 29,
  'forearm.right': 29.5,
  'wrist.left': 17,
  'wrist.right': 17.2,
  'waist': 92,
  'stomach': 95,
  'hip': 102,
  'upper_thigh.left': 58,
  'upper_thigh.right': 58.4,
  'mid_thigh.left': 52,
  'mid_thigh.right': 52.3,
  'knee.left': 38,
  'knee.right': 38,
  'calf.left': 38,
  'calf.right': 38.2,
  'ankle.left': 22,
  'ankle.right': 22,
};

Map<String, Map<String, String>> loadTexts() => {
      for (final code in supportedLanguages)
        code: AppStrings.parse(File('assets/l10n/$code.json').readAsStringSync()),
    };

void main() {
  final fields =
      parseFieldDefs(File('assets/measurement/measurement_fields.json').readAsStringSync());

  testWidgets('full session: protocol order, how-to text, results', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3; // 360 x 800, a small phone
    addTearDown(tester.view.reset);

    final texts = loadTexts();
    final store = InMemoryMeasurementStore();
    final bpStore = InMemoryBpStore();
    await tester.pumpWidget(ImperialFitnessApp(
      language: LanguageController(texts),
      fields: fields,
      store: store,
      bpStore: bpStore,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('log')));
    await tester.pumpAndSettle();

    // Start without age: error shown.
    await tester.tap(find.byKey(const Key('next')));
    await tester.pump();
    expect(find.byKey(const Key('error')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('age')), '34');
    await tester.tap(find.byKey(const Key('next')));
    await tester.pumpAndSettle();

    final steps = stepsFor(
        fields, const FlowOptions(sex: Sex.male, hasCallipers: false, previous: null));
    expect(steps.length, 23);

    for (var i = 0; i < steps.length; i++) {
      final f = steps[i];
      // The step shows its label and its "how to take it" text.
      expect(find.text(texts['en']!['meas.field.${f.id}.label']!), findsWidgets);
      expect(find.text(texts['en']!['meas.field.${f.id}.how']!), findsOneWidget);

      // Next with nothing typed on a required step shows an error.
      if (i == 0) {
        await tester.tap(find.byKey(const Key('next')));
        await tester.pump();
        expect(find.byKey(const Key('error')), findsOneWidget);
      }

      if (f.id == 'bp_systolic') {
        // Three readings; the saved value is the average of the 2nd and 3rd.
        const readings = [[136, 88, 74], [130, 84, 70], [126, 80, 66]];
        for (var r = 0; r < 3; r++) {
          await tester.enterText(find.byKey(Key('bp.top.$r')), '${readings[r][0]}');
          await tester.enterText(find.byKey(Key('bp.bottom.$r')), '${readings[r][1]}');
          await tester.enterText(find.byKey(Key('bp.pulse.$r')), '${readings[r][2]}');
        }
      }
      for (final key in f.id == 'bp_systolic' ? const <String>[] : f.valueKeys) {
        final v = sample[key]!;
        await tester.enterText(find.byKey(Key('$key.0')), '$v');
        if (f.takesTwoReadings) {
          // For the waist, make the first two readings 1.5 cm apart so the
          // third reading box appears.
          final second = f.id == 'waist' ? v + 1.5 : v;
          await tester.enterText(find.byKey(Key('$key.1')), '$second');
          await tester.pump();
          if (f.id == 'waist') {
            expect(find.byKey(Key('$key.2')), findsOneWidget);
            await tester.enterText(find.byKey(Key('$key.2')), '$v');
            await tester.pump();
          }
        }
      }
      await tester.ensureVisible(find.byKey(const Key('next')));
      await tester.tap(find.byKey(const Key('next')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('error')), findsNothing, reason: f.id);
    }

    // Note page, then save.
    await tester.enterText(find.byKey(const Key('note')), 'Slept badly');
    await tester.tap(find.byKey(const Key('next')));
    await tester.pumpAndSettle();

    // Saved with the waist as the average of the two closest readings.
    final saved = (await store.latest())!;
    expect(saved.value('waist'), closeTo(92, 1e-9));
    expect(saved.value('bicep_relaxed.right'), 34);
    expect(saved.conditionsNote, 'Slept badly');
    expect(saved.value('bp_systolic'), 128); // (130 + 126) / 2
    expect(saved.value('bp_diastolic'), 82); // (84 + 80) / 2
    final checks = await bpStore.all();
    expect(checks.length, 1);
    expect(checks.single.pulse, 68);

    // Results: waist first, BMI after body fat, body fat labelled estimate.
    final en = texts['en']!;
    expect(find.text(en['res.title']!), findsOneWidget);
    final waistY = tester.getTopLeft(find.text(en['res.waist.title']!)).dy;
    final whtrY = tester.getTopLeft(find.text(en['res.whtr.title']!)).dy;
    expect(waistY, lessThan(whtrY));
    await tester.scrollUntilVisible(find.text(en['res.bf.estimate_label']!), 200);
    expect(find.text(en['res.bf.estimate_label']!), findsOneWidget);
    await tester.scrollUntilVisible(find.text(en['res.bmi.note']!), 200);
    // Blood pressure card: average of readings 2 and 3, with MAP.
    await tester.scrollUntilVisible(find.byKey(const Key('bp.result')), 200);
    expect(find.text('128/82 mmHg'), findsOneWidget);
    expect(find.text('Mean arterial pressure (MAP): 97 mmHg'), findsOneWidget);
    expect(find.text(en['bp.level.raised']!), findsOneWidget);
    await tester.scrollUntilVisible(
        find.textContaining('${en['meas.field.bicep_relaxed.label']}:'), 200);
  });

  testWidgets('language switch shows Pidgin how-to text', (tester) async {
    final texts = loadTexts();
    final language = LanguageController(texts);
    await tester.pumpWidget(ImperialFitnessApp(
      language: language,
      fields: fields,
      store: InMemoryMeasurementStore(),
      bpStore: InMemoryBpStore(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('log')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('age')), '30');
    await tester.ensureVisible(find.byKey(const Key('next')));
    await tester.tap(find.byKey(const Key('next')));
    await tester.pumpAndSettle();

    language.setLanguage('pcm');
    await tester.pumpAndSettle();
    expect(find.text(texts['pcm']!['meas.field.height.how']!), findsOneWidget);
  });

  test('results use skinfolds over tape when both exist', () {
    final s = MeasurementSession(
      measuredAt: DateTime(2026, 12, 2),
      unitDisplay: 'cm',
      sex: Sex.male,
      ageYears: 30,
      values: {
        ...sample,
        'skinfold_chest': 15,
        'skinfold_abdomen': 25,
        'skinfold_thigh': 20,
      },
    );
    final r = buildResults(s, fields);
    expect(r.bodyFatIsEstimate, isFalse);
    expect(r.bodyFatPercent, closeTo(17.95, 0.01));
    expect(r.sideFlags.map((f) => f.fieldId), ['bicep_relaxed']);
  });

  test('without skinfolds the body fat is marked as an estimate', () {
    final s = MeasurementSession(
      measuredAt: DateTime(2026, 12, 2),
      unitDisplay: 'cm',
      sex: Sex.male,
      ageYears: 30,
      values: Map.of(sample),
    );
    final r = buildResults(s, fields);
    expect(r.bodyFatIsEstimate, isTrue);
    expect(r.whtr, closeTo(92 / 175, 1e-9));
    expect(r.whtrRisk, RiskLevel.increased);
  });
}
