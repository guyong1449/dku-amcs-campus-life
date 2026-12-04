import '../models/campus_run.dart';
import '../models/game.dart';
import 'campus_catalog.dart';

class CampusRule {
  const CampusRule(
      {this.before = const [],
      this.withCourse = const [],
      this.excludes = const [],
      this.year = 1});

  // Each inner list is a choice (OR); all outer groups must pass (AND).
  final List<List<String>> before;
  final List<List<String>> withCourse;
  final List<String> excludes;
  final int year;
}

// Class of 2026 and Beyond — Course Offering List ALL, columns X–Y,
// cross-checked against the AMCS CS and Math tabs. These are the rules
// relevant to courses in the campus game, with local IDs for course aliases.
const calculus = ['MATH101B', 'MATH105'];
const mathFoundations = ['MATH205', 'MATH206'];
const computing = ['CS101', 'CS201', 'STAT102'];
const campusRules = <String, CampusRule>{
  'CS208': CampusRule(before: [
    ['CS201', 'INFOSCI201']
  ]),
  'MATH101': CampusRule(excludes: ['MATH105']),
  'MATH317': CampusRule(before: [
    ['MATH201'],
    ['MATH202'],
    ['MATH206']
  ]),
  'MATH404': CampusRule(before: [mathFoundations]),
  'MATH407': CampusRule(before: [
    ['MATH201'],
    ['MATH202']
  ]),
  'MATH408': CampusRule(before: [
    ['MATH201'],
    ['MATH202']
  ]),
  'MATH411': CampusRule(before: [calculus, mathFoundations]),
  'MATH412': CampusRule(before: [
    ['MATH202'],
    ['MATH308']
  ]),
  'MATH413': CampusRule(before: [
    ['MATH302'],
    ['MATH303'],
    ['MATH403']
  ]),
  'MATH414': CampusRule(before: [
    ['MATH201'],
    ['MATH202']
  ]),
  'MATH450': CampusRule(before: [
    ['MATH308']
  ]),
  'CS101': CampusRule(excludes: ['STAT102', 'CS201']),
  'STAT102': CampusRule(excludes: ['CS101']),
  'CS203': CampusRule(withCourse: [
    ['CS201', 'MATH202']
  ]),
  'CS204': CampusRule(before: [
    ['CS201']
  ]),
  'CS205': CampusRule(before: [
    ['CS201']
  ]),
  'CS303': CampusRule(before: [
    ['CS201'],
    ['MATH202'],
    mathFoundations
  ]),
  'CS306': CampusRule(before: [
    ['CS201']
  ], withCourse: [
    ['CS205']
  ]),
  'CS307': CampusRule(before: [
    ['CS201']
  ]),
  'CS308': CampusRule(before: [
    ['CS201'],
    ['CS203', 'MATH205', 'MATH206']
  ]),
  'CS309': CampusRule(before: [
    ['MATH201'],
    ['MATH202'],
    ['MATH206'],
    ['CS201']
  ], excludes: [
    'MATH405'
  ]),
  'CS310': CampusRule(before: [
    ['CS201']
  ]),
  'CS311': CampusRule(before: [
    ['CS205']
  ]),
  'CS320': CampusRule(before: [
    ['CS101', 'CS201']
  ]),
  'CS401': CampusRule(before: [
    ['CS301', 'CS306', 'CS308', 'CS310', 'CS311']
  ]),
  'CS403': CampusRule(before: [
    ['CS205']
  ]),
  'CS404': CampusRule(before: [
    ['CS205']
  ]),
  'CS405': CampusRule(before: [
    ['CS205'],
    ['CS306']
  ]),
  'CS406': CampusRule(before: [
    ['CS201'],
    ['CS203']
  ]),
  'MATH105': CampusRule(excludes: ['MATH101', 'MATH101B']),
  'MATH101A': CampusRule(excludes: ['MATH105']),
  'MATH101B': CampusRule(before: [
    ['MATH101A']
  ], excludes: [
    'MATH105'
  ]),
  'MATH201': CampusRule(before: [calculus]),
  'MATH202': CampusRule(before: [calculus]),
  'MATH203': CampusRule(before: [calculus]),
  'MATH206': CampusRule(before: [calculus], excludes: ['MATH205']),
  'MATH301': CampusRule(before: [
    ['MATH201'],
    ['MATH202'],
    mathFoundations
  ]),
  'MATH302': CampusRule(before: [
    computing,
    ['MATH201'],
    ['MATH202']
  ], excludes: [
    'MATH304'
  ]),
  'MATH303': CampusRule(before: [
    ['MATH201'],
    ['MATH202']
  ]),
  'MATH306': CampusRule(before: [
    ['MATH203', 'MATH205']
  ]),
  'MATH307': CampusRule(before: [
    ['MATH201'],
    ['MATH202'],
    ['MATH203']
  ]),
  'MATH308': CampusRule(before: [
    ['MATH203', 'MATH206', 'STAT211']
  ]),
  'MATH401': CampusRule(before: [
    ['MATH202']
  ]),
  'MATH403': CampusRule(before: [
    ['MATH303'],
    ['MATH308']
  ]),
  'MATH405': CampusRule(before: [
    ['MATH201'],
    ['MATH202'],
    mathFoundations
  ], excludes: [
    'CS309'
  ]),
  'MATH406': CampusRule(before: [
    ['MATH201'],
    ['MATH202']
  ]),
  'MATH409': CampusRule(before: [
    ['MATH202']
  ], year: 3),
  'PHYS121': CampusRule(before: [calculus]),
  'IS205': CampusRule(before: [
    ['PHYS121', 'CHEM110', 'BIOL110']
  ]),
  'STAT301': CampusRule(before: [
    ['MATH201'],
    mathFoundations
  ]),
  'CCORE201': CampusRule(before: [
    ['CCORE101']
  ], year: 2),
  'CCORE202': CampusRule(before: [
    ['CCORE201']
  ], year: 3),
  // A/B classes are reserved as linked sessions rather than double-booked.
  'EAP101B': CampusRule(before: [
    ['EAP101A']
  ]),
  'EAP102A': CampusRule(before: [
    ['EAP101B']
  ]),
  'EAP102B': CampusRule(before: [
    ['EAP102A']
  ]),
};

