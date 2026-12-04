import '../models/campus_appearance.dart';
import '../models/campus_run.dart';
import 'campus_catalog.dart';

enum CampusExpression {
  neutral('neutral', ('Calm', '平静睁眼')),
  talk('talk', ('Speaking', '睁眼说话')),
  smile('smile', ('Gentle smile', '睁眼轻笑')),
  laugh('laugh', ('Laughing', '爽朗地笑')),
  happySmile('happy', ('Happy smile', '开心闭眼笑')),
  happyLaugh('happylaugh', ('Happy laugh', '开心大笑')),
  resignedSmile('relieved', ('Wry smile', '释然地笑')),
  resignedLaugh('resignedlaugh', ('Wry laugh', '无奈地笑出声')),
  angry('angry', ('Annoyed', '生气皱眉')),
  angryTalk('angrytalk', ('Protesting', '生气地说话')),
  blush('blush', ('Blushing', '害羞脸红')),
  blushHappyLaugh('blushhappylaugh', ('Blushing with joy', '脸红开心大笑')),
  blushHappySmile('blushhappysmile', ('Beaming bashfully', '脸红开心微笑')),
  blushLaugh('blushlaugh', ('Bashful laugh', '害羞地笑出声')),
  blushSmile('blushsmile', ('Bashful smile', '脸红轻笑')),
  blushTalk('blushtalk', ('Speaking bashfully', '脸红地说话')),
  challengingLaugh('challenginglaugh', ('Playful victory laugh', '得意地笑出声')),
  challengingSmile('challengingsmile', ('Competitive grin', '跃跃欲试的笑')),
  flustered('flustered', ('Flustered', '手足无措')),
  flusteredLaugh('flusteredlaugh', ('Awkward laugh', '尴尬地笑出声')),
  flusteredSmile('flusteredsmile', ('Awkward smile', '尴尬微笑')),
  flusteredTalk('flusteredtalk', ('Stumbling for words', '慌张地接话')),
  sad('sad', ('Disappointed', '失落')),
  sadTalk('sadtalk', ('Speaking sadly', '失落地说话')),
  scared('scared', ('Alarmed', '被吓到')),
  scaredLaugh('scaredlaugh', ('Laughing after a scare', '惊魂未定地笑出声')),
  scaredSmile('scaredsmile', ('Shaken smile', '受惊后勉强微笑')),
  scaredTalk('scaredtalk', ('Speaking in alarm', '惊慌地说话')),
  surprised('surprised', ('Surprised', '意外睁大眼')),
  surprisedSmile('surprisedsmile', ('Pleasantly surprised', '惊喜微笑')),
  surprisedTalk('surprisedtalk', ('Exclaiming in surprise', '惊讶地开口')),
  surprisedLaugh('surrpisedlaugh', ('Startled into laughing', '又惊又笑')),
  sweat('sweat', ('Under pressure', '紧张冒汗')),
  sweatLaugh('sweatlaugh', ('Nervous laugh', '冒汗地笑出声')),
  sweatSmile('sweatsmile', ('Relieved under pressure', '冒汗后松口气')),
  sweatTalk('sweattalk', ('Speaking under pressure', '边冒汗边说话')),
  embarrassedLaughClosed(
      'embarrassedlaughclosed', ('Eyes-closed awkward laugh', '尴尬得闭眼笑出声')),
  embarrassedSmileClosed(
      'embarrassedsmileclosed', ('Eyes-closed awkward smile', '尴尬地闭眼微笑')),
  furious('vangry', ('Furious', '气得皱眉')),
  furiousTalk('vangrytalk', ('Angry protest', '强烈地抱怨')),
  furiousLaugh('vangrylaugh', ('Frustrated laugh', '气得笑出声')),
  furiousLaughClosed(
      'vangrylaughclosed', ('Eyes-closed frustrated laugh', '气得闭眼笑出声')),
  furiousSmile('vangrysmile', ('Tense smile', '带着火气的笑')),
  furiousSmileClosed(
      'vangrysmileclosed', ('Eyes-closed tense smile', '憋着火闭眼微笑')),
  furiousPoliteLaugh(
      'vangrypolitelaugh', ('Polite laugh through frustration', '压着火气客套地笑出声')),
  furiousPoliteSmile(
      'vangrypolitesmile', ('Polite smile through frustration', '压着火气客套微笑')),
  worriedSweat('worriedsweat', ('Worried and sweating', '担心得冒汗')),
  worriedSweatTalk('worriedsweattalk', ('Worried speech', '担心得冒汗地说话')),
  sadLaugh('sadlaugh', ('Laughing off a disappointment', '失落地笑出声')),
  sadSmile('sadsmile', ('Disappointed smile', '有点失落的微笑')),
  seriousLaugh('seriouslaugh', ('Getting serious with a laugh', '较真地笑出声')),
  seriousSmile('serioussmile', ('A determined smile', '认真而坚定的笑'));

