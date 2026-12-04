import 'campus_portrait.dart';
import '../../domain/models/campus_run.dart';
import '../../domain/engine/campus_expression.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../domain/engine/campus_catalog.dart';
import '../../domain/models/campus_appearance.dart';
import '../language.dart';
import '../../domain/models/campus_relationship.dart';

part 'campus_npc_style.dart';
part 'campus_event_sets.dart';
part 'campus_learning_spaces.dart';
part 'campus_teaching_rooms.dart';
part 'campus_event_interaction.dart';
part 'campus_scene_motion.dart';
part 'campus_landmarks.dart';
part 'campus_academic_actions.dart';
part 'campus_dining_art.dart';
part 'campus_social_actions.dart';
part 'campus_daily_actions.dart';
part 'campus_piano_completion.dart';
part 'campus_choreography.dart';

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
      final id when id.startsWith('dining:') => EventAct.meal,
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
      'readingCircle' ||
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
      'social' || 'online' || 'diceThesis' => EventAct.game,
      'arcadeSnake' ||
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
Duration campusEventDuration(int originalMilliseconds, {int occurrence = 1}) {
  final multiplier = switch (occurrence) {
    >= 6 => 3.0,
    5 => 2.0,
    >= 3 => 1.5,
    _ => 1.0,
  };
  return Duration(microseconds:
      (originalMilliseconds * 1000 / (_eventPlaybackRate * multiplier)).round());
}

class CampusEventScene extends StatelessWidget {
  const CampusEventScene(
      {super.key,
      required this.task,
      required this.title,
      required this.reward,
      required this.appearance,
      this.companion,
      this.motion,
      this.npc,
      this.interactive = false,
      this.occurrence = 1,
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
  final int occurrence;
  final CampusNpcStyle? npc;
  final bool reduced, interactive;
  final VoidCallback onEnd, onSkip;

  @override
  Widget build(BuildContext context) {
    return _EventPlayback(
        key: ValueKey((task.id, index)),
        occurrence: occurrence,
        steps: interactive
            ? campusInteractionSteps[task.id] ?? const []
            : const [],
        reduced: reduced,
        onEnd: onEnd,
        builder: (value, pending, clue, controls) {
          final finished = !pending && (reduced || value >= _resultStart);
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
                          child: Text(clue ?? title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xff25443d)))),
                      IconButton(
                          tooltip: context.choose('Skip animations', '跳过本次动画'),
                          onPressed: pending ? null : onSkip,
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
                              label:
                                  context.choose(task.title.$1, task.title.$2),
                              child: RepaintBoundary(
                                  child: _SceneDrawing(
                                      key: ValueKey((task.id, index)),
                                      npc: npc ?? campusSceneNpc(null, task),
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
                if (task.id.startsWith('classroom:') || campusWorkshopEditions.containsKey(task.id) || campusLocalOutings.containsKey(task.id))
                  Padding(padding: const EdgeInsets.fromLTRB(12, 7, 12, 9),
                      child: Text(context.choose(task.detail.$1, task.detail.$2),
                          style: const TextStyle(fontSize: 13, height: 1.35,
                              color: Color(0xff374d55)))),
                if (controls != null) controls,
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
    if (location == CampusSetting.catLane) {
      return Align(
          alignment: Alignment.topLeft,
          child: Padding(
              padding: const EdgeInsets.all(4),
              child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: const Color(0xfffaf3df),
                      borderRadius: BorderRadius.circular(7)),
                  child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      child: Text(reward,
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xff385849)))))));
    }
    final (icon, accent) = switch (location) {
      CampusSetting.pianoRoom => (Icons.piano_rounded, const Color(0xff916245)),
      CampusSetting.kitchen || CampusSetting.workshop => (
          Icons.celebration_rounded,
          const Color(0xffb26242)
        ),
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
      CampusSetting.tieredHall || CampusSetting.seminarRoom || CampusSetting.hybridForum ||
      CampusSetting.lecture => (Icons.slideshow_outlined, _campusBlue),
      CampusSetting.computerClass || CampusSetting.cubicles || CampusSetting.digitalHub =>
        (Icons.desktop_windows_outlined, _campusBlue),
      CampusSetting.mediaClass || CampusSetting.screeningRoom => (Icons.movie_outlined,_campusGreen),
      CampusSetting.library => (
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
              right: 88,
              bottom: 80,
              width: 48,
              height: 36,
              child: ExcludeSemantics(
                  child: _CompletionFlourish(
                      setting: location,
                      act: eventAct(task),
                      accent: accent,
                      progress: ((progress - _resultStart) / (1 - _resultStart))
                          .clamp(0.0, 1.0),
                      reduced: reduced))),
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
      required this.npc,
      required this.task,
      required this.character,
      this.companion,
      required this.progress});
  final CampusTask task;
  final CampusCharacter character;
  final CampusNpcStyle npc;
  final CampusCharacter? companion;
  final CampusEntrance? motion;
  final double progress;

  @override
  State<_SceneDrawing> createState() => _SceneDrawingState();
}

