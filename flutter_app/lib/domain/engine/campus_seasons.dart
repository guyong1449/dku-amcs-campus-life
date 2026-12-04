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

const festivalTasks = <String, CampusTask>{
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
  }
  switch (m) {
    case 10:
      yield ('nationalDay', DateTime(y, 10, 1));
      yield ('halloween', DateTime(y, 10, 31));
    case 11:
      final first = DateTime(y, 11, 1);
      yield (
        'friendsgiving',
        DateTime(y, 11, 1 + (DateTime.thursday - first.weekday + 7) % 7 + 21)
      );
    case 12:
      yield ('winterBreak', DateTime(y, 12, 25));
    case 2:
      final date = _springFestival[y]!;
      yield ('newYearTable', DateTime(y, date.$1, date.$2));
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
        t.points);
  }
}
