import '../models/campus_run.dart';
import '../models/campus_relationship.dart';
import '../models/game.dart';
import 'campus_requirements.dart';
import 'amcs_courses.dart';

typedef CampusCopy = (String, String);
typedef CampusOffer = ({
  List<String> choices,
  Map<String, List<String>> plans,
  List<String> locked,
  String? elective
});

const campusCore = <String, (String, CampusCopy, int)>{
  'MATH101': ('MATH 101', ('Introductory Calculus', '微积分导论'), 4),
  'CS208': ('COMPSCI 208', ('Computer Graphics', '计算机图形学'), 4),
  'MATH407': ('MATH 407', ('General Relativity', '广义相对论'), 4),
  'MATH411': ('MATH 411', ('Stochastic Process for Finance', '金融随机过程'), 4),
  'MATH413': ('MATH 413', ('Scientific Computing', '科学计算'), 4),
  'MATH414': ('MATH 414', ('Optimization and Control', '优化与控制'), 4),
  'WOC211': ('WOC 211', ('Developing a Research Proposal', '撰写研究计划'), 2),
  'WOC201': ('WOC 201', ('Academic Writing 1', '学术写作一'), 2),
  'WOC202': ('WOC 202', ('Academic Writing 2', '学术写作二'), 2),
  'EAP101A': ('EAP 101A', ('Writing about Language Learning A', '语言学习写作 A'), 2),
  'EAP101B': ('EAP 101B', ('Writing about Language Learning B', '语言学习写作 B'), 2),
  'EAP102A': ('EAP 102A', ('Writing about Cultural Learning A', '文化学习写作 A'), 2),
  'EAP102B': ('EAP 102B', ('Writing about Cultural Learning B', '文化学习写作 B'), 2),
  'WRIT': ('Writing', ('First-year writing seminar', '大一写作课'), 2),
  'WOC': ('WOC', ('Academic communication elective', '学术交流选修'), 2),
  'CCORE101': ('GChina · CCORE 101', ('China in the World', '世界中的中国'), 4),
  'CCORE201': (
    'GCC · CCORE 201',
    ('Global Challenges in Science, Technology, and Health', '科学、技术与健康的全球挑战'),
    4
  ),
  'CCORE202': (
    'CC3 · CCORE 202',
    ('Ethics, Citizenship & the Examined Life', '伦理、公民身份与反思的人生'),
    4
  ),
  'PROJECT': ('Project', ('AMCS project studio', 'AMCS 项目工作坊'), 4),
  'MATH105': ('MATH 105', ('Calculus', '微积分'), 4),
  'STAT102': ('STATS 102', ('Introduction to Data Science', '数据科学导论'), 4),
  'STAT101': ('STATS 101', ('Applied Statistical Methods', '应用统计方法'), 4),
  'CHEM110': ('CHEM 110', ('Integrated Science · Chemistry', '综合科学 · 化学'), 4),
  'BIOL110': ('BIOL 110', ('Integrated Science · Biology', '综合科学 · 生物'), 4),
  'ARHU101': (
    'ARHU 101',
    ('Art of Interpretation · Written Texts', '阐释艺术 · 文本'),
    4
  ),
  'ARHU102': (
    'ARHU 102',
    ('Art of Interpretation · Images and Sound', '阐释艺术 · 图像与声音'),
    4
  ),
  'ECON101': ('ECON 101', ('Principles of Economics', '经济学原理'), 4),
  'SOSC101': (
    'SOSC 101',
    ('Foundational Questions in Social Science', '社会科学基础问题'),
    4
  ),
  'ELECTIVE': ('Seminar', ('Open elective seminar', '开放选修研讨课'), 4),
};

String campusCode(GameCatalog catalog, String id) =>
    campusCore[id]?.$1 ??
    catalog.courses[id]?.code ??
    id.replaceFirstMapped(RegExp(r'^([A-Z]+)(?=\d)'), (m) => '${m[1]} ');
int campusCredits(GameCatalog catalog, String id) =>
    amcsCourses[id]?.credits ??
    campusCore[id]?.$3 ??
    catalog.courses[id]!.credits;

int campusSessionLimit(CampusRun run) => run.session == 0 ? 8 : 10;

int campusLoad(GameCatalog catalog, Iterable<String> courses) => courses
    .where((id) => id != 'PE')
    .fold(0, (sum, id) => sum + campusCredits(catalog, id));

CampusOffer campusOffer(CampusRun run) {
  final math = run.track == 'math';
  final (preferred, candidates) = switch (run.session) {
    0 => (const <String>[], ['CS101', 'MATH105', 'STAT102', 'PHYS121']),
    1 => (['CCORE101'], ['MATH105', 'CS101', 'STAT102', 'PHYS121']),
    2 => (['MATH202'], ['MATH201', 'CS201', 'MATH105', 'PHYS121']),
    3 => (['IS205', 'PHYS121'], ['CS201', 'MATH201', 'PHYS121', 'MATH105']),
    4 => (
        ['MATH206'],
        math
            ? ['MATH203', 'MATH303', 'MATH201']
            : ['CS205', 'CS203', 'CS201', 'CS101']
      ),
    5 => (
        ['CCORE201'],
        math
            ? ['MATH303', 'MATH203', 'MATH201']
            : ['CS203', 'CS205', 'CS201', 'CS101']
      ),
    6 => (
        ['MATH302'],
        math
            ? ['MATH307', 'MATH308', 'MATH301']
            : ['CS306', 'CS310', 'CS311', 'CS205', 'CS201']
      ),
    7 => (
        [math ? 'MATH308' : 'CS308'],
        math
            ? ['MATH307', 'MATH401', 'STAT301']
            : ['CS308', 'CS205', 'CS203', 'CS204', 'CS201']
      ),
    8 => (
        ['CCORE202'],
        math
            ? ['MATH401', 'MATH409', 'MATH306']
            : ['CS320', 'CS309', 'CS306', 'MATH301']
      ),
    _ => (
        ['PROJECT'],
        math
            ? ['MATH403', 'MATH405', 'MATH406']
            : ['CS403', 'CS404', 'CS310', 'CS406']
      ),
  };
  const eap = ['EAP101A', 'EAP101B', 'EAP102A', 'EAP102B'];
  final language = eap.where((id) => !campusPassed(run, id)).firstOrNull;
  final core = run.session >= 8
      ? 'CCORE202'
      : run.session >= 5
          ? 'CCORE201'
          : run.session >= 1
              ? 'CCORE101'
              : null;
  const coreOrder = ['CCORE101', 'CCORE201', 'CCORE202'];
  final requiredCore = core == null
      ? null
      : coreOrder
          .take(coreOrder.indexOf(core) + 1)
          .where((id) => !campusPassed(run, id) && campusGates(run, id).isEmpty)
          .firstOrNull;
  final reserved = [
    if (requiredCore != null) requiredCore,
    if (language != null) language,
    if (run.session == 0) 'WRIT',
  ];
  final elective = language == null && run.session > 0
      ? ['WOC211', 'WOC201', 'WOC202']
          .where((id) => !campusPassed(run, id))
          .firstOrNull
      : null;
  final fallback = {
    ...preferred,
    ...candidates,
    'MATH105',
    'CS201',
    'MATH202',
    'MATH201',
    'MATH206',
    'PHYS121',
    'IS205',
    'CS205',
    'CS203',
    'MATH203',
    'CS101',
    'STAT102',
    'STAT301',
    'MATH301',
    'MATH306',
    'CHEM110',
    'BIOL110',
    'STAT101',
    'ARHU101',
    'ARHU102',
    'ECON101',
    'SOSC101',
    'ELECTIVE',
    ...amcsCourses.keys,
  };
  final pool = run.session == 0
      ? {...candidates, 'CHEM110', 'BIOL110', 'ARHU101', ...amcsCourses.keys}
      : {...candidates, ...fallback};
  final options = pool
      .where((id) =>
          !reserved.contains(id) &&
          (!campusPassed(run, id) || id == 'ELECTIVE'))
      .toList();
  final plans = <String, List<String>>{};
  for (final main in options) {
    final roster = [main, ...reserved];
    final open = run.session != 0 && requiredCore == null;
    if (!open) {
      if (campusGates(run, main, reserved).isEmpty) plans[main] = roster;
      continue;
    }
    // A co-requisite can use the second four-credit slot, displacing the
    // suggested companion rather than exceeding the session credit limit.
    for (final companion in fallback) {
      if (companion == main ||
          reserved.contains(companion) ||
          (campusPassed(run, companion) && companion != 'ELECTIVE')) {
        continue;
      }
      final paired = [...roster, companion];
      if (campusGates(run, main, [companion, ...reserved]).isEmpty &&
          campusGates(run, companion, roster).isEmpty) {
        plans[main] = paired;
        break;
      }
    }
  }

  // Session 1 has just one four-credit seat. Other sessions can use a
  // second 4-credit course, with one optional 2-credit section.
  return (
    choices: plans.keys.toList(),
    plans: plans,
    locked: pool
        .where((id) => !campusPassed(run, id) && !plans.containsKey(id))
        .toList(),
    elective: elective,
  );
}

const campusSeatSeconds = 9;

bool campusSeatOpen(int index, int beat, {required bool crowded}) {
  if (beat < 0 || beat >= campusSeatSeconds) return false;
  // Popular sections release returned seats twice during the round.
  if (crowded) return beat == 3 || beat == 4 || beat == 7 || beat == 8;
  return (beat + index) % 4 < 3;
}

