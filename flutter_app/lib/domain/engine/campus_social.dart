part of 'campus_catalog.dart';

typedef CampusPeer = ({
  CampusCopy name,
  CampusCopy interest,
  CampusCopy question
});
const campusPeers = <String, CampusPeer>{
  'che': (
    name: ('Che', '阿澈'),
    interest: ('compare two prototypes', '一起测原型'),
    question: (
      'I changed two things at once. Can we figure out which one helped?',
      '我昨天一下改了两处，看不出来是哪处有用。你能帮我一起测一下吗？'
    )
  ),
  'maya': (
    name: ('Maya', '玛雅'),
    interest: ('read through a script', '一起琢磨台词'),
    question: (
      'This joke falls flat in translation. Want to read both versions with me?',
      '这句台词我一翻译，笑点就没了。你能帮我听听哪个版本好一点吗？'
    )
  ),
  'he': (
    name: ('Xiao He', '小禾'),
    interest: ('compare field notes', '一起看观察记录'),
    question: (
      'Only one patch of seedlings wilted. Could we compare our notes?',
      '偏偏就那一块苗蔫了。你有空和我对一下这周的浇水记录吗？'
    )
  ),
  'yan': (
    name: ('Yan', '阿妍'),
    interest: ('look through a contact sheet', '一起挑照片'),
    question: (
      'I tried two exposures in the same spot. Which one shows the shadows better?',
      '同一个地方我试了两种曝光。你帮我看看，哪张还能看清暗处的细节？'
    )
  ),
  'zhou': (
    name: ('Zhou', '小周'),
    interest: ('compare project ideas', '一起聊选题'),
    question: (
      'I have two ideas for the assignment and only time for one. Can I run them by you?',
      '作业我想了两个题，只来得及做一个。你有空听我讲讲吗？'
    )
  ),
};

