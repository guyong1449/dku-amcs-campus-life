import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';

void main() {
  for (final goal in ['open', 'research']) {
    test('Freshman enrollment through a packed midterm on the $goal route', () {
      final catalog = GameCatalog(
          File('assets/curriculum.json').readAsStringSync(),
          File('assets/events.json').readAsStringSync());
      final engine = GameEngine(catalog, 7);
      var save = GameSave();
      void act(String action, [Json args = const {}]) {
        save =
            engine.apply(save, GameAction.campus, {'action': action, ...args});
      }

      act('start', {'seed': 7, 'studentName': 'Lin', 'goal': goal});
      var settledPeak = false;
      for (var step = 0; step < 42 && !settledPeak; step++) {
        final r = save.campus!;
        switch (r.phase) {
          case CampusPhase.enroll:
            final offer = campusOffer(r);
            final main = offer.choices
                .firstWhere((c) => c != CampusEngine.fullSection(r, offer));
            act('enroll', {'main': main, 'pe': true, 'grading': 'balanced'});
            break;
          case CampusPhase.plan:
            final peak = campusPeak(r);
            final before = r.sanity;
            final tasks = CampusEngine.tasks(r);
            final picks = <String, int>{};
            const priority = [
              'visit',
              'contact',
              'referral',
              'pitch',
              'pilot',
              'compare',
              'share',
              'labUpdate'
            ];
            int rank(String id) =>
                priority.contains(id) ? priority.indexOf(id) : 100;
            final research = tasks.where((t) => t.metric == 'research').toList()
              ..sort((a, b) => rank(a.id).compareTo(rank(b.id)));
            for (final t in [
              if (research.isNotEmpty) research.first,
              if (peak || r.week == 0 || research.isEmpty)
                ...tasks.where((t) => t.course != null).take(1)
            ]) {
              if (CampusEngine.fitSelections(r, {...picks, t.id: t.ap}) !=
                  null) {
                picks[t.id] = t.ap;
              }
            }
            if (picks.containsKey('visit') && r.researchTopic == null) {
              act('researchSetup',
                  {'topic': '比较两种自习室预约方式', 'course': r.courses.first});
            }
            var plan = CampusEngine.fitSelections(r, picks)!;
            var forecast = CampusEngine.outcome(r, tasks, plan.schedule);
            var change = CampusEngine.metricChanges(r, forecast);
            final initial = change['sanity'];
            act('run', {'draft': plan.draft, 'strategy': r.strategy.name});
            if (r.phase == CampusPhase.message) {
              final work = CampusEngine.tasks(r, includeMessage: true);
              plan = CampusEngine.fitSelections(r, picks)!;
              forecast = CampusEngine.outcome(r, work, plan.schedule);
              change = CampusEngine.metricChanges(r, forecast);
              act('reply', {'draft': plan.draft, 'reply': 'skip'});
            }
            expect(r.phase, CampusPhase.receipt);
            expect(r.ledger, forecast);
            expect(r.lastMetricChange, change);
            final raw = forecast.where((row) => row.$2 == 'sanity').fold<int>(
                0,
                (sum, row) =>
                    sum +
                    (row.$1.startsWith('homework:') ? row.$3 : 2 * row.$3));
            expect(initial, change['sanity']);
            expect(r.sanity, (before + raw).clamp(0, 100));
            expect(r.sanity, before + change['sanity']!);
            if (peak) {
              expect(picks.keys.any((k) => research.any((t) => t.id == k)),
                  isTrue);
              expect(picks.keys.any((k) => k.startsWith('course:')), isTrue);
              expect(raw, lessThan(-6));
              expect(r.sanity, before + raw);
              settledPeak = true;
            } else {
              act('next', {'quick': true});
            }
            break;
          case CampusPhase.track:
            act('track', {'track': 'cs'});
            break;
          case CampusPhase.summer:
            act('summer', {'path': 'personal'});
            break;
          default:
            fail('Unexpected phase');
        }
      }
      expect(settledPeak, isTrue);
    });
  }
}