List<String>? campusSeatPlan(CampusRun run, CampusOffer offer, String main,
    {String? companion}) {
  final base = offer.plans[main];
  if (base == null) return null;
  // Core, writing, language and required co-requisites come with the main
  // section. An optional second four-credit seat has to be won separately.
  final last = base.last;
  final hasPairSlot = base.length > 1 &&
      !last.startsWith('EAP') &&
      !last.startsWith('CCORE') &&
      last != 'WRIT';
  if (!hasPairSlot) return companion == null ? base : null;
  final reserved = base.take(base.length - 1).toList();
  if (companion == null) {
    return campusGates(run, main, reserved.skip(1)).isEmpty ? reserved : base;
  }
  if (!offer.choices.contains(companion)) return null;
  final plan = [...reserved, companion];
  if (plan.toSet().length != plan.length ||
      campusGates(run, main, plan.where((id) => id != main).toList())
          .isNotEmpty ||
      campusGates(run, companion, plan.where((id) => id != companion).toList())
          .isNotEmpty) {
    return null;
  }
  return plan;
}

class CampusTask {
  const CampusTask(
      this.id, this.title, this.detail, this.metric, this.ap, this.points,
      {this.from = 0,
      this.until = 8,
      this.course,
      this.contiguous = false,
      this.contactBond});
  final String id;
  final CampusCopy title;
  final CampusCopy detail;
  final String metric;
  final int ap;
  final int points;
  final int from;
  final int until;
  final String? course;
  final bool contiguous;
  final CampusBond? contactBond;
}

class CampusMessage {
  const CampusMessage(this.id, this.title, this.message, this.task,
      {this.relationship});
  final String id;
  final CampusCopy title;
  final CampusCopy message;
  final CampusTask task;
  final CampusRelationshipEpisode? relationship;
}

class CampusPunchline {
  const CampusPunchline(
      this.take, this.pass, this.success, this.decline, this.keepsake,
      {this.slots = 2, this.points = 8});

  final CampusCopy take;
  final CampusCopy pass;
  final CampusCopy success;
  final CampusCopy decline;
  final CampusCopy keepsake;
  final int slots;
  final int points;
}

const campusPunchlines = <String, CampusPunchline>{
  'makeupReview': CampusPunchline(
    ('Use the makeup slot', '用这次补交窗口'),
    ('Keep the current plan', '先保住本周安排'),
    (
      'I replaced the missing submission. One overdue checkpoint is off my list.',
      '我把缺的提交补上了。积压清掉一项。'
    ),
    (
      'I kept this week on track. The omitted submission is still on my list.',
      '我保住了这周的安排，那项提交还留在积压里。'
    ),
    ('A submission recovered', '补交已处理'),
    slots: 2,
    points: 5,
  ),
  'lessonOffline': CampusPunchline(
    ('Open the cached notes', '打开之前存的讲义'),
    ('Start the written part first', '先写能离线做的题'),
    (
      'The notes had the one diagram I needed. I finished the exercise and saved a local copy.',
      '讲义里正好有我缺的那张图。我做完练习，顺手给下次留了离线版。'
    ),
    (
      'I answered the questions I could do offline. The video was still buffering.',
      '我先写完能离线做的题。视频还在转圈。'
    ),
    ('Offline tutorial notes', '离线教程讲义'),
    slots: 1,
    points: 5,
  ),
  'cloudHold': CampusPunchline(
    ('Run the small test locally', '在本地跑个小测试'),
    ('Document the blocker and move on', '记下来，先做别的'),
    (
      'The local run caught a broken input before I burned another cloud slot.',
      '本地小跑先抓住了坏输入，没再白占一轮云端机时。'
    ),
    (
      'I added the error to my notes and protected the rest of the week.',
      '我把报错记进实验笔记，先保这周剩下的事。'
    ),
    ('Local fallback benchmark', '本地验证结果'),
    points: 8,
  ),
  'cultureAfterparty': CampusPunchline(
    ('Join the language café', '去语言咖啡桌赴约'),
    ('Keep tonight free', '今晚先留给自己'),
    (
      'I found the stall crew again. We traded snacks and fixed each other’s terrible tongue-twisters.',
      '我又遇到了摆摊那群人。我们交换零食，还互相纠正绕口令。'
    ),
    (
      'I sent a quick thanks and saved the invitation in my diary.',
      '我回了句谢谢，把邀请留在日记里。'
    ),
    ('A seat at the culture table', '文化桌上的一个座位'),
    slots: 1,
    points: 7,
  ),
  'hackSprint': CampusPunchline(
    ('Cut features and ship a real demo', '砍掉功能，把能跑的版本交上去'),
    ('Keep the week for coursework', '先把本周作业守住'),
    (
      'We cut the dashboard. The one button left worked live and someone asked for our repo.',
      '我们砍了仪表盘。剩下的那个按钮现场跑通，还有人来问源码。'
    ),
    (
      'I kept the idea and the whiteboard photo for another weekend.',
      '我把点子和白板照片留下了，下个周末再试。'
    ),
    ('A prototype that ran live', '现场跑通的原型'),
    points: 9,
  ),
  'group': CampusPunchline(
    ('Agree on owners and deadlines', '和组员确认分工与截止时间'),
    ('Finish my own assignment first', '先把自己的作业交了'),
    (
      'We gave each part an owner and deadline. I know who is checking the chart and who is writing the draft.',
      '我们确认了各段的负责人和截止时间。现在我知道谁核对图、谁写初稿。'
    ),
    (
      'I protected my own deadline. The draft still has only a heading, and the group has to decide who does the rest.',
      '我先保住了自己的截止时间。共享文档仍然只有标题，小组还要确认谁负责剩下的部分。'
    ),
    ('A group task checklist', '小组分工表'),
    slots: 1,
    points: 5,
  ),
  'teammate': CampusPunchline(
    ('Review their changes and finish my part', '检查队友的改动，再完成自己那一段'),
    ('Leave the review until tomorrow', '明天再看改动'),
    (
      'Their chart and notes were usable. I could finish my own part without redoing the whole draft.',
      '队友补上的图和批注都能用，我完成了自己的那一段，也省掉了重做整份文档。'
    ),
    (
      'Their work is in the shared draft. I left the review until I have more time.',
      '队友的成果还在共享文档里，我手头忙完再回头核对。'
    ),
    ('A useful review from a teammate', '队友认真改过的稿'),
    slots: 1,
    points: 6,
  ),
  'expo': CampusPunchline(
    ('I help run the club table', '我去帮忙带桌游摊'),
    ('I keep my afternoon free', '我先保住下午的安排'),
    (
      'I taught the newcomers a game. The club put my name down for its last game night.',
      '我教新来的同学玩了一局，社团把我加进了最后一场桌游夜的名单。'
    ),
    (
      'I kept my afternoon free and let the club find another host.',
      '我保住了下午的安排，让社团再找一位帮手。'
    ),
    ('Club expo host', '桌游摊帮手'),
  ),
  'farewell': CampusPunchline(
    ('I play one last round', '我去打最后一局'),
    ('I let the club fill my seat', '我把座位让给其他同学'),
    (
      'I made it to the final round and tucked the scorecard into my diary.',
      '我赶上了最后一局，把记分卡夹进了日记。'
    ),
    (
      'I passed on the last round this time, and the club filled my seat.',
      '这次我没去打最后一局，社团把座位留给了其他同学。'
    ),
    ('Final game-night scorecard', '最后一局的记分卡'),
  ),
  'shuttle': CampusPunchline(
    ('I catch the last shuttle', '我赶末班车去漫展'),
    ('I stay on campus', '我留在学校'),
    (
      'I caught the shuttle and kept the ticket stub from my first con.',
      '我赶上末班车，把第一次去漫展的票根留了下来。'
    ),
    ('I stayed on campus and left the con ticket unused.', '我留在了学校，这张漫展票没用上。'),
    ('Anime con ticket stub', '我的漫展票根'),
  ),
  'exhibit': CampusPunchline(
    ('I stop by the student exhibition', '我顺路去看学生展'),
    ('I keep my plans', '我先按原计划走'),
    (
      'I saw the exhibit and took home a postcard of my favorite piece.',
      '我看完了展，带回一张最喜欢的作品明信片。'
    ),
    (
      'I kept my plans and saved the exhibit name to look up later.',
      '我按原计划走了，把展览名字存下来以后再找。'
    ),
    ('Student exhibition postcard', '学生展明信片'),
  ),
  'baseline': CampusPunchline(
    ('I run the baseline before closing', '我赶在关门前跑基线'),
    ('I leave the machine for later', '我把实验留到下一次'),
    (
      'I saved the baseline plot and can compare future runs against it.',
      '我存下了基线图，下次有结果可以拿它对比。'
    ),
    (
      'I left the lab slot open and kept my original schedule.',
      '我把机位留了出来，按原来的安排过完了这周。'
    ),
    ('Baseline plot', '我的基线图'),
  ),
  'seminar': CampusPunchline(
    ('I rehearse my SRS presentation', '我去彩排暑研汇报'),
    ('I keep this slot for other work', '我把时间留给手头的事'),
    (
      'I tightened my explanation and saved my slides for the showcase.',
      '我把讲法理顺了，也存好了可以带去展示的讲稿。'
    ),
    (
      'I skipped rehearsal and kept my notes for another chance to present.',
      '这次没去彩排，我先把笔记留着，等下次汇报。'
    ),
    ('SRS presentation slides', '暑研汇报讲稿'),
  ),
  'diceThesis': CampusPunchline(
    ('I join the emergency game', '我去救这场紧急桌游局'),
    ('I protect my own deadline', '我先保自己的 DDL'),
    (
      'I won on a weird rulebook footnote. Somehow everyone voted me club treasurer.',
      '我靠一条冷门规则赢下了这一局。大家当场一致通过让我管社团的账。'
    ),
    (
      'I went back to finish my homework. They named a house rule after my absence.',
      '我回去守住了作业。桌游社用我的缺席命名了一条新家规。'
    ),
    ('Emergency board game', '紧急桌游局'),
  ),
  'posterBlank': CampusPunchline(
    ('I reprint an honest poster', '我重打一张实话版海报'),
    ('I finish today’s homework', '我先回去交今天的作业'),
    (
      'My replacement poster only had one readable chart, and three people stayed to ask how I built it.',
      '我重打的海报只有一张能看懂的图，结果有三个人留下来问我怎么做出来的。'
    ),
    (
      'I took the blank poster down. Someone had already asked for my artist statement.',
      '我把那张空白海报撤了下来，竟然已经有人来问我的创作理念。'
    ),
    ('One honest chart', '一张没糊弄人的图'),
    points: 10,
  ),
  'washerUnion': CampusPunchline(
    ('I ping the dorm chat for the owner', '我去宿舍群帮衣服找失主'),
    ('I switch to another washer', '我换一台空洗衣机'),
    (
      'I tracked down the owner. The dorm chat finally stopped analysing that sock photo.',
      '我终于在宿舍群找到了失主。群里总算停止鉴定那张袜子照片了。'
    ),
    (
      'I moved to an empty washer. The first dorm-chat reply still said my socks looked familiar.',
      '我换了台空洗衣机。宿舍群第一条回的还是「这袜子有点眼熟」。'
    ),
    ('Laundry dispute mediator', '洗衣机纠纷调解员'),
    slots: 1,
    points: 5,
  ),
  'gpuAuction': CampusPunchline(
    ('I run one clean benchmark', '我留下来跑一个小测试'),
    ('I give up my queue slot', '我把机位让给下一位'),
    (
      'My tiny benchmark finished cleanly. The person behind me called it the first responsible GPU run tonight.',
      '我的小测试稳稳跑完了。排在我后面的人说，这是今晚第一次有人合理用卡。'
    ),
    (
      'I handed over my slot. The next job in the queue was named “final_final_really_final”.',
      '我让出了机位。队列里下一个作业叫「final_final_真的最终版」。'
    ),
    ('A GPU slot, well spent', '这张卡没白排'),
    points: 10,
  ),
  'dumplingAlibi': CampusPunchline(
    ('I ask the counter for a fresh plate', '我找窗口换一份熟的'),
    ('I grab hot noodles instead', '我改去吃碗热面'),
    (
      'My second plate was actually cooked. I kept the first dumpling photo just in case.',
      '我换来的第二份终于熟了。第一张饺子照片我留着当纪念。'
    ),
    (
      'I went for hot noodles instead. The chat is still holding a trial for that dumpling.',
      '我改吃了碗热面，群里还在为那颗饺子开庭。'
    ),
    ('Hot lunch at last', '终于吃到热饭'),
    slots: 1,
    points: 4,
  ),
  'demoLab': CampusPunchline(
    ('Stay and run the full lab', '我留下跑完整实验'),
    ('Go to the con first', '我先去漫展'),
    (
      'I stayed for the full run and saved my baseline plot. By the time I looked up, the con group photo had already landed in the chat.',
      '我留下来跑完了完整实验，baseline 图稳稳存好。一抬头，群里已经发了漫展大合照。'
    ),
    (
      'I made the con check-in on time. The GPU and its queue can wait for my next slot.',
      '我保住了漫展检票时间，玩得很尽兴。显卡和它的长队就留待以后再排。'
    ),
    ('The last GPU', '最后一张活着的显卡'),
  ),
};

