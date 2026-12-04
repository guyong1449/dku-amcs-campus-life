import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../language.dart';

class CampusSeatSprint extends StatefulWidget {
  const CampusSeatSprint({super.key, required this.courses, this.crowded});
  final List<(String, String)> courses;
  final String? crowded;

  @override
  State<CampusSeatSprint> createState() => _CampusSeatSprintState();
}

class _CampusSeatSprintState extends State<CampusSeatSprint> {
  Timer? _timer;
  int _beat = 0;
  bool _started = false;
  String? _priority;
  final _captures = <String, int>{};

  void _start() {
    _timer?.cancel();
    setState(() {
      _captures.clear();
      _beat = 0;
      _started = true;
    });
    _claimPriority();
    if (_ended) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _beat++;
        _claimPriority();
      });
      if (_ended) timer.cancel();
    });
  }

  void _claimPriority() {
    final index = widget.courses.indexWhere((course) => course.$1 == _priority);
    if (index >= 0 &&
        campusSeatOpen(index, _beat, crowded: _priority == widget.crowded)) {
      _captures.putIfAbsent(_priority!, () => _beat);
    }
  }

  int? _nextOpening(int index, bool hot) {
    for (var next = _beat + 1; next < campusSeatSeconds; next++) {
      if (campusSeatOpen(index, next, crowded: hot)) return next - _beat;
    }
    return null;
  }

  bool get _ended =>
      _beat >= campusSeatSeconds || _captures.length == widget.courses.length;

  void _catch(String id, int index) {
    if (!_started ||
        _ended ||
        _captures.containsKey(id) ||
        !campusSeatOpen(index, _beat, crowded: widget.crowded == id)) {
      return;
    }
    setState(() => _captures[id] = _beat);
    if (_ended) _timer?.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        scrollable: true,
        title: Text(context.choose('Course seat rush', '限时抢课')),
        content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                  !_started
                      ? context.choose(
                          'You have 9 seconds. Queue for one course to claim its first opening automatically. Tap other courses as seats appear.',
                          '你有 9 秒。可以先排一门优先课，放位时自动拿下；倒计时中自己点抢其他课程。')
                      : _ended
                          ? context.choose('Seats secured: ${_captures.length}',
                              '本轮抢到 ${_captures.length} 门')
                          : context.choose(
                              '${campusSeatSeconds - _beat}s left · ${_captures.length} secured',
                              '剩 ${campusSeatSeconds - _beat} 秒 · 已抢 ${_captures.length} 门'),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              if (!_started)
                Wrap(spacing: 6, children: [
                  for (final course in widget.courses)
                    ChoiceChip(
                        key: ValueKey('seat-priority-${course.$1}'),
                        label: Text(context.choose(
                            'Queue: ${course.$2}', '优先排 ${course.$2}')),
                        selected: _priority == course.$1,
                        onSelected: (selected) => setState(
                            () => _priority = selected ? course.$1 : null)),
                ]),
              if (_started && !_ended) ...[
                const SizedBox(height: 8),
                LinearProgressIndicator(value: 1 - _beat / campusSeatSeconds),
              ],
              for (final (index, course) in widget.courses.indexed)
                Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Builder(builder: (context) {
                      final caught = _captures.containsKey(course.$1);
                      final hot = widget.crowded == course.$1;
                      final open = _started &&
                          !_ended &&
                          !caught &&
                          campusSeatOpen(index, _beat, crowded: hot);
                      final next = _nextOpening(index, hot);
                      final status = caught
                          ? context.choose('Secured', '已抢到')
                          : open
                              ? context.choose('Open!', '有位，抢！')
                              : _ended
                                  ? context.choose('Missed', '未抢到')
                                  : !_started
                                      ? (hot
                                          ? context.choose('Popular', '热门')
                                          : context.choose('Ready', '就绪'))
                                      : next == null
                                          ? context.choose('Closed', '本轮已满')
                                          : context.choose('Opens in ${next}s',
                                              '$next 秒后放位');
                      return FilledButton.tonalIcon(
                        key: ValueKey('seat-grab-${course.$1}'),
                        style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            backgroundColor: const Color(0xff176b50),
                            foregroundColor: Colors.white,
                            disabledForegroundColor: caught ? const Color(0xff28583f) : null,
                            disabledBackgroundColor:
                                caught ? const Color(0xffc9eeda) : null),
                        onPressed: open ? () => _catch(course.$1, index) : null,
                        icon: Icon(caught
                            ? Icons.check_circle
                            : open
                                ? Icons.touch_app
                                : Icons.event_seat_outlined),
                        label: Text(_started && !caught && !_ended && _priority == course.$1
                            ? context.choose('${course.$2} · Queued · $status', '${course.$2} · 优先排队 · $status')
                            : '${course.$2} · $status'),
                      );
                    })),
            ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.choose('Back', '返回'))),
          if (!_started || _ended && _captures.isEmpty)
            FilledButton(
                key: const ValueKey('seat-start'),
                onPressed: _start,
                child: Text(!_started
                    ? context.choose('Start countdown', '开始倒计时')
                    : context.choose('Try again', '再抢一次'))),
          if (_started && _captures.isNotEmpty)
            FilledButton(
                key: const ValueKey('seat-choose'),
                onPressed: () => Navigator.pop(context, Map.of(_captures)),
                child: Text(context.choose('Choose timetable', '挑选课表'))),
        ],
      );
}