typedef PeerMeeting = ({List<String> people, CampusCopy greeting});
const _meetings = <String, PeerMeeting>{
  "algoRelay": (
    people: ["che", "zhou"],
    greeting: (
      "How did you pass that last problem? My edge case kept failing.",
      "你刚才最后一题怎么过的？我一直卡在那组边界上"
    )
  ),
  "mathModel": (
    people: ["he", "zhou"],
    greeting: ("Could you send me the plot you made?", "你做的那张图我还想再看看，可以发给我吗？")
  ),
  "fridayRun": (
    people: ["he", "che"],
    greeting: (
      "Same time next week? I know a shadier route.",
      "下周还跑吗？我知道一条树荫多的路"
    )
  ),
  "parkRun": (
    people: ["yan", "che"],
    greeting: ("I got a photo of that finish. Want a copy?", "刚才冲线那张拍得挺好，我发给你吧")
  ),
  "visitorDay": (
    people: ["yan", "he"],
    greeting: ("Would you two like a photo together?", "你带朋友来玩呀？要不要我帮你们拍一张合照？")
  ),
  "nyuChallenge": (
    people: ["che", "zhou"],
    greeting: (
      "Bring the final version next time you come to Shanghai!",
      "下次你们来上海，记得把最后那版带给我看看"
    )
  ),
  "xjtluCup": (
    people: ["yan", "zhou"],
    greeting: (
      "I caught the last goal on camera. Want to see it?",
      "我拍到最后那个进球了，一起看回放吗？"
    )
  ),
  "shanghaiDay": (
    people: ["yan", "maya"],
    greeting: (
      "Come back another weekend? I saved some places near the station.",
      "下次还想来吗？我存了几家靠近车站的小店"
    )
  ),
  "hangzhouDay": (
    people: ["he", "yan"],
    greeting: (
      "Send me the bridge photo when we get home?",
      "回去把照片发我一份吧，刚才那张桥影我很喜欢"
    )
  ),
  "wuhanVisit": (
    people: ["zhou", "he"],
    greeting: (
      "Want the link for the course we were talking about?",
      "刚才说的那门课，我把介绍发给你？"
    )
  ),
  "wuhanExchange": (
    people: ["zhou", "che"],
    greeting: (
      "Want to try the next exercise together tomorrow?",
      "明天那节课要不要一起坐？后面那道题我还想跟你讨论一下"
    )
  ),
  "courseShowcase": (
    people: ["che", "zhou"],
    greeting: (
      "What was the idea you said you had run out of time to try?",
      "你刚才说有一个想法没来得及试，是哪个？"
    )
  ),
  "gradPhoto": (
    people: ["yan", "maya"],
    greeting: (
      "You are in this one too. Let me send the original.",
      "你也在这张里，把微信给我，我把原图发给你"
    )
  ),
  "countdown": (
    people: ["maya", "zhou"],
    greeting: (
      "Happy new year! Did you get a video of the countdown?",
      "新年快乐！刚才那段倒数你录到了吗？"
    )
  ),
  "pumpkinCarve": (
    people: ["maya", "yan"],
    greeting: (
      "Shall we get a photo of both lanterns together?",
      "要不要把两盏灯放在一起拍？"
    )
  ),
  "couplets": (
    people: ["he", "zhou"],
    greeting: (
      "May I have the spare paper? I want to write one more character.",
      "剩下那张红纸给我吧，我想再写个福字"
    )
  ),
  "moonCake": (
    people: ["yan", "he"],
    greeting: (
      "What filling do you think it is? It tastes like osmanthus.",
      "你尝出来了吗？我觉得这块像桂花"
    )
  ),
  "thanksKitchen": (
    people: ["zhou", "maya"],
    greeting: (
      "How did you make the dressing? I want to try it next time.",
      "那个酱怎么调的？下次我想自己试试"
    )
  ),
  'boothShift': (
    people: ['che', 'zhou'],
    greeting: (
      "A student saves me the last club sticker and asks when I will be back.",
      "隔壁摊的同学给我留了张贴纸：“你下次值班是哪天？”"
    )
  ),
  'soundCheck': (
    people: ['maya', 'zhou'],
    greeting: (
      "A singer asks which line got lost when the band came in.",
      "台上的同学跑下来问：“乐队一进来，你还能听清我最后那句吗？”"
    )
  ),
  'speakerQuestion': (
    people: ['zhou', 'he'],
    greeting: (
      "Someone opens their notes to the same page. We go up together.",
      "旁边的同学翻到同一页：“我也想问这个，要不一起去？”"
    )
  ),
  'hangPrints': (
    people: ['yan', 'maya'],
    greeting: (
      "The student holding the level asks me to step back and check the frame.",
      "扶着画框的同学朝我招手：“你退两步看看，右边是不是还低一点？”"
    )
  ),
  'demoRehearsal': (
    people: ['che', 'zhou'],
    greeting: (
      "My teammate hands me the clicker and offers to time the next run.",
      "队友把翻页笔递给我：“这回你先讲，我坐下面给你掐时间”"
    )
  ),
  'swapNotes': (
    people: ['he', 'zhou'],
    greeting: (
      "My neighbor got the missing line but wants a photo of my diagram.",
      "旁边的同学把本子推过来：“我记了那行。你的图能借我拍一下吗？”"
    )
  ),
  'projectInterview': (
    people: ['che', 'he'],
    greeting: (
      "The student tries it a different way and asks to see our next version.",
      "来试用的同学反过来教了我们一种用法，还问下回改好了能不能叫上他"
    )
  ),
  'shareTable': (
    people: ['yan', 'he'],
    greeting: (
      "The student across the table asks which stall sold those skewers.",
      "对面的同学看了看我手里的烤串：“你是在哪家买的？我刚才绕了一圈都没找到”"
    )
  ),
  'hackTeam': (
    people: ['che', 'zhou'],
    greeting: (
      'Our teammate pulls up a chair. “Want to see the bit I finally got working?”',
      '队友把电脑转过来：“刚才演示的时候你站得远，要不要看看我们最后怎么跑通的？”'
    )
  ),
  'clubMusical': (
    people: ['maya', 'yan'],
    greeting: (
      'As the lights come up, the student next to me asks which song I liked best.',
      '散场时，旁边的同学问：“你最喜欢哪首？我到现在还在哼开场那段”'
    )
  ),
  'guestLecture': (
    people: ['zhou', 'he'],
    greeting: (
      'Someone beside me has circled the same slide. “Did you catch the name of that book?”',
      '旁边的同学也在记刚才那页：“你听清老师说的书名了吗？”'
    )
  ),
  'friendPhoto': (
    people: ['yan', 'maya'],
    greeting: (
      'A student stops beside the same print. “Have you ever seen the lake look that color?”',
      '我们在同一张照片前站了好一会儿。旁边的同学问：“你见过湖边这么红的晚霞吗？”'
    )
  ),
  'gardenClub': (
    people: ['he', 'yan'],
    greeting: (
      'We finish labeling the seedlings. “Want to see how these looked a week ago?”',
      '刚插完最后一块名牌，旁边的同学翻出手机：“你看，上星期这棵还这么小”'
    )
  ),
  'theatreNight': (
    people: ['maya', 'zhou'],
    greeting: (
      'Backstage, someone hands me a script. “How did that last line sound from the audience?”',
      '后台有人递来一页剧本：“刚才最后那句，坐在台下能听清吗？”'
    )
  ),
  'majorMixer': (
    people: ['zhou', 'che'],
    greeting: (
      'We both stay after the panel to ask the same question about courses.',
      '散场后我们都没走，原来两个人都想问学长同一门选修课'
    )
  ),
  'greenTrail': (
    people: ['he', 'che'],
    greeting: (
      'At the last stop a teammate shows me a shortcut they marked on the map.',
      '走完最后一站，队友拿出刚才那张地图：“咱俩开头好像绕了好大一圈”'
    )
  ),
  'midAutumn': (
    people: ['yan', 'he'],
    greeting: (
      'Someone holds up a lantern riddle. “Have you worked this one out?”',
      '旁边的同学举起一张灯谜：“这张你猜出来没？我卡好久了”'
    )
  ),
  'halloween': (
    people: ['maya', 'che'],
    greeting: (
      'Outside the haunted house we recognize each other from class under the face paint.',
      '出了鬼屋才发现，一直走在我前面那个画了猫脸的人，居然跟我上同一门课'
    )
  ),
  'friendsgiving': (
    people: ['zhou', 'maya'],
    greeting: (
      'Someone passes me a dish. “It’s a family recipe. Want to try it?”',
      '隔壁桌的同学端来一盘菜：“按我家里的做法做的，尝尝？”'
    )
  ),
  'newYearTable': (
    people: ['he', 'zhou'],
    greeting: (
      'The student at the next table offers to show me a different dumpling fold.',
      '隔壁桌的同学看见我捏的饺子漏了馅，笑着过来教我怎么收口'
    )
  ),
  'earthDay': (
    people: ['he', 'yan'],
    greeting: (
      'A teammate shows me the bird they spotted while we were counting litter.',
      '一路记垃圾数量的同学叫住我：“先别走，你看树上那只鸟”'
    )
  ),
};
const extraClubs = <String, CampusTask>{
  'boothShift': CampusTask(
      'boothShift',
      ("Help run the club booth", "去社团招新摊值班"),
      (
        "The demo table is already full. We need a second person to explain the game.",
        "摊位前排起了队，朋友把一叠卡片递给我，让我先带排头的两个人玩一轮"
      ),
      'life',
      1,
      3,
      sceneSource: 'cultureBooth'),
  'soundCheck': CampusTask(
      'soundCheck',
      ("Help with the musical sound check", "去剧场帮忙试麦"),
      (
        "The crew needs someone in the back row to listen for the singers.",
        "音响台想找个人坐到最后一排，听听合唱的时候能不能听清主唱"
      ),
      'life',
      1,
      3,
      sceneSource: 'theatre'),
  'speakerQuestion': CampusTask(
      'speakerQuestion',
      ("Stay for a question after the talk", "讲座散场后去问个问题"),
      (
        "I circled a question in the margin. The speaker is still by the lectern.",
        "笔记边上还圈着个问号。主讲人还在收电脑，我决定过去问问"
      ),
      'academic',
      1,
      3,
      sceneSource: 'guestLecture'),
  'hangPrints': CampusTask(
      'hangPrints',
      ("Help hang the photo prints", "去帮朋友布摄影展"),
      (
        "There is one empty frame and two prints left to choose from.",
        "墙上还剩一个空位，朋友带来了两张备选照片，让我站远一点帮忙挑"
      ),
      'life',
      1,
      3,
      sceneSource: 'friendPhoto'),
  'demoRehearsal': CampusTask(
      'demoRehearsal',
      ("Rehearse the hackathon demo", "和黑客松队友彩排演示"),
      (
        "Our first run took four minutes. We have three on stage.",
        "第一次讲完用了四分钟，上台只有三分钟。我们决定删掉一页，从真正能跑的地方开始讲"
      ),
      'academic',
      1,
      3,
      sceneSource: 'hackTeam'),
  'swapNotes': CampusTask(
      'swapNotes',
      ("Compare class notes", "下课和同学对笔记"),
      (
        "I copied the diagram but missed a condition on the board.",
        "图倒是画全了，老师擦黑板前补的那个条件我没抄到"
      ),
      'academic',
      1,
      3,
      sceneSource: 'studyBuddy'),
  'projectInterview': CampusTask(
      'projectInterview',
      ("Interview someone for the innovation project", "给大创项目做第一次访谈"),
      (
        "We have three questions and a classmate willing to try our idea.",
        "我们列了三个问题，请一位同学试了试刚画出来的方案"
      ),
      'research',
      1,
      3,
      sceneSource: 'pitch'),
  'shareTable': CampusTask(
      'shareTable',
      ("Share a table at Dayu Bay", "去大渔湾和同学拼桌"),
      (
        "Only one table by the water has any room left.",
        "湖边只剩一桌还有空位，我端着刚买的小吃过去问能不能坐"
      ),
      'life',
      1,
      3,
      sceneSource: 'stalls'),
  'gardenClub': CampusTask(
      'gardenClub',
      ('Join the campus garden workshop', '去校园花园帮忙'),
      (
        'There are seedlings to label and a watering rota to sort out.',
        '花圃新种了一批苗，大家正忙着认品种、写名牌和排浇水的班'
      ),
      'life',
      1,
      3),
  'theatreNight': CampusTask(
      'theatreNight',
      ('Help backstage at Chinese Theater Night', '去中文戏剧之夜帮后台'),
      (
        'The crew needs someone to check when the props come on.',
        '朋友说今晚演短剧，后台还缺个人对道具出场的顺序'
      ),
      'life',
      2,
      6),
  'majorMixer': CampusTask(
      'majorMixer',
      ('Go to a student major panel', '去听学长学姐聊选课'),
      (
        'Students from several majors are bringing their own schedules.',
        '几位学长学姐带了自己的课表来，想问的那门课正好有人上过'
      ),
      'academic',
      1,
      3),
  'greenTrail': CampusTask(
      'greenTrail',
      ('Try the Sustainability Day trail', '参加可持续发展日的校园寻宝'),
      (
        'Our team has a map and a handful of clues about places around campus.',
        '我们领到一张地图，要顺着线索在校园里找到几个平时没留意过的地方'
      ),
      'life',
      1,
      3),
};

