import 'campus_portrait.dart';
import '../../domain/engine/campus_expression.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../language.dart';
import '../../domain/models/campus_relationship.dart';

part 'campus_event_sets.dart';
part 'campus_scene_motion.dart';
part 'campus_landmarks.dart';

enum EventAct {
  homework,
  chat,
  lab,
  date,
  music,
  game,
  meal,
  repair,
  walk,
  laundry,
  talk,
  cat,
  hunt,
  readRiddle
}

EventAct eventAct(CampusTask task) => switch (task.id) {
      final id when id.startsWith('peerMeal:') => EventAct.meal,
      final id when id.startsWith('peerInvite:') => switch (task.sceneSource) {
          'theatre' => EventAct.music,
          'stalls' => EventAct.meal,
          _ => EventAct.walk
        },
      final id when id.startsWith('peerStudy:') =>
        id.endsWith(':research') ? EventAct.lab : EventAct.talk,
      final id when id.startsWith('outing:') => switch (id.split(':').last) {
          '0' || '1' || '3' => EventAct.meal,
          '4' => EventAct.music,
          '5' => EventAct.talk,
          _ => EventAct.walk
        },
      'algoRelay' || 'mathModel' => EventAct.homework,
      'nyuChallenge' => EventAct.lab,
      'moonCake' || 'thanksKitchen' => EventAct.meal,
      'pumpkinCarve' || 'couplets' => EventAct.repair,
      'courseShowcase' || 'wuhanExchange' => EventAct.talk,
      'countdown' || 'gradPhoto' => EventAct.chat,
      'midAutumn' => EventAct.readRiddle,
      'halloween' || 'greenTrail' => EventAct.hunt,
      'newYearTable' || 'friendsgiving' || 'dragonBoat' => EventAct.meal,
      'theatreNight' => EventAct.music,
      'speakerQuestion' ||
      'hangPrints' ||
      'projectInterview' ||
      'majorMixer' ||
      'womensDay' ||
      'friendPhoto' =>
        EventAct.talk,
      'source' ||
      'dateMeet' ||
      'swapNotes' ||
      'boothShift' ||
      'peerChat' ||
      'winterBreak' =>
        EventAct.chat,
      'dateInvite' ||
      'dateWalk' ||
      'dateTogether' ||
      'arcadeDate' =>
        EventAct.date,
      'contact' ||
      'referral' ||
      'profCoffee' ||
      'profLunch' ||
      'friendTea' ||
      'mentor' ||
      'clubWelcome' ||
      'family' =>
        EventAct.chat,
      'pitch' ||
      'visit' ||
      'share' ||
      'poster' ||
      'posterBlank' ||
      'guestLecture' ||
      'seminar' ||
      'clubShowcase' ||
      'teachBack' ||
      'innovation' =>
        EventAct.talk,
      'soundCheck' ||
      'club' ||
      'clubMusical' ||
      'micEncore' ||
      'music' ||
      'band' =>
        EventAct.music,
      'social' || 'online' || 'arcadeSnake' || 'diceThesis' => EventAct.game,
      'shareTable' ||
      'lakePicnic' ||
      'dumplingAlibi' ||
      'dinner' ||
      'canteen' ||
      'takeout' =>
        EventAct.meal,
      'demoRehearsal' ||
      'hackTeam' ||
      'cloudHold' ||
      'lessonOffline' ||
      'help' ||
      'gcc' ||
      'ac' =>
        EventAct.repair,
      'washer' || 'washerUnion' || 'dryer' => EventAct.laundry,
      'commonsMaze' || 'sortRush' || 'boardLost' => EventAct.hunt,
      'cat' => EventAct.cat,
      _ when task.metric == 'academic' => EventAct.homework,
      _ when task.metric == 'research' => EventAct.lab,
      _ => EventAct.walk,
    };

const _resultStart = .70;
const _eventPlaybackRate = 1.2;
Duration campusEventDuration(int originalMilliseconds) => Duration(
    microseconds: (originalMilliseconds * 1000 / _eventPlaybackRate).round());

