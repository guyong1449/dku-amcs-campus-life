import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/ui/widgets/campus_event_scene.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('music, contact and dinner use the same person across a save reload',
      () {
    final run = CampusRun.fresh(1252)..week = 1;
    final concert = campusRouteTasks['clubMusical']!;
    final who = campusActivityPeer(run, concert.id)!;
    final look = campusPersonStyle(run, 'peer:$who');
    expect(campusSceneNpc(run, concert), look);
    final loaded = CampusRun.fromJson(run.toJson());
    final dinner =
        CampusTask('peerMeal:12:$who:goobne', ('', ''), ('', ''), 'life', 1, 1);
    expect(campusSceneNpc(loaded, dinner), look);
  });

  test('each class uses the assigned professor including a secondary course',
      () {
    final run = CampusRun.fresh(1252)..courses = ['CS101', 'WOC201', 'CS208'];
    final spaces = <CampusSetting>{};
    for (final course in run.courses) {
      final task = CampusTask(
          'classroom:$course', ('', ''), ('', ''), 'academic', 0, 0,
          course: course);
      final name = run.instructor(course).$2;
      expect(
          campusSceneNpc(run, task), campusPersonStyle(run, 'professor:$name'));
      spaces.add(eventSetting(task));
    }
    expect(spaces, {
      CampusSetting.tieredHall,
      CampusSetting.seminarRoom,
      CampusSetting.lecture
    });
  });

  test('each environment has an event and glasses are a minority for faculty',
      () {
    final spaces = campusActivityIndex().map((e) => eventSetting(e.$2)).toSet();
    expect(spaces, CampusSetting.values.toSet());
    expect(spaces.length, greaterThanOrEqualTo(50));
    final looks = [
      for (var code = 0; code < 184320; code += 7) CampusNpcStyle(code, true)
    ];
    final rate = looks.where((style) => style.glasses).length / looks.length;
    expect(rate, closeTo(.25, .002));
    expect(looks.map((s) => s.bag).toSet(), {0, 1, 2});
    expect(looks.map((s) => s.trousers).toSet().length, 6);
  });
}