const _messageSeeds = <(String, CampusCopy, CampusCopy, String)>[
  (
    'makeupReview',
    ('A makeup slot opened', '老师开了一个补交窗口'),
    (
      'One older submission is still outstanding. This slot can clear it, if I make room.',
      '之前还有一项提交积压。挤出这段时间，就能补上它。'
    ),
    'academic'
  ),
  (
    'lessonOffline',
    ('The tutorial froze at 99%', '教程缓冲到 99% 就卡住了'),
    (
      'The assignment is open. The only chapter I need is stuck on a spinning circle.',
      '作业已经打开。偏偏我缺的那一节教程只剩一个转圈。'
    ),
    'academic'
  ),
  (
    'cloudHold',
    ('The cloud lab wants another sign-in', '云实验室突然不让我进'),
    (
      'My job reached the front of the queue just as the account asked for verification.',
      '作业刚排到第一，账号突然跳出了验证。'
    ),
    'research'
  ),
  (
    'cultureAfterparty',
    ('The culture stall saved me a seat', '文化展的朋友给我留了座'),
    (
      'After we packed up the stall, the crew invited me back for a language café and leftover snacks.',
      '收完摊后，群里叫我去语言咖啡桌，还说给我留了零食。'
    ),
    'life'
  ),
  (
    'hackSprint',
    ('The prototype broke before the pitch', '路演前原型突然跑不起来'),
    (
      'Our hackathon slot is next. I can cut the broken screen and demo the part we actually tested.',
      '黑客松下一个就轮到我们。现在还能砍掉坏掉的页面，演示跑过测试的部分。'
    ),
    'research'
  ),
  (
    'peer',
    ('EAP peer review moved up', 'EAP 互评提前了'),
    (
      'The class chat says peer review moved up—I can check a draft before tonight or keep my schedule.',
      '群通知说 EAP 互评提前了——我可以在今晚前帮忙看一段开头，或者先按原计划走。'
    ),
    'life'
  ),
  (
    'expo',
    ('One last club table', '社团展最后一摊'),
    (
      'The board game club needs one extra pair of hands at the expo table.',
      '社团展桌游摊发来通知，正好缺我这一个帮手。'
    ),
    'life'
  ),
  (
    'source',
    ('GChina interview window', 'GChina 校园访谈'),
    (
      'My campus interview slot just opened right after lunch.',
      '我的校园访谈窗口刚好排在午饭后，去不去得现在定。'
    ),
    'research'
  ),
  (
    'shuttle',
    ('Last shuttle to the con', '漫展末班车'),
    (
      'My con ticket is already in my phone, and the last shuttle leaves from the gate soon.',
      '漫展电子票就在我手机里，校门口末班车马上要发了。'
    ),
    'life'
  ),
  (
    'help',
    ('TA office hours still open', '助教还没走'),
    (
      'The TA is still in the lab if I bring the shortest bug that breaks my code.',
      '助教还没走，我现在带着最短的报错例子过去还来得及。'
    ),
    'research'
  ),
  (
    'club',
    ('Rehearsal room opened up', '排练房空出来了'),
    (
      'The booking system shows the rehearsal room is free for another half hour.',
      '预约系统提示排练房还能多用半小时，我正好可以去练一段。'
    ),
    'life'
  ),
  (
    'data',
    ('My dataset finally arrived', '数据终于传完了'),
    (
      'The download notification just popped up—I can verify the columns right now.',
      '下载完成的通知刚弹出来，我现在可以先把列名检查一遍。'
    ),
    'research'
  ),
  (
    'family',
    ('Dinner check-in from home', '家里问我吃了没'),
    (
      'Family chat popped up asking for a photo of tonight’s dinner.',
      '家庭群弹出消息，问我今晚吃没吃饭、顺手发张照片。'
    ),
    'life'
  ),
  (
    'fair',
    ('Career fair slot opened', '招聘会有空位'),
    (
      'An alum chat slot opened up where I can walk through my first project.',
      '招聘会空出一个交流位，我可以趁机聊聊我的第一个项目。'
    ),
    'life'
  ),
  (
    'baseline',
    ('A lab machine just freed up', '实验室空出机位'),
    (
      'Lab notice: one machine freed up, enough for me to run a baseline before closing.',
      '实验室通知：空出一台机器，关门前正好够我塞一次 baseline。'
    ),
    'research'
  ),
  (
    'gcc',
    ('GCC group topic vote', 'GCC 组里要定题'),
    (
      'Group chat poll: energy use or food waste? I need to help lock our starting point.',
      '小组群在催定题：能耗还是食物浪费？我得先帮大家把方向定下来。'
    ),
    'research'
  ),
  (
    'rain',
    ('Rain changed my afternoon', '下雨改约'),
    (
      'Weather alert cancelled frisbee—I can switch to tea indoors instead.',
      '下雨通知把飞盘吹没了，我正好改去室内喝杯茶。'
    ),
    'life'
  ),
  (
    'lab',
    ('My lab script finished', '实验结果出来了'),
    (
      'Terminal ping: my script finished, and I should save a plot before the slot closes.',
      '终端提示脚本跑完了，我得在机位关闭前把图存下来。'
    ),
    'research'
  ),
  (
    'travel',
    ('Kunshan afternoon train', '昆山小旅行'),
    (
      'If I catch the next train, I can explore town and still make it back by dinner.',
      '赶上下一班车的话，我能出去逛一圈，晚饭前还能回学校。'
    ),
    'life'
  ),
  (
    'mock',
    ('Pop-up mock interview', '临时模拟面试'),
    (
      'There’s an open slot to practice pitching my project in one minute.',
      '临时空出一个模拟面试位，我可以练练一分钟讲完我的项目。'
    ),
    'life'
  ),
  (
    'archive',
    ('Reproduce my own plot', '从头复现那张图'),
    (
      'My chart looks great, so I should verify I can reproduce it cleanly from scratch.',
      '那张图看着不错，但我最好现在从头再跑一遍确认能复现。'
    ),
    'research'
  ),
  (
    'cc3',
    ('CC3 debate side swap', 'CC3 讨论临时换边'),
    (
      'Seminar update: we’re swapping one piece of evidence with the other group.',
      '研讨课通知临时换边，我得先和另一组交换一条证据。'
    ),
    'research'
  ),
  (
    'band',
    ('Friends on stage tonight', '今晚礼堂有演出'),
    (
      'There’s an aisle seat waiting for me if I step away from my desk now.',
      '礼堂过道边给我留了座，我现在合上电脑刚好赶得上。'
    ),
    'life'
  ),
  (
    'poster',
    ('One-page poster fix', '还有一页海报要改'),
    (
      'My figure legend needs a rewrite so someone outside the lab can actually read it.',
      '我的海报图例太硬核了，得改成隔壁组也能看懂的版本。'
    ),
    'research'
  ),
  (
    'farewell',
    ('Last board game night', '这学期最后一局桌游'),
    (
      'Group chat ping: one last short round before everyone packs up for break.',
      '群里发来最后一局桌游召集，大家放假前正好凑一桌。'
    ),
    'life'
  ),
  (
    'volunteer',
    ('Expo volunteer ping', '社团招募志愿者'),
    (
      'The expo booth needs someone to host the opening table for an hour.',
      '社团展发通知招志愿者，我可以去帮忙带开场第一桌。'
    ),
    'life'
  ),
  (
    'swim',
    ('Pool lane wide open', '泳池空道提醒'),
    (
      'The gym tracker shows open lanes—I could squeeze in a quiet swim before dinner.',
      '场馆提示泳池有空道，晚饭前我去游一会儿肯定很解压。'
    ),
    'life'
  ),
  (
    'seminar',
    ('SRS research rehearsal', '暑研汇报彩排'),
    (
      'Because I did Summer SRS, I’m invited to rehearse Q&A before the showcase.',
      '因为我参加过暑研 SRS，汇报彩排通知我去做第一轮问答热身。'
    ),
    'research'
  ),
  (
    'mentor',
    ('Mentor feedback arrived', '导师回了项目提纲'),
    (
      'Inbox ping: my mentor suggested running one tiny test before writing another page.',
      '邮箱提醒：导师回了我的提纲，建议我先跑一个小测试再写下一页。'
    ),
    'research'
  ),
  (
    'cat',
    ('Campus cat diplomacy', '小猫外交'),
    (
      'A campus cat claimed my study chair. APA notice reminds me to leave feeding to the care team.',
      '一只校园小猫占了我的自习椅。APA 公告提醒我把投喂交给照护组。'
    ),
    'life'
  ),
  (
    'work',
    ('My /work directory looks empty', '/work 突然空了'),
    (
      'My mock cluster shows an empty /work folder. Should I check the backup or finish my homework?',
      '模拟集群里我的 /work 目录突然空了。我是先找备份，还是先赶作业？'
    ),
    'research'
  ),
  (
    'music',
    ('Music Night + starts in 10', 'Music Night + 十分钟后开场'),
    (
      'The stage starts in ten minutes and there’s a seat saved for me near the front.',
      '演出十分钟后开场，前排已经给我占好了位。'
    ),
    'life'
  ),
  (
    'canteen',
    ('Lunch, interrupted', '食堂午饭暂停'),
    (
      'That bite looks suspiciously undercooked. I should swap it and let the counter know.',
      '这一口看着有点生。我得找窗口换一份，顺便提醒一下阿姨。'
    ),
    'life'
  ),
  (
    'ac',
    ('The thermostat disagrees with winter', '空调正在反季节运行'),
    (
      'It is freezing outside, and my dorm AC somehow locked itself onto Cooler.',
      '外面冷得要命，我屋里的空调居然倔强地开了制冷。'
    ),
    'life'
  ),
  (
    'exhibit',
    ('Pop-up exhibit at AB / HUM', 'AB / HUM SPACE 看展'),
    (
      'Campus notice: a tiny student exhibition is up right now and the artist is still there.',
      '校园通知说 AB / HUM 有个小展，作者本人正好还在现场。'
    ),
    'life'
  ),
  (
    'innovation',
    ('Innovation proposal due tonight', '大创申报今晚截止'),
    (
      'I have a topic, a plan, and half an abstract. Should I push it over the line tonight?',
      '我有题目、有思路，还有半份摘要。今晚冲不冲提交？'
    ),
    'research'
  ),
  (
    'teammate',
    ('Someone actually read the doc', '共享文档被认真改好了'),
    (
      'Notification: three genuinely useful edits landed on our draft and the broken chart is fixed.',
      '文档通知：有人真的认真读了稿，还顺手修好了我那张坏掉的图。'
    ),
    'academic'
  ),
  (
    'group',
    ('The 2 a.m. group doc ping', '凌晨两点的共享文档提醒'),
    (
      'The shared doc says “almost done.” I opened it and found one freshly bolded title.',
      '共享文档状态写着「快写完了」。我点进去一看，里面只多了一个加粗标题。'
    ),
    'academic'
  ),
  (
    'boardLost',
    ('My skateboard went missing', '我的滑板找不到了'),
    (
      'The rack outside is empty. Check Lost & Found now, or just walk to class on time?',
      '门口滑板架空了。我是先去失物招领，还是先走去上课？'
    ),
    'life'
  ),
  (
    'takeout',
    ('My noodles vanished', '我的外卖不见了'),
    (
      'The pickup shelf has every order on campus except my noodles. Time for dinner plan B?',
      '外卖架上全校的饭都在，唯独没有我的面。晚饭要不要换方案？'
    ),
    'life'
  ),
  (
    'washer',
    ('Laundry queue drama', '洗衣机吞钱了'),
    (
      'The machine took my payment, and there are still somebody else’s wet clothes inside.',
      '扫码扣完钱我才发现，滚筒里还躺着别人的湿衣服。'
    ),
    'life'
  ),
  (
    'dryer',
    ('My hoodie is still damp', '烘干机烘不干'),
    (
      'Two cycles later my hoodie is still damp, and dinner plans are starting soon.',
      '转了两轮我的卫衣还是湿的，而晚饭约会马上就要开始了。'
    ),
    'life'
  ),
  (
    'dinner',
    ('Dinner table for four', '晚饭聚餐差我一个'),
    (
      'The dinner chat says one seat is left for me—can I close my laptop now?',
      '聚餐群说就差我一个人了，我现在能把电脑合上吗？'
    ),
    'life'
  ),
  (
    'online',
    ('One quick online round', '联机再来一把'),
    (
      'Lobby invite popped up. One quick round fits if I start right now.',
      '游戏房间邀请弹了出来。现在开刚好能打一把。'
    ),
    'life'
  ),
  (
    'desk',
    ('Quiet desk, open terminal', '工位还有一盏灯'),
    (
      'My desk is finally quiet, and I have just enough time to run one small experiment.',
      '工位终于安静下来，这段空档刚好够我跑一个小实验。'
    ),
    'research'
  ),
  (
    'diceThesis',
    ('Emergency summons from the board game club', '桌游社发布紧急召集令'),
    (
      'Club ping: their last player left to write a thesis, and my own deadline is suspiciously close.',
      '桌游社发来紧急召集：最后一位玩家去写论文了，而我自己的 DDL 好像也不太远。'
    ),
    'life'
  ),
  (
    'posterBlank',
    ('The printer went minimalist on me', '打印机突然走极简主义'),
    (
      'My research poster came out blank except for a QR code that opens today’s lunch menu.',
      '我刚打出来的科研海报一片空白，只剩一个扫进去是午餐菜单的二维码。'
    ),
    'research'
  ),
  (
    'washerUnion',
    ('The washer took my money again', '洗衣机又吞我钱了'),
    (
      'It took my payment, stayed silent, and still has somebody else’s wet laundry inside.',
      '钱刚扣完，机器纹丝不动，里面还躺着别人的湿衣服。'
    ),
    'life'
  ),
  (
    'gpuAuction',
    ('The last working GPU has a waitlist', '唯一能跑的显卡挂了排队表'),
    (
      'Lab whiteboard says “one small test each.” The person ahead of me asks if 80 epochs counts as one.',
      '实验室白板写着「每人一个小测试」。排在我前面的人问，80 个 epoch 算不算一个。'
    ),
    'research'
  ),
  (
    'dumplingAlibi',
    ('My dumpling has retained counsel', '我的饺子已经请了律师'),
    (
      'This dumpling looks suspiciously undercooked. Its defence is that it was only “lightly steamed.”',
      '我碗里这颗饺子看着没熟。它的辩词是，自己只是「轻蒸了一下」。'
    ),
    'life'
  ),
];

