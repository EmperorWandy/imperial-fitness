// Blood pressure rules (docs/assessment/blood-pressure.md) and the
// "Check blood pressure" screen.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:imperial_fitness/heart/blood_pressure.dart';
import 'package:imperial_fitness/heart/bp_check_screen.dart';
import 'package:imperial_fitness/heart/bp_store.dart';
import 'package:imperial_fitness/l10n/strings.dart';
import 'package:imperial_fitness/measurements/indicators.dart' show RiskLevel;
import 'package:material_ui/material_ui.dart';

BpCheck check(DateTime when, int sys, int dia) => BpCheck(
      measuredAt: when,
      // The first reading is ignored, so make it different on purpose.
      readings: [BpReading(sys + 15, dia + 10), BpReading(sys, dia), BpReading(sys, dia)],
    );

void main() {
  group('Three readings, average of the 2nd and 3rd', () {
    test('first reading is ignored', () {
      final c = BpCheck(measuredAt: DateTime(2026, 12, 2), readings: const [
        BpReading(150, 95, 80),
        BpReading(132, 86, 72),
        BpReading(128, 82, 70),
      ]);
      expect(c.systolic, 130);
      expect(c.diastolic, 84);
      expect(c.pulse, 71);
      expect(c.display, '130/84');
    });

    test('pulse is null unless readings 2 and 3 both have it', () {
      final c = BpCheck(measuredAt: DateTime(2026, 12, 2), readings: const [
        BpReading(130, 85, 70),
        BpReading(130, 85),
        BpReading(130, 85, 70),
      ]);
      expect(c.pulse, isNull);
    });

    test('a check needs exactly three readings', () {
      expect(() => BpCheck(measuredAt: DateTime(2026), readings: const [BpReading(120, 80)]),
          throwsArgumentError);
    });
  });

  test('MAP = DBP + (SBP - DBP) / 3', () {
    expect(meanArterialPressure(120, 80), closeTo(93.33, 0.01));
    expect(meanArterialPressure(140, 90), closeTo(106.67, 0.01));
  });

  group('Levels (the higher number decides)', () {
    test('band edges', () {
      expect(bpLevel(119, 79), BpLevel.normal);
      expect(bpLevel(120, 70), BpLevel.raised);
      expect(bpLevel(110, 80), BpLevel.raised);
      expect(bpLevel(139, 89), BpLevel.raised);
      expect(bpLevel(140, 70), BpLevel.high);
      expect(bpLevel(130, 90), BpLevel.high);
      expect(bpLevel(159, 99), BpLevel.high);
      expect(bpLevel(160, 80), BpLevel.veryHigh);
      expect(bpLevel(179, 109), BpLevel.veryHigh);
      expect(bpLevel(180, 90), BpLevel.severe);
      expect(bpLevel(150, 110), BpLevel.severe);
    });

    test('140/90 to 159/99 is no longer shown as healthy', () {
      expect(bpRiskColourLevel(bpLevel(145, 92)), RiskLevel.high);
      expect(bpRiskColourLevel(bpLevel(128, 82)), RiskLevel.increased);
      expect(bpRiskColourLevel(bpLevel(115, 75)), RiskLevel.healthy);
    });
  });

  group('See a doctor at a sustained 140/90', () {
    final day1 = DateTime(2026, 12, 1, 8);
    final day2 = DateTime(2026, 12, 3, 8);

    test('first high check: check again on another day', () {
      expect(doctorAdvice(check(day2, 145, 85), []), DoctorAdvice.recheck);
    });

    test('high on two different days: see a doctor', () {
      expect(doctorAdvice(check(day2, 145, 85), [check(day1, 130, 92)]),
          DoctorAdvice.seeDoctor);
    });

    test('two high checks on the same day do not count as sustained', () {
      final morning = DateTime(2026, 12, 3, 7);
      expect(doctorAdvice(check(day2, 145, 85), [check(morning, 150, 95)]),
          DoctorAdvice.recheck);
    });

    test('only the latest earlier day counts', () {
      // High on 1 Dec, then normal on 2 Dec, then high on 3 Dec: not sustained.
      final earlier = [check(day1, 150, 95), check(DateTime(2026, 12, 2), 118, 76)];
      expect(doctorAdvice(check(day2, 145, 85), earlier), DoctorAdvice.recheck);
    });

    test('an old high check (over 4 weeks) does not count', () {
      final old = DateTime(2026, 10, 1);
      expect(doctorAdvice(check(day2, 145, 85), [check(old, 150, 95)]), DoctorAdvice.recheck);
    });

    test('below 140/90: no doctor message', () {
      expect(doctorAdvice(check(day2, 135, 88), [check(day1, 150, 95)]), DoctorAdvice.none);
    });

    test('160/100 and 180/110 get their own messages at once', () {
      expect(doctorAdvice(check(day2, 165, 85), []), DoctorAdvice.seeDoctorSoon);
      expect(doctorAdvice(check(day2, 185, 85), []), DoctorAdvice.doctorBeforeExercise);
    });
  });

  test('a check survives saving as JSON', () {
    final c = check(DateTime(2026, 12, 2, 9), 128, 82);
    final back = BpCheck.fromJson(c.toJson());
    expect(back.systolic, 128);
    expect(back.readings.first.systolic, 143);
  });

  testWidgets('check screen: three readings, result and doctor prompt', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final texts = {
      for (final code in supportedLanguages)
        code: AppStrings.parse(File('assets/l10n/$code.json').readAsStringSync()),
    };
    final en = texts['en']!;
    final store = InMemoryBpStore();
    await store.save(check(DateTime(2026, 12, 1, 8), 146, 92)); // high yesterday

    await tester.pumpWidget(Lang(
      controller: LanguageController(texts),
      child: MaterialApp(
        home: BpCheckScreen(store: store, now: () => DateTime(2026, 12, 2, 8)),
      ),
    ));
    await tester.pumpAndSettle();

    // Only two readings typed: error.
    for (var r = 0; r < 2; r++) {
      await tester.enterText(find.byKey(Key('bp.top.$r')), '150');
      await tester.enterText(find.byKey(Key('bp.bottom.$r')), '94');
    }
    await tester.ensureVisible(find.byKey(const Key('bp.save')));
    await tester.tap(find.byKey(const Key('bp.save')));
    await tester.pump();
    expect(find.text(en['bp.need_three']!), findsOneWidget);

    await tester.enterText(find.byKey(const Key('bp.top.2')), '142');
    await tester.enterText(find.byKey(const Key('bp.bottom.2')), '90');
    await tester.ensureVisible(find.byKey(const Key('bp.save')));
    await tester.tap(find.byKey(const Key('bp.save')));
    await tester.pumpAndSettle();

    expect(find.text('146/92 mmHg'), findsWidgets); // (150+142)/2, (94+90)/2
    expect(find.byKey(const Key('bp.advice.seeDoctor')), findsOneWidget);
    expect((await store.all()).length, 2);

    // "Why this?" opens to show the reason and its sources.
    await tester.ensureVisible(find.byKey(const Key('why.bp_doctor')));
    await tester.tap(find.byKey(const Key('why.bp_doctor')));
    await tester.pumpAndSettle();
    expect(find.text(en['why.bp_doctor.text']!), findsOneWidget);
  });
}