const _dinnerPlaces = {
  'mammamia': (
    ('Mammamia!', 'Mammamia!'),
    (
      'We split a pizza and kept chatting over the last slice.',
      '我们点了个披萨分着吃，聊了半天才发现最后一块还在盘子里'
    )
  ),
  'goobne': (
    ('Goobne', '贡乃'),
    (
      'We shared a plate of fried chicken and stayed to talk after the plates were cleared.',
      '我们分着吃了一盘炸鸡，盘子都空了还坐着聊了好一会儿'
    )
  ),
  'stalls': (
    ('the waterfront stalls', '湖边的小摊'),
    (
      'We walked between the stalls and each picked something for the other to try.',
      '我们沿着湖边的小摊慢慢逛，一人挑了一样，换着尝了尝'
    )
  ),
};

typedef StudentEncounter = ({
  String id,
  String person,
  CampusCopy title,
  CampusCopy greeting
});
String? campusActivityPeer(CampusRun run, String source) {
  final meeting = _meetings[source];
  if (meeting == null) return null;
  return meeting.people[(run.seed + run.round ~/ 8) % meeting.people.length];
}

Iterable<StudentEncounter> campusStudentEncounters(CampusRun run) sync* {
  if (run.demo ||
      run.phase != CampusPhase.receipt ||
      !run.relationships.enabled.contains(CampusBond.club)) {
    return;
  }
  for (final (source, _, gain) in run.ledger) {
    if (gain <= 0) continue;
    final meeting = _meetings[source];
    if (meeting != null) {
      final who = campusActivityPeer(run, source)!;
      yield (
        id: 'meet:${run.round}:$source',
        person: who,
        title: campusRouteTasks[source]!.title,
        greeting: meeting.greeting
      );
    } else if (source.startsWith('peerStudy:')) {
      final parts = source.split(':');
      if (parts.last != 'research') continue;
      final host = parts[2];
      final group = campusPeers.keys.toList();
      final who = group[(group.indexOf(host) + 1) % group.length];
      final name = campusPeers[host]!.name;
      yield (
        id: 'meet:${run.round}:$source',
        person: who,
        title: ('Introduced by ${name.$1}', '${name.$2}介绍认识的朋友'),
        greeting: (
          '${name.$1} brings a classmate who has been wondering about the same thing.',
          '${name.$2}拉来一位同学：“上次我们聊的那个问题，你俩都试过，正好认识一下”'
        )
      );
    }
  }
}