enum GateKind { before, together, excluded, year }

typedef CourseGate = ({GateKind kind, List<String> ids, int year});

bool campusPassed(CampusRun run, String id) =>
    (run.transcript[id] ?? 0) >= 60 ||
    (id == 'MATH101B' && (run.transcript['MATH101'] ?? 0) >= 60);

List<CourseGate> campusGates(CampusRun run, String id,
    [Iterable<String> enrolled = const []]) {
  final rule = campusRules[id];
  if (rule == null) return const [];
  return [
    if (run.year < rule.year)
      (kind: GateKind.year, ids: const <String>[], year: rule.year),
    for (final group in rule.before)
      if (!group.any((course) => campusPassed(run, course)))
        (kind: GateKind.before, ids: group, year: 0),
    for (final group in rule.withCourse)
      if (!group.any(
          (course) => campusPassed(run, course) || enrolled.contains(course)))
        (kind: GateKind.together, ids: group, year: 0),
    for (final excluded in rule.excludes)
      if (campusPassed(run, excluded) || enrolled.contains(excluded))
        (kind: GateKind.excluded, ids: [excluded], year: 0),
  ];
}

typedef CampusMilestone = ({
  String id,
  CampusCopy label,
  CampusCopy detail,
  bool done,
});

typedef CampusRouteSummary = ({
  String goal,
  String targetCourse,
  double? gpa,
  List<String> missingPrereqs,
  List<CampusMilestone> milestones,
  List<CampusCopy> bonus,
  bool reached,
});

List<String> campusTargetOptions(String? track) =>
    track == 'math' ? const ['MATH308', 'MATH303'] : const ['CS306', 'CS310'];

String campusTargetCourse(CampusRun run) {
  final options = campusTargetOptions(run.track);
  return options.contains(run.targetCourse) ? run.targetCourse! : options.first;
}

double? campusGpa(GameCatalog catalog, CampusRun run) {
  final transcript = run.transcript;
  if (transcript.isEmpty) return null;
  final credits =
      transcript.keys.fold(0, (sum, id) => sum + campusCredits(catalog, id));
  if (credits == 0) return null;
  final points = transcript.entries.fold(
      0.0,
      (sum, row) =>
          sum +
          campusCredits(catalog, row.key) *
              (switch (row.value) {
                >= 90 => 4.0,
                >= 85 => 3.7,
                >= 80 => 3.3,
                >= 75 => 3.0,
                >= 70 => 2.7,
                >= 65 => 2.3,
                >= 60 => 2.0,
                _ => 0.0
              }));
  return points / credits;
}

