// Checks every formula against hand-worked values from indicators.md.

import 'package:flutter_test/flutter_test.dart';
import 'package:imperial_fitness/measurements/indicators.dart';
import 'package:imperial_fitness/measurements/readings.dart';

const inch = 2.54;

void main() {
  group('BMI', () {
    test('70 kg at 175 cm is 22.9, healthy', () {
      final v = bmi(weightKg: 70, heightCm: 175)!;
      expect(v, closeTo(22.86, 0.01));
      expect(bmiCategory(v), 'healthy');
    });
    test('categories at the cut-offs', () {
      expect(bmiCategory(18.4), 'underweight');
      expect(bmiCategory(18.5), 'healthy');
      expect(bmiCategory(25.0), 'overweight');
      expect(bmiCategory(30.0), 'obese');
    });
    test('missing height gives null', () => expect(bmi(weightKg: 70), isNull));
  });

  group('Waist-to-height', () {
    test('ratio and bands', () {
      expect(waistToHeight(waistCm: 85, heightCm: 170), closeTo(0.5, 1e-9));
      expect(waistToHeightRisk(0.49), RiskLevel.healthy);
      expect(waistToHeightRisk(0.5), RiskLevel.increased);
      expect(waistToHeightRisk(0.59), RiskLevel.increased);
      expect(waistToHeightRisk(0.6), RiskLevel.high);
    });
  });

  group('Waist circumference', () {
    test('men: over 94 increased, over 102 high', () {
      expect(waistRisk(94, Sex.male), RiskLevel.healthy);
      expect(waistRisk(94.1, Sex.male), RiskLevel.increased);
      expect(waistRisk(102.1, Sex.male), RiskLevel.high);
    });
    test('women: over 80 increased, over 88 high', () {
      expect(waistRisk(80, Sex.female), RiskLevel.healthy);
      expect(waistRisk(80.5, Sex.female), RiskLevel.increased);
      expect(waistRisk(88.5, Sex.female), RiskLevel.high);
    });
  });

  group('Waist-to-hip', () {
    test('raised at 0.90 men, 0.85 women', () {
      expect(waistToHipRisk(0.89, Sex.male), RiskLevel.healthy);
      expect(waistToHipRisk(0.90, Sex.male), RiskLevel.increased);
      expect(waistToHipRisk(0.84, Sex.female), RiskLevel.healthy);
      expect(waistToHipRisk(0.85, Sex.female), RiskLevel.increased);
    });
  });

  group('Body fat, tape estimate (US Navy)', () {
    test('man: 70 in tall, neck 15 in, waist 34 in gives 17.5%', () {
      final v = navyBodyFat(
        sex: Sex.male,
        heightCm: 70 * inch,
        neckCm: 15 * inch,
        waistCm: 34 * inch,
      )!;
      expect(v, closeTo(17.51, 0.01));
    });
    test('woman: 64 in tall, neck 13, waist 30, hip 40 gives 31.7%', () {
      final v = navyBodyFat(
        sex: Sex.female,
        heightCm: 64 * inch,
        neckCm: 13 * inch,
        waistCm: 30 * inch,
        hipCm: 40 * inch,
      )!;
      expect(v, closeTo(31.75, 0.01));
    });
    test('woman without hip gives null', () {
      expect(
        navyBodyFat(sex: Sex.female, heightCm: 160, neckCm: 33, waistCm: 76),
        isNull,
      );
    });
  });

  group('Body fat, skinfolds (Jackson-Pollock 3-site + Siri)', () {
    test('man, sum 60 mm, age 30 gives 17.9%', () {
      expect(skinfoldBodyFat(sex: Sex.male, sumMm: 60, ageYears: 30),
          closeTo(17.95, 0.01));
    });
    test('woman, sum 70 mm, age 25 gives 27.0%', () {
      expect(skinfoldBodyFat(sex: Sex.female, sumMm: 70, ageYears: 25),
          closeTo(26.98, 0.01));
    });
    test('sites per sex', () {
      expect(skinfoldSitesFor(Sex.male),
          ['skinfold_chest', 'skinfold_abdomen', 'skinfold_thigh']);
      expect(skinfoldSitesFor(Sex.female),
          ['skinfold_triceps', 'skinfold_suprailiac', 'skinfold_thigh']);
    });
  });

  group('Lean mass, FFMI, target weight', () {
    test('80 kg at 20% fat', () {
      expect(fatMassKg(80, 20), 16);
      expect(leanMassKg(80, 20), 64);
      expect(ffmi(64, 180), closeTo(19.75, 0.01));
      expect(ffmiNormalised(64, 180), closeTo(19.75, 0.01));
    });
    test('doc example: 70 kg lean at 18% target is 85.4 kg', () {
      expect(targetWeightKg(70, 18), closeTo(85.37, 0.01));
    });
  });

  test('ape index', () {
    expect(apeIndex(wingspanCm: 185, heightCm: 180), 5);
    expect(apeIndex(heightCm: 180), isNull);
  });

  group('Left/right difference', () {
    test('flag only above 1.3 cm', () {
      expect(isSideDifferenceFlagged(35.0, 33.7), isFalse); // exactly 1.3
      expect(isSideDifferenceFlagged(35.0, 33.6), isTrue);
      expect(sideDifference(30, 31.5), closeTo(1.5, 1e-9));
    });
  });

  group('Blood pressure check', () {
    test('screening cut-offs', () {
      expect(bloodPressureRisk(systolic: 120, diastolic: 80), RiskLevel.healthy);
      expect(bloodPressureRisk(systolic: 160, diastolic: 90), RiskLevel.increased);
      expect(bloodPressureRisk(systolic: 150, diastolic: 110), RiskLevel.high);
      expect(bloodPressureRisk(systolic: 120), isNull);
    });
  });

  group('Readings rules', () {
    test('two close readings are averaged', () {
      expect(finalValue([80.0, 80.6]), closeTo(80.3, 1e-9));
      expect(needsThirdReading(80.0, 80.6), isFalse);
    });
    test('far apart readings need a third; closest two are averaged', () {
      expect(needsThirdReading(80.0, 81.5), isTrue);
      expect(finalValue([80.0, 81.5, 81.3]), closeTo(81.4, 1e-9));
    });
    test('inches convert to cm for storage', () {
      expect(toStorage(10, isLength: true, inches: true), closeTo(25.4, 1e-9));
      expect(toStorage(70, isLength: false, inches: true), 70);
    });
  });
}
