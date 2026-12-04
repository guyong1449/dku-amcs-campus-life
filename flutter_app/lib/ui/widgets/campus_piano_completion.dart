part of 'campus_event_scene.dart';

extension _PianoRoom on _EventPainter {
  void _pianoRoom(Canvas c, double t) {
    c.save();
    c.clipRect(const Rect.fromLTRB(0, 34, 300, 162));

    // Warm, quiet practice room with a sunlit window and soft tree shadows.
    box(c, 0, 34, 300, 128, 0, const Color(0xffead7bd));
    box(c, 0, 118, 300, 44, 0, const Color(0xffb78661));
    for (var i = 0; i < 8; i++) {
      line(c, i * 43.0, 120, i * 43.0 + 10, 162, const Color(0xffd3a47c), 1);
    }
    box(c, 22, 45, 70, 49, 2, const Color(0xff8c6549));
    box(c, 26, 49, 62, 41, 1, const Color(0xffc7e2dc));
    box(c, 55, 49, 3, 41, 0, const Color(0xfff6e9d1));
    box(c, 26, 68, 62, 3, 0, const Color(0xfff6e9d1));
    // Sunbeams and leafy silhouettes across the wall.
    fill(
        c,
        Path()
          ..moveTo(28, 50)
          ..lineTo(87, 50)
          ..lineTo(113, 117)
          ..lineTo(62, 117)
          ..close(),
        const Color(0x33fff0c5));
    for (final p in const [
      Offset(35, 59),
      Offset(47, 55),
      Offset(74, 62),
      Offset(67, 75),
      Offset(40, 79),
      Offset(81, 53)
    ]) {
      oval(c, p.dx, p.dy, 14, 6, const Color(0x47718d68));
    }

    // Tied-back fabric exposes the window and catches a little of the breeze.
    line(c, 16, 43, 98, 43, const Color(0xff756250), 2);
    for (final right in [false, true]) {
      c.save();
      if (right) {
        c.translate(114, 0);
        c.scale(-1, 1);
      }
      final sway = math.sin(t * 6) * 1.4;
      fill(
          c,
          Path()
            ..moveTo(19, 44)
            ..lineTo(43, 44)
            ..quadraticBezierTo(40, 55, 30, 68)
            ..quadraticBezierTo(31, 81, 35 + sway, 93)
            ..lineTo(19, 93)
            ..close(),
          const Color(0xff8aafa4));
      for (final xx in [22.0, 27.0, 32.0]) {
        outline(
            c,
            Path()
              ..moveTo(xx, 45)
              ..quadraticBezierTo(xx + 1, 57, 25, 68)
              ..quadraticBezierTo(xx - 2, 80, xx + sway, 92),
            const Color(0xff6b968b),
            .9);
      }
      line(c, 20, 68, 30, 69, const Color(0xffc8a667), 2);
      c.restore();
    }
    // Upright piano body, keyboard, music stand, and open score.
    box(c, 143, 66, 91, 55, 4, const Color(0xff523b32));
    box(c, 148, 72, 81, 43, 2, const Color(0xff76523e));
    box(c, 150, 104, 77, 12, 1, const Color(0xfff4e8cf));
    for (var i = 0; i < 14; i++) {
      final x = 151.0 + i * 5.35;
      line(c, x, 104, x, 116, const Color(0xff8d7968), .55);
      if (i % 7 != 2 && i % 7 != 6) {
        box(c, x - 1.3, 104, 2.6, 7, .5, const Color(0xff292b2c));
      }
    }
    // Music rest supports two open pages, with visible staff marks.
    fill(
        c,
        Path()
          ..moveTo(162, 69)
          ..lineTo(170, 51)
          ..lineTo(216, 51)
          ..lineTo(223, 69)
          ..close(),
        const Color(0xff4b3932));
    fill(
        c,
        Path()
          ..moveTo(169, 64)
          ..lineTo(174, 53)
          ..lineTo(194, 55)
          ..lineTo(193, 67)
          ..close(),
        const Color(0xfffff4dc));
    fill(
        c,
        Path()
          ..moveTo(195, 55)
          ..lineTo(214, 53)
          ..lineTo(219, 64)
          ..lineTo(195, 67)
          ..close(),
        const Color(0xfffff4dc));
    for (var i = 0; i < 3; i++) {
      line(c, 174, 57 + i * 3.0, 192, 59 + i * 3.0, const Color(0xffa8957e),
          .55);
      line(c, 197, 59 + i * 2.5, 214, 57 + i * 2.5, const Color(0xffa8957e),
          .55);
    }
    box(c, 148, 117, 5, 13, 1, const Color(0xff493a34));
    box(c, 222, 117, 5, 13, 1, const Color(0xff493a34));

    // Piano bench sits to the left, with clear room for the seated player.
    box(c, 124, 127, 31, 6, 2, const Color(0xff6b4938));
    box(c, 128, 133, 3, 11, 1, const Color(0xff493a34));
    box(c, 149, 133, 3, 11, 1, const Color(0xff493a34));
    c.restore();
  }
}

class _CompletionFlourish extends StatelessWidget {
  const _CompletionFlourish(
      {required this.setting,
      required this.act,
      required this.accent,
      required this.progress,
      required this.reduced});

  final CampusSetting setting;
  final EventAct act;
  final Color accent;
  final double progress;
  final bool reduced;

  @override
  Widget build(BuildContext context) {
    final travel =
        reduced ? 1.0 : Curves.easeOutCubic.transform(progress.clamp(0.0, 1.0));
    final icon = switch (setting) {
      CampusSetting.garden ||
      CampusSetting.wuhanCherryLane =>
        Icons.eco_rounded,
      CampusSetting.theatre ||
      CampusSetting.pianoRoom =>
        Icons.music_note_rounded,
      CampusSetting.kitchen ||
      CampusSetting.workshop ||
      CampusSetting.lanterns ||
      CampusSetting.dining ||
      CampusSetting.haunted =>
        Icons.celebration_rounded,
      CampusSetting.lab ||
      CampusSetting.hackathon =>
        Icons.lightbulb_outline_rounded,
      CampusSetting.lake || CampusSetting.pool => Icons.auto_awesome,
      _ when act == EventAct.music => Icons.music_note_rounded,
      _ => Icons.auto_awesome,
    };
    return IgnorePointer(
      child: Transform.translate(
        offset: reduced
            ? Offset.zero
            : Offset(14 * (1 - travel), 14 * (1 - travel) - 6 * travel),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
              left: 5,
              top: 7,
              child: Icon(icon,
                  key: const ValueKey('completion-star'),
                  size: 15,
                  color: accent)),
          Positioned(
              left: 24,
              top: 3,
              child: Icon(Icons.auto_awesome,
                  size: 8, color: Color.lerp(accent, Colors.white, .3))),
          Positioned(
              left: 17,
              top: 21,
              child: Icon(
                  icon == Icons.music_note_rounded
                      ? Icons.music_note_rounded
                      : Icons.grain_rounded,
                  size: 9,
                  color: Color.lerp(accent, Colors.white, .18))),
        ]),
      ),
    );
  }
}