enum PeerRelationship { undecided, friends, dating }

PeerRelationship campusPeerRelationship(CampusRun run, String who) {
  final history = run.studentHistory[who] ?? const [];
  if (history.any((e) => e.id == 'relationship:$who:dating')) {
    return PeerRelationship.dating;
  }
  if (history.any((e) => e.id == 'relationship:$who:friends')) {
    return PeerRelationship.friends;
  }
  return PeerRelationship.undecided;
}

bool campusCanChooseRelationship(CampusRun run, String who) =>
    (run.phase == CampusPhase.receipt || run.phase == CampusPhase.plan) &&
    run.relationships.enabled.contains(CampusBond.romance) &&
    campusPeerRelationship(run, who) == PeerRelationship.undecided &&
    (run.studentHistory[who]?.any((e) => e.id.startsWith('peerInvite:')) ??
        false);

void choosePeerRelationship(CampusRun run, String who, String choice) {
  if (!campusPeers.containsKey(who) ||
      !const {'dating', 'friends'}.contains(choice)) {
    throw const FormatException('请选择你和这位同学的关系');
  }
  final id = 'relationship:$who:$choice';
  final history = run.studentHistory[who];
  if (history != null && history.any((e) => e.id == id)) return;
  if (history == null || !campusCanChooseRelationship(run, who)) {
    throw const FormatException('等彼此再熟一点吧');
  }
  final dating = choice == 'dating';
  final title = dating
      ? ('We started dating', '我们在一起了')
      : ('We decided to stay friends', '我们约好继续当朋友');
  final before = run.romanceScore;
  history.add(CampusRelationshipEpisode(
      id: id,
      bond: dating ? CampusBond.romance : CampusBond.friendship,
      contact: campusPeers[who]!.name,
      title: title,
      message: title,
      action: title,
      success: dating
          ? (
              'I said I liked them too. We held hands on the way back.',
              '我说我也喜欢你。回去的时候，我们牵了一路的手'
            )
          : (
              'We agreed we liked things the way they were. Our dinner plans still stand.',
              '我说想继续当朋友。对方点点头：“那说好了，上次那家店还得再去”'
            ),
      affinity: dating ? 2 : 0));
  if (run.phase == CampusPhase.receipt && dating) {
    final delta = run.romanceScore - before;
    run.ledger.add((id, 'romance', delta));
    run.lastMetricChange
        ?.update('romance', (n) => n + delta, ifAbsent: () => delta);
  }
}