const _demoMessage = CampusMessage(
    'demoLab',
    ('One GPU. One con ticket.', '一张显卡，一张漫展票'),
    (
      'My CS 306 homework is almost done. The lab just pinged that one GPU is free, and my con ticket gate opens soon.',
      '我的作业还剩一点，实验室群刚通知空出一张显卡，手机里那张漫展票再过一会儿就要检票。'
    ),
    CampusTask('demoLab', ('Lab', '跑实验'),
        ('Save a baseline plot.', '留下一张 baseline 图。'), 'research', 2, 10,
        from: 3, until: 6));

// A run keeps its encounter so a reload or the diary shows the same scene.
const _firstMeetings = <(CampusCopy, CampusCopy, CampusCopy)>[
  (
    ('After class', '下课的走廊'),
    (
      'Outside the lecture hall, {name} asks me about the last proof.',
      '教学楼走廊里，{name}翻开笔记，问我最后那步证明是怎么写的。'
    ),
    ('Compare notes', '一起对笔记')
  ),
  (
    ('At the whiteboard', '教室后排的白板'),
    (
      'After class, {name} draws a counterexample and passes me the pen.',
      '课后，{name}在白板上画了个反例，把笔递给我，让我接着画。'
    ),
    ('Finish the diagram', '一起把图画完')
  ),
  (
    ('At the project fair', '大创招募摊位'),
    (
      'At the project fair, {name} asks which part of a prototype I would build first.',
      '大创招募摊位前，{name}摊开草图，问我最想先做哪一块。'
    ),
    ('Sketch an idea', '一起画出第一版')
  ),
  (
    ('The makerspace demo', '创客空间的大创演示'),
    (
      'A sensor comes loose. {name} holds the board while I reconnect it.',
      '大创演示前传感器松了。{name}扶着板子，给我腾出位置接线。'
    ),
    ('Fix the demo together', '一起修好演示装置')
  ),
  (
    ('Club night', '活动室的桌游夜'),
    (
      'There is one empty chair at the club table. {name} deals me in.',
      '社团活动室刚好空了一把椅子。{name}给我发了牌，带我走第一轮。'
    ),
    ('Pull up a chair', '坐下来玩一局')
  ),
  (
    ('Packing up the club booth', '广场上的社团摊位'),
    (
      'A gust lifts the club banner. {name} catches one end and calls me over.',
      '社团收摊时一阵风掀起横幅，{name}抓住一边，喊我帮忙压住另一边。'
    ),
    ('Pack up together', '一起收摊')
  ),
  (
    ('The group assignment', '图书馆的小组作业'),
    (
      'In a library study room, {name} notices our slides disagree and opens the data with me.',
      '图书馆讨论间里，{name}发现两页幻灯片的数据对不上，叫我一起查原表。'
    ),
    ('Check the figures', '一起核对原表')
  ),
  (
    ('One last rehearsal', '自习室的小组彩排'),
    (
      'During our group rehearsal, {name} offers to practise a tricky handoff with me.',
      '小组作业彩排总卡在换人那一句。大家散了，{name}留下来和我把这一段顺了两遍。'
    ),
    ('Practise the handoff', '留下来一起排练')
  ),
];

