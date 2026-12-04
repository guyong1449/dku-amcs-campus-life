import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/engine/game_engine.dart';
import '../domain/engine/scheduler.dart';
import '../domain/models/game.dart';
import 'game_controller.dart';
import 'play_pages.dart';
import 'reference_content.dart';
import 'theme.dart';
import 'language.dart';

class StatusPage extends StatelessWidget {
  const StatusPage(this.controller, {super.key});
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    final run = controller.save!.run;
    return ListView(
      padding: semesterPadding,
      children: [
        if (run != null) ...[
          Panel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                GameText('当前进程', style: sectionStyle(context)),
                const SizedBox(height: 12),
                _MetricBar('睡眠', run.sleep / 100, '${run.sleep} / 100', sky),
                _MetricBar(
                    '理智', run.sanity / 100, '${run.sanity} / 100', seafoam),
                _MetricBar('必修完成度', run.graduationProgress,
                    '${(100 * run.graduationProgress).floor()}%', sand),
                const SizedBox(height: 8),
                Wrap(spacing: 18, runSpacing: 9, children: [
                  StatTile(
                      '本学期 GPA 预测',
                      run.courses.isEmpty
                          ? '—'
                          : run.forecast.toStringAsFixed(2)),
                  StatTile(
                      '累计 GPA',
                      run.history.isEmpty
                          ? '—'
                          : run.cumulativeGpa.toStringAsFixed(2)),
                  StatTile('总回合', '${run.rounds} / 32'),
                  StatTile('学业警告', '${run.warnings}', color: sand),
                  StatTile('饥饿警告', '${run.starvations}', color: sand),
                ]),
              ])),
          if (run.courses.isNotEmpty) ...[
            const SizedBox(height: 12),
            Panel(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  GameText('课程进度', style: sectionStyle(context)),
                  for (final c in run.courses)
                    _MetricBar(c.name, (c.progress / 100).clamp(0, 1),
                        '${c.progress.floor()}%', seafoam),
                ])),
          ],
          const SizedBox(height: 12),
        ],
        if (run == null)
          Center(
              child: Text(context.choose(
                  'Start a run to see your records.', '开始游戏后，这里会显示你的记录。'))),
        if (run != null && run.log.isNotEmpty) ...[
          const SizedBox(height: 12),
          Panel(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                GameText('结算日志', style: sectionStyle(context)),
                const SizedBox(height: 8),
                for (final line in run.log.take(18))
                  Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GameText(line,
                          style: const TextStyle(color: softInk))),
              ])),
        ],
      ],
    );
  }
}

class _MetricBar extends StatelessWidget {
  const _MetricBar(this.label, this.fraction, this.value, this.color);
  final String label;
  final double fraction;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: GameText(label)),
            GameText(value,
                style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 4),
          LinearProgressIndicator(
              value: fraction,
              color: color,
              backgroundColor: panelLift,
              borderRadius: BorderRadius.circular(4),
              semanticsLabel: label,
              semanticsValue: value),
        ]),
      );
}

class LibraryPage extends StatelessWidget {
  const LibraryPage(
      {super.key,
      required this.controller,
      required this.open,
      required this.openKnowledge});
  final GameController controller;
  final void Function(String title, Widget content) open;
  final ValueChanged<int?> openKnowledge;

  @override
  Widget build(BuildContext context) {
    final save = controller.save!;
    return ListView(
      padding: semesterPadding,
      children: [
        Panel(
            color: panelLift,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              GameText(save.nickname.isEmpty ? 'AMCS 学生档案' : save.nickname,
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium!
                      .copyWith(fontWeight: FontWeight.w800)),
              GameText(
                  '${save.enrollment} 入学 · ${save.run?.track?.name.toUpperCase() ?? '待分流'}',
                  style: const TextStyle(color: softInk)),
              const SizedBox(height: 12),
              GameText('${save.memory} MP · 已遇到 ${save.seen.length} / 15 种事件',
                  style: const TextStyle(color: seafoam)),
            ])),
        const SizedBox(height: 14),
        Panel(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(children: [
            _LibraryLink(Icons.person_outline, '个人档案', '昵称、入学年份与 Track',
                () => open('个人档案', ProfilePage(controller))),
            _LibraryLink(Icons.memory, '记忆库', '跨局加成与事件图鉴',
                () => open('记忆库', MemoryPage(controller))),
            _LibraryLink(Icons.flag_outlined, '结局图鉴', '结局记录与达成日期',
                () => open('结局图鉴', EndingGallery(save))),
            _LibraryLink(Icons.menu_book_outlined, 'OS 知识库', '调度策略、事件概念与课表来源',
                () => openKnowledge(null)),
            _LibraryLink(Icons.help_outline, '设置与 FAQ', '游戏规则、数据与参考资料',
                () => open('设置与 FAQ', const FaqPage())),
          ]),
        ),
      ],
    );
  }
}

