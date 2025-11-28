// test/cycle_calculations_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:femcare/utils/cycle_calculations.dart';
import 'package:femcare/models/cycle_model.dart';

void main() {
  group('Tests des calculs de cycle', () {
    test('Test basique - création CycleModel', () {
      final cycle = CycleModel(
        startDate: DateTime(2024, 1, 1),
        endDate: DateTime(2024, 1, 5),
      );

      expect(cycle.calculatedLength, 5);
    });

    test('Test basique - calcul longueur moyenne', () {
      final cycles = [
        CycleModel(startDate: DateTime(2024, 1, 1), endDate: DateTime(2024, 1, 5)),
        CycleModel(startDate: DateTime(2024, 1, 29), endDate: DateTime(2024, 2, 4)),
      ];

      final average = CycleCalculations.calculateAverageCycleLength(cycles);
      expect(average, 28.0);
    });
  });
}