  const CampusExpression(this.asset, this.label);
  final String asset;
  final CampusCopy label;
}

typedef _Face = CampusExpression;
typedef _Cast = CampusCharacter;

enum _Moment {
  opening(('At the start', '事件开场')),
  completed(('When completed', '行动完成')),
  sample(('When a sample is saved', '留住小样')),
  declined(('When passed over', '决定先不接')),
  missed(('When attempted but missed', '接下后确实没完成'));

  const _Moment(this.label);
  final CampusCopy label;
}

class _EventFaces {
  const _EventFaces(
      {this.opening, this.completed, this.sample, this.declined, this.missed});

  final _Face? opening;
  final _Face? completed;
  final _Face? sample;
  final _Face? declined;
  final _Face? missed;

  _Face? at(_Moment moment) => switch (moment) {
        _Moment.opening => opening,
        _Moment.completed => completed,
        _Moment.sample => sample,
        _Moment.declined => declined,
        _Moment.missed => missed,
      };
}

const _eventFaces = {
  'profCoffee': _EventFaces(opening: _Face.talk, completed: _Face.smile),
  'profLunch': _EventFaces(opening: _Face.talk, completed: _Face.happySmile),
  'arcadeDate':
      _EventFaces(opening: _Face.blushSmile, completed: _Face.blushHappySmile),
  'lakePicnic': _EventFaces(opening: _Face.talk, completed: _Face.happyLaugh),
  'friendTea': _EventFaces(opening: _Face.talk, completed: _Face.smile),
  'friendProject':
      _EventFaces(opening: _Face.talk, completed: _Face.happySmile),
  'clubWelcome':
      _EventFaces(opening: _Face.flustered, completed: _Face.blushSmile),
  'clubShowcase':
      _EventFaces(opening: _Face.challengingSmile, completed: _Face.happyLaugh),
  'dateInvite':
      _EventFaces(opening: _Face.blush, completed: _Face.blushHappySmile),
  'dateWalk':
      _EventFaces(opening: _Face.blushSmile, completed: _Face.happySmile),
  'demoLab': _EventFaces(
      opening: _Face.neutral,
      completed: _Face.smile,
      sample: _Face.resignedSmile),
  'peer': _EventFaces(opening: _Face.talk),
  'expo': _EventFaces(opening: _Face.talk, completed: _Face.blushSmile),
  'shuttle': _EventFaces(
      opening: _Face.sweat, completed: _Face.happySmile, missed: _Face.sad),
  'fair': _EventFaces(opening: _Face.blushTalk),
  'data': _EventFaces(opening: _Face.surprised),
  'baseline': _EventFaces(completed: _Face.sweatSmile),
  'lab': _EventFaces(opening: _Face.surprisedTalk),
  'travel': _EventFaces(completed: _Face.happyLaugh),
  'mock':
      _EventFaces(opening: _Face.flustered, completed: _Face.flusteredSmile),
  'band': _EventFaces(opening: _Face.blush, completed: _Face.blushHappyLaugh),
  'farewell': _EventFaces(opening: _Face.talk, completed: _Face.happyLaugh),
  'seminar': _EventFaces(opening: _Face.talk),
  'cat': _EventFaces(opening: _Face.surprisedLaugh),
  'work': _EventFaces(opening: _Face.scared, completed: _Face.scaredLaugh),
  'music': _EventFaces(opening: _Face.talk, completed: _Face.blushHappySmile),
  'canteen': _EventFaces(opening: _Face.scaredTalk),
  'ac': _EventFaces(opening: _Face.angry),
  'innovation':
      _EventFaces(opening: _Face.sweatTalk, completed: _Face.sweatSmile),
  'teammate': _EventFaces(opening: _Face.surprisedSmile),
  'group': _EventFaces(opening: _Face.angryTalk),
  'lessonOffline':
      _EventFaces(opening: _Face.flusteredTalk, completed: _Face.resignedSmile),
  'cloudHold': _EventFaces(opening: _Face.sweatTalk, completed: _Face.smile),
  'cultureAfterparty':
      _EventFaces(opening: _Face.surprisedSmile, completed: _Face.happySmile),
  'hackSprint':
      _EventFaces(opening: _Face.sweat, completed: _Face.challengingSmile),
  'makeupReview':
      _EventFaces(opening: _Face.talk, completed: _Face.resignedSmile),
  'boardLost': _EventFaces(missed: _Face.sadTalk),
  'washer': _EventFaces(opening: _Face.angryTalk),
  'dryer': _EventFaces(opening: _Face.sweat),
  'dinner':
      _EventFaces(opening: _Face.flusteredTalk, completed: _Face.blushLaugh),
  'online': _EventFaces(completed: _Face.challengingLaugh),
  'diceThesis':
      _EventFaces(opening: _Face.challengingSmile, completed: _Face.happyLaugh),
  'posterBlank':
      _EventFaces(opening: _Face.surprised, completed: _Face.flusteredLaugh),
  'washerUnion': _EventFaces(opening: _Face.angry, completed: _Face.sweatLaugh),
  'gpuAuction': _EventFaces(
      opening: _Face.challengingSmile, completed: _Face.scaredSmile),
  'dumplingAlibi': _EventFaces(
      opening: _Face.surprisedLaugh,
      completed: _Face.laugh,
      declined: _Face.resignedLaugh),
};

