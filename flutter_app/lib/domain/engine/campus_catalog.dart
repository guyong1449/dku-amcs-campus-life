import '../models/campus_run.dart';
import '../models/campus_relationship.dart';
import '../models/game.dart';
import 'campus_requirements.dart';
import 'amcs_courses.dart';

part 'campus_social.dart';
part 'campus_seasons.dart';

typedef CampusCopy = (String, String);
typedef CampusOffer = ({
  List<String> choices,
  Map<String, List<String>> plans,
  List<String> locked,
  List<String> reserved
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
  'CCORE101': ('CC1 · CCORE 101', ('China in the World', '世界中的中国'), 4),
  'CCORE201': (
    'CC2 · CCORE 201',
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
      : run.session >= 4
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
  final writing = language ??
      ['WOC211', 'WOC201', 'WOC202']
          .where((id) => !campusPassed(run, id))
          .firstOrNull ??
      'WOC';
  final reserved = [
    if (requiredCore != null) requiredCore,
    writing,
    if (run.session == 0) 'WRIT',
  ];
  final fallback = {
    ...preferred,
    ...candidates,
    if (run.year == 2 && campusPassed(run, 'CCORE201')) 'CCORE202',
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
    reserved: reserved,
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
  final hasPairSlot = base.length == offer.reserved.length + 2;
  if (!hasPairSlot) return companion == null ? base : null;
  final reserved = [main, ...offer.reserved];
  if (companion == null) {
    // The open seminar guarantees a full timetable. Linked co-requisites
    // stay together even when only the main section was requested.
    if (main == 'ELECTIVE' ||
        campusGates(run, main, offer.reserved).isNotEmpty) {
      return base;
    }
    return [...reserved, 'ELECTIVE'];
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
      this.contactBond,
      this.sceneSource});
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
  final String? sceneSource;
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
    ('Use the makeup slot', '去补交作业'),
    ('Keep the current plan', '先忙这周的事'),
    (
      'I replaced the missing submission. One overdue checkpoint is off my list.',
      '老师收到了，我总算把上次漏的那份交上了'
    ),
    (
      'I kept this week on track. The omitted submission is still on my list.',
      '这周先按原计划来，上次那份作业还欠着'
    ),
    ('A submission recovered', '补交回执'),
    slots: 2,
    points: 5,
  ),
  'lessonOffline': CampusPunchline(
    ('Open the cached notes', '打开存好的讲义'),
    ('Start the written part first', '先写不用看视频的题'),
    (
      'The notes had the one diagram I needed. I finished the exercise and saved a local copy.',
      '原来那张图讲义里也有。我照着做完了题，把这页单独存了一份'
    ),
    (
      'I answered the questions I could do offline. The video was still buffering.',
      '我先把会的几题写了，回头再看视频'
    ),
    ('Offline tutorial notes', '离线讲义'),
    slots: 1,
    points: 5,
  ),
  'cloudHold': CampusPunchline(
    ('Run the small test locally', '在自己电脑上跑一次'),
    ('Document the blocker and move on', '记下报错，先忙别的'),
    (
      'The local run caught a broken input before I burned another cloud slot.',
      '在自己电脑上一试就看见了，有一列数据读错了'
    ),
    (
      'I added the error to my notes and protected the rest of the week.',
      '我把报错截了图，等能登录了再接着查'
    ),
    ('Local fallback benchmark', '本地测试记录'),
    points: 8,
  ),
  'cultureAfterparty': CampusPunchline(
    ('Join the language café', '过去一起坐会儿'),
    ('Keep tonight free', '今晚先回宿舍'),
    (
      'I found the stall crew again. We traded snacks and fixed each other’s terrible tongue-twisters.',
      '零食还真给我留着。有人教我一句绕口令，我念了三遍都没念对'
    ),
    (
      'I sent a quick thanks and saved the invitation in my diary.',
      '我回了句“下回一定”，先回宿舍歇着了'
    ),
    ('A seat at the culture table', '咖啡桌上的合照'),
    slots: 1,
    points: 7,
  ),
  'hackSprint': CampusPunchline(
    ('Cut features and ship a real demo', '先演示能用的部分'),
    ('Keep the week for coursework', '回去赶作业'),
    (
      'We cut the dashboard. The one button left worked live and someone asked for our repo.',
      '我们跳过坏掉的页面，把剩下的功能演示完了。下台时还有人来问代码放在哪儿'
    ),
    (
      'I kept the idea and the whiteboard photo for another weekend.',
      '我把白板上的点子拍了下来，等作业交了再接着做'
    ),
    ('A prototype that ran live', '现场演示的原型'),
    points: 9,
  ),
  'group': CampusPunchline(
    ('Agree on owners and deadlines', '在群里把分工定下来'),
    ('Finish my own assignment first', '先把自己的作业交了'),
    (
      'We gave each part an owner and deadline. I know who is checking the chart and who is writing the draft.',
      '群里终于定下来了：我核对图表，另外两个人分头写初稿'
    ),
    (
      'I protected my own deadline. The draft still has only a heading, and the group has to decide who does the rest.',
      '我先交了自己的作业。再打开共享文档时，还是只有那个标题'
    ),
    ('A group task checklist', '小组分工表'),
    slots: 1,
    points: 5,
  ),
  'teammate': CampusPunchline(
    ('Review their changes and finish my part', '看看队友改了什么'),
    ('Leave the review until tomorrow', '明天再看'),
    (
      'Their chart and notes were usable. I could finish my own part without redoing the whole draft.',
      '我照着队友的批注把自己那段补齐了，这次总算不用从头改'
    ),
    (
      'Their work is in the shared draft. I left the review until I have more time.',
      '我回了句“收到”，等手头这份交了再看'
    ),
    ('A useful review from a teammate', '队友的批注'),
    slots: 1,
    points: 6,
  ),
  'expo': CampusPunchline(
    ('I help run the club table', '去摊位教一局'),
    ('I keep my afternoon free', '下午先忙自己的事'),
    (
      'I taught the newcomers a game. The club put my name down for its last game night.',
      '第一局是我教的。收摊时他们把我拉进群，说放假前还想再约一桌'
    ),
    (
      'I kept my afternoon free and let the club find another host.',
      '我跟朋友说下午走不开，请他再问问别人'
    ),
    ('Club expo host', '桌游摊合照'),
  ),
  'farewell': CampusPunchline(
    ('I play one last round', '去打最后一局'),
    ('I let the club fill my seat', '让别人先玩'),
    (
      'I made it to the final round and tucked the scorecard into my diary.',
      '我赶上了。散场时大家在计分纸上签了名，我把它夹进了日记'
    ),
    (
      'I passed on the last round this time, and the club filled my seat.',
      '我没赶上，群里倒是很热闹，连最后一局的比分都发来了'
    ),
    ('Final game-night scorecard', '最后一局的计分纸'),
  ),
  'shuttle': CampusPunchline(
    ('I catch the last shuttle', '赶末班车去漫展'),
    ('I stay on campus', '留在学校'),
    (
      'I caught the shuttle and kept the ticket stub from my first con.',
      '车刚到我就上去了。回来收拾包时，才发现票根一直揣在兜里'
    ),
    ('I stayed on campus and left the con ticket unused.', '我没去赶车，手机里那张票也就没用上'),
    ('Anime con ticket stub', '漫展票根'),
  ),
  'exhibit': CampusPunchline(
    ('I stop by the student exhibition', '去看朋友的照片'),
    ('I keep my plans', '改天再去'),
    (
      'My friend showed me a night shot and told me how long she waited for that one window to light up.',
      '朋友带我看了那张夜景。她说拍了好几晚，就为了等窗边那盏灯亮起来'
    ),
    (
      'I kept my plans and saved the exhibit name to look up later.',
      '我问清了展到哪天，想等我们俩都有空再一起去'
    ),
    ('Student exhibition postcard', '摄影展明信片'),
  ),
  'baseline': CampusPunchline(
    ('I run the baseline before closing', '趁机位空着跑基线'),
    ('I leave the machine for later', '下次再跑'),
    (
      'I saved the baseline plot and can compare future runs against it.',
      '结果跑出来了，我把配置和图一起存好，下次改了方法就拿它来比'
    ),
    (
      'I left the lab slot open and kept my original schedule.',
      '我在群里说了声今天不用，后面排队的同学接着跑'
    ),
    ('Baseline plot', '基线结果图'),
  ),
  'seminar': CampusPunchline(
    ('I rehearse my SRS presentation', '去彩排暑研汇报'),
    ('I keep this slot for other work', '这次先不去'),
    (
      'I tightened my explanation and saved my slides for the showcase.',
      '队友听我讲到第三页就举手了。我才发现，那条曲线还得多解释一句'
    ),
    (
      'I skipped rehearsal and kept my notes for another chance to present.',
      '我把讲稿存好了，下次约到时间再练'
    ),
    ('SRS presentation slides', '改过的汇报讲稿'),
  ),
  'diceThesis': CampusPunchline(
    ('I join the emergency game', '去桌游社凑一桌'),
    ('I protect my own deadline', '回去赶作业'),
    (
      'I won on a weird rulebook footnote. Somehow everyone voted me club treasurer.',
      '最后一轮有人记错了规则，我翻到那页才发现，居然是我赢了'
    ),
    (
      'I went back to finish my homework. They named a house rule after my absence.',
      '我发了张没写完的作业给他们，群里回了一排“快去写”'
    ),
    ('Emergency board game', '那晚的计分纸'),
  ),
  'posterBlank': CampusPunchline(
    ('I reprint an honest poster', '检查文件，再印一张'),
    ('I finish today’s homework', '先把空白海报撤下来'),
    (
      'My replacement poster only had one readable chart, and three people stayed to ask how I built it.',
      '我换了导出设置，图终于印全了。贴出去没多久，就有同学停下来问那张图怎么看'
    ),
    (
      'I took the blank poster down. Someone had already asked for my artist statement.',
      '我去撤海报时，已经有人扫过那个码，还问我推荐食堂哪个菜'
    ),
    ('One honest chart', '重印的海报'),
    points: 10,
  ),
  'washerUnion': CampusPunchline(
    ('I ping the dorm chat for the owner', '在宿舍群里问一声'),
    ('I switch to another washer', '换台洗衣机'),
    (
      'I tracked down the owner. The dorm chat finally stopped analysing that sock photo.',
      '我报了机器编号，没一会儿就有人下来拿衣服，还跟我说了声谢谢'
    ),
    (
      'I moved to an empty washer. The first dorm-chat reply still said my socks looked familiar.',
      '我换了旁边那台。等衣服洗上了，群里才有人回：“那双袜子好像是我的”'
    ),
    ('Laundry dispute mediator', '洗衣房的群消息'),
    slots: 1,
    points: 5,
  ),
  'gpuAuction': CampusPunchline(
    ('I run one clean benchmark', '排到我就跑这组实验'),
    ('I give up my queue slot', '把位置让给下一位'),
    (
      'My tiny benchmark finished cleanly. The person behind me called it the first responsible GPU run tonight.',
      '轮到我时配置都准备好了，结果一出来，我就把卡让给了下一个人'
    ),
    (
      'I handed over my slot. The next job in the queue was named “final_final_really_final”.',
      '我擦掉了白板上自己的名字，告诉下一位可以开始跑了'
    ),
    ('A GPU slot, well spent', '这次实验的日志'),
    points: 10,
  ),
  'dumplingAlibi': CampusPunchline(
    ('I ask the counter for a fresh plate', '拿到窗口换一份'),
    ('I grab hot noodles instead', '换碗热面吃'),
    (
      'My second plate was actually cooked. I kept the first dumpling photo just in case.',
      '窗口给我重新煮了一份。我拍了张热气腾腾的照片，告诉室友这回能吃了'
    ),
    (
      'I went for hot noodles instead. The chat is still holding a trial for that dumpling.',
      '我换了碗面。等我吃完，室友还在问那盘饺子后来怎么样了'
    ),
    ('Hot lunch at last', '热乎的午饭'),
    slots: 1,
    points: 4,
  ),
  'demoLab': CampusPunchline(
    ('Stay and run the full lab', '留下来跑完实验'),
    ('Go to the con first', '先去漫展'),
    (
      'I stayed for the full run and saved my baseline plot. By the time I looked up, the con group photo had already landed in the chat.',
      '我把基线图存好，拿起手机时，朋友已经把漫展合照发过来了'
    ),
    (
      'I made the con check-in on time. The GPU and its queue can wait for my next slot.',
      '我赶上了检票，把没跑的那组实验记在了明天的安排里'
    ),
    ('The last GPU', '基线结果图'),
  ),
};

const campusEventResults = <String, CampusCopy>{
  'peer': (
    'We read the opening together and marked the sentence that needed an example.',
    '我读完开头，圈出了一句没看懂的地方。同学说他也卡在那儿，准备换个例子'
  ),
  'source': (
    'I left lunch with a page of interview notes.',
    '午饭后聊了半个小时，笔记记了满满一页'
  ),
  'help': (
    'We traced the error to the input on the first line.',
    '我把报错重现给助教看。两个人从第一行查起，很快找到了问题'
  ),
  'club': (
    'We finally got through the whole song together.',
    '半小时刚好够用，这次我们从头到尾合了一遍'
  ),
  'data': (
    'I checked the columns and noted which one was missing.',
    '我把列名和说明挨个对了一遍，还真少了一列，幸好没直接开始跑'
  ),
  'family': (
    'I sent a dinner photo and got one back from home.',
    '我拍了晚饭发过去，家里也回了一张。今天两边居然都吃了番茄炒蛋'
  ),
  'fair': (
    'The alum asked about my project and told me what to show first next time.',
    '校友听完我的项目，指着其中一页说：“下次可以先讲这个”'
  ),
  'gcc': (
    'We picked a topic and divided up the first round of interviews.',
    '群里投完票，我们把题目定了，顺手分好了第一轮谁去问谁'
  ),
  'rain': (
    'We watched the rain from a table by the window.',
    '我们找了张靠窗的桌子喝茶。等雨停了，反倒都不想走了'
  ),
  'lab': (
    'I saved the results and the run configuration before logging out.',
    '退出机位之前，我把图和配置都拷回来了'
  ),
  'travel': (
    'I took the afternoon train and made it back for dinner.',
    '我赶上了那班车，在昆山逛了一下午，回来还赶上了晚饭'
  ),
  'mock': (
    'On my second try I could explain the project in a minute.',
    '第一遍还没讲到结果时间就到了。第二遍少讲了两句背景，正好一分钟'
  ),
  'archive': (
    'I reran the original settings and got the same curve.',
    '照着原配置又跑了一遍，两条曲线对上了。这回我把步骤也记下来了'
  ),
  'cc3': (
    'Arguing the other side made me reread the evidence.',
    '真换到另一边才发现，同一条例子还能这样讲'
  ),
  'band': (
    'I caught the first song. My friend waved from the stage.',
    '我刚坐下，第一首歌就开始了。朋友在台上看见我，还冲我挥了下手'
  ),
  'poster': (
    'My neighbor could finally tell the two curves apart.',
    '我把图例换成了方法名，隔壁组的同学这次一眼就看明白了'
  ),
  'volunteer': (
    'By the second game the new players were teaching each other.',
    '第一局我还在挨个讲规则，第二局他们已经会互相提醒了'
  ),
  'swim': ('I got in a few laps before dinner.', '我趁泳池人少游了几个来回，出来的时候刚好饿了'),
  'mentor': (
    'I sent the result back to my advisor with a question.',
    '照着老师的建议跑了一次，我把结果和一个没想通的问题一起回了过去'
  ),
  'cat': (
    'The care team said to let the cat sleep, so I pulled up another chair.',
    '照护组说让它接着睡就行。我从旁边拖了把椅子回来'
  ),
  'work': (
    'I found yesterday’s backup and copied the files back.',
    '昨天那份备份还在。我把文件拷回来，又看了一遍，好在都能打开'
  ),
  'music': (
    'I slipped into the seat my friend had saved just as the music started.',
    '刚坐到朋友留的位置上，台上就开始唱了'
  ),
  'canteen': (
    'The counter cooked me a fresh serving.',
    '窗口看了一眼就给我重新做了一份，我坐下来总算能安心吃了'
  ),
  'ac': (
    'The room finally warmed up after someone reset the thermostat.',
    '宿管帮我重新调了一下，回屋坐了会儿，吹出来的风总算是热的了'
  ),
  'innovation': (
    'We read the abstract one last time and sent the proposal in.',
    '我跟队友把摘要从头念了一遍，改掉一句拗口的话，赶在截止前交上去了'
  ),
  'boardLost': (
    'Someone had handed my board in at Lost and Found.',
    '失物招领那块板底下有我贴的贴纸，确实是我的'
  ),
  'takeout': (
    'I ate something hot and messaged the restaurant about the mix-up.',
    '我给店家发了取餐架的照片，先去食堂吃了碗热的'
  ),
  'washer': (
    'The owner came downstairs and freed up the machine.',
    '我在群里问了一声，楼上同学很快下来把衣服拿走了'
  ),
  'dryer': (
    'I hung the hoodie up and wore a different one to dinner.',
    '我把卫衣挂起来，换了件干的出门，刚好赶上吃饭'
  ),
  'dinner': (
    'I put my laptop away and joined my friends for dinner.',
    '我收了电脑赶过去，他们连我平时爱点的菜都记得'
  ),
  'online': (
    'We played a round, said goodnight and logged off.',
    '我们打完那把就下线了，临走还约了下次有空再玩'
  ),
  'desk': (
    'I got the experiment running before I left my desk.',
    '今天那组实验终于跑起来了。我把日志存好才关电脑'
  ),
};

const _messageSeeds = <(String, CampusCopy, CampusCopy, String)>[
  (
    'makeupReview',
    ('A makeup slot opened', '作业还能补交'),
    (
      'One older submission is still outstanding. This slot can clear it, if I make room.',
      '老师把提交入口又打开了，上次漏交的作业还能补'
    ),
    'academic'
  ),
  (
    'lessonOffline',
    ('The tutorial froze at 99%', '教程卡在 99%'),
    (
      'The assignment is open. The only chapter I need is stuck on a spinning circle.',
      '前几节都能看，偏偏作业要用的那节一直在转圈'
    ),
    'academic'
  ),
  (
    'cloudHold',
    ('The cloud lab wants another sign-in', '云实验室要重新登录'),
    (
      'My job reached the front of the queue just as the account asked for verification.',
      '我的任务终于排到第一个了，屏幕上却弹出了登录验证'
    ),
    'research'
  ),
  (
    'cultureAfterparty',
    ('The culture stall saved me a seat', '收完摊去吃点东西'),
    (
      'After we packed up the stall, the crew invited me back for a language café and leftover snacks.',
      '刚才一起摆摊的同学发来消息：“我们在语言咖啡桌这边，给你留了点吃的，来吗？”'
    ),
    'life'
  ),
  (
    'hackSprint',
    ('The prototype broke before the pitch', 'HackDKU 上台前出了点问题'),
    (
      'Our hackathon slot is next. I can cut the broken screen and demo the part we actually tested.',
      '再过一组就轮到我们了，偏偏有个页面打不开。队友问：“要不先演示另外两个功能？”'
    ),
    'research'
  ),
  (
    'peer',
    ('EAP peer review moved up', 'EAP 互评提前了'),
    (
      'The class chat says peer review moved up—I can check a draft before tonight or keep my schedule.',
      '同学把草稿发给我：“你今晚有空吗？想麻烦你帮我看看开头”'
    ),
    'life'
  ),
  (
    'expo',
    ('One last club table', '桌游摊缺个人'),
    (
      'The board game club needs one extra pair of hands at the expo table.',
      '桌游社的朋友发来消息，第一桌来了几个新手，问我能不能过去教一局'
    ),
    'life'
  ),
  (
    'source',
    ('GChina interview window', '午饭后的校园访谈'),
    (
      'My campus interview slot just opened right after lunch.',
      'GChina 的访谈约在午饭后。对方想确认我去不去，好把时间留出来'
    ),
    'research'
  ),
  (
    'shuttle',
    ('Last shuttle to the con', '去漫展的末班车'),
    (
      'My con ticket is already in my phone, and the last shuttle leaves from the gate soon.',
      '票已经买好了，再不收拾东西，校门口那班车就要走了'
    ),
    'life'
  ),
  (
    'help',
    ('TA office hours still open', '助教还在办公室'),
    (
      'The TA is still in the lab if I bring the shortest bug that breaks my code.',
      '那个报错我查了半天。助教说他还在，让我带电脑过去看看'
    ),
    'research'
  ),
  (
    'club',
    ('Rehearsal room opened up', '排练室有人退订了'),
    (
      'The booking system shows the rehearsal room is free for another half hour.',
      '刚看到预约提醒，排练室空了半小时，够我们把那首歌再过一遍'
    ),
    'life'
  ),
  (
    'data',
    ('My dataset finally arrived', '数据下好了'),
    (
      'The download notification just popped up—I can verify the columns right now.',
      '等了一下午，总算下完了。我想先打开看看，每一列跟说明里写的是不是一样'
    ),
    'research'
  ),
  (
    'family',
    ('Dinner check-in from home', '家里问我吃饭了没'),
    (
      'Family chat popped up asking for a photo of tonight’s dinner.',
      '家里发来一句：“今晚吃什么呀？拍张照片给我们看看”'
    ),
    'life'
  ),
  (
    'fair',
    ('Career fair slot opened', '去招聘会见见校友'),
    (
      'An alum chat slot opened up where I can walk through my first project.',
      '午饭后有位校友在招聘会，我正好可以拿上自己做的项目去跟人聊聊'
    ),
    'life'
  ),
  (
    'baseline',
    ('A lab machine just freed up', '实验室空出一台机器'),
    (
      'Lab notice: one machine freed up, enough for me to run a baseline before closing.',
      '群里有人说机器用完了。现在开始跑的话，关门前应该能拿到基线结果'
    ),
    'research'
  ),
  (
    'gcc',
    ('GCC group topic vote', '小组还没定题'),
    (
      'Group chat poll: energy use or food waste? I need to help lock our starting point.',
      '群里一半人想做校园能耗，一半人想做食物浪费，大家在等我投最后一票'
    ),
    'research'
  ),
  (
    'rain',
    ('Rain changed my afternoon', '下雨了，飞盘打不成了'),
    (
      'Weather alert cancelled frisbee—I can switch to tea indoors instead.',
      '场地上都是水。有人提议：“反正都出来了，要不进去喝杯茶？”'
    ),
    'life'
  ),
  (
    'lab',
    ('My lab script finished', '实验跑完了'),
    (
      'Terminal ping: my script finished, and I should save a plot before the slot closes.',
      '终端里已经有结果了，趁机位还没收回，我得把图和日志一起存下来'
    ),
    'research'
  ),
  (
    'travel',
    ('Kunshan afternoon train', '下午去昆山逛逛'),
    (
      'If I catch the next train, I can explore town and still make it back by dinner.',
      '下一班车还有一会儿，现在出门正好能逛一圈，晚饭前回来'
    ),
    'life'
  ),
  (
    'mock',
    ('Pop-up mock interview', '多了个模拟面试名额'),
    (
      'There’s an open slot to practice pitching my project in one minute.',
      '学长说还有个空位，要我试试能不能用一分钟讲清楚自己做的项目'
    ),
    'life'
  ),
  (
    'archive',
    ('Reproduce my own plot', '这张图能再跑出来吗？'),
    (
      'My chart looks great, so I should verify I can reproduce it cleanly from scratch.',
      '整理笔记才发现，我忘了记这张图是怎么跑的。幸好原来的配置还在'
    ),
    'research'
  ),
  (
    'cc3',
    ('CC3 debate side swap', 'CC3 讨论要换边'),
    (
      'Seminar update: we’re swapping one piece of evidence with the other group.',
      '老师让两组交换立场。刚才我们用来反驳对方的例子，现在得换个角度讲'
    ),
    'research'
  ),
  (
    'band',
    ('Friends on stage tonight', '今晚朋友上台'),
    (
      'There’s an aisle seat waiting for me if I step away from my desk now.',
      '朋友把座位号发给我：“过道边那个给你留着，开场前来就行”'
    ),
    'life'
  ),
  (
    'poster',
    ('One-page poster fix', '海报上的图看不明白'),
    (
      'My figure legend needs a rewrite so someone outside the lab can actually read it.',
      '隔壁组的同学看了半天，指着两条线问：“哪条才是你的结果？”'
    ),
    'research'
  ),
  (
    'farewell',
    ('Last board game night', '放假前再玩一局'),
    (
      'Group chat ping: one last short round before everyone packs up for break.',
      '桌游群里有人问：“走之前还能凑一桌吗？差一个人”'
    ),
    'life'
  ),
  (
    'volunteer',
    ('Expo volunteer ping', '帮社团带一桌新人'),
    (
      'The expo booth needs someone to host the opening table for an hour.',
      '下午的社团展缺人教规则，朋友问我能不能去带第一桌'
    ),
    'life'
  ),
  (
    'swim',
    ('Pool lane wide open', '晚饭前去游泳'),
    (
      'The gym tracker shows open lanes—I could squeeze in a quiet swim before dinner.',
      '泳池这会儿人少，我的泳衣也在宿舍，吃饭前来得及游一会儿'
    ),
    'life'
  ),
  (
    'seminar',
    ('SRS research rehearsal', '暑研汇报彩排'),
    (
      'Because I did Summer SRS, I’m invited to rehearse Q&A before the showcase.',
      '暑研时的队友问我要不要一起彩排，顺便互相问几个台下可能会问的问题'
    ),
    'research'
  ),
  (
    'mentor',
    ('Mentor feedback arrived', '导师回邮件了'),
    (
      'Inbox ping: my mentor suggested running one tiny test before writing another page.',
      '导师在提纲旁边留了句话：“这个想法可以试试，先跑一次看看结果？”'
    ),
    'research'
  ),
  (
    'cat',
    ('Campus cat diplomacy', '我的椅子上睡了只猫'),
    (
      'A campus cat claimed my study chair. APA notice reminds me to leave feeding to the care team.',
      '我回来时，猫已经在椅子上睡着了。旁边贴着照护组的提醒，让大家别自己喂'
    ),
    'life'
  ),
  (
    'work',
    ('My /work directory looks empty', '我的 /work 文件去哪儿了？'),
    (
      'My mock cluster shows an empty /work folder. Should I check the backup or finish my homework?',
      '登录模拟集群一看，昨天的文件找不到了。我记得还存过一份备份'
    ),
    'research'
  ),
  (
    'music',
    ('Music Night + starts in 10', 'Music Night + 快开场了'),
    (
      'The stage starts in ten minutes and there’s a seat saved for me near the front.',
      '朋友说前排还有座，离开场只剩十分钟了'
    ),
    'life'
  ),
  (
    'canteen',
    ('Lunch, interrupted', '这份午饭好像没熟'),
    (
      'That bite looks suspiciously undercooked. I should swap it and let the counter know.',
      '咬了一口觉得不对劲，我想端回窗口问问能不能换一份'
    ),
    'life'
  ),
  (
    'ac',
    ('The thermostat disagrees with winter', '宿舍空调怎么在制冷？'),
    (
      'It is freezing outside, and my dorm AC somehow locked itself onto Cooler.',
      '外面已经够冷了，出风口还在吹冷风。我又看了一眼遥控器，真是雪花图标'
    ),
    'life'
  ),
  (
    'exhibit',
    ('A friend’s photography show', '去看朋友的摄影展'),
    (
      'A friend has photos up in the Academic Building. She wants to show me her favorite print this afternoon.',
      '朋友的照片在学术楼展出来了。她说下午会在，想当面给我看她最喜欢的那张'
    ),
    'life'
  ),
  (
    'innovation',
    ('Innovation proposal due tonight', '大创申报今晚截止'),
    (
      'I have a topic, a plan, and half an abstract. Should I push it over the line tonight?',
      '题目已经定了，摘要还差半页。队友问：“今晚要不要一起写完交上去？”'
    ),
    'research'
  ),
  (
    'teammate',
    ('Someone actually read the doc', '队友把图改好了'),
    (
      'Notification: three genuinely useful edits landed on our draft and the broken chart is fixed.',
      '打开共享文档，昨天对不上的那张图已经改好了，旁边还留着怎么算的'
    ),
    'academic'
  ),
  (
    'group',
    ('The 2 a.m. group doc ping', '凌晨两点的小组消息'),
    (
      'The shared doc says “almost done.” I opened it and found one freshly bolded title.',
      '队友说“快写完了”。我点开共享文档，昨天那行标题倒是加粗了'
    ),
    'academic'
  ),
  (
    'boardLost',
    ('My skateboard went missing', '门口的滑板不见了'),
    (
      'The rack outside is empty. Check Lost & Found now, or just walk to class on time?',
      '我把滑板停在门口，上完课回来却没看见。要不要先去失物招领问问？'
    ),
    'life'
  ),
  (
    'takeout',
    ('My noodles vanished', '我的面不在外卖架上'),
    (
      'The pickup shelf has every order on campus except my noodles. Time for dinner plan B?',
      '取餐照片里明明有这碗面，我在架子上找了两遍，就是没找着'
    ),
    'life'
  ),
  (
    'washer',
    ('Laundry queue drama', '洗衣机里还有衣服'),
    (
      'The machine took my payment, and there are still somebody else’s wet clothes inside.',
      '扫完码才看见，上一筒衣服还没拿走，钱倒是已经扣了'
    ),
    'life'
  ),
  (
    'dryer',
    ('My hoodie is still damp', '卫衣还是湿的'),
    (
      'Two cycles later my hoodie is still damp, and dinner plans are starting soon.',
      '烘了两轮，袖口一捏还有水。朋友已经在问我几点出门吃饭了'
    ),
    'life'
  ),
  (
    'dinner',
    ('Dinner table for four', '晚饭给我留了位'),
    (
      'The dinner chat says one seat is left for me—can I close my laptop now?',
      '群里发来一张桌子的照片：“给你留了个位子，什么时候到？”'
    ),
    'life'
  ),
  (
    'online',
    ('One quick online round', '来打一把吗？'),
    (
      'Lobby invite popped up. One quick round fits if I start right now.',
      '朋友发来组队邀请，说打完这把就下。我看了眼时间，还来得及'
    ),
    'life'
  ),
  (
    'desk',
    ('Quiet desk, open terminal', '工位终于安静了'),
    (
      'My desk is finally quiet, and I have just enough time to run one small experiment.',
      '旁边的讨论刚结束，正好有段整块时间，我想把今天那组实验跑完'
    ),
    'research'
  ),
  (
    'diceThesis',
    ('Emergency summons from the board game club', '桌游社临时缺个人'),
    (
      'Club ping: their last player left to write a thesis, and my own deadline is suspiciously close.',
      '本来约好的人回去改论文了，群里问谁能顶一下。我看了眼自己的作业，还差一页'
    ),
    'life'
  ),
  (
    'posterBlank',
    ('The printer went minimalist on me', '海报只印出了二维码'),
    (
      'My research poster came out blank except for a QR code that opens today’s lunch menu.',
      '打印机吐出来一大张白纸，中间就一个码。我扫了一下，居然是食堂菜单'
    ),
    'research'
  ),
  (
    'washerUnion',
    ('The washer took my money again', '钱扣了，洗衣机没动'),
    (
      'It took my payment, stayed silent, and still has somebody else’s wet laundry inside.',
      '我在机器前等了半天。门没开，滚筒也没转，里面还有一双不知是谁的袜子'
    ),
    'life'
  ),
  (
    'gpuAuction',
    ('The last working GPU has a waitlist', '排队等实验室的显卡'),
    (
      'Lab whiteboard says “one small test each.” The person ahead of me asks if 80 epochs counts as one.',
      '白板上写着每人先跑一组。前面那位回头问：“我这一组要跑八十轮，也算一组吧？”'
    ),
    'research'
  ),
  (
    'dumplingAlibi',
    ('My dumpling has retained counsel', '这盘饺子好像没熟'),
    (
      'This dumpling looks suspiciously undercooked. Its defence is that it was only “lightly steamed.”',
      '我把饺子掰开拍给室友看。室友回了句：“你还是先拿回窗口问问吧”'
    ),
    'life'
  ),
];

const _demoMessage = CampusMessage(
    'demoLab',
    ('One GPU. One con ticket.', '一张显卡，一张漫展票'),
    (
      'My CS 306 homework is almost done. The lab just pinged that one GPU is free, and my con ticket gate opens soon.',
      '作业还差一点就写完了。实验室刚空出一张显卡，漫展那边也快开始检票了'
    ),
    CampusTask('demoLab', ('Lab', '跑实验'),
        ('Save a baseline plot.', '留下一张 baseline 图'), 'research', 2, 10,
        from: 3, until: 6));

// A run keeps its encounter so a reload or the diary shows the same scene.
const _firstMeetingScenes = [
  'guestLecture',
  'teachBack',
  'fair',
  'hackTeam',
  'social',
  'cultureBooth',
  'studyBuddy',
  'majorMixer'
];
const _firstMeetings = <(CampusCopy, CampusCopy, CampusCopy)>[
  (
    ('After class', '下课以后'),
    (
      'Outside the lecture hall, {name} asks me about the last proof.',
      '{name}在走廊叫住我，把笔记翻到最后一行：“老师这一步怎么推的？我没跟上”'
    ),
    ('Compare notes', '一起看看笔记')
  ),
  (
    ('At the whiteboard', '教室后面的白板'),
    (
      'After class, {name} draws a counterexample and passes me the pen.',
      '人都快走光了，{name}还在白板上画图。看见我过来，就把笔递给我：“你说的反例长什么样？”'
    ),
    ('Finish the diagram', '接过笔画给对方看')
  ),
  (
    ('At the project fair', '大创招募摊位'),
    (
      'At the project fair, {name} asks which part of a prototype I would build first.',
      '{name}把项目草图往我这边推了推：“你要是来，最想做哪一块？”'
    ),
    ('Sketch an idea', '坐下聊聊想法')
  ),
  (
    ('The makerspace demo', '大创演示前'),
    (
      'A sensor comes loose. {name} holds the board while I reconnect it.',
      '轮到演示才发现有根线松了。{name}帮我扶住板子：“你接吧，我拿着”'
    ),
    ('Fix the demo together', '一起把线接好')
  ),
  (
    ('Club night', '社团桌游夜'),
    (
      'There is one empty chair at the club table. {name} deals me in.',
      '{name}往旁边挪了挪：“坐这儿吧，你第一次玩？我边玩边教你”'
    ),
    ('Pull up a chair', '坐下来玩一局')
  ),
  (
    ('Packing up the club booth', '社团收摊时'),
    (
      'A gust lifts the club banner. {name} catches one end and calls me over.',
      '横幅被风吹起来，{name}一手抓住一角，冲我喊：“快，帮我按一下那头！”'
    ),
    ('Pack up together', '过去搭把手')
  ),
  (
    ('The group assignment', '图书馆的小组讨论'),
    (
      'In a library study room, {name} notices our slides disagree and opens the data with me.',
      '{name}指着两页幻灯片问：“这两个数怎么不一样？咱们看看原表吧”'
    ),
    ('Check the figures', '一起核对数字')
  ),
  (
    ('One last rehearsal', '小组汇报彩排'),
    (
      'During our group rehearsal, {name} offers to practise a tricky handoff with me.',
      '我们每次换人讲都会卡一下。散场时，{name}问我：“要不留下来，把接话那句再练一遍？”'
    ),
    ('Practise the handoff', '留下来再练一遍')
  ),
];

const _relationshipStories = <String,
    (CampusBond, CampusCopy, CampusCopy, CampusCopy, CampusCopy, bool)>{
  'friendTea': (
    CampusBond.friendship,
    ('Tea after class', '下课去喝茶'),
    (
      '{name} has a free hour after class and asks to get tea together.',
      '{name}在教室门口等我：“下一节有课吗？要不要一起去喝杯茶？”'
    ),
    ('Get tea and catch up', '一起去喝茶'),
    (
      'We made time to catch up and talked about how the semester is going.',
      '本来只打算喝一杯，聊起选课，坐着坐着就快到晚饭了'
    ),
    false
  ),
  'profCoffee': (
    CampusBond.mentor,
    ('Office hours over coffee', '和教授喝杯咖啡'),
    (
      '{name} sketches two paths through a maze on a napkin. Which one reaches the lost USB drive?',
      '喝咖啡时，{name}听说我在找实验室的 U 盘，拿餐巾纸画了张路线图，让我顺着找找'
    ),
    ('Try the napkin maze', '拿着图去找 U 盘'),
    (
      'We found the drive and stayed to talk about graph search.',
      'U 盘真在那儿。回来一看，刚才那张草图正好能拿来讲图搜索'
    ),
    false
  ),
  'lakePicnic': (
    CampusBond.friendship,
    ('Picnic by the lake', '去湖边野餐'),
    (
      '{name} brought a picnic blanket but left the snacks on the other side of the garden.',
      '{name}刚把野餐毯铺好就想起来了：“零食是不是还在花园那头的长椅上？”'
    ),
    ('Go find the picnic snacks', '一起回去拿零食'),
    (
      'We found the snacks and ate by the water until sunset.',
      '我们把零食拎回来，坐在湖边聊天，一抬头天都暗了'
    ),
    false
  ),
  'arcadeDate': (
    CampusBond.romance,
    ('An arcade date', '一起打街机'),
    (
      '{name} has one arcade token left and offers me the controls.',
      '{name}摊开手给我看最后一枚游戏币：“还差一点就破纪录了，再来一把？”'
    ),
    ('Share the last token', '一起再打一局'),
    (
      'We wrote both our initials on the score screen.',
      '这次真的上榜了，我们把两个人的名字缩写都留在了屏幕上'
    ),
    true
  ),
  'profLunch': (
    CampusBond.mentor,
    ('Lunch with the professor', '和教授拼桌吃饭'),
    (
      '{name} asks which lab question I would try with one free afternoon.',
      '{name}端着餐盘坐下来，问我：“要是今天下午都有空，你最想试哪个想法？”'
    ),
    ('Draw an experiment on a napkin', '边吃边聊实验'),
    (
      'We left lunch with a sketch and a time for the next meeting.',
      '聊到最后，我们在餐巾纸背面写下了要跑的第一组实验，还约了下次见面的时间'
    ),
    true
  ),
  'friendProject': (
    CampusBond.friendship,
    ('A weekend side project', '周末一起做个小项目'),
    (
      'After we got to know each other, {name} suggested building a small project together.',
      '{name}把上次聊天时想到的点子发了过来：“周末一起试试？先把最想用的功能做出来”'
    ),
    ('Make a first draft together', '一起做第一版'),
    (
      'We made a first version and swapped ideas for the next one.',
      '第一版总算能用了。我们边试边记，列出了下次最想改的两处'
    ),
    true
  ),
  'clubWelcome': (
    CampusBond.club,
    ('Try a club session', '去社团玩一晚'),
    (
      '{name} from the club invites me to meet the group at its welcome session.',
      '{name}问我今晚有没有空：“我们社团有活动，你来吧，我介绍几个人给你认识”'
    ),
    ('Go to the welcome session', '去参加迎新'),
    (
      'I got to know the group and helped put things away at the end.',
      '刚到时我只认识一个人，散场后已经能边收椅子边跟大家开玩笑了'
    ),
    false
  ),
  'clubShowcase': (
    CampusBond.club,
    ('Help with the showcase', '帮忙准备社团展示'),
    (
      'I helped at the club before, so {name} asked me to lead a small part of the showcase.',
      '{name}给我发来展示的流程，问我愿不愿意接其中一段：“上次你给新人讲得挺清楚的”'
    ),
    ('Take a showcase shift', '接下这段展示'),
    (
      'I handled my part of the showcase, and we finished packing up together.',
      '一开始我还有点紧张，后来台下有人接话，就越讲越顺了'
    ),
    true
  ),
  'dateInvite': (
    CampusBond.romance,
    ('Coffee for two', '单独去喝杯咖啡'),
    (
      '{name} asks if I would like to get coffee together. The invitation is low-pressure.',
      '{name}发来消息：“周五下课喝杯咖啡吗？就我们俩”'
    ),
    ('Accept the coffee invitation', '约好下课见'),
    (
      'We had coffee and agreed we would both like to meet again.',
      '喝完谁也没急着走。回去的路上，我们已经在商量下次去哪儿了'
    ),
    false
  ),
  'dateMeet': (
    CampusBond.romance,
    ('How we met', '第一次碰面'),
    ('We meet on campus.', '我们在学校碰见了'),
    ('Say hello', '打个招呼'),
    ('We exchanged contacts and agreed to meet again.', '走之前我们加了微信，约好有空再聊'),
    false
  ),
  'dateTogether': (
    CampusBond.romance,
    ('Shall we make it official?', '我们要不要在一起？'),
    (
      'After our walk, {name} says they would like to be a couple and asks how I feel.',
      '快走到宿舍时，{name}停了下来：“我挺喜欢你的。你呢？”'
    ),
    ('I would like that too', '说我也喜欢你'),
    (
      'We both said yes and made plans for our first weekend as a couple.',
      '我说我也喜欢。到楼下刚分开，手机上就来了句：“那周末一起吃饭？”'
    ),
    true
  ),
  'dateWalk': (
    CampusBond.romance,
    ('A second outing', '周末再见一面'),
    (
      'After coffee, {name} suggests a weekend walk so we can talk a little more.',
      '{name}问我：“周末要出去走走吗？上次你说的那件事我还想听”'
    ),
    ('Make time for the walk', '一起去散步'),
    (
      'We went for a walk and talked about what we both want next.',
      '我们沿湖走了一圈。我把上次没讲完的事讲完，对方居然还记得里面每个人的名字'
    ),
    true
  ),
};

CampusRelationshipEpisode? _relationshipEpisode(CampusRun run, String id,
    {RelationshipCopy? savedContact}) {
  if (run.pendingRelationship?.id == id) return run.pendingRelationship;
  if (run.facultyRequest?.id == id) return run.facultyRequest;
  final story = _relationshipStories[id];
  final custom = id == 'facultyCustom:${run.relationships.facultyRevision}'
      ? run.relationships.facultyCustom
      : id == 'relationCustom:${run.relationships.customRevision}'
          ? run.relationships.custom
          : null;
  if (story == null && custom != null) {
    return CampusRelationshipEpisode(
        id: id,
        bond: custom.bond,
        contact: custom.bond == CampusBond.mentor ? run.visitingProfessor : run.contact(custom.bond),
        title: (custom.title, custom.title),
        message: (custom.message, custom.message),
        action: (custom.action, custom.action),
        success: ('I followed through on “${custom.title}”.', '我们按约定见了面'),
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
                '{name}从图书馆门口的咖啡车旁招手：“我刚排到，你喝什么？”'
              ),
              defaultAction
            ),
          ('dateWalk', 1) => (
              ('The long way by the lake', '沿湖绕一圈'),
              (
                'After coffee, {name} suggests the lakeside path. We take the long way back.',
                '喝完咖啡，{name}问：“今天晚霞挺好看的，要不沿湖走回去？”'
              ),
              defaultAction
            ),
          ('dateTogether', 1) => (
              ('Before we go upstairs', '宿舍楼下的那句话'),
              (
                'Outside the residence hall, {name} asks if I want to call this a relationship.',
                '快到宿舍门口，{name}停下来问：“那以后介绍你的时候，我可以说你是我对象吗？”'
              ),
              defaultAction
            ),
          _ => (defaultTitle, defaultMessage, defaultAction),
        };
  final contact = savedContact ?? (bond == CampusBond.mentor ? run.visitingProfessor : run.contact(bond));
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
    final episode = run.completedCustomInvites[id] ??
        _relationshipEpisode(run, id,
            savedContact: run.professorEncounters['legacy/$id']);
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

Iterable<CampusRelationshipEpisode> campusFacultyVisits(CampusRun run) sync* {
  if (run.demo || !run.relationships.enabled.contains(CampusBond.mentor)) {
    return;
  }
  final options = [
    'profCoffee',
    if (run.professorEncounters.isNotEmpty || run.courses.isNotEmpty)
      'profLunch',
    if (run.relationships.facultyCustom != null)
      'facultyCustom:${run.relationships.facultyRevision}'
  ];
  for (final id in options) {
    if (!run.memories.contains('met:$id')) yield _relationshipEpisode(run, id)!;
  }
}

String? _upcomingRelationship(CampusRun run) {
  if (run.round < 3 || run.round.isEven) return null;
  final facultyId = 'facultyCustom:${run.relationships.facultyRevision}';
  if (run.relationships.enabled.contains(CampusBond.mentor) &&
      run.relationships.facultyCustom != null &&
      !run.memories.contains('event:$facultyId')) {
    return facultyId;
  }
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
  final lowSanity =
      run.sanity <= run.lowSanity && !run.memories.contains('event:family');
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
          (run.goal != 'open' &&
              nextDate == 'dateMeet' &&
              run.round % 4 == 3 &&
              run.round >= 7)
      ? nextDate
      : null;
  final chosen = run.messageId ??
      run.facultyRequest?.id ??
      date ??
      switch (run.round) {
        1 => ['shuttle', 'washerUnion', 'dumplingAlibi'][run.seed % 3],
        2 when run.goal == 'research' => 'gpuAuction',
        2 when run.goal == 'life' => 'expo',
        2 when run.goal == 'open' => ['expo', 'club', 'group'][run.seed % 3],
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
            from: 2,
            until: 7,
            contactBond: relationship.bond,
            sceneSource: chosen == 'dateMeet'
                ? _firstMeetingScenes[run.seed % _firstMeetings.length]
                : null),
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

bool campusHasMidterm(String course) => !course.startsWith('EAP');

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
  ...extraClubs,
  ...campusVisits,
  ...festivalTasks,
  'trackLaps': CampusTask('trackLaps', ('A few laps before dinner', '晚饭前去操场跑两圈'),
      ('Take the outside lane at an easy pace.', '沿着外圈慢慢跑，跑完正好去吃饭'), 'life', 1, 1),
  'campusCatPlay': CampusTask(
      'campusCatPlay', ('Sit with the campus cat', '去树荫下逗猫'),
      ('A tabby is watching a fallen leaf on the path.', '小路边的猫正盯着一片落叶，我蹲下来陪它玩一会儿'),
      'life', 1, 1),
  'clubMusical': CampusTask(
      'clubMusical',
      ('See the student musical', '去看音乐剧'),
      (
        'A friend in the cast sent me a seat number. They have been rehearsing that opening number for weeks.',
        '朋友把座位号发给我了。开场那首歌我听他们排了好几周，今晚终于能看整场了'
      ),
      'life',
      2,
      6),
  'guestLecture': CampusTask(
      'guestLecture',
      ('Catch a talk at the library', '去图书馆听讲座'),
      (
        'An artisan is bringing a few pieces to the library. I want to ask how long it took to learn that first piece.',
        '今天图书馆请了位做昆山传统手艺的师傅，还带了作品来。我想听听他刚入行时是怎么学的'
      ),
      'life',
      1,
      3),
  'friendPhoto': CampusTask(
      'friendPhoto',
      ('See a friend’s photography show', '去看朋友的摄影展'),
      (
        'A friend sent me a photo of the exhibition wall. I recognized the spot by the lake and want to see the print.',
        '朋友发来一张布展的照片。我一眼就认出了湖边那个拐角，想去看看洗出来的大图'
      ),
      'life',
      1,
      3),
  'hackTeam': CampusTask(
      'hackTeam',
      ('Join a HackDKU team', '和同学组队参加 HackDKU'),
      (
        'Our team has an idea but no demo yet. We booked a room to build the first screen together.',
        '同学在群里喊人组队。我们约了间讨论室，想先把最想演示的那个功能做出来'
      ),
      'life',
      2,
      6),
  'labUpdate': CampusTask(
      'labUpdate',
      ('Deliver this week’s lab update', '准备周五的组会'),
      (
        'The lab needs one plot before Friday’s meeting.',
        '周五要轮到我汇报了，得把这周的结果整理成一张大家都看得懂的图'
      ),
      'research',
      2,
      5),
  'contact': CampusTask(
      'contact',
      ('Ask a professor after class', '下课找老师聊聊'),
      (
        'Bring one question to office hours and ask to sit in on a lab meeting.',
        '课上那个问题还没聊完，我想去办公室接着问，也打听一下能不能旁听组会'
      ),
      'research',
      1,
      2),
  'referral': CampusTask(
      'referral',
      ('Ask a senior for an introduction', '请学长介绍一下'),
      (
        'A senior from the club offers an introduction to their lab.',
        '学长说他们组会可以旁听，问我要不要下次跟他一起去'
      ),
      'research',
      1,
      2),
  'pitch': CampusTask(
      'pitch',
      ('Pitch a student project', '和同学一起写大创计划'),
      (
        'Sketch a prototype for an innovation project and ask a mentor for feedback.',
        '我们把想做的事写在一页纸上，打算拿给老师看看，从哪儿开始比较合适'
      ),
      'research',
      1,
      2),
  'visit': CampusTask(
      'visit',
      ('Visit the lab meeting', '第一次去听组会'),
      (
        'The team has replied. Join the discussion and take a small starter task.',
        '老师回消息了，让我这周过去听听，散会后再聊我能从哪儿做起'
      ),
      'research',
      1,
      3),
  'pilot': CampusTask(
      'pilot',
      ('Benchmark the baseline', '先把基线跑一遍'),
      (
        'Fix the evaluation conditions and record your reference measurements.',
        '先照原来的设置跑一遍，把结果记下来。以后改了东西，才知道有没有用'
      ),
      'research',
      2,
      5),
  'compare': CampusTask(
      'compare',
      ('Test one change', '跑一组对照实验'),
      (
        'Test one change under the same conditions and compare the results.',
        '这次只改一处，其他设置照旧，看看结果到底差多少'
      ),
      'research',
      2,
      7),
  'share': CampusTask(
      'share',
      ('Show the lab a first result', '组会上讲讲实验结果'),
      (
        'Bring both measurements. Explain the difference, even if the change was slower.',
        '两组结果都出来了。我把它们画在一起，想听听大家怎么看'
      ),
      'research',
      2,
      7),
  'topicExperiment': CampusTask(
      'topicExperiment',
      ('Investigate my question', '试试我的研究想法'),
      (
        'Choose a comparison and record what would support or contradict the idea.',
        '之前记下的想法终于能试了。我想先看看，结果跟我猜的是不是一回事'
      ),
      'research',
      2,
      5),
  'paperDraft': CampusTask(
      'paperDraft',
      ('Write the paper', '开始写论文'),
      (
        'Write the question, add the comparison plot, and explain one result that surprised you.',
        '图都有了，我先把最想回答的问题写清楚。那组没按预期跑出来的结果，也值得单独讲讲'
      ),
      'research',
      3,
      6),
  'paperSubmit': CampusTask(
      'paperSubmit',
      ('Submit before the deadline', '把论文投出去'),
      (
        'Check the anonymous PDF with your coauthors and submit it.',
        '截稿前我们又从头看了一遍，改好那张跑版的图。点提交以后，大家都在等确认邮件'
      ),
      'research',
      1,
      3),
  'paperReply': CampusTask(
      'paperReply',
      ('Answer the reviewers', '回复审稿意见'),
      (
        'A reviewer questions the comparison. Rerun the disputed condition and write a response.',
        '有位审稿人问起那组反常的结果。我想按原来的设置再跑一遍，把原因说清楚'
      ),
      'research',
      2,
      5),
  'paperDecision': CampusTask(
      'paperDecision',
      ('The acceptance email', '论文中了'),
      (
        'Your paper was accepted. Confirm the author list and send the camera-ready version.',
        '我点开邮件，第一行就是 Congratulations！赶紧把消息发给合作者，我们还得一起核对终稿'
      ),
      'research',
      1,
      3),
  'conference': CampusTask(
      'conference',
      ('Present the paper at the conference', '去会上讲论文'),
      (
        'Pack your slides. Someone in the audience asks about an unexpected result.',
        '台下有人问起那组反常的数据。还好带了备用页，可以把当时做过的对照翻出来给大家看'
      ),
      'research',
      3,
      6),
  'mentorJunior': CampusTask(
      'mentorJunior',
      ('Coach a first-time researcher', '带社团新人跑实验'),
      (
        'A new club member cannot reproduce the figure. Compare configurations together and let them rerun it.',
        '有个学弟照着论文跑了几次，图总是对不上。我们把配置一项项对了一遍，让他自己再试一次'
      ),
      'research',
      2,
      4),
  'studyBuddy': CampusTask(
      'studyBuddy',
      ('Meet a study partner', '约同学一起做两道题'),
      (
        'Compare one solution after class and swap contact details.',
        '下课还有一道题没想通，我想找旁边的同学对对思路，顺便加个微信'
      ),
      'academic',
      1,
      3),
  'teachBack': CampusTask(
      'teachBack',
      ('Host a whiteboard session', '给同学讲一道题'),
      (
        'Your study partner brings two classmates. Explain the example together.',
        '上次一起做题的同学又带了两个人过来，指着白板说：“你把昨天那个例子再画一遍吧？”'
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
  const clubActivities = [
    'clubMusical',
    'guestLecture',
    'friendPhoto',
    'hackTeam'
  ];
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
    if (run.round % 3 == 2)
      campusRouteTasks[
          clubActivities[(run.seed + run.round ~/ 3) % clubActivities.length]]!,
    if ((run.seed + run.round) % 3 == 0) campusRouteTasks['campusCatPlay']!,
    if ((run.seed + run.round) % 3 == 1) campusRouteTasks['trackLaps']!,
    for (final id in {
      if (run.round >= 3)
        extraClubs.keys
            .elementAt((run.seed + run.round - 3) % extraClubs.length),
      if (run.phase == CampusPhase.message)
        ...run.schedule.where(extraClubs.containsKey),
    })
      extraClubs[id]!,
    ...campusVisitPlans(run),
    ...campusSeasonPlans(run),
    if (research != null &&
        (run.goal != 'open' || run.round >= 3 || m.contains('lab:contact')))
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
    ('get bubble tea', '买奶茶'),
    (
      'We got our usual drinks and caught up in the queue.',
      '排队的时候聊起这周的事，店员喊了两遍取餐号，我们才听见'
    ),
    1
  ),
  (
    ('get dinner at Dayu Bay', '去大渔湾吃饭'),
    (
      'We picked a place at Dayu Bay and ordered a dish each to share.',
      '到了大渔湾，我们找家店坐下来，一人点了道想吃的菜，换着尝了尝'
    ),
    1
  ),
  (
    ('ride to Dayu Bay', '骑车去大渔湾兜风'),
    (
      'We rode along the waterfront and stopped to watch the evening light on the water.',
      '我们沿着水边骑了一段，看见晚霞就停下来，坐着聊到天快黑了'
    ),
    2
  ),
  (
    ('browse the stalls at Dayu Bay', '去大渔湾逛小摊'),
    (
      'We walked past the stalls and doubled back for the skewers we had smelled on the way in.',
      '我们在大渔湾逛了一圈，最后又绕回入口，买了刚才闻着特别香的烤串'
    ),
    3
  ),
  (
    ('see the student musical', '去看音乐剧'),
    (
      'We were still humming the opening song on the walk back.',
      '回去的路上我们都在哼开场曲，唱到同一个地方又一起忘了词'
    ),
    2
  ),
  (
    ('see a friend’s photo show', '去看朋友的摄影展'),
    (
      'Our friend showed us the print and then the dozen shots that came before it.',
      '朋友先给我们看墙上那张，又翻出手机里之前拍的十几张。原来他在那里等了那么久'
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
      final place = scene == 1
          ? _dinnerPlaces.values
              .elementAt((run.seed + run.round ~/ 2 + bond.index) %
                  _dinnerPlaces.length)
              .$1
          : null;
      final id = 'outing:${run.round}:${bond.name}:$scene';
      if (!enabled &&
          !(run.phase == CampusPhase.message && run.schedule.contains(id))) {
        continue;
      }
      yield CampusTask(
          id,
          (
            'Ask ${contact.$1} to ${activity.$1}',
            '约${contact.$2}一起${activity.$2}'
          ),
          (
            place == null
                ? 'Plan: $slots slots together · ♡ +1 per slot.'
                : 'Dayu Bay · ${place.$1} · ♡ +1',
            place == null ? '相处 $slots 格 · 每格 ♡ +1' : '大渔湾 · ${place.$2} · ♡ +1'
          ),
          'life',
          slots,
          slots,
          contactBond: bond,
          sceneSource: scene == 1
              ? _dinnerPlaces.keys.elementAt(
                  (run.seed + run.round ~/ 2 + bond.index) %
                      _dinnerPlaces.length)
              : null);
    }
  }
}

CampusRelationshipEpisode campusOutingMemory(
    CampusRun run, CampusTask task, int spent, int gained) {
  final bond = task.contactBond!;
  final scene = _outingScenes[int.parse(task.id.split(':').last)];
  final dinner = task.id.endsWith(':1')
      ? _dinnerPlaces.values.elementAt(
          (run.seed + run.round ~/ 2 + bond.index) % _dinnerPlaces.length)
      : null;
  final detail = spent == task.ap
      ? dinner?.$2 ?? scene.$2
      : ('We only had time for part of our plan.', '后来还有事，我们只一起待了一会儿');
  return CampusRelationshipEpisode(
      id: task.id,
      bond: bond,
      contact: run.contact(bond),
      title: task.title,
      action: task.title,
      message: task.detail,
      success: (
        '${detail.$1} $spent slots together · ♡ +$gained.',
        '${detail.$2}\n相处 $spent 格 · ♡ +$gained'
      ),
      affinity: gained);
}

const campusDiningTasks = [
  CampusTask('dining:salad',('Salad bowl','沙拉'),('Pick greens and toppings at the salad bar','在沙拉窗口挑蔬菜和配料'),'life',1,3),
  CampusTask('dining:noodles',('Noodle soup','汤面'),('Get a bowl from the noodle counter','去面档端一碗热汤面'),'life',1,3),
  CampusTask('dining:sandwich',('Sandwich','三明治'),('Pick up a toasted sandwich','去轻食档拿一份烤三明治'),'life',1,3),
  CampusTask('dining:steak',('Steak','西餐牛排'),('Order steak with vegetables','去西餐窗口点一份牛排配时蔬'),'life',1,3),
  CampusTask('dining:pasta',('Pasta','意面'),('Order pasta with tomato sauce','去意面档点一盘番茄意面'),'life',1,3),
];
const restTask = CampusTask(
    'rest', ('Rest', '补觉'), ('Recover 1 energy.', '恢复 1 点精力'), 'energy', 1, 1);
const socialTask = CampusTask('social', ('Board game night', '桌游夜'),
    ('Two slots with friends.', '社团活动室还有空位，可以过去玩两局'), 'life', 2, 8,
    from: 5, contiguous: true);
const plannedLabTask = CampusTask(
    'plannedLab',
    ('Lab notebook check', '去实验室跑一组实验'),
    ('Keep a clean result in my lab notebook.', '跑完这组实验，把结果和配置一起记下来'),
    'research',
    2,
    8,
    from: 3);
const conTask = CampusTask('social', ('Anime con', '漫展'),
    ('My ticket check-in is in slots 6–7.', '我的检票时间在第 6–7 格'), 'life', 2, 8,
    from: 5, until: 7, contiguous: true);

const sortTask = CampusTask(
    'sortRush',
    ('Staff the lost-property booth', '去社团失物招领摊帮忙'),
    ('Match the lost item to its owner.', '看同学的描述，把捡到的东西还给失主'),
    'life',
    1,
    4,
    from: 3);
const cultureTask = CampusTask(
    'cultureBooth',
    ('World Culture Expo', '世界文化展'),
    ('Help a friend keep their stall running.', '朋友在文化展上摆摊，想找我过去搭把手'),
    'life',
    2,
    7,
    from: 3,
    contiguous: true);
const musicTask = CampusTask(
    'micEncore',
    ('Music Night', '开放麦音乐夜'),
    ('Help the band check the microphone before the show.', '开演前帮乐队接好话筒，再调一下音量'),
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
        ('Help a friend find a key.', '花一格帮朋友找钥匙'),
        'life',
        1,
        5),
    5 || 10 || 19 => const CampusTask(
        'arcadeSnake',
        ('Help at the tray return', '在食堂帮忙收餐盘'),
        ('Separate the leftovers and stack the trays after lunch.', '午饭后帮忙倒掉剩菜，把用完的餐盘摞好'),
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

      throw const FormatException('无效的移动记录');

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



// List event types once; a different classmate or week uses the same artwork.
Iterable<(CampusCopy, CampusTask)> campusActivityIndex() sync* {
  const offers = ('Campus invitations', '校园邀约'),
      plans = ('Weekly activities', '每周行动'),
      relationships = ('People and outings', '相识与出游'),
      seasons = ('Festivals', '节日');
  CampusTask entry(String id, CampusCopy title,
          {String metric = 'life', String? source}) =>
      CampusTask(id, title, ('', ''), metric, 1, 0, sceneSource: source);
  for (final (id, title, _, metric) in _messageSeeds) {
    yield (offers, entry(id, title, metric: metric));
  }
  yield (offers, _demoMessage.task);
  for (final e in _relationshipStories.entries) {
    yield (relationships, entry(e.key, e.value.$2));
  }
  for (final t in campusRouteTasks.values) {
    yield (festivalTasks.containsKey(t.id) ? seasons : plans, t);
  }
  final weekly = <String, CampusTask>{};
  for (var i = 0; i < 20; i++) {
    final r = CampusRun(0)
      ..session = i ~/ 2
      ..week = i % 2;
    final t = campusWeeklyActivity(r);
    weekly[t.id] = t;
  }
  for (final t in [restTask, ...weekly.values, plannedLabTask, conTask]) {
    yield (plans, t);
  }
  for (final (i, (activity, _, _)) in _outingScenes.indexed) {
    yield (relationships, entry('outing:1:friendship:$i', activity));
  }
  for (final (place, info)
      in _dinnerPlaces.entries.map((e) => (e.key, e.value))) {
    yield (
      relationships,
      entry('peerMeal:1:zhou:$place',
          ('Dinner at ${info.$1.$1}', '约人去${info.$1.$2}吃饭'))
    );
  }
  for (final (place, activity, _) in _peerHangouts) {
    yield (
      relationships,
      entry('peerInvite:1:zhou:$place',
          ('A friend invites me for ${activity.$1}', '同学约我${activity.$2}'),
          source: place)
    );
  }
  for (final (i, (title, _, _)) in _firstMeetings.indexed) {
    yield (
      relationships,
      entry('dateMeet', title, source: _firstMeetingScenes[i])
    );
  }
  for (final (id, title, metric) in const [
    ('peerChat', ('Exchange contacts', '聊两句，加个微信'), 'life'),
    (
      'peerStudy:1:zhou:academic',
      ('Study with a friend', '和朋友讨论功课'),
      'academic'
    ),
    (
      'peerStudy:1:zhou:research',
      ('Try a research idea together', '和朋友一起试个想法'),
      'research'
    ),
    ('relationCustom:1', ('Custom invitation', '自定义同学邀约'), 'life'),
    ('facultyCustom:1', ('Custom faculty meeting', '自定义教授邀约'), 'life'),
    ('relationship:zhou:dating', ('Start dating', '我们在一起了'), 'romance'),
    ('relationship:zhou:friends', ('Stay friends', '我们约好继续当朋友'), 'life'),
    ('course:example', ('After-class practice', '课后加练'), 'academic'),
    ('course:midterm', ('Midterm review', '期中备考'), 'academic'),
    ('makeup:1', ('Makeup submission', '补交作业'), 'academic')
  ]) {
    yield (
      id.startsWith('course:') || id.startsWith('makeup:')
          ? plans
          : relationships,
      entry(id, title, metric: metric)
    );
  }
  for (final (id, title) in const [
    ('srs', ('Summer research', 'SRS 暑研')),
    ('intern', ('Summer internship', '暑期实习')),
    ('personal', ('A summer of my own', '自主暑假'))
  ]) {
    yield (plans, entry(id, title));
  }
  for (final g in campusMiniGames.values) {
    yield (('Minigames','小游戏'),entry(g.id,g.title));
  }
  yield (('Registration','选课'),entry('registration:seats',('Registration queue','抢课排队')));
  for (final t in campusDiningTasks) {
    yield (('Dining hall','食堂吃饭'),t);
  }
}