const _relationshipStories = <String,
    (CampusBond, CampusCopy, CampusCopy, CampusCopy, CampusCopy, bool)>{
  'friendTea': (
    CampusBond.friendship,
    ('Tea after class', '下课一起喝茶'),
    (
      '{name} has a free hour after class and asks to get tea together.',
      '{name}下课后正好有空，问要不要一起喝杯茶。'
    ),
    ('Get tea and catch up', '一起喝茶聊聊'),
    (
      'We made time to catch up and talked about how the semester is going.',
      '我们留了点时间喝茶，也聊了聊这学期过得怎么样。'
    ),
    false
  ),
  'profCoffee': (
    CampusBond.mentor,
    ('Office hours over coffee', '和教授喝杯咖啡'),
    (
      '{name} sketches two paths through a maze on a napkin. Which one reaches the lost USB drive?',
      '{name}在餐巾纸上画了个迷宫：实验室丢的 U 盘会在哪条路上？'
    ),
    ('Try the napkin maze', '接过餐巾纸找 U 盘'),
    (
      'We found the drive and stayed to talk about graph search.',
      '我们找到了 U 盘，顺势聊起图搜索。'
    ),
    false
  ),
  'lakePicnic': (
    CampusBond.friendship,
    ('Picnic by the lake', '和朋友湖边野餐'),
    (
      '{name} brought a picnic blanket but left the snacks on the other side of the garden.',
      '{name}带了野餐毯，却把零食落在花园另一头。'
    ),
    ('Go find the picnic snacks', '穿过花园去找点心'),
    (
      'We found the snacks and ate by the water until sunset.',
      '我们找到点心，在湖边一直聊到天黑。'
    ),
    false
  ),
  'arcadeDate': (
    CampusBond.romance,
    ('An arcade date', '双人街机约会'),
    (
      '{name} has one arcade token left and offers me the controls.',
      '{name}把最后一枚街机币放在我手心，问我要不要一起打个纪录。'
    ),
    ('Share the last token', '一起投币开一局'),
    (
      'We wrote both our initials on the score screen.',
      '我们把两个人名字的首字母一起留在排行榜上。'
    ),
    true
  ),
  'profLunch': (
    CampusBond.mentor,
    ('Lunch with the professor', '和教授拼桌吃饭'),
    (
      '{name} asks which lab question I would try with one free afternoon.',
      '{name}端着餐盘过来，问我：如果有一下午空闲，最想验证哪个猜想？'
    ),
    ('Draw an experiment on a napkin', '在餐巾纸上画个实验'),
    (
      'We left lunch with a sketch and a time for the next meeting.',
      '聊完饭都凉了，纸上多了一个实验，也约好了下次见面。'
    ),
    true
  ),
  'friendProject': (
    CampusBond.friendship,
    ('A weekend side project', '周末一起做点小东西'),
    (
      'After we got to know each other, {name} suggested building a small project together.',
      '熟起来以后，{name}提议周末一起做个小项目。'
    ),
    ('Make a first draft together', '一起做出第一版'),
    (
      'We made a first version and swapped ideas for the next one.',
      '我们一起做出了第一版，也对了下次要怎么改。'
    ),
    true
  ),
  'clubWelcome': (
    CampusBond.club,
    ('Try a club session', '去社团体验一晚'),
    (
      '{name} from the club invites me to meet the group at its welcome session.',
      '社团的{name}邀请我去体验活动，顺便认识大家。'
    ),
    ('Go to the welcome session', '去参加迎新活动'),
    (
      'I got to know the group and helped put things away at the end.',
      '我认识了几位社团成员，活动结束后也一起收拾了场地。'
    ),
    false
  ),
  'clubShowcase': (
    CampusBond.club,
    ('Help with the showcase', '一起筹备社团展示'),
    (
      'I helped at the club before, so {name} asked me to lead a small part of the showcase.',
      '上次给社团帮过忙，这次{name}问我愿不愿意负责展示的一小段。'
    ),
    ('Take a showcase shift', '认领一段展示安排'),
    (
      'I handled my part of the showcase, and we finished packing up together.',
      '我负责的部分顺利结束，最后和社员一起收了摊。'
    ),
    true
  ),
  'dateInvite': (
    CampusBond.romance,
    ('Coffee for two', '两个人去喝咖啡'),
    (
      '{name} asks if I would like to get coffee together. The invitation is low-pressure.',
      '{name}问我愿不愿意两个人去喝杯咖啡，没空也可以改天。'
    ),
    ('Accept the coffee invitation', '答应一起去喝咖啡'),
    (
      'We had coffee and agreed we would both like to meet again.',
      '我们喝了咖啡，也都愿意下次再约。'
    ),
    false
  ),
  'dateMeet': (
    CampusBond.romance,
    ('How we met', '我们是怎么认识的'),
    ('We meet on campus.', '我们在校园里遇见。'),
    ('Say hello', '打个招呼'),
    ('We exchanged contacts and agreed to meet again.', '我们交换了联系方式，说好下次见。'),
    false
  ),
  'dateTogether': (
    CampusBond.romance,
    ('Shall we make it official?', '我们要不要在一起？'),
    (
      'After our walk, {name} says they would like to be a couple and asks how I feel.',
      '散步之后，{name}告诉我，想和我正式交往，也想听听我是怎么想的。'
    ),
    ('I would like that too', '告诉对方，我也想在一起'),
    (
      'We both said yes and made plans for our first weekend as a couple.',
      '我们都说了愿意，约好周末一起吃饭。这次可以大方地说是和对象约会了。'
    ),
    true
  ),
  'dateWalk': (
    CampusBond.romance,
    ('A second outing', '第二次单独约会'),
    (
      'After coffee, {name} suggests a weekend walk so we can talk a little more.',
      '上次喝完咖啡后，{name}提议周末一起散步，再多聊一会儿。'
    ),
    ('Make time for the walk', '留出时间一起散步'),
    (
      'We went for a walk and talked about what we both want next.',
      '我们一起走了一段路，也聊清楚了两个人接下来想怎么相处。'
    ),
    true
  ),
};

