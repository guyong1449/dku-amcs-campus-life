import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../domain/engine/amcs_courses.dart';

import '../domain/engine/campus_catalog.dart';
import '../domain/engine/campus_engine.dart';
import '../domain/engine/campus_expression.dart';
import '../domain/engine/campus_requirements.dart';
import '../domain/engine/game_engine.dart';
import '../domain/models/campus_appearance.dart';
import '../domain/models/campus_run.dart';
import 'campus_tree.dart';
import 'game_controller.dart';
import 'language.dart';
import 'play_pages.dart' show PhaseLayout, semesterPadding;
import 'theme.dart';
import 'widgets/campus_portrait.dart';
import 'widgets/campus_mini_game.dart';
import 'widgets/campus_relationship_panel.dart';
import 'widgets/campus_scene_card.dart';
import 'widgets/campus_event_scene.dart';

String _say(BuildContext context, CampusCopy copy) =>
    context.choose(copy.$1, copy.$2);
String _signed(int n) => n > 0 ? '+$n' : '$n';

const _mint = Color(0xffe2edda);
const _peach = Color(0xfff6e1d5);
const _butter = Color(0xfff7ebca);
const _lilac = Color(0xffebe4f3);
const _mist = Color(0xffe4edf4);
const _paperLine = Color(0xffc7caba);

class _Paper extends StatelessWidget {
  const _Paper(
      {super.key,
      required this.child,
      this.color = panelInk,
      this.padding = const EdgeInsets.all(12)});
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          border: Border.all(color: _paperLine, width: 1.2),
          borderRadius: BorderRadius.circular(17),
          boxShadow: const [
            BoxShadow(color: Color(0x28667255), offset: Offset(0, 3))
          ],
        ),
        child: child,
      );
}

const _catAsset = 'assets/ui/campus_cat.png';

class ChipSticker extends StatelessWidget {
  const ChipSticker(
      {super.key, required this.icon, required this.color, this.size = 42});
  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(size * .29),
            border: Border.all(color: _paperLine)),
        child: Icon(icon, size: size * .59, color: gameInk),
      );
}

IconData _messageIcon(CampusMessage event) => switch (event.id) {
      'cat' => Icons.pets_rounded,
      'music' || 'club' || 'band' => Icons.music_note_rounded,
      'work' => Icons.folder_off_outlined,
      'desk' || 'demoLab' || 'lab' || 'gpuAuction' => Icons.science_outlined,
      'dinner' ||
      'canteen' ||
      'takeout' ||
      'dumplingAlibi' =>
        Icons.restaurant_rounded,
      'washer' ||
      'dryer' ||
      'washerUnion' =>
        Icons.local_laundry_service_outlined,
      'online' ||
      'expo' ||
      'farewell' ||
      'diceThesis' =>
        Icons.sports_esports_outlined,
      'posterBlank' => Icons.print_outlined,
      'exhibit' => Icons.palette_outlined,
      'shuttle' || 'travel' => Icons.directions_bus_rounded,
      'ac' => Icons.ac_unit_rounded,
      _ => _metrics[event.task.metric]!.$2,
    };

CampusCopy _eventAction(String id) => switch (id) {
      'cat' => ('Find the care team', '联系照护组'),
      'peer' => ('Read the draft', '帮忙看一眼初稿'),
      'expo' => ('Join their table', '去桌游摊凑个人'),
      'source' => ('Grab my notebook', '拿上笔记去采访'),
      'help' => ('Show the TA my bug', '带着报错找助教'),
      'club' => ('Take the rehearsal slot', '拎上东西去排练'),
      'data' => ('Check that file', '先看一眼数据'),
      'family' => ('Send a dinner photo', '拍张晚饭给家里'),
      'fair' => ('Go meet the alum', '去和学长聊聊'),
      'baseline' => ('Claim the machine', '先占住这台机器'),
      'gcc' => ('Help pick a topic', '帮小组定个题'),
      'rain' => ('Switch to tea', '改去喝茶'),
      'lab' => ('Save the plot', '先把图存下来'),
      'travel' => ('Catch the train', '赶这一班车'),
      'mock' => ('Do a practice round', '试讲一轮'),
      'archive' => ('Try to reproduce it', '从头复现一次'),
      'cc3' => ('Trade arguments', '和另一组换证据'),
      'band' => ('Take that seat', '坐过去给朋友捧场'),
      'poster' => ('Fix the figure', '去救一下海报图例'),
      'farewell' => ('Play one last round', '最后来一局'),
      'volunteer' => ('Host the first game', '帮忙带第一桌'),
      'swim' => ('Grab my swimsuit', '拿上泳衣就走'),
      'seminar' => ('Join the rehearsal', '去现场帮忙彩排'),
      'mentor' => ('Run one small test', '先跑个小测试'),
      'teammate' => ('Build on their edits', '接着队友改过的稿做'),
      'work' => ('Check the backup', '去找备份'),
      'music' => ('Go hear my friend', '去听朋友演出'),
      'canteen' => ('Ask for a fresh serving', '和窗口说一声'),
      'ac' => ('Sort out the thermostat', '去找宿管调空调'),
      'exhibit' => ('See the exhibition', '去看展'),
      'innovation' => ('Finish the proposal', '补完申报书'),
      'group' => ('Split the actual work', '重新拆分工'),
      'boardLost' => ('Check Lost & Found', '去失物招领'),
      'takeout' => ('Find a dinner backup', '换个晚饭方案'),
      'washer' => ('Sort out the laundry', '先解决洗衣'),
      'dryer' => ('Hang it up and go', '晾起来再出门'),
      'dinner' => ('Join the table', '合上电脑去聚餐'),
      'online' => ('Join one round', '上线打一把'),
      'desk' => ('Run the experiment', '留在工位跑实验'),
      _ => ('Make room', '腾时间接下'),
    };

const _metrics = {
  'research': (('Research', '科研'), Icons.science_outlined, sky),
  'life': (('Life', '生活'), Icons.celebration_outlined, Color(0xff79527b)),
  'academic': (('Study', '学业'), Icons.school_outlined, seafoam),
  'energy': (('Energy', '行动格'), Icons.bolt_rounded, Color(0xff805623)),
  'sanity': (('Sanity', '理智'), Icons.psychology_outlined, Color(0xff5d4b80)),
};
const _metricColors = {
  'research': _mist,
  'life': _peach,
  'academic': _mint,
  'energy': _butter,
  'sanity': _lilac,
};

typedef _CampusTone = (CampusCopy label, Color accent, Color tint);

_CampusTone _campusTone(CampusTask task) {
  if (const {
    'arcadeSnake',
    'commonsMaze',
    'sortRush',
    'micEncore',
    'social',
    'diceThesis',
    'online'
  }.contains(task.id)) {
    return (('Game', '小游戏'), const Color(0xff654587), const Color(0xffede3f7));
  }
  return switch (task.metric) {
    'academic' => (('Coursework', '学业'), seafoam, _mint),
    'research' => (('Research', '科研'), sky, _mist),
    'life' => (('Campus life', '校园'), const Color(0xff8b5042), _peach),
    _ => (('Break', '休息'), const Color(0xff805623), _butter),
  };
}

class _CampusVitals extends StatelessWidget {
  const _CampusVitals(this.run, {this.changes, this.forecast = false});

  final CampusRun run;
  final Map<String, int>? changes;
  final bool forecast;

  @override
  Widget build(BuildContext context) {
    final values = run.metrics;
    return Padding(
        padding: const EdgeInsets.fromLTRB(12, 3, 12, 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final (i, entry) in _metrics.entries.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
                child: Semantics(
                    container: true,
                    label: forecast ? context.choose('Preview', '预计') : null,
                    child: Container(
                        key: ValueKey('vital:${entry.key}'),
                        padding: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 2),
                        decoration: BoxDecoration(
                            color: _metricColors[entry.key],
                            borderRadius: BorderRadius.circular(9)),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(entry.value.$2,
                                        size: 13, color: entry.value.$3),
                                    const SizedBox(width: 3),
                                    Text(_say(context, entry.value.$1),
                                        style: TextStyle(
                                            color: entry.value.$3,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 11))
                                  ])),
                          FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text('${values[entry.key]}',
                                        style: const TextStyle(
                                            color: gameInk,
                                            fontSize: 22,
                                            height: 1.2,
                                            fontWeight: FontWeight.w800)),
                                    if ((changes?[entry.key] ?? 0) != 0) ...[
                                      const SizedBox(width: 2),
                                      _ScoreBadge(changes![entry.key]!)
                                    ]
                                  ]))
                        ])))),
          ]
        ]));
  }
}

class _ScoreBadge extends StatelessWidget {
  const _ScoreBadge(this.value);
  final int value;

  @override
  Widget build(BuildContext context) {
    final color = value < 0 ? const Color(0xff963d36) : const Color(0xff186045);
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: ScaleTransition(
              scale: Tween<double>(begin: .82, end: 1).animate(anim),
              child: child)),
      child: Container(
          key: ValueKey(value),
          padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
          decoration: BoxDecoration(
              color: value == 0 ? Colors.transparent : color,
              borderRadius: BorderRadius.circular(8)),
          child: Text(_signed(value),
              style: TextStyle(
                  color: value == 0 ? softInk : Colors.white,
                  fontSize: 11,
                  height: 1.12,
                  fontWeight: FontWeight.w900))),
    );
  }
}

class _CampusGoalPreview extends StatelessWidget {
  const _CampusGoalPreview(this.current);

  final Map<String, int> current;