const _peerHangouts = [
  (
    'shanghai',
    ('a day in Shanghai', '周末去上海'),
    (
      'Want to catch a morning train and walk along the river?',
      '周六搭早一点的车去上海吗？我们可以沿江走走'
    )
  ),
  (
    'hangzhou',
    ('a day by West Lake', '周末去杭州'),
    (
      'How about a day at West Lake? I can check the return trains.',
      '周日想不想去杭州逛西湖？我来查回程的车'
    )
  ),
  (
    'lake',
    ('a walk at Dayu Bay', '去大渔湾散步'),
    (
      'Want to walk by the lake after class? I still want to hear the rest of that story.',
      '下课去湖边走走吗？上次吃饭你讲的那件事，后来怎么样了？'
    )
  ),
  (
    'theatre',
    ('the student musical', '去看音乐剧'),
    (
      'I have two seats for Friday’s show. Want the one next to me?',
      '周五那场我留了两个座，你要不要坐我旁边？'
    )
  ),
  (
    'stalls',
    ('the waterfront stalls', '去大渔湾逛小摊'),
    (
      'The stall we passed last time is back. Shall we split something?',
      '上次路过的那家摊又出摊了，一起去买点东西分着吃？'
    )
  ),
];

bool isCampusPeerPlan(String id) =>
    id.startsWith('peerMeal:') ||
    id.startsWith('peerStudy:') ||
    id.startsWith('peerInvite:');