class _LibraryLink extends StatelessWidget {
  const _LibraryLink(this.icon, this.title, this.subtitle, this.open);
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: seafoam),
        title: GameText(title),
        subtitle: GameText(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: open,
      );
}

class ProfilePage extends StatefulWidget {
  const ProfilePage(this.controller, {super.key});
  final GameController controller;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController _name;
  late final TextEditingController _year;
  bool _writing = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.controller.save!.nickname);
    _year = TextEditingController(
        text: widget.controller.save!.enrollment.toString());
  }

  @override
  void dispose() {
    _name.dispose();
    _year.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final year = int.tryParse(_year.text);
    if (_name.text.trim().isEmpty ||
        year == null ||
        year < 2000 ||
        year > 2099) {
      setState(() => _message = '请填写昵称和有效的四位入学年份。');
      return;
    }
    setState(() => _writing = true);
    final ok = await widget.controller.dispatch(
        GameAction.profile, {'nickname': _name.text, 'enrollment': year});
    if (!mounted) return;
    setState(() {
      _writing = false;
      _message = ok ? '已保存' : widget.controller.actionError ?? '暂时无法保存，请重试。';
    });
  }

  @override
  Widget build(BuildContext context) => ListView(
        padding: semesterPadding,
        children: [
          TextField(
              controller: _name,
              maxLength: 24,
              decoration: InputDecoration(labelText: context.tr('昵称'))),
          const SizedBox(height: 10),
          TextField(
            controller: _year,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4)
            ],
            decoration: InputDecoration(labelText: context.tr('入学年份')),
          ),
          const SizedBox(height: 14),
          GameText(
              '专业 · AMCS / ${widget.controller.save?.run?.track?.name.toUpperCase() ?? '待分流'}'),
          const SizedBox(height: 14),
          FilledButton(
              onPressed: _writing ? null : _save,
              child: const GameText('保存档案')),
          if (_message != null)
            Padding(
                padding: const EdgeInsets.only(top: 10),
                child: GameText(_message!,
                    style:
                        TextStyle(color: _message == '已保存' ? seafoam : alert))),
        ],
      );
}

class MemoryPage extends StatelessWidget {
  const MemoryPage(this.controller, {super.key});
  final GameController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        builder: (context, child) {
          final save = controller.save!;
          return ListView(
            padding: semesterPadding,
            children: [
              Panel(
                  child: Wrap(spacing: 22, runSpacing: 10, children: [
                StatTile('记忆点余额', '${save.memory} MP'),
                StatTile('已遇到事件', '${save.seen.length} / 15'),
                StatTile('图鉴已解锁', '${save.archive.length} / 15'),
              ])),
              const SizedBox(height: 14),
              if (save.hint) ...[
                const Panel(
                    child: TextBlock('学长留下的攻略', '在第二回合结束前，优先让每门课达到 40% 进度。')),
                const SizedBox(height: 14),
              ],
              GameText('下局加成', style: sectionStyle(context)),
              for (final entry in bonusText.entries)
                ListTile(
                  title: GameText(entry.value.$1),
                  subtitle: GameText(entry.value.$2),
                  trailing: OutlinedButton(
                    onPressed: controller.busy ||
                            save.memory < bonusPrices[entry.key]! ||
                            (save.bonuses[entry.key] ?? 0) > 0
                        ? null
                        : () => controller
                            .dispatch(GameAction.purchase, {'id': entry.key}),
                    child: GameText((save.bonuses[entry.key] ?? 0) > 0
                        ? '已备好'
                        : '${bonusPrices[entry.key]} MP'),
                  ),
                ),
              const SizedBox(height: 14),
              GameText('事件卡图鉴', style: sectionStyle(context)),
              for (final card in controller.catalog.events.values)
                if (save.archive.contains(card.id))
                  ExpansionTile(
                      title: GameText(card.name),
                      subtitle: GameText(card.concept),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      children: [
                        GameText(card.effect),
                        const SizedBox(height: 8),
                        GameText(eventNotes[card.id]!)
                      ])
                else
                  ListTile(
                    title: GameText(
                        save.seen.contains(card.id) ? card.name : '未遇到的事件'),
                    leading: const Icon(Icons.lock_outline),
                    trailing: save.seen.contains(card.id)
                        ? TextButton(
                            onPressed: controller.busy || save.memory < 10
                                ? null
                                : () => controller.dispatch(
                                    GameAction.archive, {'id': card.id}),
                            child: const GameText('10 MP'),
                          )
                        : null,
                  ),
            ],
          );
        },
      );
}