class CampusEventScene extends StatelessWidget {
  const CampusEventScene(
      {super.key,
      required this.task,
      required this.title,
      required this.reward,
      required this.appearance,
      this.companion,
      this.motion,
      required this.index,
      required this.total,
      required this.reduced,
      required this.onEnd,
      required this.onSkip});
  final CampusTask task;
  final String title, reward;
  final CampusAppearance appearance;
  final CampusCharacter? companion;
  final CampusEntrance? motion;
  final int index, total;
  final bool reduced;
  final VoidCallback onEnd, onSkip;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: campusEventDuration(reduced ? 550 : 4400),
        onEnd: onEnd,
        builder: (context, value, _) {
          final finished = reduced || value >= _resultStart;
          return Material(
              color: const Color(0xfffaf8ef),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xffb4cbb5))),
              clipBehavior: Clip.antiAlias,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: Row(children: [
                      Text('${index + 1}/$total',
                          style: const TextStyle(
                              color: Color(0xff426454),
                              fontWeight: FontWeight.w700)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xff25443d)))),
                      IconButton(
                          tooltip: context.choose('Skip animations', '跳过本次动画'),
                          onPressed: onSkip,
                          icon: const Icon(Icons.fast_forward_rounded)),
                    ])),
                SizedBox(
                    height: 128,
                    width: double.infinity,
                    child: Stack(fit: StackFit.expand, children: [
                      ExcludeSemantics(
                          excluding: finished,
                          child: Semantics(
                              image: true,
                              label: eventAct(task) == EventAct.meal
                                  ? context.choose(task.title.$1, task.title.$2)
                                  : context.choose(
                                      const [
                                        'Two students catch a runaway textbook',
                                        'Two people meet and chat',
                                        'A small experiment finishes',
                                        'The pair share a heart',
                                        'The musicians play',
                                        'The players finish a round',
                                        'Two bowls arrive',
                                        'The connection comes back',
                                        'Two friends head out',
                                        'The laundry cycle ends',
                                        'The team presents a chart',
                                        'A student meets a cat',
                                        'The lost item is found',
                                        'Two students read the riddle hanging from a lantern'
                                      ][eventAct(task).index],
                                      const [
                                        '两个同学追上飞跑的课本',
                                        '两人见面，轮流说话',
                                        '实验跑完，屏幕上出现结果',
                                        '两人靠近，爱心冒出来',
                                        '两人一起演奏',
                                        '一局游戏打完',
                                        '两碗热饭端上桌',
                                        '重新连上网络',
                                        '两个同学出发了',
                                        '洗衣机转完了',
                                        '两人在白板前讲解',
                                        '学生遇见小猫',
                                        '找到了遗失的物品',
                                        '两位同学停在室内的灯笼下，一起读谜签'
                                      ][eventAct(task).index]),
                              child: RepaintBoundary(
                                  child: _SceneDrawing(
                                      key: ValueKey((task.id, index)),
                                      task: task,
                                      motion: motion,
                                      character: appearance.character,
                                      companion:
                                          companion ?? _namedCompanion(task),
                                      progress: reduced
                                          ? _resultStart
                                          : math.min(value, _resultStart))))),
                      if (finished)
                        _SceneResult(
                            key: const ValueKey('event-completion'),
                            task: task,
                            appearance: appearance,
                            reward: reward,
                            progress: value,
                            reduced: reduced)
                    ])),
              ]));
        });
  }
}

class _SceneResult extends StatelessWidget {
  const _SceneResult(
      {super.key,
      required this.task,
      required this.appearance,
      required this.reward,
      required this.progress,
      required this.reduced});
  final CampusTask task;
  final CampusAppearance appearance;
  final String reward;
  final double progress;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final location = eventSetting(task);
    final (icon, accent) = switch (location) {
      CampusSetting.theatre => (
          Icons.music_note_rounded,
          const Color(0xff865880)
        ),
      CampusSetting.gallery => (
          Icons.photo_camera_outlined,
          const Color(0xff596e83)
        ),
      CampusSetting.pizzeria => (
          Icons.local_pizza_outlined,
          const Color(0xffa4573c)
        ),
      CampusSetting.chicken || CampusSetting.dining => (
          Icons.restaurant_rounded,
          const Color(0xff985d40)
        ),
      CampusSetting.foodCart || CampusSetting.market => (
          Icons.storefront_outlined,
          const Color(0xffa16d39)
        ),
      CampusSetting.lake || CampusSetting.pool => (
          Icons.water_rounded,
          const Color(0xff507b86)
        ),
      CampusSetting.lanterns => (
          Icons.nightlight_round,
          const Color(0xff9c6740)
        ),
      CampusSetting.wuhanCherryLane => (
          Icons.local_florist_outlined,
          const Color(0xffa26078)
        ),
      CampusSetting.garden => (Icons.eco_outlined, const Color(0xff517955)),
      CampusSetting.lab || CampusSetting.hackathon => (
          Icons.laptop_mac_rounded,
          const Color(0xff42736d)
        ),
      CampusSetting.library || CampusSetting.lecture => (
          Icons.menu_book_rounded,
          const Color(0xff686385)
        ),
      CampusSetting.cafe => (
          Icons.local_cafe_outlined,
          const Color(0xff896951)
        ),
      CampusSetting.haunted => (Icons.flashlight_on, const Color(0xff71597e)),
      CampusSetting.arcade => (
          Icons.sports_esports_outlined,
          const Color(0xff806397)
        ),
      CampusSetting.laundry => (
          Icons.local_laundry_service_outlined,
          const Color(0xff557e84)
        ),
      _ => (Icons.bookmark_outline_rounded, const Color(0xff5d806d))
    };
    final reveal =
        reduced ? 1.0 : ((progress - _resultStart) / .13).clamp(0.0, 1.0);
    final ease = Curves.easeInOut.transform(reveal);
    final paper = Color.lerp(const Color(0xfffffbef), accent, .045)!;
    return Opacity(
        opacity: ease,
        child: Stack(fit: StackFit.expand, children: [
          ColoredBox(color: paper.withAlpha(116)),
          Positioned(
              left: 12,
              right: 111,
              top: 10,
              bottom: 10,
              child: Align(
                  alignment: Alignment.centerLeft,
                  child: Transform.translate(
                      offset: Offset(0, 4 * (1 - ease)),
                      child: DecoratedBox(
                          decoration: BoxDecoration(
                              color: paper,
                              border: Border(
                                  left: BorderSide(color: accent, width: 3)),
                              boxShadow: const [
                                BoxShadow(
                                    color: Color(0x33776248),
                                    blurRadius: 4,
                                    offset: Offset(1, 2))
                              ]),
                          child: Padding(
                              padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
                              child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ExcludeSemantics(
                                        child: Icon(icon,
                                            size: 18, color: accent)),
                                    const SizedBox(width: 7),
                                    Flexible(
                                        child: Semantics(
                                            liveRegion: true,
                                            child: Text(reward,
                                                style: const TextStyle(
                                                    fontSize: 15,
                                                    height: 1.22,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xff304b40)))))
                                  ])))))),
          Positioned(
              right: 0,
              bottom: 0,
              child: Transform.translate(
                  offset: Offset(4 * (1 - ease), 0),
                  child: CampusPortrait(
                      size: 103,
                      appearance: appearance,
                      expression: campusActionExpression(task.id, task.metric,
                          character: appearance.character)))),
          Positioned(
              right: 93,
              bottom: 88,
              child: IgnorePointer(
                  child: ExcludeSemantics(
                      child: Opacity(
                          opacity: reduced
                              ? 0.85
                              : (.45 +
                                  .5 *
                                      math.sin(math.pi *
                                          ((progress - _resultStart) /
                                                  (1 - _resultStart))
                                              .clamp(0.0, 1.0))),
                          child: Icon(Icons.auto_awesome,
                              key: const ValueKey('completion-star'),
                              size: 15,
                              color: accent))))),
        ]));
  }
}

