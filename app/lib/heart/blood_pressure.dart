// Blood pressure rules: how a reading is taken, how the final value is
// worked out, and what each level means.
//
// Every number here comes from docs/assessment/blood-pressure.md, which
// gives the source for each rule (see docs/evidence/sources.md). If you
// change a number in that document, change it here too and run
// test/blood_pressure_test.dart.
//
// The method copies the owner's MSc study (Akinwande, 2026, Chapter 3):
// sit quietly for 5 minutes, take 3 readings 1 minute apart, and record the
// average of the 2nd and 3rd. The first reading is thrown away because it is
// often higher while the body settles.

import '../measurements/indicators.dart' show RiskLevel;

/// How many readings make one blood pressure check.
const int readingsPerCheck = 3;

/// "See a doctor" line: 140/90 or more on two different days.
const int doctorSystolic = 140;
const int doctorDiastolic = 90;

/// Two high checks count as "sustained" only if they are on different days
/// and no more than this many days apart. (Guess for the owner to confirm:
/// the study used two screening days close together.)
const int sustainedWindowDays = 28;

/// One reading from the monitor. Pulse is optional because not every
/// monitor shows it.
class BpReading {
  const BpReading(this.systolic, this.diastolic, [this.pulse]);
  final int systolic;
  final int diastolic;
  final int? pulse;

  Map<String, dynamic> toJson() => {
    'sys': systolic,
    'dia': diastolic,
    if (pulse != null) 'pulse': pulse,
  };

  factory BpReading.fromJson(Map<String, dynamic> j) => BpReading(
    (j['sys'] as num).toInt(),
    (j['dia'] as num).toInt(),
    (j['pulse'] as num?)?.toInt(),
  );
}

/// Average of the 2nd and 3rd values. Needs exactly three values.
double meanOfLastTwo(List<num> values) {
  if (values.length != readingsPerCheck) {
    throw ArgumentError('A blood pressure check needs exactly 3 readings.');
  }
  return (values[1] + values[2]) / 2;
}

/// Mean arterial pressure: DBP + one third of (SBP - DBP).
/// This is the formula on the thesis data forms (Appendices E and F).
double meanArterialPressure(double systolic, double diastolic) =>
    diastolic + (systolic - diastolic) / 3;

/// The five levels the app uses.
///
/// * normal: below 120 and below 80
/// * raised: 120 to 139 or 80 to 89 (the "pre-hypertension" band in the
///   study, from JNC 7)
/// * high: 140 to 159 or 90 to 99 (see a doctor if it stays this high)
/// * veryHigh: 160 to 179 or 100 to 109
/// * severe: 180 or more, or 110 or more (doctor before any exercise)
///
/// The higher of the two numbers decides the level.
enum BpLevel { normal, raised, high, veryHigh, severe }

BpLevel bpLevel(num systolic, num diastolic) {
  if (systolic >= 180 || diastolic >= 110) return BpLevel.severe;
  if (systolic >= 160 || diastolic >= 100) return BpLevel.veryHigh;
  if (systolic >= doctorSystolic || diastolic >= doctorDiastolic) return BpLevel.high;
  if (systolic >= 120 || diastolic >= 80) return BpLevel.raised;
  return BpLevel.normal;
}

/// Colour for each level, using the app's traffic light.
RiskLevel bpRiskColourLevel(BpLevel level) {
  switch (level) {
    case BpLevel.normal:
      return RiskLevel.healthy;
    case BpLevel.raised:
      return RiskLevel.increased;
    case BpLevel.high:
    case BpLevel.veryHigh:
    case BpLevel.severe:
      return RiskLevel.high;
  }
}

/// True when a reading is at or above the "see a doctor" line.
bool atOrAboveDoctorLine(num systolic, num diastolic) =>
    systolic >= doctorSystolic || diastolic >= doctorDiastolic;

/// One full check: three readings and the time they were taken.
class BpCheck {
  BpCheck({this.id, required this.measuredAt, required this.readings}) {
    if (readings.length != readingsPerCheck) {
      throw ArgumentError('A blood pressure check needs exactly 3 readings.');
    }
  }

  int? id;
  final DateTime measuredAt;
  final List<BpReading> readings;

  double get systolic => meanOfLastTwo(readings.map((r) => r.systolic).toList());
  double get diastolic => meanOfLastTwo(readings.map((r) => r.diastolic).toList());

  /// Pulse from readings 2 and 3, or null if either is missing.
  double? get pulse {
    final p = readings.map((r) => r.pulse).toList();
    if (p[1] == null || p[2] == null) return null;
    return (p[1]! + p[2]!) / 2;
  }

  double get map => meanArterialPressure(systolic, diastolic);
  BpLevel get level => bpLevel(systolic, diastolic);
  bool get isAtOrAboveDoctorLine => atOrAboveDoctorLine(systolic, diastolic);

  /// Rounded "128/82" text for the screen.
  String get display => '${systolic.round()}/${diastolic.round()}';

  Map<String, dynamic> toJson() => {
    'measured_at': measuredAt.toIso8601String(),
    'readings': readings.map((r) => r.toJson()).toList(),
  };

  factory BpCheck.fromJson(Map<String, dynamic> j, {int? id}) => BpCheck(
    id: id,
    measuredAt: DateTime.parse(j['measured_at'] as String),
    readings: (j['readings'] as List<dynamic>)
        .map((r) => BpReading.fromJson(r as Map<String, dynamic>))
        .toList(),
  );
}

/// What the app should tell the user after a check.
enum DoctorAdvice {
  /// Below 140/90: no doctor message.
  none,

  /// 140/90 to 159/99 for the first time: check again on another day.
  recheck,

  /// 140/90 or more on two different days: see a doctor.
  seeDoctor,

  /// 160/100 or more: see a doctor soon, light activity only until then.
  seeDoctorSoon,

  /// 180/110 or more: no exercise until a doctor says it is safe.
  doctorBeforeExercise,
}

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Decides the doctor message for [current], using earlier checks.
///
/// "Sustained" follows the study's screening rule: 140/90 or more on two
/// separate days. Only the latest earlier check on a different day, taken
/// within [sustainedWindowDays], is used.
DoctorAdvice doctorAdvice(BpCheck current, List<BpCheck> earlier) {
  switch (current.level) {
    case BpLevel.severe:
      return DoctorAdvice.doctorBeforeExercise;
    case BpLevel.veryHigh:
      return DoctorAdvice.seeDoctorSoon;
    case BpLevel.normal:
    case BpLevel.raised:
      return DoctorAdvice.none;
    case BpLevel.high:
      break;
  }
  final others =
      earlier
          .where(
            (c) =>
                !_sameDay(c.measuredAt, current.measuredAt) &&
                c.measuredAt.isBefore(current.measuredAt) &&
                current.measuredAt.difference(c.measuredAt).inDays <= sustainedWindowDays,
          )
          .toList()
        ..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
  if (others.isNotEmpty && others.first.isAtOrAboveDoctorLine) {
    return DoctorAdvice.seeDoctor;
  }
  return DoctorAdvice.recheck;
}
