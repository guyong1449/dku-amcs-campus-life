part of 'campus_catalog.dart';

// Each turn represents a stretch of the academic year, starting in September.
const _calendarMonths = [9, 10, 11, 12, 2, 3, 4, 5];
int campusCalendarMonth(CampusRun run) => _calendarMonths[(run.round - 1) % 8];
int campusCalendarYear(CampusRun run) =>
    2025 + run.year + (campusCalendarMonth(run) < 9 ? 1 : 0);
CampusCopy campusMonthLabel(CampusRun run) {
  final m = campusCalendarMonth(run);
  final y = campusCalendarYear(run);
  const months = {
    9: 'Sep',
    10: 'Oct',
    11: 'Nov',
    12: 'Dec',
    2: 'Jan–Feb',
    3: 'Mar',
    4: 'Apr',
    5: 'May'
  };
  return ('${months[m]} $y', m == 2 ? '$y年1–2月' : '$y年$m月');
}

const campusVisits = <String, CampusTask>{
  "algoRelay": CampusTask(
      "algoRelay",
      ("Team algorithm contest", "和队友打算法赛"),
      (
        "My teammate caught the empty-input case. I will patch it while they check the next problem.",
        "队友突然问了一句：“输入是空的呢？”我赶紧补上这组测试，让他先看下一题"
      ),
      "academic",
      2,
      5,
      sceneSource: "hackTeam"),
  "mathModel": CampusTask(
      "mathModel",
      ("Join a modeling team", "和队友参加数学建模比赛"),
      (
        "One column has missing values. We compare two ways to handle them before writing up the model.",
        "我们把两种假设下的结果并排放进图里，才发现结论差这么远。队友说这段一定得写进报告"
      ),
      "academic",
      3,
      6,
      sceneSource: "hackTeam"),
  "fridayRun": CampusTask(
      "fridayRun",
      ("Run with a club friend on Friday", "周五跟跑团朋友慢跑"),
      (
        "A friend from the running club is doing an easy lap after class and asks if I want to come.",
        "跑团的同学问我周五下课要不要慢跑一圈：“不用追配速，我今天也想跑慢点”"
      ),
      "life",
      1,
      3,
      sceneSource: "track"),
  "parkRun": CampusTask(
      "parkRun",
      ("Help at a campus 5K", "去校园五公里做志愿者"),
      (
        "We set out cones at the turn and cheer the last runner through.",
        "我们把转弯处的路标摆好，等最后一位跑者过来，跟着他一路拍手到终点"
      ),
      "life",
      1,
      3,
      sceneSource: "track"),
  "visitorDay": CampusTask(
      "visitorDay",
      ("Show a visiting friend around DKU", "带外校朋友逛 DKU"),
      (
        "My friend has seen the lake in my photos and asks me to show them where I took them.",
        "朋友说总看我发湖边的照片，这次要我带路。走到那棵树下，我们照着上次的角度又拍了一张"
      ),
      "life",
      2,
      4,
      sceneSource: "gardenClub"),
  "nyuChallenge": CampusTask(
      "nyuChallenge",
      ("Join a DKU–NYU Shanghai challenge", "和上纽同学做创新挑战"),
      (
        "Our NYU Shanghai teammates meet us in the Qiantan courtyard. We try the prototype once more before our three-minute demo.",
        "上纽的队友在前滩校园的庭院等我们。离演示还剩十分钟，正好把原型再试一遍"
      ),
      "academic",
      2,
      5,
      sceneSource: "nyuQiantan"),
  "xjtluCup": CampusTask(
      "xjtluCup",
      ("Cheer at an intercollegiate match", "去西浦看校际比赛"),
      (
        "We meet in front of the Central Building, then head to the match. A friend hands me the scoreboard at halftime.",
        "朋友约我在中心楼前碰头，再一起去看比赛。中场休息时，他把记分板递给了我"
      ),
      "life",
      2,
      4,
      sceneSource: "xjtluCentral"),
  "shanghaiDay": CampusTask(
      "shanghaiDay",
      ("Spend Saturday in Shanghai", "周六约朋友逛上海"),
      (
        "We take the train into Shanghai and leave the afternoon free to walk along the river.",
        "我们只订了来回的车票。中午从小店出来，谁也不急着赶路，就顺着江边慢慢走"
      ),
      "life",
      2,
      4,
      sceneSource: "shanghai"),
  "hangzhouDay": CampusTask(
      "hangzhouDay",
      ("Take a weekend trip to Hangzhou", "周末约朋友去杭州"),
      (
        "We get off by West Lake and stop for noodles when our shoes begin to rub.",
        "我们沿西湖走到脚酸，钻进路边的面馆坐下。朋友一边翻照片一边说，刚才那段桥真好看"
      ),
      "life",
      3,
      5,
      sceneSource: "hangzhou"),
  "wuhanVisit": CampusTask(
      "wuhanVisit",
      ("Visit Wuhan University in spring", "春天去武大交流"),
      (
        "A Wuhan University student takes us down Cherry Blossom Avenue. We stop by the stone arches to take a photo.",
        "武大的同学带我们走樱花大道。走到老斋舍的拱门前，正好起了阵风，我们赶紧停下来拍照"
      ),
      "life",
      3,
      5,
      sceneSource: "wuhanCherryLane"),
  "wuhanExchange": CampusTask(
      "wuhanExchange",
      ("Join the winter exchange at Wuhan University", "寒假去武大交换"),
      (
        "After our exchange class, a teammate shows me a photo of the Old Dormitories in bloom. We find the arch where they took it.",
        "交换课结束后，队友翻出春天拍的照片，领我去找老斋舍的拱门：“就是这儿。三月你再来，这一路都是樱花”"
      ),
      "academic",
      1,
      3,
      sceneSource: "wuhanCherryLane"),
  "courseShowcase": CampusTask(
      "courseShowcase",
      ("Present the last course project", "在结课展示上讲自己的项目"),
      (
        "We try the demo once more before classmates come over to ask how we built it.",
        "展示前我把演示跑了最后一遍。讲完后，有同学还站在桌边，想看我们是怎么做出那个效果的"
      ),
      "academic",
      1,
      3,
      sceneSource: "guestLecture"),
  "gradPhoto": CampusTask(
      "gradPhoto",
      ("Take a graduation photo with a senior", "陪学长学姐拍毕业照"),
      (
        "I hold the flowers while a senior straightens their cap, then join the picture.",
        "学姐把花塞给我，腾出手扶正帽子。快门按下前，她又把我拉进了镜头"
      ),
      "life",
      1,
      3,
      sceneSource: "gardenClub"),
};