CampusCharacter? _namedCompanion(CampusTask task) {
  if (!isCampusPeerPlan(task.id)) return null;
  return campusPeerCharacter(task.id.split(':')[2]);
}

CampusCharacter? campusPeerCharacter(String who) {
  return switch (who) {
    'maya' => CampusCharacter.bubblegum,
    'he' => CampusCharacter.tan,
    'zhou' => CampusCharacter.brunet,
    'yan' => CampusCharacter.black,
    'che' => CampusCharacter.blond,
    _ => null,
  };
}

class _SceneDrawing extends StatefulWidget {
  const _SceneDrawing(
      {super.key,
      required this.motion,
      required this.task,
      required this.character,
      this.companion,
      required this.progress});
  final CampusTask task;
  final CampusCharacter character;
  final CampusCharacter? companion;
  final CampusEntrance? motion;
  final double progress;

  @override
  State<_SceneDrawing> createState() => _SceneDrawingState();
}

class _SceneDrawingState extends State<_SceneDrawing> {
  late final entrance = widget.motion ?? _nextCampusEntrance();
  late final _professor = const BoxDecoration(
          image: DecorationImage(
              image: AssetImage(campusProfessorAsset), fit: BoxFit.contain))
      .createBoxPainter(() {
    if (mounted) setState(() {});
  });
  @override
  void dispose() {
    _professor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bond = widget.task.contactBond;
    return CustomPaint(
        painter: _EventPainter(
            eventAct(widget.task),
            eventSetting(widget.task),
            widget.task.id,
            widget.motion ?? entrance,
            widget.character,
            widget.companion,
            widget.progress,
            bond,
            bond == CampusBond.mentor || widget.task.id == 'contact'
                ? _professor
                : null));
  }
}

const campusProfessorAsset = 'assets/ui/campus_cat.png';

class CampusContactAvatar extends StatelessWidget {
  const CampusContactAvatar(this.bond,
      {super.key, this.size = 66, this.character});
  final CampusBond bond;
  final double size;
  final CampusCharacter? character;
  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: bond == CampusBond.mentor
            ? Image.asset(campusProfessorAsset, excludeFromSemantics: true)
            : CustomPaint(painter: _ContactPainter(bond, character)),
      );
}

class _ContactPainter extends CustomPainter with _CampusBrushes {
  _ContactPainter(this.bond, this.character);
  final CampusCharacter? character;
  final CampusBond bond;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 56, size.height / 56);
    runner(canvas, const Offset(28, 51), true, true, .28, false,
        character ?? CampusCharacter.blond,
        bond: bond, castFriend: character != null);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ContactPainter old) =>
      old.bond != bond || old.character != character;
}