  static const _groups = [
    (_mint, Icons.school_outlined, [('academic', campusBalanceStudy)]),
    (
      _mist,
      Icons.science_outlined,
      [
        ('research', campusBalanceResearch),
        ('life', campusBalanceLife),
      ]
    ),
    (
      _lilac,
      Icons.bedtime_outlined,
      [
        ('energy', campusBalanceEnergy),
        ('sanity', campusBalanceSanity),
      ]
    ),
  ];

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.choose('Balance goals', '平衡目标'),
                style: const TextStyle(
                    fontSize: 12, height: 1.15, color: softInk)),
            for (final (color, icon, metrics) in _groups)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                    color: color, borderRadius: BorderRadius.circular(10)),
                child: Row(
                  children: [
                    Icon(icon, color: gameInk, size: 17),
                    const SizedBox(width: 7),
                    for (final (metric, target) in metrics)
                      Expanded(child: _metric(context, metric, target)),
                  ],
                ),
              ),
          ],
        ),
      );

  Widget _metric(BuildContext context, String metric, int target) {
    final value = current[metric]!;
    final remaining = target - value;
    final label = metric == 'energy'
        ? context.choose('Action slots', '行动格')
        : _say(context, _metrics[metric]!.$1);
    return Column(
      key: ValueKey('vital:$metric'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 4,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 12, height: 1.15, color: gameInk)),
            Text('$value / $target',
                style: const TextStyle(
                    fontSize: 12,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                    color: gameInk)),
          ],
        ),
        Text(
            remaining > 0
                ? context.choose('$remaining short · goal $target',
                    '还差 $remaining · 目标 $target')
                : context.choose('Met · goal $target', '达标 · 目标 $target'),
            style: TextStyle(
                fontSize: 11,
                height: 1.15,
                color: remaining > 0 ? softInk : seafoam)),
      ],
    );
  }
}

const _goals = {
  'balanced': ('Balanced campus', '平和校园'),
  'gpa': ('Chase GPA', '冲 GPA'),
  'research': ('Chase research', '冲科研'),
  'life': ('Free-spirited life', '随性生活'),
};

const _goalSubtitles = {
  'balanced': (
    'Keep up with class, make time for campus life and research, and get some rest.',
    '保课程、做点科研、过好校园生活，也留出休息时间。'
  ),
  'gpa': (
    'Unlock my target major course early and keep GPA at 3.50+.',
    '选定目标专业课，提前解决先修，把 GPA 守在 3.50 以上。'
  ),
  'research': (
    'Try a sample, finish full runs, and leave a showcaseable result.',
    '试小样、做完完整实验，靠暑研 SRS 或关键实验留下成果。'
  ),
  'life': (
    'Join events I genuinely like and collect distinct campus stories.',
    '参加自己喜欢的活动，收集有区别的校园经历。'
  ),
};

const _grading = {
  'balanced': ('Balanced grading', '均衡评分'),
  'projects': ('Project-heavy', '项目占比高'),
  'exam': ('Exam-heavy', '考试占比高'),
};

typedef CampusStart = ({
  String goal,
  String studentName,
  CampusAppearance appearance
});

Future<CampusStart?> chooseCampusStart(
    BuildContext context, CampusAppearance current, String goal) async {
  final name = await _chooseStudentName(context, '');
  if (name == null || !context.mounted) return null;
  final appearance =
      await chooseCampusAppearance(context, current, starting: true);
  return appearance == null
      ? null
      : (goal: goal, studentName: name, appearance: appearance);
}

Future<String?> _chooseStudentName(BuildContext context, String current) =>
    showDialog<String>(
        context: context, builder: (_) => _StudentNameDialog(initial: current));

class _StudentNameDialog extends StatefulWidget {
  const _StudentNameDialog({required this.initial});
  final String initial;

  @override
  State<_StudentNameDialog> createState() => _StudentNameDialogState();
}

class _StudentNameDialogState extends State<_StudentNameDialog> {
  final _form = GlobalKey<FormState>();
  late String _name = widget.initial;

  void _submit() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(context, CampusRun.validStudentName(_name));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        scrollable: true,
        title: Text(context.choose('Name the student', '给孩子起个名字')),
        content: Form(
          key: _form,
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.choose(
                    'Help this student find their way through DKU. Their name will appear in the campus diary.',
                    '你会陪这个孩子度过校园生活。校园日记会用孩子的名字。')),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('campus-student-name'),
                  autofocus: true,
                  initialValue: widget.initial,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                      labelText: context.choose('Student name', '孩子的名字')),
                  onChanged: (value) => _name = value,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (value) =>
                      CampusRun.validStudentName(value) == null
                          ? context.choose('Enter a name of 1–24 characters.',
                              '请输入 1 到 24 个字符的名字。')
                          : null,
                ),
              ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.choose('Cancel', '取消'))),
          FilledButton(
              onPressed: _submit,
              child: Text(context.choose('Confirm name', '确认名字'))),
        ],
      );
}

class CampusHome extends StatelessWidget {
  const CampusHome(
      {super.key,
      required this.controller,
      required this.onPlay,
      required this.onDemo,
      required this.onLegacy});
  final GameController controller;
  final ValueChanged<CampusStart?> onPlay;
  final VoidCallback onDemo;
  final VoidCallback onLegacy;

  Future<void> _startWithAppearance(BuildContext context, String goal) async {
    final setup =
        await chooseCampusStart(context, controller.save!.appearance, goal);
    if (context.mounted && setup != null) onPlay(setup);
  }

  @override
  Widget build(BuildContext context) {
    final run = controller.save!.campus;
    return ListView(padding: semesterPadding, children: [
      _Paper(
          color: _mint,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(children: [
            Image.asset(_catAsset,
                height: 168,
                cacheWidth: 640,
                excludeFromSemantics: true,
                fit: BoxFit.contain),
            const SizedBox(height: 6),
            Text(context.gameTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                    fontWeight: FontWeight.w900,
                    height: 1.02,
                    letterSpacing: -0.7)),
            const SizedBox(height: 7),
            Text(
                context.choose(
                    'Help a student find their way through DKU, one week at a time.',
                    '陪这个孩子一周一周过好 DKU 的校园生活。'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: softInk, height: 1.3)),
          ])),
      const SizedBox(height: 16),
      OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
              backgroundColor: panelLift,
              foregroundColor: gameInk,
              side: const BorderSide(color: seafoam, width: 1.5)),
          onPressed: controller.busy
              ? null
              : run == null
                  ? () => _startWithAppearance(context, 'balanced')
                  : () => onPlay(null),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(run == null
              ? context.choose('Start freshman year', '开始大一生活')
              : run.phase == CampusPhase.finale
                  ? context.choose('Open my scrapbook', '翻开校园纪念册')
                  : context.choose('Continue campus life', '继续校园生活'))),
      if (run != null)
        Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
                [
                  if (run.studentName.isNotEmpty) run.studentName,
                  _when(context, run)
                ].join(' · '),
                textAlign: TextAlign.center,
                style: const TextStyle(color: softInk))),
      ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(context.choose('Career options', '生涯选项')),
          children: [
            if (run != null)
              TextButton.icon(
                icon: const Icon(Icons.edit_outlined),
                label: Text(run.studentName.isEmpty
                    ? context.choose('Name this student', '给孩子起名')
                    : context.choose('Edit student name', '修改孩子的名字')),
                onPressed: controller.busy
                    ? null
                    : () async {
                        final name =
                            await _chooseStudentName(context, run.studentName);
                        if (name != null) {
                          await controller.dispatch(GameAction.campus,
                              {'action': 'nameStudent', 'studentName': name});
                        }
                      },
              ),
            TextButton.icon(
                onPressed: controller.busy
                    ? null
                    : () async {
                        final goal = await showModalBottomSheet<String>(
                            context: context,
                            builder: (sheet) => SafeArea(
                                    child: SingleChildScrollView(
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                      ListTile(
                                          title: Text(sheet.choose(
                                              'Which goal should the student pursue?',
                                              '想陪孩子朝哪个目标走？')),
                                          subtitle: run == null
                                              ? null
                                              : Text(sheet.choose(
                                                  'Starting here replaces my current campus run.',
                                                  '从这里开局会替换我当前的校园生涯。'))),
                                      for (final entry in _goals.entries)
                                        ListTile(
                                            title: Text(
                                                _say(sheet, entry.value),
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.w800)),
                                            subtitle: Text(_say(sheet,
                                                _goalSubtitles[entry.key]!)),
                                            onTap: () => Navigator.pop(
                                                sheet, entry.key)),
                                    ]))));
                        if (goal != null && context.mounted) {
                          await _startWithAppearance(context, goal);
                        }
                      },
                icon: const Icon(Icons.flag_outlined),
                label:
                    Text(context.choose('Choose a goal and start', '选择目标并开局'))),
            TextButton.icon(
              onPressed: controller.busy
                  ? null
                  : () async {
                      final appearance = await chooseCampusAppearance(
                          context, controller.save!.appearance,
                          starting: false);
                      if (appearance != null) {
                        await controller.dispatch(GameAction.appearance,
                            {'appearance': appearance.toJson()});
                      }
                    },
              icon: const Icon(Icons.checkroom_outlined),
              label: Text(context.choose('My look', '我的造型')),
            ),
            const SizedBox(height: 8),
            _Paper(
                color: _butter,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.confirmation_number_outlined,
                        color: sky),
                    title: Text(context.choose('Six slots left', '还有六格，去哪儿？')),
                    subtitle: Text(context.choose(
                        'An assignment, a lab slot, and anime con.',
                        '作业、科研和漫展撞车。')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: controller.busy ? null : onDemo)),
            if (controller.save!.run != null)
              TextButton(
                  onPressed: onLegacy,
                  child: Text(context.choose('Open classic save', '打开旧版模拟存档'))),
          ]),
    ]);
  }
}

String _when(BuildContext context, CampusRun run) => run.demo
    ? context.choose('CS-306 · Replayable demo', 'CS-306 · 可重复试玩')
    : context.choose(
        'Year ${run.year} · ${run.session % 4 < 2 ? 'Fall' : 'Spring'} · S${run.session % 4 + 1}',
        '大${const [
          '一',
          '二',
          '三'
        ][run.year - 1]}${run.session % 4 < 2 ? '上' : '下'} · S${run.session % 4 + 1}');

String _weekWhen(BuildContext context, CampusRun run) => run.demo
    ? _when(context, run)
    : '${_when(context, run)} · ${context.choose('Week ${run.week + 1}', '第${run.week + 1}周')}';

class CampusPage extends StatefulWidget {
  const CampusPage(
      {super.key,
      required this.controller,
      required this.run,
      required this.onHome,
      required this.onReplay});
  final GameController controller;
  final CampusRun run;
  final VoidCallback onHome;
  final VoidCallback onReplay;

