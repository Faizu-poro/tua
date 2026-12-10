import 'dart:math';

enum CyclePhase { menstrual, follicular, ovulatory, luteal }

class CyclePrediction {
  final DateTime earliestNextPeriod;
  final DateTime latestNextPeriod;
  final int averageLengthDays;
  final bool lowConfidence;

  const CyclePrediction({
    required this.earliestNextPeriod,
    required this.latestNextPeriod,
    required this.averageLengthDays,
    required this.lowConfidence,
  });
}

class CyclePredictor {
  static const int defaultCycleLength = 28;

  /// Predicts next period range using up to the last 6 recorded cycle lengths.
  /// Estimates only — never for contraception or medical diagnosis.
  static CyclePrediction predict({
    required DateTime lastPeriodStart,
    required List<int> recentCycleLengths,
  }) {
    final window = recentCycleLengths.length > 6
        ? recentCycleLengths.sublist(recentCycleLengths.length - 6)
        : recentCycleLengths;

    if (window.isEmpty) {
      final est = lastPeriodStart.add(const Duration(days: defaultCycleLength));
      return CyclePrediction(
        earliestNextPeriod: est.subtract(const Duration(days: 2)),
        latestNextPeriod: est.add(const Duration(days: 2)),
        averageLengthDays: defaultCycleLength,
        lowConfidence: true,
      );
    }

    final avg = (window.reduce((a, b) => a + b) / window.length).round();
    final minLen = window.reduce(min);
    final maxLen = window.reduce(max);
    final spread = max(1, ((maxLen - minLen) / 2).ceil());

    final expected = lastPeriodStart.add(Duration(days: avg));
    return CyclePrediction(
      earliestNextPeriod: expected.subtract(Duration(days: spread)),
      latestNextPeriod: expected.add(Duration(days: spread)),
      averageLengthDays: avg,
      lowConfidence: window.length < 3,
    );
  }

  static CyclePhase estimatePhase(
    int cycleDay, {
    int averageLength = defaultCycleLength,
    int periodLength = 5,
  }) {
    if (cycleDay <= periodLength) return CyclePhase.menstrual;
    final ovulationDay = max(10, averageLength - 14);
    if (cycleDay < ovulationDay - 1) return CyclePhase.follicular;
    if (cycleDay <= ovulationDay + 1) return CyclePhase.ovulatory;
    return CyclePhase.luteal;
  }

  /// Whole days from [a] to [b], ignoring time of day and daylight saving.
  static int daysBetween(DateTime a, DateTime b) {
    final ua = DateTime.utc(a.year, a.month, a.day);
    final ub = DateTime.utc(b.year, b.month, b.day);
    return ub.difference(ua).inDays;
  }

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Cycle lengths (days between consecutive period starts). Gaps outside
  /// 15–60 days are skipped, because they usually mean a period was not logged.
  static List<int> cycleLengthsFromStarts(List<DateTime> sortedStarts) {
    final lengths = <int>[];
    for (var i = 1; i < sortedStarts.length; i++) {
      final len = daysBetween(sortedStarts[i - 1], sortedStarts[i]);
      if (len >= 15 && len <= 60) lengths.add(len);
    }
    return lengths;
  }

  /// Builds a forecast from logged period start dates. Returns null when no
  /// period has been logged yet. These are estimates only, never for
  /// contraception or diagnosis.
  static CycleForecast? forecast({
    required List<DateTime> starts,
    DateTime? today,
    int periodLength = 5,
  }) {
    if (starts.isEmpty) return null;
    final now = dateOnly(today ?? DateTime.now());
    final sorted = starts.map(dateOnly).toSet().toList()..sort();
    final lastStart = sorted.last;

    final lengths = cycleLengthsFromStarts(sorted);
    final window =
        lengths.length > 6 ? lengths.sublist(lengths.length - 6) : lengths;

    int avg;
    int spread;
    final bool low;
    if (window.isEmpty) {
      avg = defaultCycleLength;
      spread = 2;
      low = true;
    } else {
      avg = (window.reduce((a, b) => a + b) / window.length).round();
      final minLen = window.reduce(min);
      final maxLen = window.reduce(max);
      spread = max(1, ((maxLen - minLen) / 2).ceil());
      low = window.length < 3;
      if (low) spread = max(spread, 2);
    }

    DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

    final expected = addDays(lastStart, avg);
    final ovulation = addDays(expected, -14);
    final cycleDay = daysBetween(lastStart, now) + 1;

    return CycleForecast(
      lastStart: lastStart,
      averageLength: avg,
      completedCycles: window.length,
      lowConfidence: low,
      expectedNext: expected,
      earliestNext: addDays(expected, -spread),
      latestNext: addDays(expected, spread),
      ovulation: ovulation,
      fertileStart: addDays(ovulation, -5),
      fertileEnd: addDays(ovulation, 1),
      cycleDay: cycleDay,
      daysUntilNext: daysBetween(now, expected),
      phase: estimatePhase(
        cycleDay,
        averageLength: avg,
        periodLength: periodLength,
      ),
      upcomingStarts: [for (var k = 0; k < 3; k++) addDays(lastStart, avg * (k + 1))],
    );
  }
}

class CycleForecast {
  const CycleForecast({
    required this.lastStart,
    required this.averageLength,
    required this.completedCycles,
    required this.lowConfidence,
    required this.expectedNext,
    required this.earliestNext,
    required this.latestNext,
    required this.ovulation,
    required this.fertileStart,
    required this.fertileEnd,
    required this.cycleDay,
    required this.daysUntilNext,
    required this.phase,
    required this.upcomingStarts,
  });

  final DateTime lastStart;
  final int averageLength;

  /// Number of real cycle lengths the average is based on (0 = default 28).
  final int completedCycles;
  final bool lowConfidence;
  final DateTime expectedNext;
  final DateTime earliestNext;
  final DateTime latestNext;

  /// Estimated ovulation (about 14 days before the next period).
  final DateTime ovulation;
  final DateTime fertileStart;
  final DateTime fertileEnd;

  /// Day 1 = first day of the latest logged period.
  final int cycleDay;

  /// Negative when the expected date has already passed (period is late).
  final int daysUntilNext;
  final CyclePhase phase;

  /// Expected start dates of the next three periods.
  final List<DateTime> upcomingStarts;
}