mixin _CampusBrushes {
  final _ink = const Color(0xff354840);
  final _paint = Paint()..isAntiAlias = true;
  void fill(Canvas c, Path path, Color color) => c.drawPath(
      path,
      _paint
        ..style = PaintingStyle.fill
        ..color = color);
  void outline(Canvas c, Path path, Color color, double width) => c.drawPath(
      path,
      _paint
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width
        ..color = color);
  void dot(Canvas c, double x, double y, double r, Color color) => c.drawCircle(
      Offset(x, y),
      r,
      _paint
        ..style = PaintingStyle.fill
        ..color = color);
  void oval(Canvas c, double x, double y, double w, double h, Color color) =>
      c.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: w, height: h),
          _paint
            ..style = PaintingStyle.fill
            ..color = color);
  void box(Canvas c, double x, double y, double w, double h, double r,
          Color color) =>
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
          _paint
            ..style = PaintingStyle.fill
            ..color = color);
  void line(Canvas c, double x, double y, double a, double b, Color color,
          double width) =>
      outline(
          c,
          Path()
            ..moveTo(x, y)
            ..lineTo(a, b),
          color,
          width);

  void runner(Canvas c, Offset at, bool friend, bool right, double stride,
      bool joyful, CampusCharacter character,
      {CampusBond? bond, bool castFriend = false}) {
    final hair = friend && !castFriend
        ? switch (bond) {
            CampusBond.friendship => const Color(0xff805a43),
            CampusBond.romance => const Color(0xff965445),
            _ => const Color(0xff483953),
          }
        : switch (character) {
            CampusCharacter.blond => const Color(0xffefc161),
            CampusCharacter.bubblegum => const Color(0xffed9fa7),
            CampusCharacter.black ||
            CampusCharacter.tan =>
              const Color(0xff393438),
            _ => const Color(0xff765343)
          };
    final skin = friend && !castFriend
        ? const Color(0xffdca37d)
        : switch (character.skinTone) {
            CampusSkinTone.light => const Color(0xffffd9b6),
            CampusSkinTone.tan => const Color(0xffd69e78),
            CampusSkinTone.deep => const Color(0xffaa7157)
          };
    final shirt = friend
        ? switch (bond) {
            CampusBond.friendship => const Color(0xff7fa587),
            CampusBond.club => const Color(0xff9b89b1),
            CampusBond.romance => const Color(0xffdc937f),
            _ => const Color(0xffe88057),
          }
        : const Color(0xff528b78);
    oval(c, at.dx, at.dy + 1, 37, 7, const Color(0x32776248));
    c.save();
    c.translate(at.dx, at.dy - stride.abs() * 1.7);
    c.scale(right ? 1.0 : -1.0, 1.0);
    final s = stride * 6;
    line(c, -4, -10, -6 - s, -3, _ink, 4);
    line(c, 3, -10, 4 + s, -2, _ink, 4);
    box(c, -9 - s, -4, 8, 4, 1.7, const Color(0xfffaf4db));
    box(c, 2 + s, -3, 8, 4, 1.7, const Color(0xfffaf4db));
    box(c, -12, -23, 9, 14, 3,
        friend ? const Color(0xff7194a0) : const Color(0xffba744b));
    box(c, -8, -24, 16, 16, 4, _ink);
    box(c, -7, -24, 14, 14, 4, shirt);
    fill(
        c,
        Path()
          ..moveTo(-6, -24)
          ..lineTo(6, -24)
          ..lineTo(1, -18)
          ..close(),
        const Color(0xfff7df97));
    line(c, 3, -18, joyful ? 12 : 8 + s * .45, joyful ? -29 : -14 - s * .55,
        shirt, 4.5);
    dot(c, joyful ? 12 : 8 + s * .45, joyful ? -29 : -14 - s * .55, 2.4, skin);
    if (friend && bond != CampusBond.friendship) {
      dot(c, -12, -39, 6.8, hair);
      dot(c, -14, -40, 2.3, const Color(0xffeaa75f));
    }
    oval(c, 0, -34, 29, 28, _ink);
    oval(c, 0, -34, 27, 26, hair);
    oval(c, 1.6, -33, 23, 21, skin);
    dot(c, -9, -32, 2.5, skin);
    final bangs = Path()
      ..moveTo(-12, -33)
      ..quadraticBezierTo(-16, -51, 1, -48)
      ..quadraticBezierTo(12, -48, 14, -38)
      ..quadraticBezierTo(8, -37, 4, -42)
      ..lineTo(4, -38)
      ..lineTo(-1, -41)
      ..quadraticBezierTo(-6, -34, -9, -35)
      ..lineTo(-11, -29)
      ..close();
    fill(c, bangs, hair);
    outline(
        c,
        Path()
          ..moveTo(-9, -42)
          ..quadraticBezierTo(-6, -46, 0, -46),
        const Color(0x66ffffff),
        1.1);
    if (joyful) {
      outline(
          c,
          Path()
            ..moveTo(-2, -33)
            ..quadraticBezierTo(0, -36, 2, -33)
            ..moveTo(7, -33)
            ..quadraticBezierTo(8.5, -35.5, 10, -33),
          _ink,
          1.4);
    } else {
      oval(c, 0, -33, 2.5, 3.6, _ink);
      oval(c, 8.5, -33.3, 2.3, 3.4, _ink);
    }
    oval(c, -3, -30.2, 4, 2, const Color(0xffdf907b));
    oval(c, 10, -30.5, 3.2, 1.7, const Color(0xffdf907b));
    outline(
        c,
        Path()
          ..moveTo(3, -29.6)
          ..quadraticBezierTo(5, -27.5, 6.8, -30),
        _ink,
        1.1);
    c.restore();
  }
}