CampusRelationshipEpisode? _relationshipEpisode(CampusRun run, String id) {
  if (run.pendingRelationship?.id == id) return run.pendingRelationship;
  final story = _relationshipStories[id];
  final custom = run.relationships.custom;
  if (story == null &&
      custom != null &&
      id == 'relationCustom:${run.relationships.customRevision}') {
    return CampusRelationshipEpisode(
        id: id,
        bond: custom.bond,
        contact: run.contact(custom.bond),
        title: (custom.title, custom.title),
        message: (custom.message, custom.message),
        action: (custom.action, custom.action),
        success: (
          'I followed through on “${custom.title}”.',
          '我完成了「${custom.title}」。'
        ),
        affinity: custom.affinity);
  }
  if (story == null) return null;
  final (bond, defaultTitle, defaultMessage, defaultAction, success, _) = story;
  final (title, message, action) = id == 'dateMeet'
      ? _firstMeetings[run.seed % _firstMeetings.length]
      : switch ((id, (run.seed ~/ 8) % 2)) {
          ('dateInvite', 1) => (
              ('Coffee by the library', '图书馆外的咖啡车'),
              (
                'Outside the library, {name} saves me a place by the coffee cart. We stay after our cups are empty.',
                '图书馆门口的咖啡车边，{name}给我留了个位置。聊到杯子都空了，谁也没急着走。'
              ),
              defaultAction
            ),
          ('dateWalk', 1) => (
              ('The long way by the lake', '沿湖绕一圈'),
              (
                'After coffee, {name} suggests the lakeside path. We take the long way back.',
                '喝过咖啡后，{name}说傍晚湖边好看，回宿舍时我们特地绕了远路。'
              ),
              defaultAction
            ),
          ('dateTogether', 1) => (
              ('Before we go upstairs', '宿舍楼下的那句话'),
              (
                'Outside the residence hall, {name} asks if I want to call this a relationship.',
                '快到宿舍门口，{name}停下来问我：「下次介绍你的时候，我可以说我们在交往吗？」'
              ),
              defaultAction
            ),
          _ => (defaultTitle, defaultMessage, defaultAction),
        };
  final contact = run.contact(bond);
  return CampusRelationshipEpisode(
      id: id,
      bond: bond,
      contact: contact,
      title: title,
      message: (
        message.$1.replaceAll('{name}', contact.$1),
        message.$2.replaceAll('{name}', contact.$2)
      ),
      action: action,
      success: success,
      affinity: 2);
}

Iterable<CampusRelationshipEpisode> campusSharedEpisodes(
    CampusRun run, CampusBond bond) sync* {
  for (final memory in run.memories.reversed) {
    if (!memory.startsWith('met:')) continue;
    final id = memory.substring(4);
    if (id == 'studyBuddy' && bond == CampusBond.friendship) {
      final task = campusRouteTasks[id]!;
      yield CampusRelationshipEpisode(
          id: id,
          bond: bond,
          contact: run.contact(bond),
          title: task.title,
          action: task.title,
          message: task.detail,
          success: task.detail,
          affinity: 0);
      continue;
    }
    final episode =
        run.completedCustomInvites[id] ?? _relationshipEpisode(run, id);
    if (episode != null && episode.bond == bond) yield episode;
  }
}

const campusDateSteps = <String, CampusCopy>{
  'dateMeet': ('Meet on campus', '在校园里认识对方'),
  'dateInvite': ('Have coffee together', '第一次单独喝咖啡'),
  'dateWalk': ('Go for a second date', '再约一次校园散步'),
  'dateTogether': ('Agree to be a couple', '告诉对方，我也愿意交往'),
};

String? _nextDate(CampusRun run) {
  if (run.round < 3 ||
      run.round.isEven ||
      !run.relationships.enabled.contains(CampusBond.romance)) {
    return null;
  }
  for (final id in campusDateSteps.keys) {
    if (run.memories.contains('met:$id')) continue;
    final recent = run.memories.any((m) =>
        m.startsWith('inviteLater:$id:') &&
        run.round - (int.tryParse(m.split(':').last) ?? run.round) < 4);
    return recent ? null : id;
  }
  return null;
}

String? _upcomingRelationship(CampusRun run) {
  if (run.round < 3 || run.round.isEven) return null;
  final custom = run.relationships.custom;
  final customId = 'relationCustom:${run.relationships.customRevision}';
  if (custom != null &&
      run.relationships.enabled.contains(custom.bond) &&
      !run.memories.contains('event:$customId')) {
    return customId;
  }
  if (run.round == 5 &&
      run.relationships.enabled.contains(CampusBond.friendship) &&
      run.relationships.points(CampusBond.friendship) >= 2 &&
      !run.memories.contains('event:friendProject')) {
    return 'friendProject';
  }
  final entries = _relationshipStories.entries.toList();
  final offset =
      run.round == 3 ? 0 : (run.seed + run.round * 3) % entries.length;
  for (var i = 0; i < entries.length; i++) {
    final entry = entries[(offset + i) % entries.length];
    final (bond, _, _, _, _, followUp) = entry.value;
    if (campusDateSteps.containsKey(entry.key) && entry.key != _nextDate(run)) {
      continue;
    }
    if (!run.relationships.enabled.contains(bond) ||
        (run.memories.contains('event:${entry.key}') &&
            !run.memories.any((m) =>
                m.startsWith('inviteLater:${entry.key}:') &&
                run.round - (int.tryParse(m.split(':').last) ?? run.round) >=
                    4)) ||
        run.memories.contains('met:${entry.key}') ||
        (bond == CampusBond.romance && run.round < 7) ||
        (followUp && run.relationships.points(bond) < 2)) {
      continue;
    }
    return entry.key;
  }
  return null;
}

bool campusRelationshipFollowUp(String id) =>
    _relationshipStories[id]?.$6 ?? false;

final campusEventTitles = Map<String, CampusCopy>.unmodifiable({
  _demoMessage.id: _demoMessage.title,
  for (final (id, title, _, _) in _messageSeeds) id: title,
  for (final entry in _relationshipStories.entries) entry.key: entry.value.$2,
});

CampusCopy campusEventTitle(String id) => campusEventTitles[id]!;

String? _lastEventMetric(CampusRun run) {
  for (var i = run.memories.length - 1; i >= 0; i--) {
    final memory = run.memories[i];
    if (memory.startsWith('event:')) {
      final id = memory.substring(6);
      if (_relationshipStories.containsKey(id) ||
          id.startsWith('relationCustom:')) {
        return 'life';
      }
      final match = _messageSeeds.where((seed) => seed.$1 == id).firstOrNull;
      if (match != null) return match.$4;
    }
  }
  return null;
}

CampusMessage campusMessage(CampusRun run) {
  if (run.demo) return _demoMessage;
  final srsFollowup = run.memories.contains('summerSrs') &&
      run.session >= 4 &&
      !run.memories.contains('event:seminar');
  final clubFollowup = run.memories.contains('keepsake:expo') &&
      !run.memories.contains('event:farewell');
  final lowStudy = run.study < 55 && !run.memories.contains('event:peer');
  final lowSanity = run.sanity <= 3 && !run.memories.contains('event:family');
  final researchOpportunity =
      run.research >= 8 && !run.memories.contains('event:baseline');
  final lifeOpportunity =
      run.life >= 16 && !run.memories.contains('event:expo');
  final cultureFollowUp = run.memories.contains('keepsake:cultureBooth') &&
      !run.memories.contains('event:cultureAfterparty');
  final tutorial = run.round >= 6 &&
      !run.memories.contains('event:lessonOffline') &&
      run.schedule.any((slot) => slot.startsWith('course:CS'));
  final cloud = run.round >= 7 &&
      !run.memories.contains('event:cloudHold') &&
      run.schedule.contains(plannedLabTask.id);
  final hackathon = run.round >= 13 &&
      !run.memories.contains('event:hackSprint') &&
      (run.memories.contains('labEvidence') ||
          run.memories.contains('keepsake:group'));
  const milestones = {
    'seminar',
    'farewell',
    'lessonOffline',
    'cloudHold',
    'cultureAfterparty',
    'hackSprint',
    'teammate',
    'makeupReview',
  };
  final pool =
      _messageSeeds.where((seed) => !milestones.contains(seed.$1)).toList();
  final key = (run.seed + run.round * 7) % pool.length;
  final seasonal = switch (run.session) { 1 => 2, 5 => 10, 8 => 16, _ => key };
  final previousMetric = _lastEventMetric(run);
  final preferMetric = previousMetric == 'life'
      ? 'research'
      : previousMetric == 'research'
          ? 'life'
          : null;
  final order = [
    if (run.week == 0) pool[seasonal],
    for (var i = 0; i < pool.length; i++) pool[(key + i) % pool.length],
  ];
  final unseen =
      order.where((seed) => !run.memories.contains('event:${seed.$1}'));
  final rotated = unseen.where((seed) => seed.$4 == preferMetric);
  final relationshipId = _upcomingRelationship(run);
  final nextDate = _nextDate(run);
  final date = run.goal == 'romance' ||
          (nextDate == 'dateMeet' && run.round % 4 == 3 && run.round >= 7)
      ? nextDate
      : null;
  final chosen = run.messageId ??
      date ??
      switch (run.round) {
        1 => ['shuttle', 'washerUnion', 'dumplingAlibi'][run.seed % 3],
        2 when run.goal == 'research' => 'gpuAuction',
        2 when run.goal == 'life' => 'expo',
        2 => 'group',
        _ when run.round % 4 == 1 && relationshipId != null => relationshipId,
        _ when srsFollowup => 'seminar',
        _ when lowSanity => 'family',
        _ when lowStudy => 'peer',
        _ when cultureFollowUp => 'cultureAfterparty',
        _ when clubFollowup && preferMetric != 'research' => 'farewell',
        _
            when run.memories.contains('keepsake:group') &&
                !run.memories.contains('event:teammate') =>
          'teammate',
        _ when cloud => 'cloudHold',
        _ when hackathon => 'hackSprint',
        _ when tutorial => 'lessonOffline',
        _ when researchOpportunity && preferMetric != 'life' => 'baseline',
        _ when lifeOpportunity && preferMetric != 'research' => 'expo',
        _ => relationshipId ??
            (rotated.firstOrNull ?? unseen.firstOrNull ?? order.first).$1,
      };

  final relationship = _relationshipEpisode(run, chosen);
  if (relationship != null) {
    return CampusMessage(
        chosen,
        relationship.title,
        relationship.message,
        CampusTask(chosen, relationship.action, relationship.message, 'life',
            run.messageAp ?? 2, 6,
            from: 2, until: 7, contactBond: relationship.bond),
        relationship: relationship);
  }

  final (id, title, originalMessage, metric) = _messageSeeds.firstWhere(
      (seed) => seed.$1 == chosen,
      orElse: () => rotated.firstOrNull ?? unseen.firstOrNull ?? order.first);
  final message = id == 'farewell' && run.memories.contains('keepsake:expo')
      ? (
          'I helped at the expo table, so the club saved me a seat for its last round.',
          '上次我去社团展帮忙带桌游摊，这次他们特意给我留了最后一局的座位。'
        )
      : originalMessage;
  final punchline = campusPunchlines[id];
  final baseSlots = punchline?.slots ?? 2;
  return CampusMessage(
      id,
      title,
      message,
      CampusTask(id, title, message, metric, run.messageAp ?? baseSlots,
          punchline?.points ?? 8,
          from: 2, until: 7));
}