  @override
  State<CampusPage> createState() => _CampusPageState();
}

class _CampusPageState extends State<CampusPage> {
  String? _main;
  List<String>? _requests;
  Map<String, int>? _captures;
  String? _companion;
  bool _allCourses = false;
  String _query = '';
  bool _elective = false;
  bool _pe = true;
  String _gradingStyle = 'balanced';
  String _path = 'personal';
  bool _showcase = false;
  final _selected = <String, int>{};
  String? _capacityNotice;
  String? _focusedTask;

  CampusRun get run => widget.run;
  GameController get controller => widget.controller;
  CampusAppearance get appearance =>
      controller.save?.appearance ?? const CampusAppearance();
  Set<String>? _clearing;
  CampusTask? _performing;
  String _performanceTitle = '', _performanceReward = '';
  int _performanceIndex = 0, _performanceCount = 0;
  Completer<void>? _sceneEnd;
  bool _skipScenes = false;

  void _finishScene() {
    final end = _sceneEnd;
    if (end != null && !end.isCompleted) end.complete();
  }

  @override
  void dispose() {
    _finishScene();
    super.dispose();
  }

  bool get busy => controller.busy || _clearing != null;

  @override
  void initState() {
    super.initState();
    if (run.phase != CampusPhase.message) return;
    final tasks = CampusEngine.tasks(run);
    for (final id in run.schedule.toSet()) {
      final task = tasks.where((task) => task.id == id).firstOrNull ??
          campusRouteTasks[id];
      if (task == null ||
          run.schedule.where((slot) => slot == id).length < task.ap) {
        continue;
      }
      final candidate = {..._selected, id: task.ap};
      if (CampusEngine.fitSelections(run, candidate) != null) {
        _selected[id] = task.ap;
      }
    }
  }

  Future<bool> _send(String action, [Map<String, dynamic> args = const {}]) =>
      controller.dispatch(
          GameAction.campus, {...args, 'action': action, 'demo': run.demo});

  String _courseName(String id) {
    final name =
        campusCore[id]?.$2.$2 ?? controller.catalog.courses[id]?.name ?? id;
    return context.choose(
        amcsCourses[id]?.title ?? campusCore[id]?.$2.$1 ?? context.tr(name),
        name);
  }

  String _catalogText(String id) {
    final item = amcsCourses[id];
    final core = campusCore[id];
    return [
      id,
      item?.codes,
      item?.title,
      core?.$2.$1,
      core?.$2.$2,
      controller.catalog.courses[id]?.name,
      _shortCode(id)
    ]
        .whereType<String>()
        .join(' ')
        .toLowerCase()
        .replaceAll('compsci', 'cs')
        .replaceAll(RegExp(r'\s+'), '');
  }

