part of 'campus_catalog.dart';

// These short outings rotate separately from talks and from bookable workshops.
const campusLocalOutings = <String, CampusTask>{
  'parcelKit': CampusTask(
      'parcelKit',
      ('Pick up supplies for the club', '去快递站领社团物资'),
      (
        'One corner had split. We checked the contents and taped the carton shut before carrying it back.',
        '纸箱角上破了一块。我们先数清里面的东西，再借了胶带把箱口封好，两个人一起抬回去'
      ),
      'life',
      1,
      2,
      sceneSource: 'boothShift'),
  'dormCoop': CampusTask(
      'dormCoop',
      ("Finish a co-op level", "和室友打通双人关卡"),
      (
        "One of us held the switch while the other crossed. Next time we swapped controllers.",
        "我一直按着开关，让室友先过桥。下一关我们换了手柄"
      ),
      'life',
      1,
      2,
      sceneSource: 'online'),
  'studyRoomCoop': CampusTask(
      'studyRoomCoop',
      ("A LAN game after the study session", "自习结束，留下来联一局"),
      (
        "Once everyone in our booked room had finished, we put on headphones and opened a local game.",
        "预约的讨论间里大家都写完了。我们戴上耳机，开了个局域网房间"
      ),
      'life',
      1,
      2,
      sceneSource: 'online'),
  'dormReplay': CampusTask(
      'dormReplay',
      ("Go over a problem downstairs", "到宿舍楼下和室友对答案"),
      (
        "We took our notebooks down to the lounge. We had the same number, but our reasoning was quite different.",
        "我们把本子带到楼下的休息厅。两个人算出的数一样，翻回去一看，思路完全不同"
      ),
      'academic',
      1,
      2,
      sceneSource: 'peer'),
  'homeMatch': CampusTask(
      'homeMatch',
      ("Watch the campus football match", "去体育场看校内足球赛"),
      (
        "From the stands we could see the winger get free before the pass came through.",
        "坐在看台上才发现，球还没传出去，边路的同学已经跑出空位了"
      ),
      'life',
      1,
      2,
      sceneSource: 'xjtluCup'),
  'noodlePickup': CampusTask(
      'noodlePickup',
      ("Collect dinner from a delivery locker", "去外卖柜拿晚饭"),
      (
        "I entered the pickup code. A door in the lower row popped open and our noodles were still warm.",
        "我在取件屏上输完取餐码，下排一扇小门弹开了。面拿出来还是热的"
      ),
      'life',
      1,
      2,
      sceneSource: 'takeout'),
  'tieredShorts': CampusTask(
      'tieredShorts',
      ("Short films in the lecture hall", "晚饭后去阶梯教室看短片"),
      (
        "The aisle lights stayed on. We waited for the credits before whispering about the final shot.",
        "过道的小灯还亮着。等片尾字幕出来，我们才凑过去聊最后那个镜头"
      ),
      'life',
      1,
      2,
      sceneSource: 'music'),
  'libraryCheckNotes': CampusTask(
      'libraryCheckNotes',
      ("Check the argument in a quiet carrel", "找个图书馆卡座理清一道题"),
      (
        "At the desk by the partition I spread out the two pages and spotted the step I had skipped.",
        "我找了个有隔板的座位，把两张草稿摊开，这才看出哪一步漏了"
      ),
      'academic',
      1,
      2,
      sceneSource: 'paperDraft'),
  'filmScoreRoom': CampusTask(
      'filmScoreRoom',
      ("Listen to two versions of a soundtrack", "在影音欣赏室听两版配乐"),
      (
        "The second mix left the footsteps in. This time we knew who was coming before the door opened.",
        "第二版留了脚步声。这次门还没开，我们就猜到了来的人是谁"
      ),
      'life',
      1,
      2,
      sceneSource: 'music'),
  'officeMap': CampusTask(
      'officeMap',
      ("Take a map to office hours", "带着地图去教授办公室"),
      (
        "I put a transparent sheet over the map. The professor circled the street where I should check the old boundary.",
        "我把描图纸铺在地图上。老师圈出了一条街，让我先去那里核对旧街界"
      ),
      'academic',
      1,
      2,
      sceneSource: 'help'),
  'baySunset': CampusTask(
      'baySunset',
      ("Take a photo from the lakeside balcony", "去大渔湾阳台拍晚霞"),
      (
        "We waited for the last boat to clear the frame. By then the reflection had turned pink.",
        "我们等最后一条船驶出画面，一回头，水里的倒影已经变成粉色了"
      ),
      'life',
      1,
      2,
      sceneSource: 'hangzhouDay'),
  'bayBoardGame': CampusTask(
      'bayBoardGame',
      ("Join a game at Dayu Bay", "去大渔湾找朋友玩桌游"),
      (
        "Someone slid a chair over by the big windows and dealt me into the next round.",
        "朋友把窗边的椅子拉过来。等这局打完，我也分到了一手牌"
      ),
      'life',
      1,
      2,
      sceneSource: 'diceThesis'),
  'bayRide': CampusTask(
      'bayRide',
      ("Cycle along the waterfront", "沿大渔湾滨水道骑一段"),
      (
        "We coasted along the path and stopped at the bend to let a family of walkers pass.",
        "我们沿着水边慢慢骑，到了弯道就停一下，让散步的一家人先过"
      ),
      'life',
      1,
      2,
      sceneSource: 'outing:1:friendship:2'),
  'demoProjection': CampusTask(
      'demoProjection',
      ("Show a prototype on the big screen", "把原型接上教室投影"),
      (
        "My teammate tried the controls from the lectern. From the back row I could finally see which buttons were too small.",
        "队友在讲台上操作，我坐到最后一排才发现，原来有两个按钮根本看不清"
      ),
      'academic',
      1,
      2,
      sceneSource: 'demoRehearsal'),
};

Iterable<CampusTask> campusLocalPlans(CampusRun run) sync* {
  if (run.demo) return;
  final week = run.round - 1;
  final ids = campusLocalOutings.keys.toList();
  ids.shuffle(Random(run.seed ^ (week ~/ ids.length * 1307 + 293)));
  for (final id in {
    ids[week % ids.length],
    if (run.phase == CampusPhase.message)
      ...run.schedule.where(campusLocalOutings.containsKey)
  }) {
    yield campusLocalOutings[id]!;
  }
}