Iterable<CampusTask> campusPeerPlans(CampusRun run) sync* {
  if (run.demo || run.studentHistory.isEmpty) return;
  bool available(String id) =>
      run.relationships.enabled.contains(CampusBond.club) ||
      run.phase == CampusPhase.message && run.schedule.contains(id);
  final known = run.studentHistory.keys.where(campusPeers.containsKey).toList();
  for (final who in known) {
    final name = campusPeers[who]!.name;
    for (final entry in _dinnerPlaces.entries) {
      final id = 'peerMeal:${run.round}:$who:${entry.key}';
      if (!available(id)) continue;
      final place = entry.value.$1;
      yield CampusTask(
          id,
          (
            'Dinner with ${name.$1} at ${place.$1}',
            '约${name.$2}去${place.$2}吃饭'
          ),
          ('Meet at Dayu Bay after class · ♡ +1', '下课在大渔湾碰头 · ♡ +1'),
          'life',
          1,
          1);
    }
  }
  final familiar = known
      .where((who) => run.studentHistory[who]!.any((e) =>
          e.id.startsWith('peerMeal:') &&
          !e.id.startsWith('peerMeal:${run.round}:')))
      .toList();
  if (familiar.isNotEmpty) {
    final who = familiar[(run.seed + run.round) % familiar.length];
    final rotation = _peerHangouts[
        (run.seed + run.round + campusPeers.keys.toList().indexOf(who)) %
            _peerHangouts.length];
    final prefix = 'peerInvite:${run.round}:$who:';
    final booked = run.phase == CampusPhase.message
        ? run.schedule.where((id) => id.startsWith(prefix)).firstOrNull
        : null;
    final (venue, activity, line) = booked == null
        ? rotation
        : _peerHangouts
                .where((item) => '$prefix${item.$1}' == booked)
                .firstOrNull ??
            rotation;
    final id = '$prefix$venue';
    if (available(id)) {
      final name = campusPeers[who]!.name;
      yield CampusTask(
          id,
          (
            '${name.$1} invites me for ${activity.$1}',
            '${name.$2}约我${activity.$2}'
          ),
          line,
          'life',
          venue == 'hangzhou' || venue == 'shanghai' ? 2 : 1,
          2,
          sceneSource: venue);
    }
  }
  if (known.isEmpty) return;
  final who = known[(run.seed + run.round) % known.length];
  final person = campusPeers[who]!;
  final hasMeal = run.studentHistory[who]!.any((e) =>
      e.id.startsWith('peerMeal:') &&
      !e.id.startsWith('peerMeal:${run.round}:'));
  final kind = hasMeal ? 'research' : 'academic';
  final id = 'peerStudy:${run.round}:$who:$kind';
  if (!available(id)) return;
  final topic = run.researchTopic;
  yield CampusTask(
      id,
      hasMeal
          ? ('Try an idea with ${person.name.$1}', '${person.name.$2}约我一起试个想法')
          : (
              '${person.name.$1} wants to ${person.interest.$1}',
              '${person.name.$2}约我${person.interest.$2}'
            ),
      hasMeal
          ? (topic == null
              ? (
                  'Remember what we talked about over dinner? I found something we can try.',
                  '上次吃饭聊的那个问题，我找到个办法了。要不要找间讨论室试一下？'
                )
              : (
                  'I found something about “$topic” after dinner. Want to try it together?',
                  '上次吃饭你提到的「$topic」，我找到点资料。咱们一起试试？'
                ))
          : person.question,
      kind,
      hasMeal ? 2 : 1,
      hasMeal ? 4 : 3);
}