class EndingGallery extends StatelessWidget {
  const EndingGallery(this.save, {super.key});
  final GameSave save;

  @override
  Widget build(BuildContext context) => ListView(
        padding: semesterPadding,
        children: [
          for (final entry in endingText.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Panel(
                  child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                    save.endings.containsKey(entry.key.name)
                        ? Icons.flag
                        : Icons.lock_outline,
                    color: seafoam),
                title: GameText(save.endings.containsKey(entry.key.name)
                    ? entry.value.$1
                    : '尚未解锁'),
                subtitle: GameText(save.endings.containsKey(entry.key.name)
                    ? '${entry.value.$2}\n${save.endings[entry.key.name]}'
                    : '通过不同课程安排和事件选择解锁。'),
              )),
            ),
        ],
      );
}

class KnowledgePage extends StatelessWidget {
  const KnowledgePage(this.catalog, {super.key, this.focus});
  final GameCatalog catalog;
  final int? focus;

  @override
  Widget build(BuildContext context) {
    final focused = catalog.events[focus];
    return ListView(
      padding: semesterPadding,
      children: [
        if (focused != null) ...[
          Panel(
              color: panelLift,
              child: TextBlock(focused.concept, eventNotes[focused.id]!)),
          const SizedBox(height: 12),
        ],
        const Panel(
            child: TextBlock('进程与就绪队列',
                '课程进入就绪队列，获得 AP 时推进，遇到 I/O 等待时让出时间片。卡片「食堂上新」对应阻塞，「选课系统崩溃」对应进程终止。')),
        const SizedBox(height: 12),
        for (final strategy in SchedulingStrategy.values)
          ExpansionTile(
              title: GameText(strategy.name.toUpperCase()),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [GameText(strategyHelp[strategy]!)]),
        const ExpansionTile(
            title: GameText('饥饿与队列压力'),
            childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              GameText(
                  'FCFS 在有限预算下可能持续忽略队尾，形成饥饿。系统抖动表现为大量时间用在换页等开销上，例如多门高强度课程逼迫频繁切换上下文。')
            ]),
        const ExpansionTile(
            title: GameText('僵尸进程'),
            childrenPadding: EdgeInsets.fromLTRB(16, 0, 16, 12),
            children: [
              GameText('子进程退出后，仍可能等待父进程收取退出状态。课程退掉后界面仍残留条目，是理解退出与回收是两步的类比。')
            ]),
        for (final card in catalog.events.values)
          ExpansionTile(
              title: GameText(card.concept),
              subtitle: GameText(card.name),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              children: [GameText(eventNotes[card.id]!)]),
        const SizedBox(height: 12),
        const SourcePanel(),
      ],
    );
  }
}

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: semesterPadding,
        children: [
          for (final item in faq.entries)
            ExpansionTile(
                title: GameText(item.key),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                children: [GameText(item.value)]),
          const SizedBox(height: 12),
          const SourcePanel(),
        ],
      );
}

class SourcePanel extends StatelessWidget {
  const SourcePanel({super.key});

  @override
  Widget build(BuildContext context) => Panel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const TextBlock(
            '资料与设定', 'DKU 官方 AMCS 页面提供课程方向与课号参考。游戏课表和角色台词为模拟设定，课堂对白均为虚构。'),
        const SizedBox(height: 9),
        const GameText(
            '操作系统概念参考 Operating Systems: Three Easy Pieces 与 Dart Isolates 文档。',
            style: TextStyle(color: softInk)),
        TextButton.icon(
          onPressed: () async {
            await Clipboard.setData(
                const ClipboardData(text: curriculumReference));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: GameText('已复制 DKU 专业资料链接')));
            }
          },
          icon: const Icon(Icons.link),
          label: const GameText('复制 DKU AMCS 参考链接'),
        ),
      ]));
}