bool campusExamWeek(CampusRun run) =>
    !run.demo && run.week == 1 && run.session.isOdd;
bool campusStackedTerm(CampusRun run) =>
    run.session.isOdd &&
    run.courses
            .where(
                (id) => amcsCourses.containsKey(id) || campusCore[id]?.$3 == 4)
            .length >=
        2 &&
    run.courses.any((id) => campusWorkload(id) >= 2);
bool campusLabMember(CampusRun run) => run.memories.contains('lab:joined');
bool campusPeak(CampusRun run) =>
    campusExamWeek(run) && campusStackedTerm(run) && campusLabMember(run);

const campusRouteTasks = <String, CampusTask>{
  'labUpdate': CampusTask(
      'labUpdate',
      ('Deliver this week’s lab update', '交本周的组会更新'),
      ('The lab needs one plot before Friday’s meeting.', '周五组会前，导师需要一张新结果图。'),
      'research',
      2,
      5),
  'contact': CampusTask(
      'contact',
      ('Ask a professor after class', '下课找教授聊选题'),
      (
        'Bring one question to office hours and ask to sit in on a lab meeting.',
        '带一个上课没聊完的问题去办公室，问问能不能旁听组会。'
      ),
      'research',
      1,
      2),
  'referral': CampusTask(
      'referral',
      ('Ask a senior for an introduction', '请社团学长帮忙引荐'),
      (
        'A senior from the club offers an introduction to their lab.',
        '社团学长说他们组会欢迎旁听，愿意帮你介绍。'
      ),
      'research',
      1,
      2),
  'pitch': CampusTask(
      'pitch',
      ('Pitch a student project', '和同学写一页大创构想'),
      (
        'Sketch a prototype for an innovation project and ask a mentor for feedback.',
        '把创新项目的点子画成原型，约导师给一轮反馈。'
      ),
      'research',
      1,
      2),
  'visit': CampusTask(
      'visit',
      ('Visit the lab meeting', '第一次旁听组会'),
      (
        'The team has replied. Join the discussion and take a small starter task.',
        '收到上次联系的回复了。去组会听一轮，领一个能独立做的小任务。'
      ),
      'research',
      1,
      3),
  'pilot': CampusTask(
      'pilot',
      ('Benchmark the baseline', '跑一轮基线'),
      (
        'Fix the evaluation conditions and record your reference measurements.',
        '固定评测条件，记录参照方法的实际表现。'
      ),
      'research',
      2,
      5),
  'compare': CampusTask(
      'compare',
      ('Test one change', '只改一个因素，跑对照'),
      (
        'Test one change under the same conditions and compare the results.',
        '沿用基线的数据和配置，只改一个因素，把改动前后的指标放进同一张表。'
      ),
      'research',
      2,
      7),
  'share': CampusTask(
      'share',
      ('Show the lab a first result', '带第一张图去组会'),
      (
        'Bring both measurements. Explain the difference, even if the change was slower.',
        '把基线和改动版放在同一张图里。即使更慢，也带去组会解释原因。'
      ),
      'research',
      2,
      7),
  'topicExperiment': CampusTask(
      'topicExperiment',
      ('Investigate my question', '验证我自己的研究问题'),
      (
        'Choose a comparison and record what would support or contradict the idea.',
        '选定比较方法，记下哪些结果支持猜想，哪些结果会让自己改主意。'
      ),
      'research',
      2,
      5),
  'paperDraft': CampusTask(
      'paperDraft',
      ('Write the paper', '把实验写成论文'),
      (
        'Write the question, add the comparison plot, and explain one result that surprised you.',
        '写清研究问题，把对照图放进正文，再解释一个和预期不同的结果。'
      ),
      'research',
      3,
      6),
  'paperSubmit': CampusTask(
      'paperSubmit',
      ('Submit before the deadline', '赶在截稿前投稿'),
      (
        'Check the anonymous PDF with your coauthors and submit it.',
        '和合作者核对匿名稿，修掉最后一张跑版的图，提交后收到稿件编号。'
      ),
      'research',
      1,
      3),
  'paperReply': CampusTask(
      'paperReply',
      ('Answer the reviewers', '审稿意见回来了'),
      (
        'A reviewer questions the comparison. Rerun the disputed condition and write a response.',
        '审稿人圈出了最反常的一组数据。按原配置复跑，把结果和解释一起写进回复。'
      ),
      'research',
      2,
      5),
  'paperDecision': CampusTask(
      'paperDecision',
      ('The acceptance email', '录用邮件来了'),
      (
        'Your paper was accepted. Confirm the author list and send the camera-ready version.',
        '邮件开头写着 Congratulations！给合作者发完消息，再核对作者顺序、交上终稿。'
      ),
      'research',
      1,
      3),
  'conference': CampusTask(
      'conference',
      ('Present the paper at the conference', '去会议讲这项工作'),
      (
        'Pack your slides. Someone in the audience asks about an unexpected result.',
        '带上报告去会场。台下有人追问那组出乎意料的数据，你翻到备用页，把当时的对照讲清楚。'
      ),
      'research',
      3,
      6),
  'mentorJunior': CampusTask(
      'mentorJunior',
      ('Coach a first-time researcher', '回来做前辈，带新人跑第一轮'),
      (
        'A new club member cannot reproduce the figure. Compare configurations together and let them rerun it.',
        '社团新人复现不出论文里的图。你们一起找出不一致的配置，让对方自己跑出第一条曲线。'
      ),
      'research',
      2,
      4),
  'studyBuddy': CampusTask(
      'studyBuddy',
      ('Meet a study partner', '约同学一起刷两题'),
      (
        'Compare one solution after class and swap contact details.',
        '下课对一道题，交换联系方式。'
      ),
      'academic',
      1,
      3),
  'teachBack': CampusTask(
      'teachBack',
      ('Host a whiteboard session', '和学习搭子开白板小讲堂'),
      (
        'Your study partner brings two classmates. Explain the example together.',
        '上次的学习搭子又带了两个人来，这回换你画图讲题。'
      ),
      'academic',
      1,
      5),
};

List<String> campusMentorCourses(CampusRun run) => {
      if (run.mentorCourse != null) run.mentorCourse!,
      ...run.courses,
      ...run.transcript.keys,
    }.toList();

const campusPaperStages = [
  'paperDraft',
  'paperSubmit',
  'paperReply',
  'paperDecision',
  'conference',
  'mentorJunior'
];

Iterable<CampusTask> _paperTasks(CampusRun run) sync* {
  final topic = run.researchTopic;
  if (topic == null) return;
  for (final id in ['topicExperiment', ...campusPaperStages]) {
    if (run.memories.contains('work:$id')) continue;
    final stage = campusRouteTasks[id]!;
    yield CampusTask(
        id,
        ('${stage.title.$1} · $topic', '${stage.title.$2} · $topic'),
        stage.detail,
        stage.metric,
        stage.ap,
        stage.points);
    return;
  }
}

List<CampusTask> campusStoryTasks(CampusRun run) {
  if (run.demo) return const [];
  final m = run.memories;
  final research = m.contains('lab:shared')
      ? null
      : m.contains('lab:compared')
          ? 'share'
          : m.contains('lab:baseline') && campusLabMember(run)
              ? 'compare'
              : m.contains('lab:joined')
                  ? 'pilot'
                  : m.contains('lab:contact')
                      ? 'visit'
                      : (run.round % 3 == 0 &&
                              (run.life > 0 || m.contains('roommate')))
                          ? 'referral'
                          : run.round.isEven
                              ? 'pitch'
                              : 'contact';
  return [
    if (research != null)
      campusRouteTasks[research]!
    else if (campusPeak(run))
      campusRouteTasks['labUpdate']!,
    if (m.contains('lab:shared')) ..._paperTasks(run),
    if (!m.contains('study:hosted') &&
        (run.round % 3 == 0 || m.contains('study:partner')))
      campusRouteTasks[
          m.contains('study:partner') ? 'teachBack' : 'studyBuddy']!
  ];
}