class _SceneDrawingState extends State<_SceneDrawing> {
  late final entrance = widget.motion ?? _nextCampusEntrance();

  @override
  Widget build(BuildContext context) {
    final bond = widget.task.id == 'contact'
        ? CampusBond.mentor
        : widget.task.contactBond;
    return CustomPaint(
        painter: _EventPainter(
            eventAct(widget.task),
            eventSetting(widget.task),
            widget.task.id,
            widget.task.sceneSource,
            widget.motion ?? entrance,
            widget.character,
            widget.companion,
            widget.progress,
            widget.npc,
            bond));
  }
}

class CampusContactAvatar extends StatelessWidget {
  const CampusContactAvatar(this.bond,
      {super.key, this.size = 66, this.character, this.npc});
  final CampusNpcStyle? npc;
  final CampusBond bond;
  final double size;
  final CampusCharacter? character;
  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _ContactPainter(bond, character, npc)),
      );
}

class _ContactPainter extends CustomPainter with _CampusBrushes {
  _ContactPainter(this.bond, this.character, this.npcStyle);
  @override
  final CampusNpcStyle? npcStyle;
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
      old.bond != bond ||
      old.character != character ||
      old.npcStyle != npcStyle;
}

mixin _CampusBrushes {
  CampusNpcStyle? get npcStyle => null;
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
      {CampusBond? bond,
      bool castFriend = false,
      bool seated = false,
      double gesture = 0}) {
    final style = friend ? npcStyle : null;
    final hair = style?.hair ??
        (friend && !castFriend
            ? switch (bond) {
                CampusBond.friendship => const Color(0xff805a43),
                CampusBond.romance => const Color(0xff965445),
                CampusBond.mentor => const Color(0xff646675),
                _ => const Color(0xff483953),
              }
            : switch (character) {
                CampusCharacter.blond => const Color(0xffefc161),
                CampusCharacter.bubblegum => const Color(0xffed9fa7),
                CampusCharacter.black ||
                CampusCharacter.tan =>
                  const Color(0xff393438),
                _ => const Color(0xff765343)
              });
    final skin = style?.skin ??
        (friend && !castFriend
            ? const Color(0xffdca37d)
            : switch (character.skinTone) {
                CampusSkinTone.light => const Color(0xffffd9b6),
                CampusSkinTone.tan => const Color(0xffd69e78),
                CampusSkinTone.deep => const Color(0xffaa7157)
              });
    final shirt = style?.shirt ??
        (friend
            ? switch (bond) {
                CampusBond.friendship => const Color(0xff7fa587),
                CampusBond.club => const Color(0xff9b89b1),
                CampusBond.romance => const Color(0xffdc937f),
                CampusBond.mentor => const Color(0xff506e87),
                _ => const Color(0xffe88057),
              }
            : const Color(0xff528b78));
    oval(c, at.dx, at.dy + 1, 37, 7, const Color(0x32776248));
    c.save();
    c.translate(at.dx, at.dy - stride.abs() * 1.7);
    c.scale(right ? 1.0 : -1.0, 1.0);
    final s = stride * 6;
    final legs = style?.trousers ?? _ink;
    if (seated) {
      for (final side in [-1.0, 1.0]) {
        final knee = 6 + side * 4;
        line(c, side * 3, -12, knee, -10, legs, 4);
        line(c, knee, -10, knee + 1, -2, legs, 3.5);
        box(c, knee - 1, -3, 7, 3.5, 1.5, const Color(0xfffaf4db));
      }
    } else {
      line(c, -4, -10, -6 - s, -3, legs, 4);
      line(c, 3, -10, 4 + s, -2, legs, 4);
      box(c, -9 - s, -4, 8, 4, 1.7, const Color(0xfffaf4db));
      box(c, 2 + s, -3, 8, 4, 1.7, const Color(0xfffaf4db));
    }
    // Same sprite rig for every person; the feet stay anchored in every pose.
    final senior = style?.faculty ?? false;
    c.scale(senior ? 1.08 : 1.0, senior ? 1.09 : 1.0);
    if (style == null || style.bag == 1) {
      box(
          c,
          -12,
          -23,
          9,
          14,
          3,
          style?.trim ??
              (friend ? const Color(0xff7194a0) : const Color(0xffba744b)));
    }
    if (style?.bag == 2) {
      // The free hand carries the bag. At a table it rests beside the chair.
      final top = seated ? -6.0 : -10.5 + stride;
      final bx = seated ? -15.0 : -11.0;
      outline(
          c,
          Path()
            ..moveTo(bx - 2.5, top)
            ..quadraticBezierTo(bx, top - 7, bx + 2.5, top),
          style!.trim,
          1.4);
      box(c, bx - 5, top, 10, 6.5, 1.6, style.trim);
      if (!seated) {
        dot(c, bx, top - 3, 1.8, skin);
      }
    }
    box(c, -8, -24, 16, 16, 4, _ink);
    box(c, -7, -24, 14, 14, 4, shirt);
    fill(
        c,
        Path()
          ..moveTo(-6, -24)
          ..lineTo(6, -24)
          ..lineTo(1, -18)
          ..close(),
        style?.collar ?? const Color(0xfff7df97));
    if (style != null) {
      if (style.skirt) {
        fill(
            c,
            Path()
              ..moveTo(-7, -14)
              ..lineTo(6, -14)
              ..lineTo(seated ? 12 : 9, -7)
              ..lineTo(-9, -7)
              ..close(),
            legs);
        line(c, -7, -8, seated ? 10 : 7, -8,
            Color.lerp(legs, Colors.white, .32)!, 1);
      }
      if (style.neckline == 1) {
        fill(
            c,
            Path()
              ..moveTo(0, -21)
              ..lineTo(3, -21)
              ..lineTo(2, -19)
              ..lineTo(4, -14)
              ..lineTo(2, -12)
              ..lineTo(0, -14)
              ..lineTo(1, -19)
              ..close(),
            style.trim);
      } else if (style.neckline == 2) {
        line(c, -6, -22, -2, -17, style.trim, 2);
        line(c, 6, -22, -2, -17, style.trim, 2);
        line(c, -2, -17, -4, -13, style.trim, 2.5);
      }
    }
    // Hands follow the torso, including when the sprite turns or takes a seat.
    final handLift = (-16 - stride * 1.6 - gesture).clamp(-23.0, -13.0);
    dot(c, joyful ? 9 : 7.8 + stride * .7, joyful ? -24 : handLift, 2.45, skin);
    if (style?.bag != 2) dot(c, -7.3, -16 + stride * .9, 2.0, skin);
    c.save();
    c.translate(0, -24);
    c.scale(senior ? .90 : (style?.isWoman == true ? .97 : 1.0),
        senior ? .96 : 1.0);
    c.translate(0, 24);
    if (style?.tiedHair ??
        (friend &&
            bond != CampusBond.friendship &&
            bond != CampusBond.mentor)) {
      dot(c, -12, -39, style == null ? 6.8 : 4.8 + style.hairShape * .55, hair);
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
    c.save();
    c.translate(0, -43);
    c.scale(1, style == null ? 1 : .82 + .045 * style.hairShape);
    c.translate(0, 43);
    fill(c, bangs, hair);
    c.restore();
    outline(
        c,
        Path()
          ..moveTo(-9, -42)
          ..quadraticBezierTo(-6, -46, 0, -46),
        const Color(0x66ffffff),
        1.1);
    if (style?.earrings == true) {
      dot(c, -9.8, -30, 1.55, _ink);
      dot(c, -9.8, -29.5, 1.20, const Color(0xffffda84));
    }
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
    if (style?.glasses ?? (bond == CampusBond.mentor)) {
      final glasses = Path()
        ..addOval(
            Rect.fromCenter(center: const Offset(0, -33), width: 7, height: 6))
        ..addOval(Rect.fromCenter(
            center: const Offset(8.5, -33), width: 7, height: 6))
        ..moveTo(3.5, -33)
        ..lineTo(5, -33);
      outline(c, glasses, _ink, 1);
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
    c.restore();
  }
}

class _EventPainter extends CustomPainter with _CampusBrushes {
  _EventPainter(this.act, this.setting, this.id, this.source, this.entrance,
      this.character, this.companion, this.progress, this.npcStyle, this.bond);
  @override
  final CampusNpcStyle npcStyle;
  final CampusBond? bond;
  final CampusCharacter? companion;
  final EventAct act;
  final CampusEntrance entrance;
  final CampusSetting setting;
  final String id;
  final String? source;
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
      dot(
          c,
          x + sign * (8 + stroke),
          y - 1.5 - stroke.abs(),
          2.3,
          friend
              ? npcStyle.skin
              : switch (character.skinTone) {
                  CampusSkinTone.light => const Color(0xffffd9b6),
                  CampusSkinTone.tan => const Color(0xffd69e78),
                  CampusSkinTone.deep => const Color(0xffaa7157),
                });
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
    if (setting == CampusSetting.badmintonHall && id.startsWith('classroom:')) {
      final beat = (math.sin(t * 12) + 1) / 2;
      for(final other in [false,true]){
        final x=other?205.0:95.0, side=other?-1.0:1.0;
        runner(c,Offset(x,141),other,!other,0,false,character,gesture:beat*3);
        line(c,x+side*8,123-beat*3,x+side*16,116-beat*3,_ink,1.3);
        outline(c,Path()..addOval(Rect.fromCenter(center:Offset(x+side*18,113-beat*3),width:8,height:12)),_campusBlue,1.2);
      }
      dot(c,111+beat*78,108-19*math.sin(beat*math.pi),1.6,const Color(0xfffff4db));
      c.restore();return;
    }
    if (id.startsWith('classroom:')) {
      final phase = (t / _resultStart).clamp(0.0, 1.0);
      final point = 3 + 3 * math.sin(phase * math.pi * 4);
      box(c, 76, 135, 23, 5, 2, const Color(0xff9a745e));
      for (final x in [78.0, 95.0]) {
        line(c, x, 140, x, 149, _ink, 2);
      }
      runner(c, const Offset(87, 145), false, true, 0, false, character,
          seated: true);
      runner(c, const Offset(220, 127), true, false, 0, false, character,
          gesture: point);
      if (setting == CampusSetting.teachingLab) {
        // The demonstration equipment sits on the instructor's bench.
        box(c,167,114,41,3,1,const Color(0xff5d756f));
        for(final x in [170.0,202.0]){line(c,x,117,x,132,_ink,1.8);}
        if(id.endsWith('BIOL110')){
          line(c,181,112,187,98,_ink,2.7);line(c,184,97,192,101,_ink,3.2);
          box(c,178,112,15,2,1,_ink);box(c,180,106,10,2,.5,_ink);
        } else {
          fill(c,Path()..moveTo(182,101)..lineTo(187,101)..lineTo(187,105)..lineTo(192,113)..lineTo(177,113)..lineTo(182,105)..close(),const Color(0xffc1d9db));
          box(c,180,110,9,2,1,Color.lerp(const Color(0xffc3d9da),const Color(0xffdf99ab),t)!);
        }
      }
      // A short slide clicker stays in the lecturer's hand.
      if(setting != CampusSetting.teachingLab) {box(c,208.5,110-point,4,2,1,const Color(0xff3f515e));}
      box(c, 98, 124, 38, 4, 1, const Color(0xffb58a66));
      for (final x in [101.0, 131.0]) {
        line(c, x, 128, x, 149, const Color(0xff856751), 2);
      }
      box(c, 104, 122, 17, 2, 0, const Color(0xfff8eed1));
      c.restore();
      return;
    }
    if (_drawEventActivity(c, t)) {
      c.restore();
      return;
    }
    // Unscripted walks and conversations use the scenery's walkable floor.
    final floor = campusFloorFor(setting);
    final walking = act == EventAct.walk;
    Offset footAt(double time, bool other) {
      final step = Curves.easeInOut.transform((time / .58).clamp(0.0, 1.0));
      final x = walking
          ? (other ? 112.0 : 147.0) + entrance.walkDirection * 36 * (step - .5)
          : (other ? 180.0 : 120.0);
      return entrance.footPosition(time,
          target: Offset(x, other ? 139 : 142),
          companion: other,
          floor: floor,
          seated: false);
    }

    for (final other in [true, false]) {
      final foot = footAt(t, other);
      final delta = foot - footAt(math.max(0.0, t - .012), other);
      final stride = end ? 0.0 : wave * (delta.distance / 1.4).clamp(0.0, 1.0);
      final right = delta.dx.abs() > .15
          ? delta.dx > 0
          : walking
              ? entrance.walkDirection > 0
              : !other;
      runner(c, foot, other, right, other ? -stride : stride, false,
          other ? companion ?? character : character,
          bond: other ? bond : null, castFriend: other && companion != null);
    }
    if (t >= campusEntranceEnd) {
      if (act == EventAct.date) {
        glyph(c, Icons.favorite_rounded, 148, 91 - wave, 13,
            const Color(0xffd77181));
      }
      if (act == EventAct.chat) {
        balloon(c, footAt(t, t > .47).dx, 76, Icons.more_horiz_rounded,
            const Color(0xff637e89));
      }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_EventPainter old) =>
      progress != old.progress ||
      entrance != old.entrance ||
      npcStyle != old.npcStyle ||
      source != old.source ||
      act != old.act ||
      setting != old.setting ||
      bond != old.bond ||
      character != old.character ||
      companion != old.companion ||
      id != old.id;
}
