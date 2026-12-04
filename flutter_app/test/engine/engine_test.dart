import 'package:flutter_test/flutter_test.dart';
import 'package:dku_amcs_os_simulator/domain/engine/ending_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/scheduler.dart';
import 'package:dku_amcs_os_simulator/domain/models/course.dart';

void main() {
  test('FCFS starves tail course while RR distributes evenly', () {
    final courses = [
      CourseProcess(
          id: 'A', code: 'A', name: 'A', credits: 4, burstW: 4, difficulty: 2),
      CourseProcess(
          id: 'B', code: 'B', name: 'B', credits: 4, burstW: 4, difficulty: 2),
      CourseProcess(
          id: 'C', code: 'C', name: 'C', credits: 4, burstW: 4, difficulty: 2),
      CourseProcess(
          id: 'D', code: 'D', name: 'D', credits: 4, burstW: 4, difficulty: 2),
    ];

    final fcfs = CourseScheduler.allocate(
        courses: courses, strategy: SchedulingStrategy.fcfs, totalAp: 8);
    expect(fcfs['A'], 3);
    expect(fcfs['B'], 3);
    expect(fcfs['C'], 2);
    expect(fcfs['D'], 0); // Starvation demonstrated

    final rr = CourseScheduler.allocate(
        courses: courses, strategy: SchedulingStrategy.rr, totalAp: 8);
    expect(rr.values.every((v) => v == 2), isTrue);
  });

  test('Kernel Panic takes highest precedence over Perfect GPA', () {
    final ending = EndingEvaluator.evaluate(
      sanity: 0,
      cumulativeGpa: 4.0,
      avgSleep: 80,
      hasAnyF: false,
      academicWarnings: 0,
      canteenEvents: 0,
      declinedTrack: false,
      seenEventCount: 15,
      hasGraduatedBefore: true,
    );
    expect(ending, EndingType.kernelPanic);
  });
}
