// The 8-week Heart health plan: numbers from thesis Table 3.1, the heart
// rate formulas, the written plan in docs, and the plan screen.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:imperial_fitness/heart/blood_pressure.dart';
import 'package:imperial_fitness/heart/heart_plan.dart';
import 'package:imperial_fitness/heart/heart_plan_screen.dart';
import 'package:imperial_fitness/heart/heart_rate.dart';
import 'package:imperial_fitness/l10n/strings.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Heart rate formulas', () {
    test('Tanaka maximum heart rate', () {
      expect(tanakaMaxHeartRate(50), closeTo(173.4, 1e-9));
      expect(tanakaMaxHeartRate(40), closeTo(180.1, 1e-9));
    });

    test('Karvonen target: resting HR + % of reserve', () {
      // Age 50, resting 70: max 173.4, reserve 103.4.
      expect(heartRateReserve(ageYears: 50, restingHr: 70), closeTo(103.4, 1e-9));
      expect(karvonenTarget(ageYears: 50, restingHr: 70, fraction: 0.40), closeTo(111.36, 1e-9));
      final z = karvonenZone(ageYears: 50, restingHr: 70, lowFraction: 0.40, highFraction: 0.59);
      expect(z.low, 111);
      expect(z.high, 131);
    });
  });

  group('Plan matches thesis Table 3.1', () {
    test('8 weeks, 3 sessions each, moderate range 40% to 59% HRR', () {
      expect(heartHealthPlan.length, 8);
      expect(heartHealthPlan.map((w) => w.week), [1, 2, 3, 4, 5, 6, 7, 8]);
      expect(heartHealthPlan.every((w) => w.sessions == 3), isTrue);
      expect(heartHealthPlan.first.lowHrr, 0.40);
      expect(heartHealthPlan.map((w) => w.highHrr).reduce((a, b) => a > b ? a : b), 0.59);
      for (final w in heartHealthPlan) {
        expect(w.lowHrr <= w.highHrr, isTrue);
        expect(w.rpeLow >= 11 && w.rpeHigh <= 14, isTrue);
      }
    });

    test('table rows', () {
      String row(PlanWeek w) =>
          '${w.week} ${w.lowPercent}-${w.highPercent} ${w.minMinutes}-${w.maxMinutes} '
          '${w.rpeLow}-${w.rpeHigh}';
      expect(heartHealthPlan.map(row), [
        '1 40-42 20-20 11-11',
        '2 42-45 25-30 11-12',
        '3 45-50 30-30 12-12',
        '4 50-55 30-30 12-13',
        '5 52-57 30-30 13-13',
        '6 54-58 30-30 13-13',
        '7 55-59 30-30 13-14',
        '8 55-59 30-30 13-14',
      ]);
    });

    test('total conditioning time is 675 to 690 minutes', () {
      expect(totalConditioningMinutes(top: false), 675);
      expect(totalConditioningMinutes(), 690);
    });

    test('the written plan in docs has the same weekly rows', () {
      final doc = File('../docs/programmes/heart-health-8-week.md').readAsStringSync();
      for (final w in heartHealthPlan) {
        final minutes =
            w.minMinutes == w.maxMinutes ? '${w.maxMinutes}' : '${w.minMinutes} to ${w.maxMinutes}';
        final rpe = w.rpeLow == w.rpeHigh ? '${w.rpeLow}' : '${w.rpeLow} to ${w.rpeHigh}';
        final expected =
            '| ${w.week} | ${w.lowPercent}% to ${w.highPercent}% | $minutes min | 3 | $rpe |';
        expect(doc.contains(expected), isTrue, reason: expected);
      }
    });
  });

  testWidgets('plan screen shows each week\'s target heart rate', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final texts = {
      for (final code in supportedLanguages)
        code: AppStrings.parse(File('assets/l10n/$code.json').readAsStringSync()),
    };
    await tester.pumpWidget(Lang(
      controller: LanguageController(texts),
      child: const MaterialApp(
        home: HeartPlanScreen(lastAdvice: DoctorAdvice.seeDoctor),
      ),
    ));
    await tester.pumpAndSettle();

    // Warning from the last blood pressure check.
    expect(find.text(texts['en']!['plan.bp_warning.seeDoctor']!), findsOneWidget);
    expect(find.byKey(const Key('plan.zone.1')), findsNothing);

    await tester.enterText(find.byKey(const Key('plan.age')), '50');
    await tester.enterText(find.byKey(const Key('plan.rhr')), '70');
    await tester.pump();
    expect(find.text('Estimated maximum heart rate: 173 beats a minute'), findsOneWidget);
    // Week 1: 40% to 42% of reserve 103.4, plus 70 = 111 to 113.
    await tester.scrollUntilVisible(find.byKey(const Key('plan.zone.1')), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Target heart rate: 111 to 113 beats a minute'), findsOneWidget);
    // Week 8: 55% to 59% = 127 to 131.
    await tester.scrollUntilVisible(find.byKey(const Key('plan.zone.8')), 200,
        scrollable: find.byType(Scrollable).first);
    expect(tester.widget<Text>(find.byKey(const Key('plan.zone.8'))).data,
        'Target heart rate: 127 to 131 beats a minute');
  });
}
