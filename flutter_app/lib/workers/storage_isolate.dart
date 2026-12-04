import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import '../domain/models/game.dart';

class StorageWorker {
  static const schemaVersion = 2;

  static Future<GameSave> load(String path) => Isolate.run(() {
        final file = File(path);
        final backup = File('$path.bak');
        if (!file.existsSync() && !backup.existsSync()) return GameSave();
        Object? error;
        for (final candidate in [file, backup]) {
          if (!candidate.existsSync()) continue;
          try {
            return _decode(candidate.readAsStringSync());
          } on UnsupportedError {
            rethrow;
          } catch (e) {
            error = e;
          }
        }
        throw FormatException('读取存档失败：$error');
      }, debugName: 'Storage read');

  static Future<void> write(String path, GameSave save) =>
      Isolate.run(() async {
        final file = File(path);
        final backup = File('$path.bak');
        final temporary = File('$path.tmp');
        await file.parent.create(recursive: true);
        await temporary.writeAsString(
            jsonEncode({
              'schemaVersion': schemaVersion,
              'payload': save.toJson(),
            }),
            flush: true);
        if (await file.exists()) {
          try {
            final raw = await file.readAsString();
            _decode(raw);
            final backupTemp = File('$path.bak.tmp');
            await backupTemp.writeAsString(raw, flush: true);
            await backupTemp.rename(backup.path);
          } on FormatException {
            // Keep the last readable backup when the primary snapshot is corrupt.
          } on TypeError {
            // An incomplete snapshot is not a usable backup.
          } on ArgumentError {
            // Invalid data identifiers can make the primary snapshot unreadable.
          }
        }
        await temporary.rename(file.path);
      }, debugName: 'Storage write');

  static GameSave _decode(String raw) {
    final data = jsonDecode(raw) as Json;
    final version = data['schemaVersion'];
    if (version is int && version > schemaVersion) {
      throw UnsupportedError('此存档由较新的版本创建。请用对应版本打开。');
    }
    final payload = switch (version) {
      null || 1 => data['payload'] as Json? ?? data,
      schemaVersion => data['payload'] as Json,
      _ => throw const FormatException('存档版本标记无效。'),
    };
    if (!payload.containsKey('memory') || !payload.containsKey('run')) {
      throw const FormatException('存档缺少必要字段。');
    }
    return GameSave.fromJson(payload);
  }
}
