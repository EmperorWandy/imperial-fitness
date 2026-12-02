// Rules for turning the readings a user types into one final value.
//
// From docs/assessment/measurement-protocol.md, section 1, step 5:
//   "Take each reading twice. If the two differ by more than 0.5 in (1 cm),
//    take a third and use the average of the closest two."
// Skinfolds (section 6): "Take 2 readings per site and record the average."

/// Tape readings further apart than this need a third reading.
const double tapeRetakeLimitCm = 1.0;

/// True when two tape readings are too far apart and a third is needed.
bool needsThirdReading(double first, double second) =>
    (first - second).abs() > tapeRetakeLimitCm;

/// Final value from up to three readings.
///
/// * one reading: that reading
/// * two readings: their average
/// * three readings: the average of the two closest together
double? finalValue(List<double> readings) {
  if (readings.isEmpty) return null;
  if (readings.length == 1) return readings.first;
  if (readings.length == 2) return (readings[0] + readings[1]) / 2;

  final a = readings[0], b = readings[1], c = readings[2];
  final pairs = [
    [a, b],
    [a, c],
    [b, c],
  ];
  pairs.sort((p, q) => (p[0] - p[1]).abs().compareTo((q[0] - q[1]).abs()));
  final closest = pairs.first;
  return (closest[0] + closest[1]) / 2;
}

/// Converts what the user typed into the storage unit (cm for lengths).
double toStorage(double typed, {required bool isLength, required bool inches}) =>
    isLength && inches ? typed * 2.54 : typed;

/// Converts a stored value into the unit the user chose to see.
double toDisplay(double stored, {required bool isLength, required bool inches}) =>
    isLength && inches ? stored / 2.54 : stored;
