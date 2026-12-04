import 'dart:io';
import 'dart:math';

import 'package:dku_amcs_os_simulator/domain/engine/ending_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/scheduler.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';

void main(List<String> args) {
  final index = args.indexOf('--runs');
  final runs = index < 0 ? 1000 : int.parse(args[index + 1]);
  if (runs < 1) throw ArgumentError('The run count must be positive.');

  final catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync());
  final engine = GameEngine(catalog, 1796256000000);
  final endings = {for (final type in EndingType.values) type: 0};
  final seen = <int>{};
  final complete = {for (final track in Track.values) track: 0};

  for (var i = 0; i < runs; i++) {
    final track = Track.values[i % Track.values.length];
    final rng = Random(i);
    final save = GameSave();
    engine.apply(save, GameAction.start,
        {'difficulty': 'normal', 'target': 3.5, 'bonuses': [], 'seed': i});
    final run = save.run!;
    while (run.phase != GamePhase.ending) {
      switch (run.phase) {
        case GamePhase.registration:
          engine.apply(save, GameAction.register, {
            'requiredChoice': run.plan.choice.firstOrNull,
            'electives': run.offered.take(run.electiveSlots).toList(),
          });
        case GamePhase.planner:
          final strategy = i % 3 == 0
              ? SchedulingStrategy.rr
              : SchedulingStrategy.values[rng.nextInt(4)];
          engine.apply(save, GameAction.strategy, {'strategy': strategy.name});
          engine.apply(save, GameAction.fastForward);
        case GamePhase.summary:
          engine.apply(save, GameAction.next);
        case GamePhase.track:
          engine.apply(save, GameAction.chooseTrack, {'track': track.name});
        default:
          throw StateError(
              'Fast-forward left an unresolved game phase: ${run.phase}');
      }
    }
    if (run.rounds == 32) complete[track] = complete[track]! + 1;
    endings[run.ending!] = endings[run.ending!]! + 1;
    seen.addAll(save.seen);
  }
  stdout.writeln(
      '$runs complete simulation runs. 32-turn completions: $complete');
  stdout.writeln('Events reached: ${seen.length}/${catalog.events.length}');
  stdout.writeln('Ending counts: $endings');
}
