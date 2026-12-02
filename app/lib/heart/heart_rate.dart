// Heart rate formulas used by the Heart health plan.
//
// * Maximum heart rate: Tanaka equation, 206.9 - (0.67 x age).
// * Target heart rate: Karvonen (heart rate reserve) method,
//   resting HR + (% x (max HR - resting HR)).
//
// Both are the formulas used in the owner's MSc study (Akinwande, 2026,
// Chapter 3 and Appendix E). Sources are listed in docs/evidence/sources.md.

/// Estimated maximum heart rate in beats per minute.
double tanakaMaxHeartRate(int ageYears) => 206.9 - 0.67 * ageYears;

/// Heart rate reserve: the gap between maximum and resting heart rate.
double heartRateReserve({required int ageYears, required int restingHr}) =>
    tanakaMaxHeartRate(ageYears) - restingHr;

/// Target heart rate for a share of heart rate reserve.
/// [fraction] is 0.40 for 40%, and so on.
double karvonenTarget({required int ageYears, required int restingHr, required double fraction}) =>
    restingHr + fraction * heartRateReserve(ageYears: ageYears, restingHr: restingHr);

/// A low and high target heart rate, rounded to whole beats.
class HeartRateZone {
  const HeartRateZone(this.low, this.high);
  final int low;
  final int high;

  @override
  String toString() => '$low to $high';
}

HeartRateZone karvonenZone({
  required int ageYears,
  required int restingHr,
  required double lowFraction,
  required double highFraction,
}) => HeartRateZone(
  karvonenTarget(ageYears: ageYears, restingHr: restingHr, fraction: lowFraction).round(),
  karvonenTarget(ageYears: ageYears, restingHr: restingHr, fraction: highFraction).round(),
);

/// Resting heart rate the formula will accept. Outside this range the
/// number is probably a typing mistake, so no zone is shown.
bool isUsableRestingHr(int bpm) => bpm >= 35 && bpm <= 110;