class _EventPainter extends CustomPainter with _CampusBrushes {
  _EventPainter(this.act, this.setting, this.id, this.entrance, this.character,
      this.companion, this.progress, this.bond, this.professor);
  final CampusBond? bond;
  final BoxPainter? professor;
  final CampusCharacter? companion;
  final EventAct act;
  final CampusEntrance entrance;
  final CampusSetting setting;
  final String id;
  final CampusCharacter character;
  final double progress;
  void courtyard(Canvas c) {
    box(c, 0, 0, 300, 210, 0, const Color(0xffc9e9e7));
    dot(c, 249, 28, 15, const Color(0xffffefb6));
    for (final x in [16.0, 129.0, 268.0]) {
      oval(c, x, 24, 39, 6, const Color(0xffe8f5e7));
      oval(c, x + 8, 21, 18, 8, const Color(0xffe8f5e7));
    }
    for (var i = 0; i < 14; i++) {
      oval(c, i * 24.0, 80, 51, 31 + (i % 3) * 9.0, const Color(0xffa9ccab));
    }
    box(c, 63, 39, 167, 46, 0, const Color(0xffdbc9a2));
    box(c, 67, 42, 159, 37, 0, const Color(0xfff7ebce));
    for (var i = 0; i < 13; i++) {
      final x = 72.0 + i * 12;
      box(c, x, 48, 7, 11, 1, const Color(0xff78a7af));
      box(c, x, 49, 2, 9, 0, const Color(0xffb6d8d6));
      box(c, x, 65, 7, 11, 1, const Color(0xff83a3a0));
    }
    fill(
        c,
        Path()
          ..moveTo(57, 40)
          ..lineTo(71, 34)
          ..lineTo(225, 34)
          ..lineTo(237, 40)
          ..lineTo(234, 42)
          ..lineTo(59, 42)
          ..close(),
        const Color(0xff658181));
    box(c, 122, 47, 28, 34, 0, const Color(0xff819c94));
    for (final x in [119.0, 133.0, 147.0]) {
      box(c, x, 46, 4, 36, 0, const Color(0xfff8f1d8));
    }
    box(c, 115, 43, 40, 4, 1, const Color(0xffa49579));
    for (final x in [25.0, 279.0]) {
      box(c, x - 2, 51, 4, 39, 1, const Color(0xff937f62));
      for (final a in [(-10.0, 0.0), (7.0, 0.0), (0.0, -11.0)]) {
        oval(c, x + a.$1, 56 + a.$2, 30, 31, const Color(0xff6ea895));
      }
      oval(c, x - 8, 46, 20, 15, const Color(0xff90baa3));
    }
    box(c, 0, 83, 300, 127, 0, const Color(0xffa0c79a));
    fill(
        c,
        Path()
          ..moveTo(88, 84)
          ..lineTo(196, 84)
          ..lineTo(365, 210)
          ..lineTo(-68, 210)
          ..close(),
        const Color(0xfff2dfb5));
    for (final y in [99.0, 123.0, 155.0, 193.0]) {
      final d = (y - 84);
      line(c, 88 - d * 1.23, y, 196 + d * 1.34, y, const Color(0xffdeccaa), 1);
    }
    for (final x in [-40.0, 57.0, 188.0, 310.0]) {
      line(c, 138 + (x - 138) * .28, 86, x, 210, const Color(0xffe5d0aa), .8);
    }
    for (final x in [39.0, 237.0]) {
      box(c, x, 82, 22, 3, 1, const Color(0xffa57d57));
      box(c, x, 88, 22, 2, 1, const Color(0xff8c7152));
      line(c, x + 3, 85, x + 3, 92, _ink, 1.5);
      line(c, x + 18, 85, x + 18, 92, _ink, 1.5);
    }
    for (var i = 0; i < 8; i++) {
      final x = i * 41.0 + 4;
      dot(c, x, 86 + (i % 3) * 2, 1.3, const Color(0xfff9e5a1));
    }
  }

