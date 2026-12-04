import 'dart:isolate';

import '../domain/engine/game_engine.dart';
import '../domain/models/game.dart';

class SchedulerWorker {
  static Future<GameSave> execute(
    GameCatalog catalog,
    GameSave state,
    GameAction action,
    Json args,
    int now,
  ) =>
      Isolate.run(() => GameEngine(catalog, now).apply(state, action, args),
          debugName: 'Scheduler');
}