List<String> campusDistinctLifeStories(CampusRun run) {
  final stories = <String>{};
  for (final memory in run.memories) {
    final category = switch (memory) {
      'roommate' ||
      'keepsake:diceThesis' ||
      'keepsake:expo' ||
      'keepsake:farewell' =>
        'tabletop',
      'keepsake:shuttle' || 'keepsake:exhibit' => 'culture',
      'keepsake:washerUnion' => 'dorm',
      'keepsake:dumplingAlibi' => 'food',
      'portfolio' || 'mentor' => 'career',
      'holiday' => 'holiday',
      'keepsake:sortRush' => 'service',
      'keepsake:micEncore' => 'music',
      'keepsake:cultureBooth' || 'keepsake:cultureAfterparty' => 'culture',
      'bond:friendship' || 'bond:romance' => 'relationships',
      'bond:club' => 'clubs',
      _ when memory.startsWith('board:') => 'tabletop',
      _ => null,
    };
    if (category != null) stories.add(category);
  }
  return stories.toList();
}

bool campusHasProject(CampusRun run) =>
    campusPassed(run, 'PROJECT') ||
    run.memories
        .any((id) => const {'project', 'poster', 'portfolio'}.contains(id));

bool campusHasResearchShowcase(CampusRun run) =>
    run.memories.any((id) => const {
          'poster',
          'replicatedSample',
          'keepsake:gpuAuction',
          'keepsake:posterBlank',
          'keepsake:seminar',
          'keepsake:hackSprint',
        }.contains(id));

bool campusHasResearchStory(CampusRun run) {
  final evidence = run.memories.contains('lab:baseline') &&
      run.memories.contains('lab:compared');
  final shared = run.memories.any(const {
    'researchShared',
    'poster',
    'keepsake:posterBlank',
    'keepsake:seminar'
  }.contains);
  return evidence && shared;
}

bool campusHasLifeFollowUp(CampusRun run) => run.memories.any(const {
      'lifeFollowUp',
      'keepsake:farewell',
      'keepsake:cultureAfterparty'
    }.contains);
const campusLifeStoryMinimum = 2;
const campusStudyEndingMinimum = 75;
const campusRoutePointsMinimum = 24;
const campusBalanceStudy = 65;
const campusBalanceLife = 12;
const campusBalanceEnergy = 6;
const campusBalanceSanity = 5;

enum CampusEnding {
  recovery(
    ('A semester to breathe', '留一段时间喘口气'),
    (
      'Energy ≤ 4 or Sanity ≤ 2. I made room for recovery.',
      '行动格 ≤ 4 或理智 ≤ 2。我先为恢复状态留出时间。'
    ),
  ),
  unfinished(
    ('The assignments that stayed with me', '那几份还没交出去的作业'),
    ('Two or more required submissions remain overdue.', '仍有至少两项必做提交没有补上。'),
  ),
  research(
    ('The result I can explain', '这组结果，我讲得清楚'),
    (
      'Research ≥ 24, a baseline, a controlled comparison and a result I shared.',
      '科研 ≥ 24，完成基线、对照实验和成果分享。'
    ),
  ),
  academic(
    ('A course worth the climb', '我拿下了目标课'),
    (
      'Study ≥ 75, GPA ≥ 3.50, and my target course passed.',
      '学业 ≥ 75、GPA ≥ 3.50，并且通过了目标课。'
    ),
  ),
  life(
    ('People I’ll keep in touch with', '以后也会联系的人'),
    (
      'Life ≥ 24, two kinds of campus stories and a follow-up invitation.',
      '生活 ≥ 24、两类校园经历，并赴过一次后续邀约。'
    ),
  ),
  romance(
    ('Our first weekend together', '这个周末，和你一起'),
    (
      'We met, spent time together and both chose to be a couple.',
      '从第一次认识到单独约会，我们都愿意正式交往。'
    ),
  ),
  balanced(
    ('A week that felt like mine', '这种校园生活刚刚好'),
    (
      'Study ≥ $campusBalanceStudy, '
          'Life ≥ $campusBalanceLife, Energy ≥ $campusBalanceEnergy, and Sanity ≥ $campusBalanceSanity.',
      '学业 ≥ $campusBalanceStudy、生活 ≥ $campusBalanceLife、'
          '行动格 ≥ $campusBalanceEnergy、理智 ≥ $campusBalanceSanity。'
    ),
  ),
  open(
    ('The next page is mine', '下一页由我来写'),
    (
      'My record shows what I built and what I can pick up next.',
      '成绩单和纪念册记录了我的收获，也留下了下次可以继续的事。'
    ),
  );

  const CampusEnding(this.title, this.detail);
  final CampusCopy title;
  final CampusCopy detail;
}

