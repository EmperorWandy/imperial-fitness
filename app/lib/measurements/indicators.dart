// Calculated indicators for the "Log measurements" screen.
//
// Every formula and cut-off here comes from docs/assessment/indicators.md.
// If you change a number in that document, change it here too and run the
// tests in test/indicators_test.dart.
//
// All lengths come in as centimetres (that is how the app stores them),
// weights as kilograms and skinfolds as millimetres. Functions return null
// when an input they need is missing, so the results screen can simply skip
// that indicator.

import 'dart:math' as math;

/// Biological sex, needed by the waist, waist-to-hip and body fat formulas.
enum Sex { male, female }

/// A simple three-level traffic light used to colour each result.
enum RiskLevel { healthy, increased, high }

const double cmPerInch = 2.54;

/// Flag a left/right limb difference bigger than this (0.5 in).
const double sideDifferenceFlagCm = 1.3;

double? _log10(double x) => x > 0 ? math.log(x) / math.ln10 : null;

// ---------------------------------------------------------------------------
// 1. BMI
// ---------------------------------------------------------------------------

double? bmi({double? weightKg, double? heightCm}) {
  if (weightKg == null || heightCm == null || heightCm <= 0) return null;
  final m = heightCm / 100;
  return weightKg / (m * m);
}

/// Underweight is reported as "increased" so the app still explains it.
RiskLevel bmiRisk(double value) {
  if (value < 18.5) return RiskLevel.increased;
  if (value < 25) return RiskLevel.healthy;
  if (value < 30) return RiskLevel.increased;
  return RiskLevel.high;
}

/// Category key used to pick the right sentence in the translation files.
String bmiCategory(double value) {
  if (value < 18.5) return 'underweight';
  if (value < 25) return 'healthy';
  if (value < 30) return 'overweight';
  return 'obese';
}

// ---------------------------------------------------------------------------
// 2. Waist-to-height ratio (shown first, with waist)
// ---------------------------------------------------------------------------

double? waistToHeight({double? waistCm, double? heightCm}) {
  if (waistCm == null || heightCm == null || heightCm <= 0) return null;
  return waistCm / heightCm;
}

RiskLevel waistToHeightRisk(double ratio) {
  if (ratio < 0.5) return RiskLevel.healthy;
  if (ratio < 0.6) return RiskLevel.increased;
  return RiskLevel.high;
}

// ---------------------------------------------------------------------------
// 3. Waist circumference
// ---------------------------------------------------------------------------

RiskLevel waistRisk(double waistCm, Sex sex) {
  final increased = sex == Sex.male ? 94.0 : 80.0;
  final high = sex == Sex.male ? 102.0 : 88.0;
  if (waistCm > high) return RiskLevel.high;
  if (waistCm > increased) return RiskLevel.increased;
  return RiskLevel.healthy;
}

// ---------------------------------------------------------------------------
// 4. Waist-to-hip ratio
// ---------------------------------------------------------------------------

double? waistToHip({double? waistCm, double? hipCm}) {
  if (waistCm == null || hipCm == null || hipCm <= 0) return null;
  return waistCm / hipCm;
}

RiskLevel waistToHipRisk(double ratio, Sex sex) {
  final limit = sex == Sex.male ? 0.90 : 0.85;
  return ratio >= limit ? RiskLevel.increased : RiskLevel.healthy;
}

// ---------------------------------------------------------------------------
// 5. Body fat, tape-only ESTIMATE (US Navy method, inputs in inches)
// ---------------------------------------------------------------------------

double? navyBodyFat({
  required Sex sex,
  double? heightCm,
  double? neckCm,
  double? waistCm,
  double? hipCm,
}) {
  if (heightCm == null || neckCm == null || waistCm == null) return null;
  final h = _log10(heightCm / cmPerInch);
  if (h == null) return null;
  if (sex == Sex.male) {
    final d = _log10((waistCm - neckCm) / cmPerInch);
    if (d == null) return null;
    return 86.010 * d - 70.041 * h + 36.76;
  }
  if (hipCm == null) return null;
  final d = _log10((waistCm + hipCm - neckCm) / cmPerInch);
  if (d == null) return null;
  return 163.205 * d - 97.684 * h - 78.387;
}

// ---------------------------------------------------------------------------
// 6. Body fat, skinfolds (Jackson-Pollock 3-site, then Siri)
// ---------------------------------------------------------------------------

/// The three skinfold field ids each sex uses.
List<String> skinfoldSitesFor(Sex sex) => sex == Sex.male
    ? const ['skinfold_chest', 'skinfold_abdomen', 'skinfold_thigh']
    : const ['skinfold_triceps', 'skinfold_suprailiac', 'skinfold_thigh'];

/// [sumMm] is the sum of the three skinfolds for that sex.
double? skinfoldBodyFat({required Sex sex, double? sumMm, int? ageYears}) {
  if (sumMm == null || ageYears == null) return null;
  final s = sumMm;
  final bd = sex == Sex.male
      ? 1.10938 - 0.0008267 * s + 0.0000016 * s * s - 0.0002574 * ageYears
      : 1.0994921 - 0.0009929 * s + 0.0000023 * s * s - 0.0001392 * ageYears;
  return (495 / bd) - 450;
}

// ---------------------------------------------------------------------------
// 7. Fat mass, lean mass and FFMI
// ---------------------------------------------------------------------------

double fatMassKg(double weightKg, double bodyFatPercent) =>
    weightKg * (bodyFatPercent / 100);

double leanMassKg(double weightKg, double bodyFatPercent) =>
    weightKg - fatMassKg(weightKg, bodyFatPercent);

double ffmi(double leanKg, double heightCm) {
  final m = heightCm / 100;
  return leanKg / (m * m);
}

double ffmiNormalised(double leanKg, double heightCm) =>
    ffmi(leanKg, heightCm) + 6.1 * (1.8 - heightCm / 100);

// ---------------------------------------------------------------------------
// 8. Target weight at a chosen body fat
// ---------------------------------------------------------------------------

double targetWeightKg(double leanKg, double targetBodyFatPercent) =>
    leanKg / (1 - targetBodyFatPercent / 100);

// ---------------------------------------------------------------------------
// 9. Ape index
// ---------------------------------------------------------------------------

double? apeIndex({double? wingspanCm, double? heightCm}) {
  if (wingspanCm == null || heightCm == null) return null;
  return wingspanCm - heightCm;
}

// ---------------------------------------------------------------------------
// 10. Left/right difference
// ---------------------------------------------------------------------------

double sideDifference(double leftCm, double rightCm) =>
    (leftCm - rightCm).abs();

bool isSideDifferenceFlagged(double leftCm, double rightCm) =>
    sideDifference(leftCm, rightCm) > sideDifferenceFlagCm;

// ---------------------------------------------------------------------------
// Blood pressure safety check
// ---------------------------------------------------------------------------
//
// Uses the same cut-offs as the health screening draft
// (design/onboarding-and-screening.md): 180/110 or above is red, 160/100
// up to 179/109 is amber. These are marked for the owner to confirm.

RiskLevel? bloodPressureRisk({int? systolic, int? diastolic}) {
  if (systolic == null || diastolic == null) return null;
  if (systolic >= 180 || diastolic >= 110) return RiskLevel.high;
  if (systolic >= 160 || diastolic >= 100) return RiskLevel.increased;
  return RiskLevel.healthy;
}
