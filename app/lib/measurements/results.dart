// Builds the list of results shown after a session is saved.
//
// The ORDER matters and follows docs/assessment/indicators.md, "Display
// rules": waist and waist-to-height come first, BMI is never shown on its
// own and always sits after the waist and body fat figures.
//
// This file only works out numbers and picks translation keys. The results
// screen turns them into text in the user's language.

import '../heart/blood_pressure.dart';
import 'field_def.dart';
import 'indicators.dart';
import 'session.dart';

class SideFlag {
  const SideFlag(this.fieldId, this.differenceCm);
  final String fieldId;
  final double differenceCm;
}

class MeasurementResults {
  MeasurementResults({
    this.waistCm,
    this.waistRiskLevel,
    this.whtr,
    this.whtrRisk,
    this.whr,
    this.whrRisk,
    this.bodyFatPercent,
    this.bodyFatIsEstimate = false,
    this.fatKg,
    this.leanKg,
    this.ffmi,
    this.ffmiNorm,
    this.bmi,
    this.bmiCategory,
    this.bmiRisk,
    this.systolic,
    this.diastolic,
    this.bpLevel,
    this.sideFlags = const [],
    this.sidesChecked = 0,
    this.apeIndexCm,
  });

  final double? waistCm;
  final RiskLevel? waistRiskLevel;
  final double? whtr;
  final RiskLevel? whtrRisk;
  final double? whr;
  final RiskLevel? whrRisk;

  final double? bodyFatPercent;

  /// True when body fat came from the tape-only US Navy formula. The screen
  /// must then label it as an estimate.
  final bool bodyFatIsEstimate;
  final double? fatKg;
  final double? leanKg;
  final double? ffmi;
  final double? ffmiNorm;

  final double? bmi;
  final String? bmiCategory;
  final RiskLevel? bmiRisk;

  final int? systolic;
  final int? diastolic;
  final BpLevel? bpLevel;

  final List<SideFlag> sideFlags;

  /// How many left/right sites had both sides measured.
  final int sidesChecked;
  final double? apeIndexCm;
}

MeasurementResults buildResults(MeasurementSession s, List<FieldDef> fields) {
  final height = s.value('height');
  final weight = s.value('weight');
  final waist = s.value('waist');
  final hip = s.value('hip');
  final neck = s.value('neck');

  // 1-2. Waist and waist-to-height (shown first).
  final whtrValue = waistToHeight(waistCm: waist, heightCm: height);

  // 4. Waist-to-hip.
  final whrValue = waistToHip(waistCm: waist, hipCm: hip);

  // 5-6. Body fat: callipers win over the tape estimate when both exist.
  double? bf;
  var isEstimate = false;
  final sites = skinfoldSitesFor(s.sex);
  final folds = sites.map(s.value).toList();
  if (folds.every((v) => v != null)) {
    bf = skinfoldBodyFat(
      sex: s.sex,
      sumMm: folds.fold<double>(0, (a, b) => a + b!),
      ageYears: s.ageYears,
    );
  }
  if (bf == null) {
    bf = navyBodyFat(
      sex: s.sex,
      heightCm: height,
      neckCm: neck,
      waistCm: waist,
      hipCm: hip,
    );
    isEstimate = bf != null;
  }
  // Ignore impossible values caused by a typing mistake.
  if (bf != null && (bf < 2 || bf > 70)) {
    bf = null;
    isEstimate = false;
  }

  // 7. Fat mass, lean mass and FFMI.
  double? fat, lean, ffmiValue, ffmiNormValue;
  if (bf != null && weight != null) {
    fat = fatMassKg(weight, bf);
    lean = leanMassKg(weight, bf);
    if (height != null) {
      ffmiValue = ffmi(lean, height);
      ffmiNormValue = ffmiNormalised(lean, height);
    }
  }

  // 1. BMI.
  final bmiValue = bmi(weightKg: weight, heightCm: height);

  // Blood pressure: stored as the average of readings 2 and 3.
  final sys = s.value('bp_systolic')?.round();
  final dia = s.value('bp_diastolic')?.round();

  // 10. Left/right differences, in protocol order.
  final flags = <SideFlag>[];
  var checked = 0;
  for (final f in fields.where((f) => f.sides == Sides.leftRight)) {
    final l = s.value('${f.id}.left');
    final r = s.value('${f.id}.right');
    if (l == null || r == null) continue;
    checked++;
    if (isSideDifferenceFlagged(l, r)) {
      flags.add(SideFlag(f.id, sideDifference(l, r)));
    }
  }

  return MeasurementResults(
    waistCm: waist,
    waistRiskLevel: waist == null ? null : waistRisk(waist, s.sex),
    whtr: whtrValue,
    whtrRisk: whtrValue == null ? null : waistToHeightRisk(whtrValue),
    whr: whrValue,
    whrRisk: whrValue == null ? null : waistToHipRisk(whrValue, s.sex),
    bodyFatPercent: bf,
    bodyFatIsEstimate: isEstimate,
    fatKg: fat,
    leanKg: lean,
    ffmi: ffmiValue,
    ffmiNorm: ffmiNormValue,
    bmi: bmiValue,
    bmiCategory: bmiValue == null ? null : bmiCategory(bmiValue),
    bmiRisk: bmiValue == null ? null : bmiRisk(bmiValue),
    systolic: sys,
    diastolic: dia,
    bpLevel: (sys == null || dia == null) ? null : bpLevel(sys, dia),
    sideFlags: flags,
    sidesChecked: checked,
    apeIndexCm: apeIndex(wingspanCm: s.value('wingspan'), heightCm: height),
  );
}