  Future<void> _official(String url) async {
    try {
      await const MethodChannel('edu.dku.cs306/catalog')
          .invokeMethod<void>('open', url);
    } on PlatformException {
      await Clipboard.setData(ClipboardData(text: url));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.choose('Link copied', '官网链接已复制'))));
      }
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: url));
    }
  }

  String _lockedReason(String id) {
    if (campusPassed(run, id)) return context.choose('Already passed', '已修通过');
    final gates = campusGates(run, id);
    return gates.isEmpty
        ? context.choose('No space in this session', '本段没有合适课位')
        : gates.map((g) {
            final codes = g.ids.map(_shortCode).join(' / ');
            return switch (g.kind) {
              GateKind.before => context.choose('First: $codes', '先修 $codes'),
              GateKind.together =>
                context.choose('Pair with $codes', '需要同修 $codes'),
              GateKind.excluded =>
                context.choose('Conflicts with $codes', '与 $codes 互斥'),
              GateKind.year =>
                context.choose('Year ${g.year} onward', '大 ${g.year} 起可选'),
            };
          }).join(' · ');
  }

  String _code(String id) => campusCode(controller.catalog, id);
  String _shortCode(String id) => _code(id).replaceFirst('COMPSCI ', 'CS ');

  Widget _heading(String title,
          [String? detail, IconData? icon, Color sticker = _mint]) =>
      Padding(
          padding: const EdgeInsets.only(bottom: 13),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(_when(context, run),
                style: const TextStyle(
                    color: seafoam, fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Row(children: [
              if (icon != null) ...[
                Transform.rotate(
                    angle: -0.12,
                    child: ChipSticker(icon: icon, color: sticker)),
                const SizedBox(width: 10),
              ],
              Expanded(
                  child: Text(title,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall!
                          .copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.45))),
            ]),
            if (detail != null)
              Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: Text(detail,
                      style: const TextStyle(color: softInk, height: 1.35))),
          ]));

  Widget _button(String text, VoidCallback onPressed,
          {IconData icon = Icons.arrow_forward_rounded}) =>
      SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
              onPressed: busy ? null : onPressed,
              icon: Icon(icon),
              label: Text(text)));

  @override
  Widget build(BuildContext context) {
    if (run.phase == CampusPhase.plan || run.phase == CampusPhase.message) {
      return _eventTimeline();
    }
    return Column(children: [
      _CampusVitals(run,
          changes: run.phase == CampusPhase.receipt ||
                  (run.demo && run.phase == CampusPhase.finale)
              ? run.settledChanges
              : null),
      Expanded(
        child: switch (run.phase) {
          CampusPhase.enroll => _enroll(),
          CampusPhase.receipt => _receipt(),
          CampusPhase.sessionEnd => _sessionEnd(),
          CampusPhase.track => _track(),
          CampusPhase.summer => _summer(),
          CampusPhase.finale => _finale(),
          _ => throw StateError('Planning phases manage their own header.'),
        },
      ),
    ]);
  }

  void _chooseMain(String id, Map<String, int> captures, CampusOffer offer) {
    _main = id;
    _companion = captures.keys
        .where((other) =>
            other != id &&
            campusSeatPlan(run, offer, id, companion: other) != null)
        .firstOrNull;
  }

  Widget _enroll() {
    final offer = campusOffer(run);
    final requests = _requests ?? offer.choices.take(3).toList();
    final captures = _captures;
    final main = _main ?? captures?.keys.firstOrNull;
    final roster = main == null
        ? null
        : campusSeatPlan(run, offer, main, companion: _companion)!;
    final displayedCourses = [
      ...?roster,
      if (_elective && offer.elective != null) offer.elective!
    ];
    final credits = campusLoad(controller.catalog, displayedCourses);
    final partners = main == null
        ? const <String>[]
        : captures!.keys
            .where((id) =>
                id != main &&
                campusSeatPlan(run, offer, main, companion: id) != null)
            .toList();
    final needle = _query
        .trim()
        .toLowerCase()
        .replaceAll('compsci', 'cs')
        .replaceAll(RegExp(r'\s+'), '');
    final visible = needle.isNotEmpty || _allCourses
        ? {...offer.choices, ...amcsCourses.keys}
            .where((id) => _catalogText(id).contains(needle))
            .toList()
        : {...offer.choices.take(4), ...requests}.toList();
    return PhaseLayout(
        surface: Colors.white,
        actions: FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          icon: Icon(captures == null ? Icons.touch_app : Icons.check),
          onPressed: busy || requests.isEmpty
              ? null
              : () async {
                  if (captures == null) {
                    final won = await showDialog<Map<String, int>>(
                        context: context,
                        builder: (_) => CampusSeatSprint(courses: [
                              for (final id in requests) (id, _shortCode(id))
                            ], crowded: CampusEngine.fullSection(run, offer)));
                    if (mounted && won != null && won.isNotEmpty) {
                      setState(() {
                        _requests = List.of(requests);
                        _captures = won;
                        _chooseMain(won.keys.first, won, offer);
                      });
                    }
                  } else {
                    await _send('enroll', {
                      'main': main,
                      'requests': requests,
                      'captures': captures,
                      'companion': _companion,
                      'pe': _pe,
                      'elective': _elective,
                      'grading': _gradingStyle
                    });
                  }
                },
          label: Text(captures == null
              ? context.choose('Rush for ${requests.length} courses',
                  '去抢这 ${requests.length} 门课')
              : context.choose('Confirm timetable', '确认这张课表')),
        ),
        children: [
          _heading(
              captures == null
                  ? context.choose('Pick courses to chase', '想抢哪些课？')
                  : context.choose('Choose your timetable', '用抢到的席位排课'),
              captures == null
                  ? context.choose(
                      'Choose up to four. When registration opens, tap each course as seats appear.',
                      '最多勾 4 门想上的课。开始后，哪门放出席位就点哪门。')
                  : context.choose(
                      'Pick your main course from your secured seats.',
                      '从已抢到的席位里选一门主课。'),
              Icons.event_seat_outlined,
              _butter),
          if (captures == null) ...[
            TextField(
                key: const ValueKey('course-search'),
                onChanged: (v) => setState(() => _query = v),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                        tooltip: context.choose('Course tree', '课程技能树'),
                        onPressed: () => _showRoutes(offer),
                        icon: const Icon(Icons.account_tree_outlined)),
                    hintText:
                        context.choose('Course code or title', '搜课号或中英文课名'),
                    border: const OutlineInputBorder())),
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(context.choose(
                    'Session limit: ${campusSessionLimit(run)} credits · PE separate',
                    '本段上限 ${campusSessionLimit(run)} 学分 · 体育另算'))),
            if (visible.isEmpty)
              Text(context.choose('No matching courses', '没有找到这门课')),
            for (final id in visible)
              CheckboxListTile(
                  key: ValueKey('seat-wish-$id'),
                  value: requests.contains(id),
                  onChanged: busy ||
                          !offer.choices.contains(id) ||
                          !requests.contains(id) && requests.length >= 4
                      ? null
                      : (checked) => setState(() {
                            _requests = checked == true
                                ? [...requests, id]
                                : requests.where((item) => item != id).toList();
                          }),
                  title: Text(_courseName(id)),
                  subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(offer.choices.contains(id)
                            ? _offerLabel(id, offer)
                            : _shortCode(id)),
                        Text([
                          context.choose(
                              '${campusCredits(controller.catalog, id)} credits',
                              '${campusCredits(controller.catalog, id)} 学分'),
                          if ((_allCourses || needle.isNotEmpty) &&
                              amcsCourses.containsKey(id)) ...[
                            if (amcsCourses[id]!.codes.contains('/'))
                              amcsCourses[id]!.codes,
                            if (amcsCourses[id]!.cs.isNotEmpty) 'CS',
                            if (amcsCourses[id]!.math.isNotEmpty)
                              context.choose('Math', '数学'),
                            if ((run.track == 'math'
                                    ? amcsCourses[id]!.math
                                    : amcsCourses[id]!.cs) ==
                                'elective')
                              context.choose('Elective', '推荐选修'),
                          ],
                          context.choose(
                              [
                                'Light',
                                'Moderate',
                                'Heavy'
                              ][campusWorkload(id) - 1],
                              ['轻量', '常规', '重课'][campusWorkload(id) - 1]),
                          if (!offer.choices.contains(id)) _lockedReason(id),
                        ].join(' · ')),
                      ])),
            if (needle.isEmpty && offer.choices.length > 4)
              TextButton(
                  onPressed: () => setState(() => _allCourses = !_allCourses),
                  child: Text(_allCourses
                      ? context.choose('Show fewer', '收起课程')
                      : context.choose('Browse course catalog', '浏览全部课程'))),
            Wrap(spacing: 8, children: [
              TextButton(
                  onPressed: () => _official(amcsCatalogUrl),
                  child: Text(context.choose('AMCS catalog ↗', '官网专业课表 ↗'))),
              TextButton(
                  onPressed: () => _official(dkuHubUrl),
                  child: Text(context.choose('DKU Hub ↗', 'DKU Hub 查开课 ↗'))),
            ]),
          ] else ...[
            Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                    onPressed: () => _showRoutes(offer),
                    icon: const Icon(Icons.route_rounded),
                    label: Text(context.choose('Course tree', '课程技能树')))),
            for (final id in captures.keys)
              RadioListTile<String>(
                  key: ValueKey('seat-keep-$id'),
                  value: id,
                  groupValue: main,
                  onChanged: busy
                      ? null
                      : (value) => setState(() {
                            _chooseMain(value!, captures, offer);
                          }),
                  title: Text(_courseName(id)),
                  subtitle: Text(_shortCode(id))),
            if (partners.isNotEmpty) ...[
              Text(context.choose('Second course', '第二门课'),
                  style: sectionStyle(context)),
              Wrap(spacing: 6, children: [
                ChoiceChip(
                    label: Text(
                        context.choose('Main + required courses', '只排主课和必修')),
                    selected: _companion == null,
                    onSelected: (_) => setState(() => _companion = null)),
                for (final id in partners)
                  ChoiceChip(
                      label: Text(_shortCode(id)),
                      selected: _companion == id,
                      onSelected: (_) => setState(() => _companion = id)),
              ]),
            ],
            if (roster != null)
              _Paper(
                  color: _mint,
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            context.choose(
                                'Timetable · $credits / ${campusSessionLimit(run)} credits',
                                '本段课表 · $credits / ${campusSessionLimit(run)} 学分'),
                            style: sectionStyle(context)),
                        Text(displayedCourses.map(_shortCode).join(' · ')),
                      ])),
            if (requests.any((id) => !captures.containsKey(id)))
              Text(context.choose('Missed: ', '本轮未抢到：') +
                  requests
                      .where((id) => !captures.containsKey(id))
                      .map(_shortCode)
                      .join(' · ')),
            TextButton(
                onPressed: busy
                    ? null
                    : () => setState(() {
                          _captures = null;
                          _main = null;
                          _companion = null;
                        }),
                child: Text(context.choose(
                    'Release seats and try again', '释放席位，重新抢课'))),
          ],
          ExpansionTile(
              title: Text(context.choose('Section preferences', '班型与选修')),
              subtitle: Text(_say(context, _grading[_gradingStyle]!)),
              children: [
                for (final entry in _grading.entries)
                  RadioListTile<String>(
                      value: entry.key,
                      groupValue: _gradingStyle,
                      onChanged: busy
                          ? null
                          : (value) => setState(() => _gradingStyle = value!),
                      title: Text(_say(context, entry.value)),
                      subtitle: Text(_gradingNote(entry.key))),
                if (offer.elective != null)
                  CheckboxListTile(
                      value: _elective,
                      onChanged: busy
                          ? null
                          : (value) =>
                              setState(() => _elective = value == true),
                      title: Text(context.choose(
                          'Add ${_shortCode(offer.elective!)} · 2 credits',
                          '加 ${_courseName(offer.elective!)} · 2 学分'))),
                if (run.pe < 8)
                  CheckboxListTile(
                      value: _pe,
                      onChanged: busy
                          ? null
                          : (value) => setState(() => _pe = value == true),
                      title: Text(
                          context.choose('Record PE this session', '本段记录体育')),
                      subtitle: Text(context.choose(
                          '1 stamp at session end', '结课时点亮 1 枚体育章'))),
              ]),
        ]);
  }

  String _offerLabel(String id, CampusOffer offer) {
    final together = campusGates(run, id)
        .where((gate) => gate.kind == GateKind.together)
        .expand((gate) => gate.ids.where(offer.plans[id]!.contains))
        .map(_shortCode)
        .join(', ');
    return together.isEmpty
        ? _shortCode(id)
        : context.choose('${_shortCode(id)} · with $together',
            '${_shortCode(id)} · 同修 $together');
  }

  Future<void> _showRoutes(CampusOffer offer,
          {CampusRun? completed, List<String> unlocked = const []}) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(
            builder: (_) => CampusTree(
                run: completed ?? run,
                catalog: controller.catalog,
                offer: offer,
                startAt: unlocked.firstOrNull,
                newlyUnlocked: unlocked.toSet())),
      );

  List<String> get _routeTargets => switch (run.track) {
        'math' => ['MATH201', 'MATH302', 'MATH307', 'MATH308'],
        'cs' => ['CS201', 'CS205', 'CS306', 'CS308'],
        _ => ['CS201', 'CS306', 'MATH201', 'MATH302'],
      };

  List<String> _newRoutes(Map<String, int> grades) {
    final after = CampusRun(run.seed)
      ..session = run.session
      ..transcript = {...run.transcript, ...grades};
    return {..._routeTargets, ...campusRules.keys}
        .where((id) =>
            (controller.catalog.courses.containsKey(id) ||
                campusCore.containsKey(id)) &&
            !campusPassed(after, id) &&
            campusGates(run, id).isNotEmpty &&
            campusGates(after, id).isEmpty)
        .toList();
  }

  String _gradingNote(String style) => switch (style) {
        'projects' => context.choose(
            'Main course: +4 if coursework reaches 75; otherwise −4.',
            '主课进度达到 75 时结课 +4，否则 −4。'),
        'exam' => context.choose(
            'Main course: +5 with 5 energy at finals; otherwise −5.',
            '期末精力至少 5 时主课 +5，否则 −5。'),
        _ => context.choose(
            'Main course score follows your coursework.', '主课按平时任务进度结课。'),
      };

  int _total(List<(String, String, int)> rows, String key) =>
      rows.where((row) => row.$2 == key).fold(0, (sum, row) => sum + row.$3);

  void _toggleTask(CampusTask task, int cost) {
    final next = {..._selected};
    if (next[task.id] == cost) {
      next.remove(task.id);
    } else {
      next[task.id] = cost;
    }
    setState(() {
      if (CampusEngine.fitSelections(run, next) == null) {
        _capacityNotice = context.choose(
            'No time for this. Tap a selected event to free up space.',
            '时间不够。点一下已选事件，就能腾出空位。');
      } else {
        _capacityNotice = null;
        _focusedTask = next.containsKey(task.id) ? task.id : null;
        _selected
          ..clear()
          ..addAll(next);
      }
    });
  }

  Widget _eventTimeline() {
    final event = run.phase == CampusPhase.message ? campusMessage(run) : null;
    final tasks = CampusEngine.tasks(run, includeMessage: event != null);
    final locked = CampusEngine.locked(run);
    final plan = CampusEngine.fitSelections(run, _selected)!;
    final lastCommitment =
        plan.schedule.lastIndexWhere((id) => id != restTask.id) + 1;
    final spent =
        lastCommitment < locked.length ? locked.length : lastCommitment;
    final remaining = run.energy - spent;
    final activity = campusWeeklyActivity(run);
    final taskOrder = [
      if (event != null) event.task,
      activity,
      ...tasks.where((task) => task.course != null),
      ...tasks
          .where((task) =>
              task.course == null &&
              task.id != activity.id &&
              task.id != event?.id)
          .toList()
          .reversed,
    ];
    final forecast = CampusEngine.outcome(run, tasks, plan.schedule);
    final goalProgress = CampusEngine.projectedDeadline(run, plan.schedule);
    return PhaseLayout(
      reverse: true,
      surface: Colors.white,
      header: Column(
        children: [
          _CampusVitals(run,
              changes: CampusEngine.metricChanges(run, forecast),
              forecast: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 3, 16, 2),
            child: _performing != null
                ? CampusEventScene(
                    key: ValueKey('perform:${_performing!.id}'),
                    task: _performing!,
                    title: _performanceTitle,
                    reward: _performanceReward,
                    appearance: appearance,
                    sampled: (_selected[_performing!.id] ?? _performing!.ap) <
                        _performing!.ap,
                    index: _performanceIndex,
                    total: _performanceCount,
                    reduced: MediaQuery.disableAnimationsOf(context),
                    onEnd: _finishScene,
                    onSkip: () {
                      _skipScenes = true;
                      _finishScene();
                    })
                : CampusSceneCard(
                    icon: event == null
                        ? Icons.calendar_today_outlined
                        : _messageIcon(event),
                    eventId: event?.id,
                    eyebrow: _weekWhen(context, run),
                    title: event == null
                        ? context.choose('Plan the week', '本周安排')
                        : context.choose('New arrival', '新事件'),
                    message: campusPeak(run)
                        ? context.choose(
                            'Midterms and lab work overlap this week.',
                            '这周几门课期中，还有实验室交付。')
                        : '',
                    appearance: appearance,
                    expression: event == null
                        ? CampusExpression.neutral
                        : campusOpeningExpression(event.id,
                            character: appearance.character),
                  ),
          ),
        ],
      ),
      actions: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_capacityNotice case final notice?)
              Text(notice, style: const TextStyle(color: alert, fontSize: 12)),
            Row(children: [
              Expanded(
                  child: Semantics(
                      label: context.choose('Spare time is rest', '空余时间自动休息'),
                      child: Text(
                          context.choose(
                              '$remaining / ${run.energy} slots left',
                              '剩 $remaining / ${run.energy} 格'),
                          key: const ValueKey('timeline-action-budget'),
                          style: const TextStyle(
                              color: gameInk,
                              fontWeight: FontWeight.w400,
                              fontSize: 14)))),
              const SizedBox(width: 8),
              Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                      onPressed: busy
                          ? null
                          : () => _advanceTimeline(
                              event, tasks, plan.draft, plan.schedule),
                      style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 48)),
                      icon: const Icon(Icons.play_arrow_rounded, size: 17),
                      label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(event == null
                              ? context.choose('Advance time', '推进时间')
                              : context.choose('Finish the week', '推进到结算'))))),
            ]),
          ]),
      children: [
        for (final task in taskOrder)
          if (locked.where((id) => id == task.id).length < task.ap)
            _eventRow(
              task,
              locked.where((id) => id == task.id).length,
              isNew: task.id == event?.id,
              event: task.id == event?.id ? event : null,
              goalProgress:
                  task.course == run.courses.first ? goalProgress : null,
            ),
        if (event == null && run.waitlist != null) _waitlist(),
      ],
    );
  }

  Future<void> _advanceTimeline(CampusMessage? event, List<CampusTask> tasks,
      List<String> draft, List<String> schedule) async {
    if (busy) return;
    final prefix = CampusEngine.locked(run);
    final applied = event == null && CampusEngine.hasInterruption(run)
        ? schedule.take(CampusEngine.interruptAt).toList()
        : schedule;
    final byId = {for (final task in tasks) task.id: task};
    final counts = <String, int>{};
    for (final id in prefix) {
      counts.update(id, (n) => n + 1, ifAbsent: () => 1);
    }
    final reached = <CampusTask>[];
    for (final id in applied.skip(prefix.length)) {
      final count = counts.update(id, (n) => n + 1, ifAbsent: () => 1);
      if (count == _selected[id] && byId.containsKey(id)) {
        reached.add(byId[id]!);
      }
    }
    final args = {
      'draft': draft,
      'strategy': run.strategy.name,
      if (event != null)
        'reply': switch (_selected[event.id]) {
          null => 'skip',
          1 when event.task.ap > 1 => 'sample',
          _ => 'take',
        }
    };
    final reduced = MediaQuery.disableAnimationsOf(context);
    _skipScenes = false;
    setState(() {
      _clearing = {};
      _performanceCount = reached.length;
    });
    try {
      for (final (index, task) in reached.indexed) {
        if (_skipScenes) break;
        final sample = _selected[task.id]! < task.ap;
        final metric = task.course == null
            ? _say(context, _metrics[task.metric]!.$1)
            : context.choose('course points', '课程分');
        _sceneEnd = Completer<void>();
        setState(() {
          _performing = task;
          _performanceIndex = index;
          _performanceTitle = task.id == event?.id
              ? _say(context, event!.title)
              : task.course == null
                  ? _taskLabel(task.id, [task])
                  : '${_shortCode(task.course!)} · ${_say(context, task.title)}';
          _performanceReward = sample
              ? context.choose('✓ Sample saved', '✓ 已留样')
              : context.choose('✓ Handled · +${task.points} $metric',
                  '✓ 已处理 · $metric +${task.points}');
        });
        await _sceneEnd!.future;
        if (!mounted) return;
        setState(() => _clearing!.add(task.id));
      }
      if (!_skipScenes && !reduced && reached.isNotEmpty) {
        await Future<void>.delayed(const Duration(milliseconds: 270));
      }
      if (mounted) await _send(event == null ? 'run' : 'reply', args);
    } finally {
      _sceneEnd = null;
      if (mounted) {
        setState(() {
          _performing = null;
          _clearing = null;
        });
      }
    }
  }

  Widget _eventRow(CampusTask task, int started,
      {required bool isNew, CampusMessage? event, int? goalProgress}) {
    final tone = _campusTone(task);
    final selected = _selected[task.id];
    final done = started >= task.ap;
    final cost = task.ap - started;
    final englishCost = cost == 1 ? '1 slot' : '$cost slots';
    final name = event != null
        ? _say(context, event.title)
        : task.course == null
            ? _taskLabel(task.id, [task])
            : '${_shortCode(task.course!)} · ${_say(context, task.title)}';
    final status = switch (task) {
      _ when done => context.choose('Already handled', '已处理'),
      _ when task.course != null && run.demo =>
        context.choose('Due this week · overdue −6', '试玩本周到期 · 逾期 −6'),
      _ when task.course != null && campusPeak(run) => context.choose(
          'Midterms + lab · review recommended', '期中、重课与实验撞期 · 建议备考'),
      _ when task.course != null && campusExamWeek(run) =>
        context.choose('Exam week · optional review', '期中周 · 自选复习'),
      _ when task.course != null =>
        context.choose('Homework done · optional', '日常作业已完成 · 自选'),
      _ when task.id.startsWith(CampusEngine.makeupPrefix) =>
        context.choose('Stays until submitted', '待补交 · 留到完成'),
      _ when task.id == plannedLabTask.id && !run.deferredLab =>
        context.choose('Can roll into next week', '没做可以留到下周'),
      _ => context.choose('Expires this week', '本周结束后消失'),
    };
    final canSample = event?.canSample == true && task.ap > 1;
    final boost = event != null && campusSampleBoosted(run, event);
    final (metricEn, metricZh) = task.course == null
        ? _metrics[task.metric]!.$1
        : ('course points', '课程分');
    final takeLabel = event?.relationship?.action ??
        campusPunchlines[event?.id]?.take ??
        (event == null ? null : _eventAction(event.id));
    final focused = _focusedTask == task.id && selected != null;
    final checked = selected != null || done;
    final details = [
      if (event != null)
        _say(context, event.message)
      else if (campusRouteTasks.containsKey(task.id))
        _say(context, task.detail),
      status,
      if (started > 0 && !done)
        context.choose('$started slots already spent', '已投入 $started 格'),
      if (goalProgress != null)
        context.choose(
            'Exam review $goalProgress/${CampusEngine.requiredSlots}',
            '期中复习 $goalProgress/${CampusEngine.requiredSlots}'),
    ];
    final card = Padding(
        key: ValueKey('timeline:${task.id}'),
        padding: const EdgeInsets.only(bottom: 5),
        child: Material(
            color: checked ? tone.$3 : Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                    color: checked ? tone.$2 : const Color(0xffe2e8e0))),
            clipBehavior: Clip.antiAlias,
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                      selected: checked,
                      child: InkWell(
                          onTap: busy || done
                              ? null
                              : () => _toggleTask(task, task.ap),
                          onLongPress: () => showModalBottomSheet<void>(
                              context: context,
                              showDragHandle: true,
                              builder: (sheet) => SafeArea(
                                  child: SingleChildScrollView(
                                      padding: const EdgeInsets.fromLTRB(
                                          20, 0, 20, 22),
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(name,
                                                style: Theme.of(sheet)
                                                    .textTheme
                                                    .titleLarge),
                                            const SizedBox(height: 8),
                                            for (final line in details)
                                              Text(line),
                                            Text(context.choose(
                                                '$englishCost · +${task.points} $metricEn',
                                                '$cost 格 · $metricZh +${task.points}')),
                                          ])))),
                          child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              child: Row(children: [
                                Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                        color: tone.$3,
                                        borderRadius: BorderRadius.circular(9)),
                                    child: Icon(
                                        tone.$1.$1 == 'Game'
                                            ? Icons.sports_esports_outlined
                                            : _metrics[task.metric]!.$2,
                                        color: tone.$2,
                                        size: 18)),
                                const SizedBox(width: 10),
                                Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                      Text(name,
                                          style: const TextStyle(
                                              color: gameInk,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15,
                                              height: 1.28)),
                                      const SizedBox(height: 2),
                                      Text(
                                          [
                                            if (isNew)
                                              context.choose('New', '新'),
                                            _say(context, tone.$1),
                                            context.choose(
                                                canSample && selected == 1
                                                    ? '1 slot'
                                                    : englishCost,
                                                canSample && selected == 1
                                                    ? '1 格'
                                                    : '$cost 格'),
                                            if (canSample && selected == 1)
                                              context.choose('Sample', '留个小样')
                                            else if (checked)
                                              context.choose(
                                                  '+${task.points} $metricEn',
                                                  '$metricZh +${task.points}')
                                          ].join(' · '),
                                          style: TextStyle(
                                              color: tone.$2,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600)),
                                      if (takeLabel != null)
                                        Text(_say(context, takeLabel),
                                            style: const TextStyle(
                                                color: softInk, fontSize: 12)),
                                      if (focused)
                                        Padding(
                                            padding:
                                                const EdgeInsets.only(top: 4),
                                            child: Text(details.join(' · '),
                                                style: const TextStyle(
                                                    color: softInk,
                                                    fontSize: 12))),
                                      if (boost)
                                        Text(
                                            context.choose(
                                                'Saved sample: 2 slots → 1 slot',
                                                '采样脚本生效 · 原需 2 格 → 现在只要 1 格'),
                                            key: const ValueKey(
                                                'sample-boost-banner'),
                                            style: const TextStyle(
                                                color: seafoam, fontSize: 12)),
                                    ])),
                                const SizedBox(width: 6),
                                Icon(
                                    checked
                                        ? Icons.check_circle_rounded
                                        : Icons.add_circle_outline_rounded,
                                    color: checked
                                        ? tone.$2
                                        : const Color(0xff819286),
                                    size: 22),
                              ])))),
                  if (canSample)
                    Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                            key: const ValueKey('timeline-event-sample'),
                            onPressed: busy ? null : () => _toggleTask(task, 1),
                            icon: Icon(
                                selected == 1
                                    ? Icons.check_circle_rounded
                                    : Icons.science_outlined,
                                size: 17),
                            label: Text(context.choose(
                                'Save a sample · 1 slot', '留个小样 · 1 格')))),
                ])));
    final clearing = _clearing?.contains(task.id) == true;
    final motion = !MediaQuery.disableAnimationsOf(context);
    final entry = !isNew || !motion
        ? card
        : TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 240),
            child: card,
            builder: (_, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                    offset: Offset(0, (1 - t) * 18), child: child)));
    if (!motion || !clearing) return entry;
    return TweenAnimationBuilder<double>(
        key: ValueKey('timeline-motion:${task.id}'),
        tween: Tween(begin: 0, end: clearing ? 1 : 0),
        duration: const Duration(milliseconds: 330),
        curve: Curves.easeInOut,
        child: entry,
        builder: (_, t, child) => Stack(alignment: Alignment.center, children: [
              Opacity(
                  opacity: 1 - t,
                  child: FractionalTranslation(
                      translation: Offset(-.9 * t, 0), child: child)),
              if (t > 0 && t < 1)
                IgnorePointer(
                    child: Opacity(
                        opacity: 4 * t * (1 - t),
                        child: Transform.translate(
                            offset: Offset(0, -18 * t),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(Icons.auto_awesome, color: tone.$2),
                              const SizedBox(width: 6),
                              Text(
                                  selected == task.ap
                                      ? context.choose(
                                          '✓ +${task.points} $metricEn',
                                          '✓ $metricZh +${task.points}')
                                      : context.choose('Sample saved', '已留样'),
                                  style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 20,
                                      color: tone.$2)),
                            ])))),
            ]));
  }

  Widget _requiredPanel() {
    final remaining = run.pendingDeadlines.length;
    final progress = run.requiredProgress;
    if (progress == null && remaining == 0) return const SizedBox.shrink();
    const target = CampusEngine.requiredSlots;
    final expired = run.week == 1 && progress != null && progress < target;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _Paper(
        key: const ValueKey('campus-required-deadline'),
        color: expired ? _peach : _butter,
        padding: const EdgeInsets.all(9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (progress != null) ...[
              Row(
                children: [
                  const Icon(Icons.assignment_outlined,
                      size: 19, color: seafoam),
                  const SizedBox(width: 6),
                  Expanded(
                      child: Text(
                          context.choose(
                              'Midterm review across courses', '多门课期中复习'),
                          style: const TextStyle(fontWeight: FontWeight.w800))),
                  Text('$progress/$target'),
                ],
              ),
              const SizedBox(height: 5),
              LinearProgressIndicator(value: progress / target),
              const SizedBox(height: 5),
              Text(
                  expired
                      ? context.choose('Overdue · makeup added to timeline',
                          '已逾期 · 补交已加入时间表')
                      : context.choose(
                          'Due at the end of week 2', '第 2 周结束时截止'),
                  style: const TextStyle(fontSize: 12, color: softInk)),
            ],
            if (remaining > 0)
              Text(
                  context.choose(
                      'Pending makeups: $remaining', '待补交 $remaining 项'),
                  style: const TextStyle(fontSize: 12, color: alert)),
          ],
        ),
      ),
    );
  }

  Widget _waitlist() {
    final waiting = run.waitlist!;
    final plan = campusOffer(run).plans[waiting];
    final can = CampusEngine.seatOpens(run) && plan != null;
    return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Panel(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
              context.choose(
                  '${_code(waiting)} was full. Enrolled in ${_shortCode(run.courses.first)}.',
                  '${_code(waiting)} 满班，已先选入 ${_shortCode(run.courses.first)}。'),
              style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(context.choose(
              can
                  ? 'A seat opened. Switching gives: ${plan.map(_shortCode).join(' · ')}'
                  : 'Waitlist #2 · No seat opened this session.',
              can
                  ? '有人退课。换入后：${plan.map(_shortCode).join(' · ')}'
                  : '候补第 2 位，本段没有空位。')),
          Wrap(spacing: 8, children: [
            if (can)
              TextButton(
                  onPressed: busy ? null : () => _send('swap', {'swap': true}),
                  child: Text(context.choose('Take the seat', '换入这门课'))),
            TextButton(
                onPressed: busy ? null : () => _send('swap', {'swap': false}),
                child: Text(context.choose('Keep backup', '保留备选'))),
          ]),
        ])));
  }

  String _taskLabel(String id, List<CampusTask> tasks) {
    if (id == restTask.id) return _say(context, restTask.title);
    final task = tasks.where((task) => task.id == id).firstOrNull ??
        campusRouteTasks[id];
    if (task?.course case final String course) return _shortCode(course);
    if (id == plannedLabTask.id) return _say(context, plannedLabTask.title);
    if (id.startsWith(CampusEngine.makeupPrefix)) {
      final session =
          int.parse(id.substring(CampusEngine.makeupPrefix.length)) + 1;
      return context.choose('Session $session makeup', '第 $session 段补交');
    }
    return task == null ? id : _say(context, task.title);
  }

  Widget _receipt() {
    final tasks =
        CampusEngine.tasks(run, includeMessage: run.messageId != null);
    final life = _total(run.ledger, 'life');
    final grades =
        !run.demo && run.week == 1 ? CampusEngine.sessionGrades(run) : null;
    final unlocked = grades == null ? const <String>[] : _newRoutes(grades);
    final event = run.messageId == null ? null : campusMessage(run);
    final mini = campusMiniGameFor(run);
    final story = run.ledger
        .where((r) => campusRouteTasks.containsKey(r.$1) && r.$3 > 0)
        .firstOrNull;
    final storyNote = switch (story?.$1) {
      'contact' || 'referral' || 'pitch' => context.choose(
          'An invitation arrived: come sit in on the next lab meeting.',
          '收到回信了：下次组会，来旁听吧。'),
      'visit' => context.choose(
          'The lab saved you a desk. Your first pilot is ready to run.',
          '组里给你留了一个工位。下次可以亲手跑第一份小样。'),
      'pilot' => context.choose(
          'The pilot worked. Bring its first figure to the group.',
          '小样跑通了。下次把第一张图带去组会。'),
      'share' => context.choose(
          'Your first lab result is in the group notes.', '你的第一份成果写进了组会记录。'),
      'studyBuddy' => context.choose(
          'Your new study partner wants to host a whiteboard session together.',
          '学习搭子加了你好友，约好下次一起讲题。'),
      'teachBack' => context.choose(
          'Your classmates used your example on the problem set.',
          '同学们拿你画的例子解出了习题。'),
      _ => null,
    };
    final showMini = mini != null &&
        !run.memories.contains('activity:${mini.id}:${run.round}');
    final complete =
        event != null && run.ledger.any((row) => row.$1 == event.id);
    final scene = campusPunchlines[event?.id];
    final usedSample = complete && campusSampleBoosted(run, event);
    final lateWork = run.ledger.any((row) => row.$1.startsWith('late:'));
    final expression =
        campusReceiptExpression(run, character: appearance.character);
    final diary = event != null
        ? _eventResult(event, complete, lateWork)
        : lateWork
            ? context.choose(
                'Oops—I missed that deadline for real.', '坏了，那个截止时间我是真的没赶上。')
            : life > 0
                ? context.choose(
                    'I finished my coursework and still made time for myself.',
                    '我把作业交上了，也给自己留出了开心的时间。')
                : context.choose('I wrapped up another week and packed my bag.',
                    '我又稳稳过完了一周，把书包收好了。');
    final next = run.demo
        ? context.choose('Finish demo', '完成试玩')
        : switch (run.session) {
            3 when grades != null =>
              context.choose('Pick your track', '去选专业方向'),
            7 when grades != null => context.choose('Summer break!', '放暑假啦！'),
            9 when grades != null => context.choose('Open scrapbook', '翻开纪念册'),
            _ => grades != null
                ? context.choose('Next session', '进入下一段')
                : context.choose('Next week', '下一周'),
          };
    return PhaseLayout(
      surface: Colors.white,
      children: [
        CampusSceneCard(
          icon: Icons.celebration_outlined,
          eventId: event?.id ?? mini?.id,
          eyebrow: _weekWhen(context, run),
          title: context.choose('Sunday recap', '周日小结'),
          message: diary,
          appearance: appearance,
          expression: expression,
          trailing: TextButton.icon(
            key: const ValueKey('recap-next'),
            onPressed: busy ? null : () => _send('next', {'quick': true}),
            style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                foregroundColor: seafoam),
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward_rounded, size: 16),
            label: Text(next),
          ),
        ),
        const SizedBox(height: 8),
        _requiredPanel(),
        if (storyNote != null) _Paper(color: _mint, child: Text(storyNote)),
        if (showMini)
          _Paper(
            color: mini.snake ? _lilac : _mint,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(mini.snake ? Icons.sports_esports : Icons.vpn_key,
                  color: seafoam),
              title: Text(_say(context, mini.title),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(context.choose(
                  'Tap to play · up to +3 Life', '点开玩一局 · 最多生活 +3')),
              trailing: const Icon(Icons.play_arrow_rounded),
              onTap: busy ? null : () => _playMiniGame(mini),
            ),
          ),
        if (event?.relationship case final relationship?)
          if (run.relationshipChange != 0)
            Padding(
                padding: const EdgeInsets.only(top: 7),
                child: Text(context.choose(
                    'Affinity with ${relationship.contact.$1} ${_signed(run.relationshipChange)}',
                    '与${relationship.contact.$2}的好感度 ${_signed(run.relationshipChange)}'))),
        if (usedSample) ...[
          const SizedBox(height: 8),
          _Paper(
              color: _mint,
              child: Text(
                context.choose(
                    'My earlier sampling script paid off—I finished this research run in just 1 slot instead of 2.',
                    '上次留下的采样脚本真管用——原本两格的科研任务，我只花 1 格就跑完了。'),
                style: const TextStyle(
                    color: gameInk, fontWeight: FontWeight.w800),
              )),
        ],
        if (scene != null && complete)
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              avatar: const Icon(Icons.auto_awesome_rounded, size: 17),
              label: Text(_say(context, scene.keepsake)),
            ),
          ),
        const SizedBox(height: 9),
        if (unlocked.isNotEmpty) ...[
          _Paper(
              color: _butter,
              padding: const EdgeInsets.all(9),
              child: Row(children: [
                const CourseUnlockMark(),
                const SizedBox(width: 8),
                Expanded(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.choose('New routes unlocked!', '解锁新路线！'),
                        style: const TextStyle(fontWeight: FontWeight.w900)),
                    Text(unlocked.take(3).map(_shortCode).join(' · ')),
                    TextButton.icon(
                      onPressed: () {
                        final completed = CampusRun.fromJson(run.toJson())
                          ..transcript.addAll(grades!);
                        _showRoutes(campusOffer(completed),
                            completed: completed, unlocked: unlocked);
                      },
                      icon: const Icon(Icons.alt_route_rounded, size: 18),
                      label: Text(context.choose('See new routes', '看新路线')),
                    ),
                  ],
                )),
              ])),
          const SizedBox(height: 8),
        ],
        if (grades != null)
          ExpansionTile(
              title: Text(context.choose('Session grades', '本段成绩')),
              subtitle: Text(
                  '${_code(run.courses.first)} · ${grades[run.courses.first]}/100'),
              tilePadding: const EdgeInsets.symmetric(horizontal: 6),
              children: [
                for (final entry in grades.entries)
                  ListTile(
                      dense: true,
                      title: Text(_courseName(entry.key)),
                      trailing: Text('${entry.value}/100')),
              ]),
        for (final row in run.ledger) _ledgerRow(row, tasks),
        if (run.checkpoint != null) _rewindButton(),
      ],
    );
  }

  Future<void> _playMiniGame(CampusMiniGame game) async {
    final answers = await showDialog<List<int>>(
      context: context,
      builder: (_) =>
          CampusMiniGameDialog(game: game, variant: run.seed + run.round),
    );
    if (mounted && answers != null) {
      await _send('activity', {'id': game.id, 'moves': answers});
    }
  }

  Widget _rewindButton() => TextButton.icon(
      onPressed: busy
          ? null
          : () async {
              final rewind = await showDialog<bool>(
                context: context,
                builder: (sheet) => AlertDialog(
                  title: Text(sheet.choose(
                      'Return to the last checkpoint?', '回到上个检查点？')),
                  content: Text(sheet.choose(
                      'Replay from the latest choice or weekly plan. Progress after it will be replaced.',
                      '回到最近一次选择或排程之前。此后的校园进度会被替换。')),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(sheet, false),
                        child: Text(sheet.choose('Keep progress', '保留进度'))),
                    FilledButton(
                        onPressed: () => Navigator.pop(sheet, true),
                        child: Text(sheet.choose('Return', '回档'))),
                  ],
                ),
              );
              if (mounted && rewind == true) await _send('rewind');
            },
      icon: const Icon(Icons.history),
      label: Text(context.choose('Last checkpoint', '回到上个检查点')));

  String _eventResult(CampusMessage event, bool complete, bool lateWork) {
    final scene = campusPunchlines[event.id];
    final title = _say(context, event.title);
    final savedSample = run.ledger.any((row) => row.$1 == 'sample:${event.id}');
    final result = switch ((complete, savedSample, run.reply)) {
      (true, _, _) when event.relationship != null =>
        _say(context, event.relationship!.success),
      (true, _, _) when run.demo => context.choose(
          'I finished the full run and saved my baseline plot.',
          '我跑完了完整实验，把基线图存了下来。'),
      (true, _, _) => scene == null
          ? context.choose('I made time for “$title” and finished it.',
              '我挤出时间，把「$title」做完了。')
          : _say(context, scene.success),
      (_, true, _) => context.choose(
          'I saved a sampling script. My next 2-slot research task will only take 1 slot.',
          '我存下了采样脚本，下次两格的科研任务只要花 1 格。'),
      (_, _, 'skip') when run.demo =>
        context.choose('I left the GPU for another week.', '我把显卡和实验留到以后再排。'),
      (_, _, 'skip') => scene == null
          ? context.choose('I stuck to my plan and passed on “$title”.',
              '我按原计划走，先把「$title」放一放。')
          : _say(context, scene.decline),
      _ => context.choose('I ran out of time before I could finish “$title”.',
          '时间先用完了，我没来得及做完「$title」。'),
    };
    final details = [
      result,
      if (run.demo)
        run.ledger.any((row) => row.$1 == conTask.id)
            ? context.choose('I made the con check-in.', '我赶上了漫展检票。')
            : context.choose(
                'I didn’t make it to the con this week.', '这周我没去成漫展。'),
      if (lateWork)
        context.choose('I missed a coursework deadline.', '我有作业没赶上截止时间。'),
    ];
    return details.join(' ');
  }

  Widget _ledgerRow((String, String, int) row, List<CampusTask> tasks) {
    final (id, metric, value) = row;
    return ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 5),
        leading:
            Icon(_metrics[metric]!.$2, color: _metrics[metric]!.$3, size: 21),
        title: Text(_reason(id, tasks)),
        subtitle: value > 0 &&
                (tasks.any((t) => t.id == id) || id.startsWith('routine:'))
            ? Text(context.choose('✓ Handled', '✓ 已处理'),
                style: const TextStyle(
                    color: seafoam, fontWeight: FontWeight.w800))
            : null,
        trailing: value == 0 ? null : _ScoreBadge(value));
  }

  String _reason(String id, List<CampusTask> tasks) {
    if (id == 'deadline:checkpoint') {
      return context.choose('Required submission overdue', '必做提交逾期');
    }
    if (id == 'sanity:combo') {
      return context.choose('Coursework → rest combo', '作业后休息 · 连携加成');
    }
    if (id.startsWith('activity:')) {
      final game = campusMiniGames[id.substring(9)];
      if (game != null) return _say(context, game.title);
    }
    if (id == 'rest') return context.choose('Time set aside for rest', '留时间补觉');
    if (id == 'tired') return context.choose('No rest this week', '这周没留休息时间');
    if (id == 'board') return context.choose('Solved the board game', '解开桌游挑战');
    if (id == 'sanity:deadlines') {
      return context.choose('Deadline stress', '逾期压力');
    }
    if (id == 'sanity:rest') {
      return context.choose('At least two rest slots', '休息满两格');
    }
    if (id == 'sanity:overload') {
      return context.choose('No time to unwind', '没有放松时间');
    }
    if (id == 'sanity:social') {
      return context.choose('Completed a social activity', '完成一次社交活动');
    }
    if (id.startsWith('partial:')) {
      return context.choose(
          '${_taskLabel(id.substring(8), tasks)} · partial credit',
          '${_taskLabel(id.substring(8), tasks)} · 部分分');
    }
    if (id.startsWith('routine:course:')) {
      return context.choose('${_shortCode(id.substring(15))} · homework done',
          '${_shortCode(id.substring(15))} · 日常作业已完成');
    }
    if (id.startsWith('late:')) {
      return context.choose(
          '${_taskLabel(id.substring(5), tasks)} · deadline missed',
          '${_taskLabel(id.substring(5), tasks)} · 逾期');
    }
    if (id.startsWith('sample:')) {
      return context.choose(
          'Saved a sample for the next experiment', '保留实验采样脚本');
    }
    if (id.startsWith('carry:')) {
      final name = _taskLabel(id.substring(6), tasks);
      return context.choose('$name · moved to next week', '$name · 留到下周');
    }
    if (id.startsWith('pending:')) {
      final name = _taskLabel(id.substring(8), tasks);
      return context.choose('$name · still pending', '$name · 继续待补交');
    }
    if (id.startsWith('expired:') || id.startsWith('missed:')) {
      final name = _taskLabel(id.substring(id.indexOf(':') + 1), tasks);
      return context.choose('$name · expired', '$name · 已到期');
    }
    return _taskLabel(id, tasks);
  }

  Widget _sessionEnd() => PhaseLayout(
          actions:
              _button(context.choose('Continue', '继续'), () => _send('next')),
          children: [
            _heading(
                context.choose('Session grades', '本段成绩'),
                context.choose(
                    'Main section: ${_say(context, _grading[run.grading]!)}',
                    '主课班型：${_say(context, _grading[run.grading]!)}')),
            for (final id in run.courses)
              ListTile(
                  title: Text(_courseName(id)),
                  subtitle: Text(
                      '${_code(id)} · ${campusCredits(controller.catalog, id)} ${context.choose('credits', '学分')}'),
                  trailing: Text('${run.transcript[id]}/100',
                      style: sectionStyle(context))),
            if (run.doingPe)
              ListTile(
                  leading:
                      const Icon(Icons.check_circle_outline, color: softInk),
                  title: Text(
                      context.choose('PE ${run.pe}/8', '体育章 ${run.pe}/8'))),
          ]);

  Widget _track() => PhaseLayout(children: [
        _heading(
            context.choose('Choose your AMCS track', '选择 AMCS 方向'),
            context.choose(
                'The next year changes your course offers.', '大二的专业课池将随方向变化。')),
        _button(context.choose('Computer Science', '计算机科学 CS'),
            () => _chooseTrack('cs'),
            icon: Icons.code_rounded),
        const SizedBox(height: 10),
        _button(context.choose('Mathematics', '数学 MATH'),
            () => _chooseTrack('math'),
            icon: Icons.functions_rounded),
      ]);

  Future<void> _chooseTrack(String track) async {
    if (run.goal != 'gpa') {
      await _send('track', {'track': track});
      return;
    }
    final target = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          ListTile(
              title:
                  Text(sheet.choose('Choose my target course', '选一门我想攻克的课'))),
          for (final id in campusTargetOptions(track))
            ListTile(
              title: Text(_courseName(id)),
              subtitle: Text(_shortCode(id)),
              onTap: () => Navigator.pop(sheet, id),
            ),
        ]),
      ),
    );
    if (mounted && target != null) {
      await _send('track', {'track': track, 'targetCourse': target});
    }
  }

  Widget _summer() => PhaseLayout(
          actions: _button(context.choose('Confirm summer plan', '确认暑假计划'),
              () => _send('summer', {'path': _path, 'showcase': _showcase})),
          children: [
            _heading(
                context.choose('How will you spend summer?', '这个暑假怎么过？'),
                context.choose(
                    'Choose one main plan and bring something back in fall.',
                    '选一个主要安排，开学带回一件成果。')),
            for (final (id, title, detail, available) in [
              (
                'srs',
                ('SRS research', 'SRS 暑研'),
                ('+10 research · baseline or poster', '+10 科研 · 实验或海报'),
                CampusEngine.canTakeSummerPath(run, 'srs')
              ),
              (
                'intern',
                ('Internship', '暑期实习'),
                ('+8 life · mentor or portfolio', '+8 生活 · 导师或作品集'),
                CampusEngine.canTakeSummerPath(run, 'intern')
              ),
              (
                'personal',
                ('Personal project or break', '个人项目或休整'),
                ('Restore action slots to 8 · +2 Sanity', '行动格恢复到 8 · 理智 +2'),
                true
              ),
            ])
              RadioListTile<String>(
                  value: id,
                  groupValue: _path,
                  onChanged: busy || !available
                      ? null
                      : (value) => setState(() {
                            _path = value!;
                            _showcase = false;
                          }),
                  title: Text(_say(context, title)),
                  subtitle: Text(available
                      ? _say(context, detail)
                      : id == 'srs'
                          ? context.choose(
                              'Contact a mentor and earn 8 research',
                              '联系导师、积累 8 点科研')
                          : context.choose('Needs 8 life', '需要 8 生活'))),
            SwitchListTile(
                title: Text(switch (_path) {
                  'srs' => context.choose('Prepare a poster', '准备一张海报'),
                  'intern' =>
                    context.choose('Build a portfolio case', '整理进作品集'),
                  _ => context.choose('Make a small project', '做一个小项目'),
                }),
                value: _showcase,
                onChanged:
                    busy ? null : (value) => setState(() => _showcase = value)),
          ]);

  Widget _finale() => PhaseLayout(
          actions: _button(
              run.demo
                  ? context.choose('Replay demo', '重玩这个关卡')
                  : context.choose('Back to campus desk', '回到校园书桌'),
              run.demo ? widget.onReplay : widget.onHome),
          children: [
            _heading(
                context.choose(
                    run.demo
                        ? 'One week, three decisions'
                        : 'Junior fall, in the books',
                    run.demo ? '一周，三种选择' : '大三上，收进纪念册'),
                context.choose(
                    run.demo
                        ? 'Try the same interruption with a different plan.'
                        : 'My grades, projects, and favorite moments carried me here.',
                    run.demo
                        ? '用同一个存档换另一种排法。'
                        : '我一路攒下的课程、项目和校园经历，都收在这本纪念册里。')),
            if (!run.demo)
              CampusStatus(controller: controller, run: run, inline: true),
            if (run.checkpoint != null) _rewindButton(),
            if (run.demo) ...[
              _Paper(
                  color: _mint,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          context.choose(
                              'What carries into next week', '带进下一周的差别'),
                          style: const TextStyle(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      ..._demoConsequences().map((line) => Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(line),
                          )),
                    ],
                  )),
            ],
          ]);

  List<String> _demoConsequences() {
    const baseSlots = 2;
    final nextLabSlots = campusResearchSlots(run, baseSlots);
    final srs = CampusEngine.canTakeSummerPath(run, 'srs');
    final intern = CampusEngine.canTakeSummerPath(run, 'intern');
    return [
      if (nextLabSlots < baseSlots)
        context.choose(
            'My saved script cuts the next lab from $baseSlots slots to $nextLabSlots.',
            '我存下的脚本能把下一次科研插单从 $baseSlots 格缩到 $nextLabSlots 格。'),
      if (srs)
        context.choose(
            'Research ${run.research} · I met the 8-point threshold for Summer SRS.',
            '科研 ${run.research} · 我有了导师联系和申请暑研的研究准备。'),
      if (intern)
        context.choose(
            'Life ${run.life} · I met the 8-point threshold for a summer internship.',
            '生活 ${run.life} · 我达到了暑期实习的 8 点门槛。'),
      if (!srs && !intern && nextLabSlots == baseSlots)
        context.choose(
            'I ended this week without a saved script or a new summer opportunity.',
            '这周过完了，我还没留下采样脚本，也没解锁新的暑期机会。'),
    ];
  }
}

