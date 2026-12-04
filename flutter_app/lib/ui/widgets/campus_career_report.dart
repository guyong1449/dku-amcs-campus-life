import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/engine/campus_requirements.dart';
import '../../domain/models/campus_career.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/models/game.dart';
import '../language.dart';
import '../theme.dart';

class CampusCareerReport extends StatelessWidget {
  const CampusCareerReport(
      {super.key, required this.run, required this.catalog});
  final CampusRun run;
  final GameCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final tr = context.choose;
    final weeks = run.careerWeeks.values.toList()
      ..sort((a, b) => a.round.compareTo(b.round));
    final events = weeks.where((w) => w.eventId != null).toList();
    final byEvent = <String, List<CampusCareerWeek>>{};
    for (final week in events) {
      final name =
          tr(week.eventEn ?? week.eventId!, week.eventZh ?? week.eventId!);
      byEvent.putIfAbsent(name, () => []).add(week);
    }
    final interactions = weeks.where((w) => w.interactionId != null);
    final passed = run.transcript.entries.where((e) => e.value >= 60);
    final credits =
        passed.fold<int>(0, (n, e) => n + campusCredits(catalog, e.key));
    final time = <String, int>{};
    final frequency = <String, int>{};
    for (final week in weeks) {
      for (final a in week.actions) {
        time.update(a.metric, (v) => v + a.slots, ifAbsent: () => a.slots);
        final key = _actionName(context, a);
        frequency.update(key, (v) => v + 1, ifAbsent: () => 1);
      }
    }
    final sorted = frequency.keys.toList()
      ..sort((a, b) {
        final count = frequency[b]!.compareTo(frequency[a]!);
        return count == 0 ? a.compareTo(b) : count;
      });
    final totalRest = weeks.fold<int>(0, (n, w) => n + w.rest);
    final totalSwitch = weeks.fold<int>(0, (n, w) => n + w.switches);
    final totalSlots =
        time.values.fold<int>(totalRest + totalSwitch, (a, b) => a + b);
    final peers = run.studentHistory.entries.where((e) => e.value.isNotEmpty);
    final encounters = peers.expand((e) => e.value);
    final partners = peers.where(
        (e) => campusPeerRelationship(run, e.key) == PeerRelationship.dating);
    final completedStages =
        campusPaperStages.where((s) => run.memories.contains('work:$s'));
    final summerYears = run.summerPaths.keys.toList()..sort();
    final gpa = campusGpa(catalog, run);
    String sumMetric(String id) => '${time[id] ?? 0}';
    String coverage =
        tr('Weekly records: ${weeks.length}/20', '周记录 ${weeks.length}/20');
    return Panel(
        child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(tr('Career in numbers', '生涯统计'), style: sectionStyle(context)),
        const SizedBox(height: 6),
        Text(tr(
            '${passed.length} courses passed · $credits credits · GPA ${gpa?.toStringAsFixed(2) ?? "—"}',
            '通过 ${passed.length} 门课 · $credits 学分 · GPA ${gpa?.toStringAsFixed(2) ?? "—"}')),
        Text(tr(
            'Research ${run.research} · Campus activity points ${run.life} · Romance ${run.romanceScore}',
            '科研 ${run.research} · 校园活动 ${run.life} · 恋爱 ${run.romanceScore}')),
        if (run.researchTopic case final topic?)
          Text(tr('Research topic: $topic', '研究课题：$topic')),
        if (completedStages.isNotEmpty)
          ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(tr('Research milestones', '科研历程')),
              children: [
                for (final id in completedStages)
                  _line(tr(campusRouteTasks[id]!.title.$1,
                      campusRouteTasks[id]!.title.$2))
              ]),
        Text(tr(
            '${peers.length} student contacts · ${encounters.length} contact diary entries',
            '认识 ${peers.length} 位同学 · ${encounters.length} 条人物往来')),
        if (partners.isNotEmpty)
          Text(tr('Dating: ', '交往对象：') +
              partners
                  .map((p) =>
                      tr(p.value.last.contact.$1, p.value.last.contact.$2))
                  .join('、')),
        if (peers.isNotEmpty || run.professorEncounters.isNotEmpty)
          ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(tr('People I met', '人物往来')),
              children: [
                for (final peer in peers)
                  _line(
                      '${tr(peer.value.last.contact.$1, peer.value.last.contact.$2)} · ${tr("${peer.value.length} diary entries", "${peer.value.length} 条往来")}'),
                for (final professor in run.professorEncounters.values.toSet())
                  _line(
                      '${tr(professor.$1, professor.$2)} · ${tr("Faculty encounters", "教授相遇")} ${run.professorEncounters.values.where((name) => name == professor).length}'),
              ]),
        if (weeks.length < 20)
          Text(
              '$coverage · ${tr("Earlier weeks have no detailed log.", "早期未记录的周次不计入下面的统计。")}'),
        if (weeks.isNotEmpty) ...[
          const Divider(),
          Text(tr('$coverage · $totalSlots time slots',
              '$coverage · 共 $totalSlots 行动格')),
          Text(tr(
              'Study ${sumMetric("academic")} · Research ${sumMetric("research")} · Activities ${sumMetric("life")} · Romance ${sumMetric("romance")}',
              '学业 ${sumMetric("academic")} · 科研 ${sumMetric("research")} · 生活 ${sumMetric("life")} · 恋爱 ${sumMetric("romance")}')),
          Text(tr('Rest $totalRest · Switching tasks $totalSwitch',
              '休息 $totalRest · 切换任务 $totalSwitch')),
          if (interactions.isNotEmpty)
            Text(tr(
                '${interactions.length} mini-games played · ${interactions.where((w) => w.interactionScore == 3).length} perfect scores',
                '事件内互动 ${interactions.length} 次 · 满分 ${interactions.where((w) => w.interactionScore == 3).length} 次')),
          ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(tr(
                  'Interruptions: ${events.length}', '插单 ${events.length} 次')),
              subtitle: Text(tr(
                  'Accepted ${events.where((w) => w.reply == "take").length} · Declined ${events.where((w) => w.reply == "skip").length}',
                  '接受 ${events.where((w) => w.reply == "take").length} 次 · 婉拒 ${events.where((w) => w.reply == "skip").length} 次')),
              children: [
                for (final e in byEvent.entries)
                  _line('${e.key}　×${e.value.length}')
              ]),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(tr('Activity counts', '各项行动次数')),
            children: [
              for (final k in sorted) _line('$k　×${frequency[k]}'),
            ],
          ),
          ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(tr('Week by week', '逐周回顾')),
              children: [for (final w in weeks) _week(context, w)]),
        ],
        if (summerYears.isNotEmpty)
          ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(tr('Summers', '暑期经历')),
              children: [
                for (final year in summerYears) _line(_summer(context, year)),
              ]),
      ],
    ));
  }

  String _summer(BuildContext context, int year) {
    final tr = context.choose;
    final summer = run.summerPaths[year]!;
    final label = tr('Year $year', '大${year == 1 ? "一" : "二"}暑假');
    final path = switch (summer.path) {
      'srs' => tr('Summer research', '暑期科研'),
      'intern' => tr('Internship', '实习'),
      _ => tr('Personal project or break', '个人项目或休整'),
    };
    final result = summer.showcase ? tr(' · Showcased work', ' · 展示成果') : '';
    return '$label · $path$result';
  }

  Widget _line(String value) => Align(
      alignment: Alignment.centerLeft,
      child: Padding(
          padding: const EdgeInsets.only(bottom: 5), child: Text(value)));

  String _actionName(BuildContext context, CampusWeekAction a) {
    final title = context.choose(a.en, a.zh);
    return a.id.startsWith('course:')
        ? '${campusCode(catalog, a.id.substring(7))} · $title'
        : title;
  }

  Widget _week(BuildContext context, CampusCareerWeek w) {
    final tr = context.choose;
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(tr('Week ${w.round}', '第 ${w.round} 周')),
      children: [
        if (w.eventId != null)
          _line(
              '${tr("Interruption: ", "插单：")}${tr(w.eventEn ?? w.eventId!, w.eventZh ?? w.eventId!)} · '
              '${w.reply == "take" ? tr("Accepted", "接受") : tr("Declined", "婉拒")}'),
        for (final a in w.actions)
          _line('${_actionName(context, a)} · ${a.slots} ${tr("slots", "格")}'),
        _line(tr('Rest ${w.rest} · Switching ${w.switches}',
            '休息 ${w.rest} 格 · 切换 ${w.switches} 格')),
        if (w.stats.isNotEmpty)
          _line([
            for (final (id, en, zh) in const [
              ('academic', 'Study', '学业'),
              ('research', 'Research', '科研'),
              ('life', 'Life', '生活'),
              ('romance', 'Romance', '恋爱'),
              ('energy', 'Energy', '行动格'),
              ('sanity', 'Sanity', '理智')
            ])
              if (w.stats[id] != null) '${tr(en, zh)} ${w.stats[id]}'
          ].join(' · ')),
        if (campusMiniGames[w.interactionId] case final game?)
          _line(
              '${tr(game.title.$1, game.title.$2)} · ${w.interactionScore}/3'),
        for (final grade in w.grades.entries)
          _line('${campusCode(catalog, grade.key)}　${grade.value}/100'),
      ],
    );
  }
}
