part of 'campus_event_scene.dart';

/// Stable, compact appearance for a campus NPC.
///
/// The six appearance choices are packed into [code] in the documented radix
/// order. Keeping the code stable makes an NPC look the same across scenes.
class CampusNpcStyle {
  const CampusNpcStyle(this.code, this.faculty);

  final int code;
  final bool faculty;

  bool get isWoman => code.isOdd;

  @override
  bool operator ==(Object other) =>
      other is CampusNpcStyle && other.code == code && other.faculty == faculty;

  @override
  int get hashCode => Object.hash(code, faculty);
}

int _castHash(String text) {
  var value = 17;
  for (final unit in text.codeUnits) {
    value = (value * 31 + unit) & 0x7fffffff;
  }
  return value;
}

CampusNpcStyle campusPersonStyle(CampusRun? run, String key) {
  final faculty = key.startsWith('professor:');
  final index = faculty
      ? run?.facultyAppearanceSlot(key.substring(10)) ?? -1
      : key.startsWith('peer:')
          ? campusPeers.keys.toList().indexOf(key.substring(5))
          : key.startsWith('contact-')
              ? CampusBond.values.indexWhere((b) => 'contact-${b.name}' == key)
              : -1;
  final slot = index < 0
      ? 1024 + _castHash(key) % 175000
      : (key.startsWith('contact-') ? 128 : 0) + index;
  // A permutation of the appearance pool keeps roster entries distinct and alternates gender.
  final seed = run?.seed ?? 306;
  return CampusNpcStyle(
      ((seed % 184320) * 8191 + (slot + (faculty ? 271 : 0)) * 19741) % 184320,
      faculty);
}

CampusNpcStyle campusSceneNpc(CampusRun? run, CampusTask task,
    {String? person}) {
  if (person != null) return campusPersonStyle(run, 'peer:$person');
  final parts = task.id.split(':');
  if (parts.length >= 3 &&
      {'peerInvite', 'peerMeal', 'peerStudy'}.contains(parts.first)) {
    return campusPersonStyle(run, 'peer:${parts[2]}');
  }
  final bond = task.contactBond;
  final visitor = task.id == 'profLunch' ||
      task.id == 'profCoffee' ||
      task.id.startsWith('facultyCustom:');
  final professor = visitor ||
      bond == CampusBond.mentor ||
      {
        'contact',
        'mentor',
        'visit',
        'guestLecture',
        'speakerQuestion',
        'labUpdate',
        'share',
        'conference'
      }.contains(task.id);
  if (professor) {
    String? name;
    if (run != null) {
      if (visitor) {
        name = run.visitingProfessor.$2;
      } else if (task.id == 'contact' &&
          run.mentorCourse == null &&
          run.courses.isNotEmpty) {
        name = run.instructor(run.courses.first).$2;
      } else {
        name = run.contact(CampusBond.mentor).$2;
      }
    }
    return campusPersonStyle(run, 'professor:${name ?? task.id}');
  }
  if (bond != null) return campusPersonStyle(run, 'contact-${bond.name}');
  return campusPersonStyle(run, 'extra:${task.id}:${run?.round ?? 0}');
}