  void textbook(Canvas c, Offset at, double t, bool shut) {
    c.save();
    c.translate(at.dx, at.dy);
    c.rotate(shut ? -.12 : math.sin(t) * .16);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      c.rotate(shut ? .48 : math.sin(t * 2) * .24);
      final wing = Path()
        ..moveTo(10, 1)
        ..quadraticBezierTo(15, -8, 23, -10)
        ..quadraticBezierTo(24, -6, 20, -3)
        ..quadraticBezierTo(24, -5, 24, -2)
        ..quadraticBezierTo(19, 4, 11, 5)
        ..close();
      fill(c, wing, const Color(0xfffffcdf));
      outline(c, wing, const Color(0xff8b947d), 1.1);
      c.restore();
    }
    box(c, -12, -10, 24, 23, 2, _ink);
    box(c, -11, -10, 22, 20, 2, const Color(0xffc85541));
    box(c, -8, -10, 1.7, 19, 0, const Color(0xfff4a36f));
    box(c, -9, 9.6, 19, 2, 1, const Color(0xfff8e5be));
    box(c, -5, -7, 12, 3.5, 1, const Color(0xfff6d481));
    dot(c, -2, 0, 1.4, _ink);
    dot(c, 5, 0, 1.4, _ink);
    outline(
        c,
        Path()
          ..moveTo(0, 2)
          ..quadraticBezierTo(1.7, 4.7, 3, 2),
        _ink,
        1);
    fill(
        c,
        Path()
          ..moveTo(5, 10)
          ..lineTo(8, 10)
          ..lineTo(8, 16)
          ..lineTo(6.4, 14.7)
          ..lineTo(5, 16)
          ..close(),
        const Color(0xff478579));
    c.restore();
  }

  void glyph(
      Canvas c, IconData icon, double x, double y, double size, Color color) {
    final text = TextPainter(
        text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
                fontFamily: icon.fontFamily,
                package: icon.fontPackage,
                fontSize: size,
                color: color,
                height: 1)),
        textDirection: TextDirection.ltr)
      ..layout();
    text.paint(c, Offset(x - text.width / 2, y - text.height / 2));
  }

  void balloon(Canvas c, double x, double y, IconData symbol, Color tone) {
    final shape = Path()
      ..moveTo(x - 9, y + 6)
      ..lineTo(x - 10, y + 14)
      ..lineTo(x - 2, y + 8)
      ..close();
    fill(c, shape, const Color(0xfffffbdf));
    box(c, x - 17, y - 11, 34, 21, 8, const Color(0xfffffbdf));
    glyph(c, symbol, x, y, 17, tone);
  }

  void _drawSwimmers(Canvas c, double t) {
    // The waterline occludes the body. Only a head, a stroke and a wake are visible.
    for (final friend in [true, false]) {
      final right =
          friend ? entrance.walkDirection < 0 : entrance.walkDirection > 0;
      final u = Curves.easeInOut.transform((t / _resultStart).clamp(0.0, 1.0));
      final x = right ? 58 + 151 * u : 242 - 151 * u;
      final y = friend ? 99.0 : 119.0;
      final stroke = math.sin(t * 26 + (friend ? 1.8 : 0));
      c.save();
      c.clipRect(Rect.fromLTWH(x - 20, y - 26, 40, 26));
      runner(c, Offset(x, y + 25 + stroke), friend, right, 0, false,
          friend ? companion ?? character : character,
          bond: bond, castFriend: friend && companion != null);
      c.restore();
      final sign = right ? 1.0 : -1.0;
      outline(
          c,
          Path()
            ..moveTo(x - sign * 13, y)
            ..quadraticBezierTo(
                x - sign * 5, y - 5 - stroke * 3, x + sign * 5, y),
          const Color(0xfff0c8a6),
          2.4);
      line(c, x - sign * 13, y + 1, x - sign * 23, y + 2,
          const Color(0xffdcf2ec), 1.4);
    }
  }

  @override
  void paint(Canvas c, Size size) {
    final t = progress, end = t >= _resultStart;
    final wave = math.sin(t * math.pi * 8);
    // Keep heads, props and the catch in view on narrow and wide layouts.
    c.save();
    c.clipRect(Offset.zero & size);
    final scale = math.min(size.width / 300, size.height / 128);
    box(c, 0, 0, size.width, size.height, 0, const Color(0xffdde9d7));
    c.translate(
        (size.width - 300 * scale) / 2, (size.height - 128 * scale) / 2);
    c.scale(scale);
    c.translate(0, -34);
    // Scenery may bleed past its horizon, but never into the letterbox.
    c.clipRect(const Rect.fromLTWH(0, 34, 300, 128));
    drawSetting(c, setting, t);
    if (setting == CampusSetting.pool && act == EventAct.walk) {
      _drawSwimmers(c, t);
      c.restore();
      return;
    }
    final ease = Curves.easeInOut.transform((t / .58).clamp(0.0, 1.0));
    final settle = Curves.easeOut.transform(((t - .56) / .16).clamp(0.0, 1.0));
    double bookPath(double angle) =>
        145 + 67 * math.sin(angle - .75) + 12 * math.sin(2 * angle);
    double px = 151, py = 104;
    const tone = Color(0xffb85342);
    if (act == EventAct.homework) {
      final chase = bookPath(t * math.pi * 3.6);
      px = chase + (155 - chase) * settle;
      py = 90 + 8 * math.sin(t * math.pi * 5.4) * (1 - settle) + 16 * settle;
    }
    final seated = act == EventAct.meal &&
        {
          CampusSetting.pizzeria,
          CampusSetting.chicken,
          CampusSetting.dining,
          CampusSetting.cafe
        }.contains(setting);
    if (seated) {
      for (final chair in [101.0, 198.0]) {
        box(c, chair - 10, 114, 21, 20, 4, const Color(0xff75504a));
        line(c, chair - 7, 130, chair - 8, 146, _ink, 2);
        line(c, chair + 7, 130, chair + 8, 146, _ink, 2);
      }
    }
    final floor = campusFloorFor(setting);
    final walking =
        act == EventAct.walk || act == EventAct.hunt || act == EventAct.cat;
    Offset footAt(double time, bool friend) {
      double targetX;
      if (walking) {
        final step = Curves.easeInOut.transform((time / .58).clamp(0.0, 1.0));
        targetX = (friend ? 112.0 : 147.0) +
            entrance.walkDirection * 36 * (step - .5);
      } else if (act == EventAct.homework) {
        final angle = time * math.pi * 3.6 + (friend ? 1.55 : -.75);
        final finish =
            Curves.easeOut.transform(((time - .56) / .16).clamp(0.0, 1.0));
        targetX =
            bookPath(angle) * (1 - finish) + (friend ? 171 : 140) * finish;
      } else if (seated) {
        targetX = friend ? 198 : 101;
      } else {
        targetX = friend ? 188 : 113;
      }
      return entrance.footPosition(time,
          target: Offset(targetX, friend ? 139 : 142),
          companion: friend,
          floor: floor,
          seated: seated);
    }

    final lead = footAt(t, false), partner = footAt(t, true);
    final prior = math.max(0.0, t - .012);
    final leadDelta = lead - footAt(prior, false);
    final partnerDelta = partner - footAt(prior, true);
    double gait(Offset delta) {
      final distance = delta.distance;
      return end ? 0 : wave * (distance / 1.4).clamp(0.0, 1.0);
    }

    final stride = gait(leadDelta), friendStride = -gait(partnerDelta);
    final x = lead.dx, fx = partner.dx;
    final faceRight = leadDelta.dx.abs() > .15
        ? leadDelta.dx > 0
        : walking
            ? entrance.walkDirection > 0
            : x < px;
    final friendRight = partnerDelta.dx.abs() > .15
        ? partnerDelta.dx > 0
        : walking
            ? entrance.walkDirection > 0
            : fx <= px;
    if (professor != null) {
      c.save();
      c.translate(fx, partner.dy - friendStride.abs() * 1.7);
      c.scale(-1, 1);
      professor!.paint(c, const Offset(-28, -43),
          const ImageConfiguration(size: Size(56, 43)));
      c.restore();
    } else {
      runner(c, partner, true, friendRight, friendStride, false,
          companion ?? character,
          bond: bond, castFriend: companion != null);
    }
    runner(c, lead, false, faceRight, stride, false, character);
    // Give actors time to reach their props before the interaction starts.
    if (t < campusEntranceEnd) {
      c.restore();
      return;
    }
    c.translate(0, ((lead.dy - 142) + (partner.dy - 139)) / 2);
    switch (act) {
      case EventAct.homework:
        if (!end) {
          for (var i = 0; i < 2; i++) {
            final xx = px - 17 - i * 8;
            final yy = py + 5 + 4 * math.sin(t * 27 + i);
            box(c, xx, yy, 6, 4, 1, const Color(0xfffffbdf));
          }
        }
        textbook(c, Offset(px, py), t * 18, end);
      case EventAct.chat:
        final side = t < .33 ? x : fx;
        balloon(c, side, 74 + (end ? 0 : wave * 1.5), Icons.more_horiz_rounded,
            const Color(0xff637e89));
        if (id == 'profCoffee' || id == 'friendTea' || id == 'profLunch') {
          glyph(c, Icons.local_cafe_rounded, x + 11, 118, 16,
              const Color(0xff846547));
          glyph(c, Icons.local_cafe_rounded, fx - 10, 116, 16,
              const Color(0xff846547));
        }
      case EventAct.lab:
      case EventAct.repair:
        box(c, 124, 105, 45, 26, 3, _ink);
        box(c, 127, 108, 39, 19, 2, const Color(0xffbde1ce));
        box(c, 119, 131, 55, 3, 1, _ink);
        if (setting == CampusSetting.hackathon &&
            (id == 'hackTeam' || id == 'hackSprint')) {
          for (var row = 0; row < 3; row++) {
            box(c, 131, 111 + row * 5.0, 6 + (t * 25 + row * 4) % 25, 2, 1,
                const Color(0xff478270));
          }
        } else if (act == EventAct.repair) {
          glyph(c, end ? Icons.wifi_rounded : Icons.wifi_off_rounded, 147, 118,
              17, end ? const Color(0xff4a9872) : tone);
        } else {
          for (var i = 0; i < 4; i++) {
            final h = (4 + i * 3) * (t * 1.9 - i * .16).clamp(0.0, 1.0);
            box(c, 132 + i * 7, 126 - h, 4, h, 1, const Color(0xff4f9984));
          }
        }
      case EventAct.date:
        const hearts = 1;
        for (var i = 0; i < hearts; i++) {
          glyph(
              c,
              Icons.favorite_rounded,
              143 + i * 10.0,
              91 - i % 2 * 8.0 - math.sin(t * 11) * 2,
              12 + i * 2,
              const Color(0xffd77181));
        }
      case EventAct.talk:
        if (setting == CampusSetting.wuhanCherryLane) {
          final xx = x + 12;
          box(c, xx, 110 - wave, 13, 10, 1, const Color(0xffffeee2));
          box(c, xx + 1.5, 111 - wave, 10, 6, 0, const Color(0xffdfacbc));
          break;
        }
        if (setting == CampusSetting.gallery) {
          glyph(c, Icons.camera_alt, x + 10, 115, 18, const Color(0xff45465b));
          if (t > .47 && t < .54) {
            dot(c, x + 18, 110, 5, const Color(0xffffefb1));
          }
          break;
        }
        box(c, 126, 81, 49, 39, 2, const Color(0xff728778));
        box(c, 129, 84, 43, 32, 1, const Color(0xfffff9df));
        final width = (t / .7).clamp(0.0, 1.0);
        line(c, 135, 111, 135 + 28 * width, 111 - 16 * width,
            const Color(0xff4c927a), 2.4);
      case EventAct.game:
        if (setting == CampusSetting.clubroom) {
          oval(c, 149, 124, 82, 15, const Color(0xff6e9685));
          for (var i = 0; i < 4; i++) {
            box(c, 126 + i * 9.0, 118 - i % 2 * 2, 8, 5, 1,
                const Color(0xffffe7bb));
          }
          box(c, 163, 116 - wave.abs() * 5, 7, 7, 2, const Color(0xffca806c));
          dot(c, 166, 119 - wave.abs() * 5, 1, _ink);
          break;
        }
        box(c, 131, 111, 34, 17, 4, const Color(0xff746185));
        glyph(c, Icons.videogame_asset_rounded, 148, 119, 26,
            const Color(0xfff5e6cd));
        balloon(c, 150, 85, Icons.casino_rounded, const Color(0xffbd8948));
      case EventAct.meal:
        if (seated) {
          box(c, 95, 121, 110, 8, 3, const Color(0xff955e48));
          for (final leg in [102.0, 195.0]) {
            line(c, leg, 129, leg, 147, _ink, 3);
          }
        }
        if (setting == CampusSetting.pizzeria) {
          oval(c, 149, 119, 49, 10, const Color(0xffffe5bc));
          oval(c, 149, 117, 42, 9, const Color(0xffd89f56));
          for (var i = 0; i < 5; i++) {
            oval(c, 136 + i * 6, 116 + i % 2 * 2, 4, 2.5, tone);
          }
          final lift = (1 - math.cos(t * math.pi * 2)) * .5;
          final xx = 136 - 20 * lift, yy = 116 - 4 * lift;
          fill(
              c,
              Path()
                ..moveTo(xx - 5, yy - 2)
                ..quadraticBezierTo(xx, yy - 5, xx + 5, yy - 2)
                ..lineTo(xx + 1, yy + 4)
                ..close(),
              const Color(0xffe6b96e));
          dot(c, xx, yy, 1.1, tone);
        } else if (setting == CampusSetting.chicken) {
          oval(c, 149, 120, 49, 8, const Color(0xff7b6650));
          oval(c, 149, 118, 47, 8, const Color(0xfff5e5c2));
          for (final (xx, yy) in [
            (140.0, 114.0),
            (149.0, 112.0),
            (153.0, 116.0)
          ]) {
            line(c, xx + 2, yy, xx + 8, yy - 3, const Color(0xfff7e9cb), 2.1);
            dot(c, xx + 8, yy - 4, 1.5, const Color(0xfff7e9cb));
            oval(c, xx, yy, 12, 8, const Color(0xff986031));
            oval(c, xx - .6, yy - .8, 10, 7, const Color(0xffd79446));
            for (final dx in [-2.0, 1.5]) {
              dot(c, xx + dx, yy - 1, 1, const Color(0xffedb863));
            }
          }
          box(c, 165, 116, 8, 4, 1, const Color(0xffe8dabd));
          oval(c, 169, 116, 7, 2, tone);
        } else if (setting == CampusSetting.foodCart) {
          for (final (hand, dir) in [(x + 8, 1.0), (fx - 8, -1.0)]) {
            line(c, hand, 126, hand + dir * 8, 115, const Color(0xff886343),
                1.3);
            for (var j = 0; j < 3; j++) {
              oval(c, hand + dir * (4 + j * 1.6), 121 - j * 2.3, 4.5, 3.3,
                  const Color(0xffc38450));
            }
          }
        } else if (setting == CampusSetting.cafe) {
          for (final xx in [129.0, 164.0]) {
            box(c, xx, 109 + wave, 10, 14, 2, const Color(0xffdfb589));
            line(c, xx + 5, 110 + wave, xx + 7, 103 + wave, _ink, 1);
          }
        } else if (id == 'dragonBoat' || id == 'newYearTable') {
          for (var i = 0; i < 4; i++) {
            final xx = 125 + i * 13.0;
            if (id == 'dragonBoat') {
              fill(
                  c,
                  Path()
                    ..moveTo(xx, 121)
                    ..lineTo(xx + 6, 110 + wave)
                    ..lineTo(xx + 13, 121)
                    ..close(),
                  const Color(0xff6c9462));
            } else {
              oval(c, xx, 119 + wave, 11, 7, const Color(0xfffaeac1));
            }
          }
        } else {
          glyph(c, Icons.ramen_dining_rounded, 132, 116 + wave, 23,
              const Color(0xffcb8250));
          glyph(c, Icons.ramen_dining_rounded, 164, 116 - wave, 23,
              const Color(0xffb5704a));
        }
      case EventAct.music:
        for (var i = 0; i < 3; i++) {
          glyph(
              c,
              Icons.music_note_rounded,
              133 + i * 11.0,
              101 - i * 5.0 - 5 * math.sin(t * 16 + i),
              15,
              const Color(0xff86668b));
        }
      case EventAct.laundry:
        box(c, 133, 101, 32, 36, 3, const Color(0xff748f8f));
        box(c, 135, 103, 28, 31, 2, const Color(0xffdcf0e6));
        dot(c, 149, 119, 10, const Color(0xff7fa7ae));
        c.save();
        c.translate(149, 119);
        c.rotate(t * 12);
        oval(c, 1, 1, 12, 5, const Color(0xfff8dead));
        c.restore();
      case EventAct.readRiddle:
        // The clue is attached to the central lantern in the set itself.
        break;
      case EventAct.hunt:
        final found = id == 'halloween'
            ? Icons.flashlight_on
            : id == 'boardLost'
                ? Icons.skateboarding_rounded
                : Icons.vpn_key_rounded;
        glyph(c, found, 165, 127 - 12 * settle, 22, const Color(0xffd59d38));
      case EventAct.cat:
        glyph(c, Icons.pets_rounded, 178 - 32 * ease, 130 - wave * 2, 24,
            const Color(0xffaf7851));
      case EventAct.walk:
        if (setting == CampusSetting.garden) {
          glyph(c, Icons.water_drop, x + 13, 116 + math.sin(t * 12) * 5, 13,
              const Color(0xff639da9));
        } else if (id == 'mayDay' ||
            (id.startsWith('outing:') && id.endsWith(':2'))) {
          for (final xx in [x, fx]) {
            for (final wheel in [xx - 9, xx + 9]) {
              outline(
                  c,
                  Path()
                    ..addOval(
                        Rect.fromCircle(center: Offset(wheel, 140), radius: 6)),
                  _ink,
                  1.7);
              line(
                  c,
                  wheel - 4 * math.cos(t * 18),
                  140 - 4 * math.sin(t * 18),
                  wheel + 4 * math.cos(t * 18),
                  140 + 4 * math.sin(t * 18),
                  _ink,
                  1);
            }
            line(c, xx - 9, 140, xx - 2, 131, tone, 2);
            line(c, xx - 2, 131, xx + 9, 140, tone, 2);
            line(c, xx + 9, 140, xx + 6, 128, tone, 2);
          }
        } else if (setting == CampusSetting.gallery) {
          glyph(c, Icons.camera_alt, x + 7, 114, 16, const Color(0xff425867));
        } else if (setting == CampusSetting.wuhanCherryLane) {
          glyph(c, Icons.camera_alt_outlined, x + 12, 117, 12,
              const Color(0xff705763));
        } else if (setting == CampusSetting.xjtluCentral) {
          box(c, x + 7, 116, 15, 10, 1.5, const Color(0xff33415a));
          line(c, x + 12, 119, x + 12, 123, const Color(0xfff8da85), 1.6);
          line(c, x + 17, 119, x + 17, 123, const Color(0xfffaf4e6), 1.6);
        } else if (setting == CampusSetting.shanghai ||
            setting == CampusSetting.hangzhou) {
          glyph(c, Icons.camera_alt_outlined, x + 10, 116, 13,
              const Color(0xff514d5e));
        } else if (setting != CampusSetting.lake) {
          glyph(c, Icons.place_rounded, 167, 100 + wave * 2, 21,
              const Color(0xffc1794d));
        }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_EventPainter old) =>
      progress != old.progress ||
      entrance != old.entrance ||
      act != old.act ||
      setting != old.setting ||
      bond != old.bond ||
      professor != old.professor ||
      character != old.character ||
      companion != old.companion ||
      id != old.id;
}