const _surprise = {
  _Face.surprised,
  _Face.surprisedTalk,
  _Face.surprisedSmile,
  _Face.surprisedLaugh
};
const _sweat = {
  _Face.sweat,
  _Face.sweatTalk,
  _Face.sweatSmile,
  _Face.sweatLaugh
};
const _missingFaces = <CampusCharacter, Set<CampusExpression>>{
  _Cast.blond: _sweat,
  _Cast.black: {..._surprise, ..._sweat},
  _Cast.bubblegum: {..._surprise, _Face.sweatSmile, _Face.sweatLaugh},
  _Cast.tan: {
    _Face.resignedSmile,
    _Face.resignedLaugh,
    _Face.challengingSmile,
    _Face.challengingLaugh,
    _Face.scaredSmile,
    _Face.scaredLaugh,
    _Face.sweat,
    _Face.sweatTalk,
  },
};

const _intenseReactions = {
  'work': _EventFaces(missed: _Face.furious),
  'group': _EventFaces(opening: _Face.furiousTalk),
};
const _closedEyeReactions = {
  'fair': _EventFaces(completed: _Face.embarrassedSmileClosed),
  'peer': _EventFaces(completed: _Face.embarrassedLaughClosed),
};
const _castScenes = <CampusCharacter, Map<String, _EventFaces>>{
  _Cast.blond: {
    ..._intenseReactions,
    'washer': _EventFaces(missed: _Face.furiousPoliteLaugh),
    'ac': _EventFaces(missed: _Face.furiousPoliteSmile),
  },
  _Cast.black: {
    ..._intenseReactions,
    ..._closedEyeReactions,
    'washer': _EventFaces(missed: _Face.furiousLaugh),
    'posterBlank': _EventFaces(missed: _Face.furiousLaughClosed),
    'takeout': _EventFaces(missed: _Face.furiousSmile),
    'ac': _EventFaces(missed: _Face.furiousSmileClosed),
  },
  _Cast.bubblegum: {
    ..._intenseReactions,
    ..._closedEyeReactions,
    'boardLost': _EventFaces(opening: _Face.worriedSweat),
    'help': _EventFaces(opening: _Face.worriedSweatTalk),
  },
  _Cast.tan: {
    ..._intenseReactions,
    ..._closedEyeReactions,
    'online': _EventFaces(completed: _Face.seriousLaugh),
    'diceThesis': _EventFaces(opening: _Face.seriousSmile),
    'travel': _EventFaces(missed: _Face.sadLaugh),
    'farewell': _EventFaces(missed: _Face.sadSmile),
  },
};

final _facesByCast = {
  for (final cast in _Cast.values)
    cast: Set<CampusExpression>.unmodifiable({
      for (final face in _Face.values.take(_Face.embarrassedLaughClosed.index))
        if (!(_missingFaces[cast]?.contains(face) ?? false)) face,
      for (final scene in (_castScenes[cast] ?? {}).values)
        for (final moment in _Moment.values)
          if (scene.at(moment) case final face?) face,
    }),
};

Set<CampusExpression> campusExpressionsFor(CampusCharacter cast) =>
    _facesByCast[cast]!;

