import 'package:flutter_test/flutter_test.dart';
import 'package:tua/core/crisis_detector.dart';
import 'package:tua/core/cycle_predictor.dart';

void main() {
  group('CrisisDetector', () {
    test('flags direct self-harm phrases', () {
      final res = CrisisDetector.inspect('I want to hurt myself tonight');
      expect(res.triggered, isTrue);
      expect(res.matchedCategory, 'direct');
    });

    test('flags indirect crisis phrases', () {
      final res = CrisisDetector.inspect("I can't do this anymore");
      expect(res.triggered, isTrue);
      expect(res.matchedCategory, 'indirect');
    });

    test('does not flag ordinary heavy feelings', () {
      final res = CrisisDetector.inspect('I feel tired and stressed about work');
      expect(res.triggered, isFalse);
    });
  });

  group('CyclePredictor', () {
    test('uses rolling last 6 cycles and computes range', () {
      final prediction = CyclePredictor.predict(
        lastPeriodStart: DateTime(2026, 11, 17),
        recentCycleLengths: [25, 28, 29, 27, 28, 30, 28],
      );
      expect(prediction.averageLengthDays, 28);
      expect(prediction.lowConfidence, isFalse);
      expect(
        prediction.earliestNextPeriod.isBefore(prediction.latestNextPeriod),
        isTrue,
      );
    });

    test('marks lowConfidence when fewer than 3 cycles logged', () {
      final prediction = CyclePredictor.predict(
        lastPeriodStart: DateTime(2026, 11, 17),
        recentCycleLengths: [28],
      );
      expect(prediction.lowConfidence, isTrue);
    });
  });

  group('CyclePredictor.forecast', () {
    test('returns null when nothing is logged', () {
      expect(CyclePredictor.forecast(starts: []), isNull);
    });

    test('uses a typical 28-day cycle with a single logged period', () {
      final f = CyclePredictor.forecast(
        starts: [DateTime(2026, 11, 1)],
        today: DateTime(2026, 11, 10),
      )!;
      expect(f.averageLength, 28);
      expect(f.lowConfidence, isTrue);
      expect(f.expectedNext, DateTime(2026, 11, 29));
      expect(f.ovulation, DateTime(2026, 11, 15));
      expect(f.cycleDay, 10);
      expect(f.daysUntilNext, 19);
    });

    test('averages real cycle lengths and flags a late period', () {
      final f = CyclePredictor.forecast(
        starts: [
          DateTime(2026, 8, 1),
          DateTime(2026, 8, 31), // 30 days
          DateTime(2026, 9, 29), // 29 days
          DateTime(2026, 10, 28), // 29 days
        ],
        today: DateTime(2026, 12, 1),
      )!;
      expect(f.averageLength, 29);
      expect(f.completedCycles, 3);
      expect(f.lowConfidence, isFalse);
      expect(f.expectedNext, DateTime(2026, 11, 26));
      expect(f.daysUntilNext, lessThan(0));
    });
  });
}