CampusEnding campusEnding(GameCatalog catalog, CampusRun run) {
  if (run.energy <= 4 || run.sanity <= 2) return CampusEnding.recovery;
  if (run.pendingDeadlines.length >= 2) return CampusEnding.unfinished;
  final research =
      run.research >= campusRoutePointsMinimum && campusHasResearchStory(run);
  final academic = run.study >= campusStudyEndingMinimum &&
      (campusGpa(catalog, run) ?? 0) >= 3.50 &&
      campusPassed(run, campusTargetCourse(run));
  final life = run.life >= campusRoutePointsMinimum &&
      campusDistinctLifeStories(run).length >= campusLifeStoryMinimum &&
      campusHasLifeFollowUp(run);
  final balanced = _balancedMilestones(run).every((item) => item.done);
  final romance =
      campusDateSteps.keys.every((id) => run.memories.contains('met:$id'));
  return switch (run.goal) {
    'romance' when romance => CampusEnding.romance,
    'research' when research => CampusEnding.research,
    'gpa' when academic => CampusEnding.academic,
    'life' when life => CampusEnding.life,
    'balanced' when balanced => CampusEnding.balanced,
    _ when research => CampusEnding.research,
    _ when academic => CampusEnding.academic,
    _ when life => CampusEnding.life,
    _ when romance => CampusEnding.romance,
    _ when balanced => CampusEnding.balanced,
    _ => CampusEnding.open,
  };
}

List<CampusMilestone> _balancedMilestones(CampusRun run) => [
      (
        id: 'study',
        label: (
          'Keep Study at $campusBalanceStudy+',
          '学业至少 $campusBalanceStudy'
        ),
        detail: (
          'Study ${run.study}/$campusBalanceStudy',
          '学业 ${run.study}/$campusBalanceStudy'
        ),
        done: run.study >= campusBalanceStudy,
      ),
      (
        id: 'interests',
        label: ('Make time for campus life', '给校园生活留点时间'),
        detail: (
          'Life ${run.life}/$campusBalanceLife',
          '生活 ${run.life}/$campusBalanceLife'
        ),
        done: run.life >= campusBalanceLife,
      ),
      (
        id: 'wellbeing',
        label: ('Make time to recover', '留出恢复时间'),
        detail: (
          'Energy ${run.energy}/$campusBalanceEnergy · Sanity ${run.sanity}/$campusBalanceSanity',
          '行动格 ${run.energy}/$campusBalanceEnergy · 理智 ${run.sanity}/$campusBalanceSanity'
        ),
        done: run.energy >= campusBalanceEnergy &&
            run.sanity >= campusBalanceSanity,
      ),
    ];

