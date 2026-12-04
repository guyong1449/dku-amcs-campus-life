enum EndingType {
  kernelPanic,
  runaway,
  perfectGpa,
  happyFish,
  canteenKing,
  hiddenScheduler,
  normalGraduation,
}

class EndingEvaluator {
  /// Strictly follows Dev Spec §2.6 precedence:
  /// Kernel Panic > Runaway > Perfect GPA > Happy Fish > Canteen King > Default.
  static EndingType evaluate({
    required int sanity,
    required double cumulativeGpa,
    required double avgSleep,
    required bool hasAnyF,
    required int academicWarnings,
    required int canteenEvents,
    required bool declinedTrack,
    required int seenEventCount,
    required bool hasGraduatedBefore,
  }) {
    if (sanity <= 0) return EndingType.kernelPanic;
    if (declinedTrack || academicWarnings >= 3 || cumulativeGpa < 1.5) {
      return EndingType.runaway;
    }
    if (seenEventCount >= 15 && hasGraduatedBefore) {
      return EndingType.hiddenScheduler;
    }
    if (cumulativeGpa >= 3.8 && sanity > 0) return EndingType.perfectGpa;
    if (cumulativeGpa >= 2.0 &&
        cumulativeGpa <= 3.0 &&
        avgSleep >= 70 &&
        !hasAnyF) {
      return EndingType.happyFish;
    }
    if (canteenEvents >= 4) return EndingType.canteenKing;
    return EndingType.normalGraduation;
  }

  static int computeMemoryPoints(double cumulativeGpa, EndingType ending) {
    final bonus = (ending == EndingType.perfectGpa ||
            ending == EndingType.hiddenScheduler)
        ? 10
        : (ending == EndingType.happyFish ? 6 : 2);
    return 10 + (cumulativeGpa * 5).floor() + bonus;
  }
}
