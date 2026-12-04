import 'package:flutter/material.dart';

import '../game_controller.dart';
import '../language.dart';
import '../theme.dart';

class IsolateMonitor extends StatelessWidget {
  const IsolateMonitor(this.controller, {super.key, required this.campus});
  final GameController controller;
  final bool campus;

  @override
  Widget build(BuildContext context) => Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.choose('Live Isolate Monitor', '实时 Isolate 监视器'),
              style: sectionStyle(context)),
          Text(
              context.choose(
                  'Counters are for this app session. A saved move runs Scheduler, then Storage.',
                  '计数从本次启动开始。每次确认操作先调度结算，再写入存档。'),
              style: const TextStyle(color: softInk)),
          _row(
              'Main UI',
              context.choose(
                  'Renders the game and receives input.', '渲染页面、处理点击和拖拽。'),
              context.choose('Root Isolate', '主 Isolate')),
          _row(
              'Scheduler',
              context.choose('Computes the schedule, event and scores.',
                  '在工作 Isolate 计算排程、事件和得分。'),
              _calls(
                  context, controller.schedulerCalls, controller.schedulerMs),
              key: const ValueKey('scheduler-stat')),
          _row(
              'Storage',
              context.choose('Reads and writes the saved snapshot and backup.',
                  '在工作 Isolate 读写 JSON 存档和备份。'),
              _calls(context, controller.storageCalls, controller.storageMs),
              key: const ValueKey('storage-stat')),
          ValueListenableBuilder<int>(
              valueListenable: controller.clock,
              builder: (context, value, child) => _row(
                  'Clock IRQ',
                  campus
                      ? context.choose(
                          'Heartbeat runs here; deadlines are used by classic Hell mode.',
                          '常驻心跳；倒计时用于旧版地狱模式。')
                      : context.choose(
                          'One heartbeat per second for Hell mode deadlines.',
                          '常驻 Isolate 每秒给地狱模式发一次心跳。'),
                  controller.clockRunning
                      ? context.choose('${controller.irqCalls} ticks',
                          '${controller.irqCalls} 次心跳')
                      : context.choose('Waiting to start', '等待启动'))),
        ]),
      );

  String _calls(BuildContext context, int count, double milliseconds) =>
      '${context.choose('$count calls', '$count 次')} · ${milliseconds.toStringAsFixed(1)} ms';

  Widget _row(String title, String description, String value, {Key? key}) =>
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(description, style: const TextStyle(color: softInk)),
          Text(value, key: key, style: const TextStyle(color: seafoam)),
        ]),
      );
}