const festivalTasks = <String, CampusTask>{
  "countdown": CampusTask(
      "countdown",
      ("Count down to the new year", "和朋友一起跨年"),
      (
        "We argue over whose phone has the right time and nearly miss midnight.",
        "大家举着手机争到底谁的钟最准，隔壁已经在喊“三、二、一”，我们赶紧跟着喊"
      ),
      "life",
      1,
      3,
      sceneSource: "winterBreak"),
  "pumpkinCarve": CampusTask(
      "pumpkinCarve",
      ("Carve a Halloween pumpkin", "万圣节一起刻南瓜灯"),
      (
        "The grin on our pumpkin is crooked. We light it anyway and like it even more.",
        "我把南瓜的嘴刻歪了，朋友说先别修。灯一亮，这个歪着嘴笑的反倒最招人喜欢"
      ),
      "life",
      1,
      3,
      sceneSource: "halloween"),
  "couplets": CampusTask(
      "couplets",
      ("Write Spring Festival couplets", "春节给宿舍写春联"),
      (
        "My roommate holds the paper steady while I try to fit the last character.",
        "室友替我压住红纸。写到最后一个字才发现地方不够，我们笑着把它写小了一圈"
      ),
      "life",
      1,
      3,
      sceneSource: "winterBreak"),
  "moonCake": CampusTask(
      "moonCake",
      ("Share mooncakes after the lantern riddles", "猜完灯谜分月饼"),
      (
        "We cut each mooncake into quarters so everyone gets to try a different filling.",
        "朋友把每个月饼都切成四小块：“先别告诉我哪个是五仁，我想自己猜”"
      ),
      "life",
      1,
      3,
      sceneSource: "friendsgiving"),
  "thanksKitchen": CampusTask(
      "thanksKitchen",
      ("Cook for Friendsgiving", "感恩节和朋友备菜"),
      (
        "We run out of bowls, so I knock next door to borrow two before dinner.",
        "凉菜拌好了，盛菜的碗却不够。我去隔壁借了两个，回来时大家已经把桌子拼好了"
      ),
      "life",
      1,
      3,
      sceneSource: "friendsgiving"),
  'midAutumn': CampusTask(
      'midAutumn',
      ('Mid-Autumn lantern riddles', '去中秋游园会猜灯谜'),
      (
        'Inside the hall, a friend points to a slip beneath a red lantern. “Sometimes a sickle, sometimes a plate. What is it?”',
        '朋友拉我走到厅里的红灯笼下，念起挂着的谜面：“有时像镰刀，有时像圆盘。猜猜是什么？”'
      ),
      'life',
      1,
      3),
  'nationalDay': CampusTask(
      'nationalDay',
      ('Take a National Day walk at Dayu Bay', '国庆去大渔湾走走'),
      (
        'Meet by the lake after lunch and find a spot away from the crowd.',
        '午饭后在湖边碰头，趁天还亮找个地方坐坐'
      ),
      'life',
      1,
      3),
  'halloween': CampusTask(
      'halloween',
      ('Try the Halloween haunted house', '万圣夜一起逛鬼屋'),
      (
        'People ahead keep screaming and then coming out laughing.',
        '前面传来一阵尖叫，刚出去的人却一直在笑。轮到我们了'
      ),
      'life',
      1,
      3),
  'friendsgiving': CampusTask(
      'friendsgiving',
      ('Bring a dish to Friendsgiving', '去朋友的感恩节聚餐'),
      (
        'Everyone is bringing a dish. I promised to help set the table.',
        '大家说一人带一道菜，我答应早点过去帮忙摆桌子'
      ),
      'life',
      1,
      3),
  'winterBreak': CampusTask(
      'winterBreak',
      ('Swap winter holiday cards', '放假前交换贺卡'),
      (
        'Before everyone leaves, we write a few lines to the friends staying on campus.',
        '室友这周就要走了，我们约好走之前互相写张贺卡'
      ),
      'life',
      1,
      3),
  'newYearTable': CampusTask(
      'newYearTable',
      ('Make dumplings for Lunar New Year', '春节一起包饺子'),
      (
        'Someone brought wrappers and two bowls of filling. There is still room at the table.',
        '饺子皮和两盆馅都备好了，桌边还空着一把椅子'
      ),
      'life',
      1,
      3),
  'womensDay': CampusTask(
      'womensDay',
      ('Join a Women’s Day reading circle', '去听三八节读书分享'),
      (
        'A classmate has brought a passage by her favorite writer to read together.',
        '同学带了一本喜欢的女作家的书，大家轮流念自己标出来的那一段'
      ),
      'life',
      1,
      3),
  'earthDay': CampusTask(
      'earthDay',
      ('Walk the lakeside on Earth Day', '地球日沿湖做观察记录'),
      (
        'Bring a notebook and see what has changed on the shore since winter.',
        '约好带本子去湖边，看看冬天拍过的那个地方现在长什么样'
      ),
      'life',
      1,
      3),
  'mayDay': CampusTask(
      'mayDay',
      ('Take a May Day bike ride', '五一去湖边骑车'),
      (
        'Meet outside the gate with our bikes and see where the path takes us.',
        '我们在校门口碰头，顺着湖边骑，累了就停下来'
      ),
      'life',
      1,
      3),
  'dragonBoat': CampusTask(
      'dragonBoat',
      ('Share zongzi for Dragon Boat Festival', '端午一起吃粽子'),
      (
        'A friend brought extra zongzi and wants to trade sweet for savory.',
        '朋友带了几个粽子，说想拿甜的换我的咸蛋黄粽子'
      ),
      'life',
      1,
      3),
};
// Lunar-to-Gregorian dates for the years covered by the playable career.
const _midAutumn = {2026: (9, 25), 2027: (9, 15), 2028: (10, 3)};
const _springFestival = {2027: (2, 6), 2028: (1, 26)};
const summerDragonBoat = {2027: (6, 9), 2028: (5, 28)};
Iterable<(String, DateTime)> campusFestivals(CampusRun run) sync* {
  if (run.demo) return;
  final y = campusCalendarYear(run), m = campusCalendarMonth(run);
  final autumn = _midAutumn[y];
  if (autumn != null && autumn.$1 == m) {
    yield ('midAutumn', DateTime(y, m, autumn.$2));
    yield ('moonCake', DateTime(y, m, autumn.$2));
  }
  switch (m) {
    case 10:
      yield ('nationalDay', DateTime(y, 10, 1));
      yield ('halloween', DateTime(y, 10, 31));
      yield ('pumpkinCarve', DateTime(y, 10, 31));
    case 11:
      final first = DateTime(y, 11, 1);
      final dinner =
          DateTime(y, 11, 1 + (DateTime.thursday - first.weekday + 7) % 7 + 21);
      yield ('friendsgiving', dinner);
      yield ('thanksKitchen', dinner);
    case 12:
      yield ('winterBreak', DateTime(y, 12, 25));
      yield ('countdown', DateTime(y, 12, 31));
    case 2:
      final date = _springFestival[y]!;
      yield ('newYearTable', DateTime(y, date.$1, date.$2));
      yield ('couplets', DateTime(y, date.$1, date.$2));
    case 3:
      yield ('womensDay', DateTime(y, 3, 8));
    case 4:
      yield ('earthDay', DateTime(y, 4, 22));
    case 5:
      yield ('mayDay', DateTime(y, 5, 1));
      final d = summerDragonBoat[y];
      if (d != null && d.$1 == 5) yield ('dragonBoat', DateTime(y, 5, d.$2));
  }
}

