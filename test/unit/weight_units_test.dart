import 'package:flutter_test/flutter_test.dart';
import 'package:forge/core/utils/weight_units.dart';
import 'package:forge/shared/models/enums.dart';

void main() {
  test('converts with the exact pound definition', () {
    expect(convertWeight(100, WeightUnit.kg, WeightUnit.lb),
        closeTo(220.462, 0.001));
    expect(convertWeight(45, WeightUnit.lb, WeightUnit.kg),
        closeTo(20.412, 0.001));
    expect(convertWeight(60, WeightUnit.kg, WeightUnit.kg), 60);
  });

  test('rounds converted loads to what a gym can set up', () {
    expect(convertToLoadable(60, WeightUnit.kg, WeightUnit.lb), 132.5);
    expect(convertToLoadable(135, WeightUnit.lb, WeightUnit.kg), 61.0);
    expect(convertToLoadable(225, WeightUnit.lb, WeightUnit.kg), 102.0);
  });
}