CampusRouteSummary campusRouteSummary(GameCatalog catalog, CampusRun run) {
  final target = campusTargetCourse(run);
  final targetCode =
      campusCode(catalog, target).replaceFirst('COMPSCI ', 'CS ');
  final gpa = campusGpa(catalog, run);
  final gates = campusGates(run, target, run.courses);
  final missingPrereqs = [
    for (final gate in gates)
      if (gate.kind == GateKind.before || gate.kind == GateKind.together)
        gate.ids
            .map(
                (id) => campusCode(catalog, id).replaceFirst('COMPSCI ', 'CS '))
            .join('/'),
  ];
  final targetPassed = campusPassed(run, target);
  final targetUnlocked = gates.isEmpty;
  final hasProject = campusHasProject(run);
  final hasShowcase = campusHasResearchShowcase(run);
  final hasResearchStory = campusHasResearchStory(run);
  final lifeStories = campusDistinctLifeStories(run);
  final gpaOk = gpa != null && gpa >= 3.50;
  final milestones = switch (run.goal) {
    'gpa' => <CampusMilestone>[
        (
          id: 'study',
          label: ('Keep recent Study at 75+', '近期学业达到 75'),
          detail: (
            'Study ${run.study}/$campusStudyEndingMinimum',
            '学业 ${run.study}/$campusStudyEndingMinimum'
          ),
          done: run.study >= campusStudyEndingMinimum,
        ),
        (
          id: 'gpa',
          label: ('Keep GPA at 3.50+', '守住 GPA 3.50+'),
          detail: (
            gpa == null
                ? 'Current GPA: — / 3.50'
                : 'Current GPA: ${gpa.toStringAsFixed(2)} / 3.50',
            gpa == null
                ? '当前 GPA：— / 3.50'
                : '当前 GPA：${gpa.toStringAsFixed(2)} / 3.50',
          ),
          done: gpaOk,
        ),
        (
          id: 'prereqs',
          label: ('Unlock $targetCode', '解锁目标课 $targetCode'),
          detail: (
            targetUnlocked
                ? 'Prerequisites ready for $targetCode'
                : 'Missing: ${missingPrereqs.join(', ')}',
            targetUnlocked
                ? '$targetCode 先修已齐，可以选课'
                : '还缺先修：${missingPrereqs.join('、')}',
          ),
          done: targetUnlocked || targetPassed,
        ),
        (
          id: 'target',
          label: ('Pass $targetCode', '攻克并修完 $targetCode'),
          detail: (
            targetPassed
                ? '$targetCode passed (${run.transcript[target]}/100)'
                : 'Pass $targetCode before Junior Fall ends',
            targetPassed
                ? '$targetCode 已通过（${run.transcript[target]}/100）'
                : '在大三上结束前修完 $targetCode',
          ),
          done: targetPassed,
        ),
      ],
    'research' => <CampusMilestone>[
        for (final (id, label, detail) in [
          (
            'lab:baseline',
            ('Record the baseline', '跑完并记录基线'),
            (
              'Use the same dataset and hardware for both runs.',
              '固定数据、硬件和批大小，记下吞吐和延迟。'
            )
          ),
          (
            'lab:compared',
            ('Compare one change', '只改一个因素跑对照'),
            (
              'Keep the baseline settings and record the difference.',
              '用同一套评测条件对照，记录改动前后的差异。'
            )
          )
        ])
          (
            id: id,
            label: label,
            detail: detail,
            done: run.memories.contains(id)
          ),
        (
          id: 'fullRun',
          label: ('Build research momentum', '跑完完整实验，积累科研进度'),
          detail: (
            'Research ${run.research}/$campusRoutePointsMinimum',
            '科研进度 ${run.research}/$campusRoutePointsMinimum',
          ),
          done: run.research >= campusRoutePointsMinimum,
        ),
        (
          id: 'showcase',
          label: ('Run an experiment and share it', '做过实验，并分享成果'),
          detail: (
            hasResearchStory
                ? 'Result recorded (SRS presentation / poster / GPU benchmark)'
                : 'Run an experiment, then show it at a poster session or rehearsal',
            hasResearchStory ? '已完成实验和成果展示' : '跑基线、做同条件对照，再去组会或暑研展示',
          ),
          done: hasResearchStory,
        ),
      ],
    'romance' => <CampusMilestone>[
        for (final step in campusDateSteps.entries)
          (
            id: step.key,
            label: step.value,
            detail: run.memories.contains('met:${step.key}')
                ? ('In our diary', '已经写进日记')
                : ('Upcoming invitation', '等待下一次邀约'),
            done: run.memories.contains('met:${step.key}')
          ),
      ],
    'life' => <CampusMilestone>[
        (
          id: 'lifeScore',
          label: ('Enjoy campus life', '把校园生活过热乎'),
          detail: (
            'Life ${run.life}/$campusRoutePointsMinimum',
            '生活 ${run.life}/$campusRoutePointsMinimum',
          ),
          done: run.life >= campusRoutePointsMinimum,
        ),
        (
          id: 'stories',
          label: ('Collect two kinds of campus stories', '留下两类校园经历'),
          detail: (
            '${lifeStories.length}/$campusLifeStoryMinimum kinds of stories',
            '已留下 ${lifeStories.length}/$campusLifeStoryMinimum 类校园经历',
          ),
          done: lifeStories.length >= campusLifeStoryMinimum,
        ),
        (
          id: 'followUp',
          label: ('Take a follow-up invitation', '赴一次后续邀约'),
          detail: (
            'Help at a stall or get to know someone, then meet again',
            '一起摆摊或认识朋友，再赴下一次约'
          ),
          done: campusHasLifeFollowUp(run),
        ),
      ],
    _ => _balancedMilestones(run),
  };

  final bonus = <CampusCopy>[
    if (run.goal != 'gpa' && gpaOk)
      (
        'Bonus · Honor GPA (${gpa.toStringAsFixed(2)})',
        '额外达成 · 高绩点（GPA ${gpa.toStringAsFixed(2)}）'
      ),
    if (run.goal != 'research' && hasShowcase)
      ('Bonus · Research artifact saved', '额外达成 · 留下科研成果'),
    if (run.goal != 'life' && lifeStories.length >= 2)
      (
        'Bonus · ${lifeStories.length} campus stories collected',
        '额外达成 · 收集 ${lifeStories.length} 段校园经历'
      ),
    if (run.goal != 'balanced' && hasProject)
      ('Bonus · Personal project completed', '额外达成 · 完成一个项目'),
  ];

  return (
    goal: run.goal,
    targetCourse: target,
    gpa: gpa,
    missingPrereqs: missingPrereqs,
    milestones: milestones,
    bonus: bonus,
    reached: milestones.every((item) => item.done),
  );
}