CampusCopy campusDinnerMemory(String venue, int count, CampusCopy name) {
  final usual = _dinnerPlaces[venue]!.$2;
  if (count.isEven) return usual;
  return switch (venue) {
    'mammamia' => (
        'We went back to Mammamia! and tried the pizza we almost ordered last time.',
        '我们在 Mammamia! 坐回上次靠窗的那桌，点了上回犹豫了半天没点的披萨'
      ),
    'goobne' => (
        'We went back to Goobne and let ${name.$1} pick the flavor this time.',
        '又约在贡乃，这回让${name.$2}挑炸鸡的口味。我俩边吃边把上次没聊完的事接着讲了'
      ),
    _ => (
        'We stopped by our favorite stall again and sat by the water.',
        '上次那家小摊还在，我们买完吃的，顺路去湖边坐了一会儿'
      ),
  };
}

void recordPeerPlan(CampusRun run, CampusTask task) {
  final parts = task.id.split(':');
  final who = parts[2];
  final history = run.studentHistory[who];
  if (history == null || history.any((e) => e.id == task.id)) return;
  final dinner = parts.first == 'peerMeal';
  final invite = parts.first == 'peerInvite';
  final dating = (dinner || invite) &&
      campusPeerRelationship(run, who) == PeerRelationship.dating;
  final success = invite
      ? switch (parts.last) {
          'shanghai' => (
              'We walked along the Huangpu River and talked on the train home.',
              '我们沿着黄浦江走到傍晚，回程的车上还有话没聊完'
            ),
          'hangzhou' => (
              'We shared noodles after walking around West Lake.',
              '从西湖走出来，我们点了两碗面，边吃边翻今天的照片'
            ),
          'lake' => (
              'We sat by the lake until the lights came on.',
              '我们沿湖走了一圈，在长椅上聊到岸边的灯都亮了'
            ),
          'theatre' => (
              'We waited until the curtain call to compare favorite songs.',
              '谢幕的时候我俩还在鼓掌。出了剧场才发现，我们最喜欢的是同一首歌'
            ),
          _ => (
              'We shared a couple of skewers by the water.',
              '我们挑了两串刚烤好的，找了个靠水的地方坐下来分着吃'
            )
        }
      : dinner
          ? campusDinnerMemory(
              parts.last,
              history
                  .where((e) =>
                      e.id.startsWith('peerMeal:') &&
                      e.id.endsWith(':${parts.last}'))
                  .length,
              campusPeers[who]!.name)
          : parts.last == 'research'
              ? (
                  'We compared our attempts and wrote down what to try next.',
                  '我们把各自试过的办法放在一起比了比，约好下次接着试'
                )
              : (
                  'We compared notes after class and worked through the question together.',
                  '下课碰面后，我们把笔记摊开，一起把那个问题理顺了'
                );
  history.add(CampusRelationshipEpisode(
      id: task.id,
      bond: dating ? CampusBond.romance : CampusBond.club,
      contact: campusPeers[who]!.name,
      title: task.title,
      message: task.detail,
      action: task.title,
      success: success,
      affinity: 1));
}