CampusExpression _supportedFace(CampusCharacter cast, CampusExpression face) {
  final available = campusExpressionsFor(cast);
  if (available.contains(face)) return face;
  final substitute = switch (face) {
    _Face.surprised => _Face.neutral,
    _Face.surprisedSmile => _Face.smile,
    _Face.surprisedTalk => _Face.talk,
    _Face.surprisedLaugh || _Face.resignedLaugh => _Face.laugh,
    _Face.sweat => _Face.flustered,
    _Face.sweatTalk => _Face.flusteredTalk,
    _Face.sweatLaugh => _Face.flusteredLaugh,
    _Face.sweatSmile => _Face.flusteredSmile,
    _Face.scaredLaugh => _Face.sweatLaugh,
    _Face.scaredSmile => _Face.sweatSmile,
    _Face.challengingSmile => _Face.seriousSmile,
    _Face.challengingLaugh => _Face.seriousLaugh,
    _ => _Face.neutral,
  };
  return available.contains(substitute) ? substitute : _Face.neutral;
}

CampusExpression? _eventFace(CampusCharacter cast, String id, _Moment moment) {
  final expression =
      _castScenes[cast]?[id]?.at(moment) ?? _eventFaces[id]?.at(moment);
  return expression == null ? null : _supportedFace(cast, expression);
}

CampusExpression campusOpeningExpression(String eventId,
        {CampusCharacter character = _Cast.brunet}) =>
    _eventFace(character, eventId, _Moment.opening) ?? _Face.neutral;

CampusExpression campusActionExpression(String id, String metric,
    {required CampusCharacter character, bool sampled = false}) {
  final tagged =
      _eventFace(character, id, sampled ? _Moment.sample : _Moment.completed);
  if (tagged != null) return tagged;
  final fallback = sampled
      ? _Face.resignedSmile
      : switch ((id, metric)) {
          ('pilot' || 'visit' || 'share', 'research') => _Face.surprisedSmile,
          (_, 'research') => _Face.challengingSmile,
          _ => _Face.smile,
        };
  return _supportedFace(character, fallback);
}

CampusExpression campusReceiptExpression(CampusRun run,
    {CampusCharacter character = _Cast.brunet}) {
  final id = run.messageId;
  if (id != null) {
    if (run.ledger.any((row) => row.$1 == id && row.$3 > 0)) {
      final row = run.ledger.firstWhere((r) => r.$1 == id && r.$3 > 0);
      return campusActionExpression(id, row.$2, character: character);
    }
    if (run.ledger.any((row) => row.$1 == 'sample:$id')) {
      return _eventFace(character, id, _Moment.sample) ??
          _supportedFace(character, _Face.resignedSmile);
    }
    if (run.reply == 'skip') {
      if (_eventFace(character, id, _Moment.declined) case final face?) {
        return face;
      }
    } else if (run.reply != null) {
      if (_eventFace(character, id, _Moment.missed) case final face?) {
        return face;
      }
    }
  }
  if (run.ledger.any((row) => row.$1.startsWith('late:'))) {
    return _supportedFace(character, _Face.resignedSmile);
  }
  if (run.sanity <= 2 && (run.settledChanges['sanity'] ?? 0) < 0) {
    return _supportedFace(character, _Face.worriedSweat);
  }
  for (final action in run.schedule.reversed) {
    if (action == 'rest') continue;
    final row = run.ledger.where((r) => r.$1 == action && r.$3 > 0).firstOrNull;
    if (row != null) {
      return campusActionExpression(action, row.$2, character: character);
    }
  }
  if (run.ledger.any((row) => row.$2 == 'life' && row.$3 > 0)) {
    return _Face.smile;
  }
  return _Face.neutral;
}

CampusExpression campusFinaleExpression(
        {required bool reached, bool recovering = false}) =>
    recovering
        ? _Face.resignedSmile
        : (reached ? _Face.happySmile : _Face.neutral);

List<CampusCopy> campusExpressionContexts(CampusExpression face,
        {CampusCharacter character = _Cast.brunet}) =>
    [
      if (face == _Face.neutral)
        (
          'Ordinary weeks, the wardrobe and routine interruptions',
          '日常周、换装预览和普通插单'
        ),
      if (face == _Face.smile)
        ('A routine task or activity paid off', '普通任务做成了，或赶上了本周活动'),
      if (face == _supportedFace(character, _Face.resignedSmile))
        ('A routine deadline slipped or I kept a sample', '一般作业逾期，或在时间紧时留住了小样'),
      if (face == _Face.happySmile)
        ('I reached my campus goal and opened the scrapbook', '达成生涯目标后打开纪念册'),
      for (final id in campusEventTitles.keys)
        for (final moment in _Moment.values)
          if (_eventFace(character, id, moment) == face)
            (
              '${campusEventTitle(id).$1} · ${moment.label.$1}',
              '${campusEventTitle(id).$2} · ${moment.label.$2}'
            ),
    ];
