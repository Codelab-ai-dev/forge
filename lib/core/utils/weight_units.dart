import '../../shared/models/enums.dart';

/// Exact international definition of the avoirdupois pound.
const kgPerLb = 0.45359237;

double convertWeight(double value, WeightUnit from, WeightUnit to) {
  if (from == to) return value;
  return from == WeightUnit.kg ? value / kgPerLb : value * kgPerLb;
}

/// Smallest load change usually available in a gym: 2.5 lb plates, 0.5 kg
/// for converted loads (fine enough for dumbbells and micro plates).
double loadableIncrement(WeightUnit unit) => unit == WeightUnit.lb ? 2.5 : 0.5;

/// Converts and rounds to a load that can actually be set up.
double convertToLoadable(double value, WeightUnit from, WeightUnit to) {
  final step = loadableIncrement(to);
  return (convertWeight(value, from, to) / step).round() * step;
}