extension _NpcDrawing on _CampusBrushes {
  void npcBody(Canvas c, CampusNpcStyle style, bool joyful, double stride,
      double gesture) {
    // The low bit selects gender; the remaining radices select shared styles.
    // Thus each hairstyle, palette, accessory, and outfit is available to both.
    var choices = style.code ~/ 2;
    final hairShape = choices % 8;
    choices ~/= 8;
    final hairTone = choices % 8;
    choices ~/= 8;
    final skinTone = choices % 6;
    choices ~/= 6;
    final outfitTone = choices % 10;
    choices ~/= 10;
    final accessory = choices % 4;
    choices ~/= 4;
    final outfit = choices % 6;

    const hairs = [
      Color(0xff332d32),
      Color(0xff49362f),
      Color(0xff76513d),
      Color(0xffb27a48),
      Color(0xffd1a45d),
      Color(0xff9b5960),
      Color(0xff574d6b),
      Color(0xffa8a6a0),
    ];
    const skins = [
      Color(0xffffdfc4),
      Color(0xffefc29f),
      Color(0xffdda17d),
      Color(0xffbd8060),
      Color(0xff925d49),
      Color(0xff684538),
    ];
    const clothes = [
      Color(0xff497c70),
      Color(0xff597a9c),
      Color(0xffb56e59),
      Color(0xff96789d),
      Color(0xffc18e4d),
      Color(0xff5b626b),
      Color(0xff738b55),
      Color(0xffbd7780),
      Color(0xff3e6975),
      Color(0xffd0b17b),
    ];
    final hair = hairs[hairTone];
    final skin = skins[skinTone];
    final shirt = clothes[outfitTone];
    final shadow = Color.lerp(skin, const Color(0xff704839), .22)!;
    final faculty = style.faculty;
    final woman = style.isWoman;
    final top = faculty ? -38.0 : -36.0;
    final shoulder = faculty ? 19.0 : 16.0;
    final bob = math.sin(stride * 2.4) * .45;
    c.save();
    c.translate(0, bob);

    // Broad, compact upper body. The runner owns legs and feet.
    final torso = Path()
      ..moveTo(-shoulder, -8)
      ..quadraticBezierTo(-shoulder + 1, -17, -9, -22)
      ..lineTo(-5, -24)
      ..lineTo(7, -24)
      ..lineTo(11, -22)
      ..quadraticBezierTo(shoulder - 1, -17, shoulder, -8)
      ..close();
    fill(c, torso, shirt);
    outline(c, torso, _ink, 1.2);

    if (faculty) {
      // Mature layered jacket and shirt, with clear lapels at sprite scale.
      fill(
          c,
          Path()
            ..moveTo(-9, -23)
            ..lineTo(-4, -25)
            ..lineTo(0, -19)
            ..lineTo(-2, -14)
            ..close(),
          const Color(0xffe9e0ca));
      fill(
          c,
          Path()
            ..moveTo(7, -23)
            ..lineTo(3, -25)
            ..lineTo(0, -19)
            ..lineTo(3, -14)
            ..close(),
          const Color(0xffe9e0ca));
      line(c, -8, -21, -4, -12, Color.lerp(shirt, _ink, .3)!, 1.2);
      line(c, 7, -21, 4, -12, Color.lerp(shirt, _ink, .3)!, 1.2);
      switch (outfit) {
        case 0:
        case 1:
          line(c, 0, -20, 0, -10, const Color(0xff65505a), 2);
        case 2:
        case 3:
          for (final y in [-16.0, -13.0, -10.0])
            line(c, -8, y, -4, y + 1, Color.lerp(shirt, _ink, .45)!, 1.1);
        default:
          box(c, 4, -16, 5, 3, 1, const Color(0xfff3e6c9));
      }
      // A few gray temple strands are optional and never define age alone.
      if (hairTone == 7 || hairTone == 6) {
        line(c, -10, -39, -9, -34, const Color(0xffd0cec6), 1.5);
      }
    } else {
      switch (outfit) {
        case 0: // hoodie
          outline(
              c,
              Path()
                ..moveTo(-7, -22)
                ..quadraticBezierTo(0, -29, 7, -22),
              Color.lerp(shirt, const Color(0xffffffff), .3)!,
              2.2);
          box(c, -3, -15, 7, 4, 1.5, Color.lerp(shirt, _ink, .12)!);
          break;
        case 1: // sporty zip jacket
          line(c, 0, -22, 0, -9, const Color(0xffeee7d4), 1.1);
          line(c, -7, -18, -4, -14, const Color(0xffeee7d4), 1.1);
          break;
        case 2: // cardigan over a tee
          box(c, -3, -23, 7, 14, 1, const Color(0xffeee7d4));
          line(c, -4, -22, -4, -9, Color.lerp(shirt, _ink, .22)!, 1.3);
          line(c, 4, -22, 4, -9, Color.lerp(shirt, _ink, .22)!, 1.3);
          dot(c, -4, -16, .7, const Color(0xfff2d486));
          dot(c, -4, -12, .7, const Color(0xfff2d486));
          break;
        case 3: // crew neck
          outline(
              c,
              Path()
                ..addOval(Rect.fromCenter(
                    center: const Offset(0, -23), width: 9, height: 4)),
              const Color(0xffefe5d0),
              1.2);
          break;
        case 4: // varsity jacket
          line(c, -9, -19, -6, -18, const Color(0xffefe5d0), 1.4);
          line(c, 7, -19, 9, -18, const Color(0xffefe5d0), 1.4);
          line(c, 0, -21, 0, -9, const Color(0xffefe5d0), 1);
          break;
        default: // collared shirt
          fill(
              c,
              Path()
                ..moveTo(-5, -24)
                ..lineTo(0, -19)
                ..lineTo(-2, -17)
                ..lineTo(-7, -22)
                ..close(),
              const Color(0xfff2e8d2));
          fill(
              c,
              Path()
                ..moveTo(5, -24)
                ..lineTo(0, -19)
                ..lineTo(2, -17)
                ..lineTo(7, -22)
                ..close(),
              const Color(0xfff2e8d2));
      }
    }

    // Near arm swings naturally; hand stays close to the torso.
    final handY = -17 + math.sin(stride * 3.0) * 1.2 - gesture.clamp(0, 2.5);
    line(c, shoulder - 2, -18, 9.5, handY, shadow, 4.2);
    line(c, shoulder - 2, -18, 9.5, handY, skin, 3.2);
    oval(c, 10.5, handY, 4.1, 4.4, skin);
    // Neck and face profile point right. Faculty have a longer jaw and nose.
    box(c, -2, -28, 6, 7, 2, skin);
    final cheek = woman ? 1.5 : 0.0;
    final jaw = faculty ? 17.0 : (woman ? 15.5 : 17.0);
    final face = Path()
      ..moveTo(-8, top + 4)
      ..quadraticBezierTo(-7, top - 5, 1, top - 5)
      ..quadraticBezierTo(9, top - 4, 10, top + 3)
      ..lineTo(13, top + 7)
      ..lineTo(10, top + 9)
      ..quadraticBezierTo(9, top + 15 + cheek, 2, top + jaw)
      ..quadraticBezierTo(-5, top + 15 + cheek, -8, top + 10)
      ..close();
    fill(c, face, skin);
    outline(c, face, Color.lerp(_ink, skin, .45)!, .8);
    dot(c, 9.6, top + 5.4, .8, shadow); // small nose
    // Subtle brow and cheek differences distinguish gender without tying it
    // to hair length, color, or accessories. Faculty keep the mature profile.
    line(c, 1.2, top + .5, woman ? 5.6 : 5.1, top + (woman ? .2 : -.4),
        Color.lerp(_ink, hair, .25)!, faculty ? 1.1 : 1.0);
    if (woman && !faculty) {
      outline(
          c,
          Path()
            ..moveTo(5, top + 9)
            ..quadraticBezierTo(6.5, top + 10, 8, top + 9),
          Color.lerp(shadow, skin, .35)!,
          .7);
    }
    if (joyful) {
      outline(
          c,
          Path()
            ..moveTo(3, top + 11)
            ..quadraticBezierTo(5.5, top + 14, 8, top + 10.5),
          _ink,
          1.1);
      outline(
          c,
          Path()
            ..moveTo(1, top + 3)
            ..quadraticBezierTo(3, top + 1.3, 5, top + 3),
          _ink,
          1.1);
    } else {
      outline(
          c,
          Path()
            ..moveTo(3, top + 12)
            ..quadraticBezierTo(5.5, top + 12.3, 7.5, top + 11.5),
          _ink,
          .9);
    }
    if (faculty) {
      // Preserve the mature temple, jaw and side-profile line for all faculty.
      outline(
          c,
          Path()
            ..moveTo(7, top + 8)
            ..quadraticBezierTo(8.5, top + 10, 7, top + 11.5),
          shadow,
          .65);
    }

    // Eight deliberately distinct silhouettes: crop, bob, swept, curls,
    // bun, undercut, long waves and tied-back hair.
    c.save();
    // Keep the forehead and eyes clear while preserving long hair at the sides.
    c.clipPath(Path()
      ..moveTo(-22, top - 18)
      ..lineTo(20, top - 18)
      ..lineTo(20, top - 2)
      ..quadraticBezierTo(10, top - 2, 6, top)
      ..quadraticBezierTo(0, top + 1, -5, top - 1)
      ..quadraticBezierTo(-9, top + 2, -8, top + 20)
      ..lineTo(-22, top + 20)
      ..close());
    oval(c, -1, top - 1, 22, 15, hair);
    switch (hairShape) {
      case 0: // cropped side part
        fill(
            c,
            Path()
              ..moveTo(-11, top + 4)
              ..quadraticBezierTo(-12, top - 8, -1, top - 9)
              ..quadraticBezierTo(9, top - 10, 11, top - 3)
              ..quadraticBezierTo(3, top - 7, -2, top - 2)
              ..lineTo(-7, top + 1)
              ..lineTo(-9, top + 6)
              ..close(),
            hair);
        line(c, -3, top - 6, 3, top - 7,
            Color.lerp(hair, const Color(0xffffffff), .2)!, .8);
        break;
      case 1: // rounded bob with blunt fringe
        oval(c, -2, top - 2, 23, 17, hair);
        box(c, -12, top + 1, 4, 9, 1.8, hair);
        box(c, 7, top + 1, 4, 8, 1.8, hair);
        box(c, -8, top - 3, 17, 3, 1.3, hair);
        break;
      case 2: // swept fringe
        fill(
            c,
            Path()
              ..moveTo(-12, top + 5)
              ..quadraticBezierTo(-15, top - 9, -2, top - 10)
              ..quadraticBezierTo(10, top - 9, 11, top - 2)
              ..quadraticBezierTo(2, top - 7, -1, top + 2)
              ..quadraticBezierTo(-6, top - 1, -9, top + 7)
              ..close(),
            hair);
        break;
      case 3: // textured curls
        for (final p in const [
          Offset(-9, -5),
          Offset(-3, -9),
          Offset(4, -8),
          Offset(9, -4)
        ]) {
          dot(c, p.dx, top + p.dy, 4.1, hair);
        }
        dot(c, -10, top - 1, 3, hair);
        break;
      case 4: // bun and face-framing locks
        dot(c, -2, top - 10, 5.2, hair);
        box(c, -11, top - 2, 4, 9, 2, hair);
        box(c, 7, top - 1, 4, 8, 2, hair);
        break;
      case 5: // close undercut with top quiff
        box(c, -10, top - 1, 3, 9, 1.5, Color.lerp(hair, skin, .13)!);
        fill(
            c,
            Path()
              ..moveTo(-10, top - 3)
              ..quadraticBezierTo(-6, top - 11, 2, top - 9)
              ..quadraticBezierTo(9, top - 8, 11, top - 2)
              ..lineTo(3, top - 5)
              ..lineTo(-2, top - 1)
              ..close(),
            hair);
        break;
      case 6: // long loose waves
        oval(c, -2, top - 1, 24, 17, hair);
        for (final x in [-11.0, 8.0]) {
          outline(
              c,
              Path()
                ..moveTo(x, top - 1)
                ..quadraticBezierTo(x - 2, top + 5, x + 1, top + 10)
                ..quadraticBezierTo(x - 2, top + 14, x + 1, top + 17),
              hair,
              3.2);
        }
        break;
      default: // tied back ponytail
        dot(c, -13, top - 1, 4.2, hair);
        line(c, -12, top - 1, -14, top + 8, hair, 3.1);
        fill(
            c,
            Path()
              ..moveTo(-11, top + 3)
              ..quadraticBezierTo(-15, top - 9, -3, top - 10)
              ..quadraticBezierTo(8, top - 10, 11, top - 3)
              ..quadraticBezierTo(3, top - 5, -2, top - 1)
              ..lineTo(-8, top + 4)
              ..close(),
            hair);
    }

    c.restore();
    if (faculty && (hairTone % 3 == 1 || outfit == 2)) {
      line(c, -7, top, -6.4, top + 5,
          Color.lerp(hair, const Color(0xffe2dfd6), .65)!, 1.7);
    }
    if (!joyful) {
      oval(c, 1, top + 4.9, 2.0, 2.6, _ink);
      oval(c, 7, top + 4.7, 1.6, 2.3, _ink);
    }
    // Four accessory states: none, glasses, hair clip, or a small earring.
    switch (accessory) {
      case 1:
        outline(
            c,
            Path()
              ..addOval(Rect.fromCenter(
                  center: Offset(3, top + 3), width: 5, height: 4))
              ..moveTo(5.5, top + 3)
              ..lineTo(8, top + 3),
            const Color(0xff39474a),
            .85);
        break;
      case 2:
        line(c, -8, top - 4, -3, top - 5, const Color(0xffefc36c), 1.7);
        dot(c, -3, top - 5, 1.1, const Color(0xfff4d88b));
        break;
      case 3:
        dot(c, 10, top + 12, 1.2, const Color(0xffe7c16e));
        break;
    }
    c.restore();
  }
}