class CampusStatus extends StatelessWidget {
  const CampusStatus(
      {super.key, required this.controller, this.run, this.inline = false});
  final GameController controller;
  final CampusRun? run;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final state = run ?? controller.save?.campus;
    if (state == null) {
      return Center(
          child: Text(context.choose(
              'Start a campus run to see your records.', '开始校园生涯后查看记录。')));
    }
    final transcript = state.transcript;
    final summary = campusRouteSummary(controller.catalog, state);
    final ending = state.phase == CampusPhase.finale
        ? campusEnding(controller.catalog, state)
        : null;
    final gpa = summary.gpa;
    final progress = [
      if (!inline) _CampusVitals(state),
      if (!inline) ...[
        const SizedBox(height: 10),
        CampusRelationshipPanel(run: state, controller: controller),
        const SizedBox(height: 10),
      ],
      if (!inline && state.goal == 'balanced')
        _CampusGoalPreview(state.metrics),
      Panel(
          color: panelLift,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          state.studentName.isEmpty
                              ? _when(context, state)
                              : state.studentName,
                          style: sectionStyle(context)),
                      if (state.studentName.isNotEmpty)
                        Text(_when(context, state)),
                      const SizedBox(height: 6),
                      Text(_say(context, _goals[state.goal]!),
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      Text('GPA ${gpa == null ? '—' : gpa.toStringAsFixed(2)}'),
                    ]),
              ),
              const SizedBox(width: 8),
              CampusPortrait(
                  size: 68,
                  appearance:
                      controller.save?.appearance ?? const CampusAppearance(),
                  expression: ending == null
                      ? CampusExpression.neutral
                      : campusFinaleExpression(
                          reached: ending != CampusEnding.open,
                          recovering: ending == CampusEnding.recovery ||
                              ending == CampusEnding.unfinished)),
            ],
          )),
      const SizedBox(height: 10),
      Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ending == null
                  ? context.choose('My route progress', '我的路线进度')
                  : _say(context, ending.title),
              style: sectionStyle(context),
            ),
            if (ending != null) ...[
              const SizedBox(height: 4),
              Text(_say(context, ending.detail)),
              const SizedBox(height: 9),
              Text(
                  summary.reached
                      ? context.choose('Starting goal reached', '开局目标已达成')
                      : context.choose('Starting goal progress', '开局目标完成进度'),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
            const SizedBox(height: 6),
            for (final item in summary.milestones)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        item.done
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color: item.done ? seafoam : softInk,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_say(context, item.label),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          Text(_say(context, item.detail),
                              style: const TextStyle(color: softInk)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            if (state.phase == CampusPhase.finale &&
                summary.bonus.isNotEmpty) ...[
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final extra in summary.bonus)
                    Chip(
                      avatar: const Icon(Icons.star_rounded, size: 16),
                      label: Text(_say(context, extra)),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 10),
      ExpansionTile(
        title: Text(context.choose('How scores affect the route', '数值如何影响路线')),
        children: [
          ListTile(
              title: Text(context.choose(
                  'Energy is this week’s action slots (4–8). Rest restores slots for next week. Deadlines and working without rest cost Sanity.',
                  'Energy 是本周行动格（4–8）。休息补回下周行动格；逾期和连续不休息会消耗理智。'))),
          for (final result
              in CampusEnding.values.where((item) => item != CampusEnding.open))
            ListTile(
                title: Text(_say(context, result.title)),
                subtitle: Text(_say(context, result.detail))),
        ],
      ),
      Panel(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(context.choose('Milestones', '阶段进度'),
            style: sectionStyle(context)),
        const SizedBox(height: 7),
        Text(
            'EAP ${transcript.entries.where((entry) => entry.key.startsWith('EAP') && entry.value >= 60).length}/4 · Common Core ${transcript.entries.where((entry) => entry.key.startsWith('CCORE') && entry.value >= 60).length}/3 · PE ${state.pe}/8'),
      ])),
      if (state.memories.any(_keepsakes.containsKey) ||
          state.memories.any((id) => id.startsWith('keepsake:')))
        Padding(
            padding: const EdgeInsets.only(top: 9),
            child: Panel(
                child: Wrap(spacing: 7, runSpacing: 4, children: [
              for (final id in state.memories)
                if (_keepsakes[id] case final label?)
                  Chip(label: Text(_say(context, label)))
                else if (id.startsWith('keepsake:') &&
                    campusPunchlines.containsKey(id.substring(9)))
                  Chip(
                    avatar: const Icon(Icons.auto_awesome_rounded, size: 16),
                    label: Text(_say(
                        context, campusPunchlines[id.substring(9)]!.keepsake)),
                  )
            ]))),
      const SizedBox(height: 12),
      Text(context.choose('Course record', '课程记录'),
          style: sectionStyle(context)),
      for (final row in transcript.entries)
        ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(campusCode(controller.catalog, row.key)),
            trailing: Text('${row.value}/100')),
    ];
    return inline
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: progress)
        : ListView(padding: semesterPadding, children: progress);
  }
}

const _keepsakes = {
  'roommate': ('Roommate game night', '室友桌游夜'),
  'poster': ('Research poster', '研究海报'),
  'sample': ('Sampling script', '采样脚本'),
  'replicatedSample': ('Replicated lab result', '复跑验证成果'),
  'keepsake:sortRush': ('Garden maze', '花园迷宫'),
  'keepsake:micEncore': ('Backstage arcade', '后台街机'),
  'keepsake:cultureBooth': ('Culture expo stall', '文化展摊位'),
  'mentor': ('Internship mentor', '实习导师'),
  'portfolio': ('Portfolio case', '作品集案例'),
  'project': ('Personal project', '个人项目'),
  'holiday': ('Summer postcard', '暑假明信片'),
};
