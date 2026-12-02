// The 8-week "Heart health" plan.
//
// Copied from Table 3.1 of the owner's MSc study (Akinwande, 2026):
// brisk walking and low-impact aerobics, 3 sessions a week, each session a
// 5-minute warm-up, the conditioning block below and a 5-minute cool-down.
// The written version is docs/programmes/heart-health-8-week.md. Keep the
// two in step; test/heart_plan_test.dart checks the numbers.

import 'heart_rate.dart';

/// Loading phases from the study.
enum PlanPhase { familiarisation, progression, maintenance }

class PlanWeek {
  const PlanWeek({
    required this.week,
    required this.phase,
    required this.lowHrr,
    required this.highHrr,
    required this.minMinutes,
    required this.maxMinutes,
    required this.rpeLow,
    required this.rpeHigh,
  });

  final int week;
  final PlanPhase phase;

  /// Share of heart rate reserve, for example 0.40 for 40%.
  final double lowHrr;
  final double highHrr;

  /// Length of the conditioning block in minutes (warm-up and cool-down
  /// are extra). Week 2 is a range, 25 to 30 minutes.
  final int minMinutes;
  final int maxMinutes;

  /// Target effort on the Borg 6 to 20 scale.
  final int rpeLow;
  final int rpeHigh;

  int get sessions => sessionsPerWeek;

  int get lowPercent => (lowHrr * 100).round();
  int get highPercent => (highHrr * 100).round();

  /// Target heart rate for this week, for one user.
  HeartRateZone zoneFor({required int ageYears, required int restingHr}) => karvonenZone(
    ageYears: ageYears,
    restingHr: restingHr,
    lowFraction: lowHrr,
    highFraction: highHrr,
  );
}

const int sessionsPerWeek = 3;
const int warmUpMinutes = 5;
const int coolDownMinutes = 5;

/// Effort checks are made at these minutes of the conditioning block.
const List<int> checkpointMinutes = [10, 20, 30];

/// Table 3.1, weeks 1 to 8. (Week 0 is the starting blood pressure check.)
const List<PlanWeek> heartHealthPlan = [
  PlanWeek(
    week: 1,
    phase: PlanPhase.familiarisation,
    lowHrr: 0.40,
    highHrr: 0.42,
    minMinutes: 20,
    maxMinutes: 20,
    rpeLow: 11,
    rpeHigh: 11,
  ),
  PlanWeek(
    week: 2,
    phase: PlanPhase.familiarisation,
    lowHrr: 0.42,
    highHrr: 0.45,
    minMinutes: 25,
    maxMinutes: 30,
    rpeLow: 11,
    rpeHigh: 12,
  ),
  PlanWeek(
    week: 3,
    phase: PlanPhase.progression,
    lowHrr: 0.45,
    highHrr: 0.50,
    minMinutes: 30,
    maxMinutes: 30,
    rpeLow: 12,
    rpeHigh: 12,
  ),
  PlanWeek(
    week: 4,
    phase: PlanPhase.progression,
    lowHrr: 0.50,
    highHrr: 0.55,
    minMinutes: 30,
    maxMinutes: 30,
    rpeLow: 12,
    rpeHigh: 13,
  ),
  PlanWeek(
    week: 5,
    phase: PlanPhase.maintenance,
    lowHrr: 0.52,
    highHrr: 0.57,
    minMinutes: 30,
    maxMinutes: 30,
    rpeLow: 13,
    rpeHigh: 13,
  ),
  PlanWeek(
    week: 6,
    phase: PlanPhase.maintenance,
    lowHrr: 0.54,
    highHrr: 0.58,
    minMinutes: 30,
    maxMinutes: 30,
    rpeLow: 13,
    rpeHigh: 13,
  ),
  PlanWeek(
    week: 7,
    phase: PlanPhase.maintenance,
    lowHrr: 0.55,
    highHrr: 0.59,
    minMinutes: 30,
    maxMinutes: 30,
    rpeLow: 13,
    rpeHigh: 14,
  ),
  PlanWeek(
    week: 8,
    phase: PlanPhase.maintenance,
    lowHrr: 0.55,
    highHrr: 0.59,
    minMinutes: 30,
    maxMinutes: 30,
    rpeLow: 13,
    rpeHigh: 14,
  ),
];

/// Total conditioning minutes over the 24 sessions, at the bottom or top of
/// each week's range. Table 3.1 gives 675 to 690 minutes. (The thesis text
/// says 720, which would need 30 minutes in every session, including weeks 1
/// and 2. Flagged for the owner.)
int totalConditioningMinutes({bool top = true}) => heartHealthPlan.fold(
  0,
  (sum, w) => sum + (top ? w.maxMinutes : w.minMinutes) * sessionsPerWeek,
);