// Short and long invitations alternate across weeks, while each save keeps its plans.
const _outingScenes = <(CampusCopy, CampusCopy, int)>[
  (
    ('grab bubble tea', '去买奶茶'),
    (
      'We traded the last tapioca pearl for a story about our week.',
      '我们一边排队一边交换这周的糗事，最后争起了杯底那颗珍珠。'
    ),
    1
  ),
  (
    ('browse the book swap', '逛换书摊'),
    ('We each picked a book for the other person.', '我们各挑了一本书给对方，扉页上留了选它的理由。'),
    1
  ),
  (
    ('walk by the lake', '沿湖散步'),
    (
      'We guessed what the birds were yelling about until the lights came on.',
      '我们沿湖猜水鸟到底在吵什么，路灯亮了才往回走。'
    ),
    2
  ),
  (
    ('visit the night market', '去夜市找吃的'),
    (
      'We split a skewer neither of us could name and caught the last bus back.',
      '我们分了一串谁也叫不出名字的小吃，掐着点搭上了末班车。'
    ),
    3
  ),
  (
    ('try the pottery studio', '去陶艺教室捏杯子'),
    (
      'Our cups came out crooked. We swapped them anyway.',
      '两个杯子都捏歪了。我们把歪的方向一比，笑着交换了作品。'
    ),
    2
  ),
  (
    ('take a photo walk downtown', '坐车去老街拍照'),
    (
      'We took a picture on the same bridge and brought back two completely different views.',
      '我们站在同一座桥上拍照，回来看才发现，一个人在拍河，另一个人在拍岸边的猫。'
    ),
    3
  ),
];

Iterable<CampusTask> campusOutings(CampusRun run) sync* {
  if (run.demo || run.round < 2) return;
  for (final bond in [CampusBond.friendship, CampusBond.romance]) {
    final enabled = run.relationships.enabled.contains(bond);
    final met = run.memories.contains('bond:${bond.name}') ||
        run.relationships.points(bond) > 0;
    if (bond == CampusBond.romance && !met) continue;
    final index = run.seed + run.round + bond.index;
    final contact = run.contact(bond);
    for (final scene in [index % 2, if (met) 2 + index % 4]) {
      final (activity, _, slots) = _outingScenes[scene];
      final id = 'outing:${run.round}:${bond.name}:$scene';
      if (!enabled &&
          !(run.phase == CampusPhase.message && run.schedule.contains(id))) {
        continue;
      }
      yield CampusTask(
          id,
          (
            'Ask ${contact.$1} to ${activity.$1}',
            '约${contact.$2}${activity.$2}'
          ),
          (
            'Plan: $slots slots together · ♥ +1 per slot.',
            '计划一起玩 $slots 格，每格 ♥ +1。'
          ),
          'life',
          slots,
          slots,
          contactBond: bond);
    }
  }
}

CampusRelationshipEpisode campusOutingMemory(
    CampusRun run, CampusTask task, int spent, int gained) {
  final bond = task.contactBond!;
  final scene = _outingScenes[int.parse(task.id.split(':').last)];
  final detail = spent == task.ap
      ? scene.$2
      : ('We only had time for part of our plan.', '时间有些紧，我们只玩了一会儿。');
  return CampusRelationshipEpisode(
      id: task.id,
      bond: bond,
      contact: run.contact(bond),
      title: task.title,
      action: task.title,
      message: task.detail,
      success: (
        '${detail.$1} $spent slots together · ♥ +$gained.',
        '${detail.$2} 实际相处 $spent 格 · ♥ +$gained。'
      ),
      affinity: gained);
}

const restTask = CampusTask(
    'rest', ('Rest', '补觉'), ('Recover 1 energy.', '恢复 1 点精力。'), 'energy', 1, 1);
const socialTask = CampusTask('social', ('Board game night', '桌游夜'),
    ('Two slots with friends.', '留出两格放松玩桌游。'), 'life', 2, 8,
    from: 5, contiguous: true);
const plannedLabTask = CampusTask(
    'plannedLab',
    ('Lab notebook check', '跑一轮实验检查'),
    ('Keep a clean result in my lab notebook.', '在实验笔记里留下一份干净的结果。'),
    'research',
    2,
    8,
    from: 3);
const conTask = CampusTask('social', ('Anime con', '漫展'),
    ('My ticket check-in is in slots 6–7.', '我的检票时间在第 6–7 格。'), 'life', 2, 8,
    from: 5, until: 7, contiguous: true);

const sortTask = CampusTask(
    'sortRush',
    ('The club maze booth', '社团的迷宫寻物摊'),
    ('The club hid three keys in a garden maze.', '同学把三把钥匙藏在花园迷宫里，过来找找。'),
    'life',
    1,
    4,
    from: 3);
const cultureTask = CampusTask('cultureBooth', ('World Culture Expo', '世界文化展'),
    ('Help a friend keep their stall running.', '帮朋友把快闪摊位撑起来。'), 'life', 2, 7,
    from: 3, contiguous: true);
const musicTask = CampusTask(
    'micEncore',
    ('Music Night', '开放麦音乐夜'),
    ('Play snake with the band while waiting backstage.', '开演前和乐队在后台比一局贪吃蛇。'),
    'life',
    1,
    5,
    from: 3);

CampusTask campusWeeklyActivity(CampusRun run) {
  if (run.demo) return conTask;
  return switch (run.round) {
    2 || 8 || 14 => const CampusTask(
        'commonsMaze',
        ('Lost in the Commons', '朋友的钥匙掉在花园了'),
        ('Help a friend find a key.', '花一格帮朋友找钥匙。'),
        'life',
        1,
        5),
    5 || 10 || 19 => const CampusTask(
        'arcadeSnake',
        ('One arcade token', '食堂门口的街机挑战'),
        ('Take a quick snake break.', '饭后来一局迷你贪吃蛇。'),
        'life',
        1,
        5),
    4 || 16 => sortTask,
    7 => cultureTask,
    11 || 17 => musicTask,
    final round
        when round % 3 == 0 && (campusLabMember(run) || run.deferredLab) =>
      plannedLabTask,
    _ => socialTask,
  };
}

class CampusMiniGame {
  const CampusMiniGame(this.id, this.title, {this.snake = false});
  final String id;
  final CampusCopy title;
  final bool snake;

  // Directions are up, right, down and left. The UI and settlement replay
  // the same moves, including wall collisions and snake growth.
  ArcadeBoard play(List<int> moves, int variant) {
    if (moves.length > 160 || moves.any((d) => d < 0 || d > 3)) {
      throw const FormatException('无效的移动记录。');
    }
    int mirror(int cell) =>
        variant.isEven ? cell : cell ~/ 5 * 5 + 4 - cell % 5;
    final walls = snake ? <int>{} : {1, 6, 8, 11, 13, 16}.map(mirror).toSet();
    final goals = (snake ? [13, 18, 17] : [10, 22, 4]).map(mirror).toList();
    final body = [mirror(snake ? 12 : 0)];
    var points = 0;
    var over = false;
    for (final move in moves) {
      if (over || points == goals.length) break;
      final x = body.first % 5 + const [0, 1, 0, -1][move];
      final y = body.first ~/ 5 + const [-1, 0, 1, 0][move];
      final next = y * 5 + x;
      final eating = next == goals[points];
      if (x < 0 ||
          y < 0 ||
          x >= 5 ||
          y >= 5 ||
          walls.contains(next) ||
          snake &&
              body
                  .take(eating ? body.length : body.length - 1)
                  .contains(next)) {
        if (snake) over = true;
        continue;
      }
      body.insert(0, next);
      if (!snake || !eating) body.removeLast();
      if (eating) points++;
    }
    return (
      body: body,
      walls: walls,
      target: points < 3 ? goals[points] : null,
      points: points,
      over: over || points == 3 || moves.length == 160
    );
  }
}

typedef ArcadeBoard = ({
  List<int> body,
  Set<int> walls,
  int? target,
  int points,
  bool over
});

const campusMiniGames = {
  'sortRush': CampusMiniGame('sortRush', ('Find the lost items', '花园迷宫寻物')),
  'micEncore':
      CampusMiniGame('micEncore', ('Backstage snake', '后台街机：贪吃蛇'), snake: true),
  'commonsMaze':
      CampusMiniGame('commonsMaze', ('Find the garden keys', '在花园里找钥匙')),
  'arcadeSnake':
      CampusMiniGame('arcadeSnake', ('Arcade snake', '街机贪吃蛇'), snake: true),
};

CampusMiniGame? campusMiniGameFor(CampusRun run) {
  for (final (id, _, points) in run.ledger) {
    if (points <= 0) continue;
    final game = switch (id) {
      'arcadeDate' => 'arcadeSnake',
      _ => id,
    };
    if (campusMiniGames.containsKey(game)) return campusMiniGames[game];
  }
  return null;
}
