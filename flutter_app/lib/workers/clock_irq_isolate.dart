import 'dart:async';
import 'dart:isolate';

class ClockIrqIsolate {
  Isolate? _isolate;
  ReceivePort? _port;

  Future<void> start(void Function(int now) onTick) async {
    stop();
    final port = ReceivePort();
    _port = port;
    port.listen((message) => onTick(message as int));
    try {
      final isolate = await Isolate.spawn(_clockLoop, port.sendPort,
          debugName: 'Clock IRQ');
      if (_port == port) {
        _isolate = isolate;
      } else {
        isolate.kill(priority: Isolate.immediate);
      }
    } catch (_) {
      if (_port == port) stop();
      rethrow;
    }
  }

  static void _clockLoop(SendPort port) {
    Timer.periodic(const Duration(seconds: 1), (_) {
      port.send(DateTime.now().millisecondsSinceEpoch);
    });
  }

  void stop() {
    _port?.close();
    _port = null;
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
  }
}