Iterable<CampusTask> campusSeasonPlans(CampusRun run) sync* {
  for (final (id, date) in campusFestivals(run)) {
    final t = festivalTasks[id]!;
    final label = '${date.month}/${date.day}';
    yield CampusTask(
        t.id,
        t.title,
        (
          '$label · ${t.detail.$1}',
          '${date.month}月${date.day}日 · ${t.detail.$2}'
        ),
        t.metric,
        t.ap,
        t.points,
        sceneSource: t.sceneSource);
  }
}

Iterable<CampusTask> campusVisitPlans(CampusRun run) sync* {
  if (run.demo) return;
  const rotation = [
    'algoRelay',
    'mathModel',
    'fridayRun',
    'parkRun',
    'visitorDay',
    'nyuChallenge',
    'xjtluCup',
    'shanghaiDay',
    'hangzhouDay'
  ];
  final month = campusCalendarMonth(run);
  final ids = {
    rotation[(run.seed + run.round - 1) % rotation.length],
    if (month == 3) 'wuhanVisit',
    if (month == 12) 'wuhanExchange',
    if (month == 5) 'gradPhoto',
    if (run.week == 1 && run.courses.isNotEmpty) 'courseShowcase',
    if (run.phase == CampusPhase.message)
      ...run.schedule.where(campusVisits.containsKey),
  };
  for (final id in ids) {
    yield campusVisits[id]!;
  }
}
