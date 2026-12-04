part of 'campus_event_scene.dart';

extension _DiningArt on _EventPainter {
  void _drawCampusDish(Canvas c, String dish, double t, double x, double fx) {
    final bob = math.sin(t * math.pi * 8) * .7;
    final pulse = math.sin(t * math.pi * 6);
    // Each motion stays close to the hand resting just above the tabletop.
    final handY = 126 - bob;
    if (dish == 'chicken') {
      // Sauce dish sits by the nearer diner; fingers make a small dipping tap.
      oval(c, x + 19, 122, 9, 3, const Color(0xfff1dfbd));
      oval(c, x + 19, 121.5, 6.5, 1.8, const Color(0xffb84935));
      oval(c, 154, 122, 40, 7, const Color(0xff855b42));
      oval(c, 154, 120, 38, 6, const Color(0xfff1dfbd));
      void drumstick(double cx, double cy, double angle) {
        c.save();
        c.translate(cx, cy);
        c.rotate(angle);
        // The tapered end meets the short bone; the wide end is a single round lobe.
        line(c, -4, 2, -8, 4, const Color(0xffffe5b4), 2.3);
        dot(c, -8.5, 3.5, 1.5, const Color(0xffffe5b4));
        dot(c, -8, 5, 1.3, const Color(0xffffe5b4));
        final leg = Path()
          ..moveTo(-5, 2)
          ..quadraticBezierTo(-1, -.3, 1, -3.5)
          ..cubicTo(5, -9, 12, -5.5, 11, -.6)
          ..cubicTo(10, 4, 6, 5, 2, 4)
          ..close();
        fill(c, leg, const Color(0xffd99539));
        outline(c, leg, const Color(0xff98572e), 1);
        line(c, 4, -3, 6, -3.9, const Color(0xfff5c470), 1.2);
        c.restore();
      }

      drumstick(146, 116, -.32);
      drumstick(161, 117, .3);
      final dip = (1 - math.cos(t * math.pi * 4)) * .5;
      final wrist = Offset(x + 9 + dip * 2, 124 - dip);
      line(c, x + 7, 127, wrist.dx, wrist.dy, const Color(0xffe8b691), 2.6);
      drumstick(wrist.dx + 6, wrist.dy - 4 + dip, -.3 + dip * .55);
      return;
    }

    switch (dish) {
      case 'salad':
        oval(c, 150, 121, 27, 4, const Color(0xfff4ead2));
        oval(c, 150, 120, 23, 3.2, const Color(0xff83a95f));
        for (final p in const [
          Offset(143, 119),
          Offset(151, 119),
          Offset(158, 120)
        ]) {
          oval(c, p.dx, p.dy, 7, 2.6, const Color(0xffa8c875));
        }
        dot(c, 148, 119.5, 1.2, const Color(0xffd9684c));
        dot(c, 155, 120, 1.1, const Color(0xffffd36d));
        line(c, x + 7, handY, x + 9 + pulse * 2, 120, const Color(0xffc8ad7c),
            1.2);
        line(c, x + 9 + pulse * 2, 120, x + 10 + pulse * 2, 117,
            const Color(0xffc8ad7c), 1.2);
        break;
      case 'noodles':
        oval(c, 150, 122, 26, 3, const Color(0xffc5d5d1));
        oval(c, 150, 120, 23, 5, const Color(0xfff4e6c8));
        for (var i = 0; i < 4; i++) {
          outline(
              c,
              Path()
                ..moveTo(141 + i * 5.0, 120)
                ..quadraticBezierTo(143 + i * 5.0, 115, 146 + i * 5.0, 120),
              const Color(0xffd6a74e),
              1.2);
        }
        line(c, x + 8, handY, x + 10 + pulse * 2, 119, const Color(0xffb88d55),
            1.1);
        line(c, x + 10 + pulse * 2, 119, x + 9 + pulse * 2, 116,
            const Color(0xffb88d55), 1.1);
        line(c, x + 12 + pulse * 2, 119, x + 11 + pulse * 2, 116,
            const Color(0xffb88d55), 1.1);
        break;
      case 'sandwich':
        final tri = Path()
          ..moveTo(138, 122)
          ..lineTo(150, 116 + bob)
          ..lineTo(162, 122)
          ..close();
        fill(c, tri, const Color(0xffe9bf79));
        outline(c, tri, const Color(0xffa96f42), 1.2);
        line(c, 141, 120, 159, 120, const Color(0xff6b9355), 1.4);
        line(c, 143, 121, 157, 121, const Color(0xffc94f41), 1.1);
        line(c, x + 8, handY, x + 10 + pulse * 2, 119, const Color(0xffd7aa85),
            2);
        break;
      case 'steak':
        oval(c, 150, 121, 29, 4, const Color(0xfff0e5d0));
        oval(c, 150, 119.5, 17, 5, const Color(0xff865039));
        line(c, 144, 119, 156, 120, const Color(0xffd7a06d), 1.1);
        line(c, x + 7, handY, x + 9 + pulse * 2, 119, const Color(0xffa7a7a0),
            1.3);
        line(c, x + 9 + pulse * 2, 119, x + 8 + pulse * 2, 116,
            const Color(0xffa7a7a0), 1.3);
        line(c, 159, 118, 164, 122, const Color(0xffbfc2bb), 1.5);
        line(c, 161, 117, 166, 121, const Color(0xffbfc2bb), 1.5);
        break;
      case 'pasta':
        oval(c, 150, 122, 27, 3, const Color(0xffc5d5d1));
        oval(c, 150, 120, 24, 5, const Color(0xffffe9bd));
        for (var i = 0; i < 4; i++) {
          outline(
              c,
              Path()
                ..moveTo(140 + i * 5.0, 120)
                ..cubicTo(139 + i * 5.0, 115, 151, 117, 145 + i * 4.0, 120),
              const Color(0xffd49c42),
              1.2);
        }
        oval(c, 151, 118, 8, 3, const Color(0xffbd4937));
        dot(c, 149, 117.5, .8, const Color(0xffffd16c));
        line(c, x + 8, handY, x + 10 + pulse * 2, 119, const Color(0xffbfc2bb),
            1.2);
        line(c, x + 10 + pulse * 2, 119, x + 11 + pulse * 2, 116,
            const Color(0xffbfc2bb), 1.2);
        break;
      default:
        // Unrecognized values retain a simple plated meal.
        oval(c, 150, 121, 26, 4, const Color(0xfff2e6ca));
        oval(c, 150, 119, 14, 4, const Color(0xffcf9851));
    }
    // A tiny wrist/fingertip gesture near the character; never spans the table.
    line(
        c, fx - 8, handY, fx - 10 - pulse * 2, 122, const Color(0xffd7aa85), 2);
    dot(c, fx - 10 - pulse * 2, 122, 1.4, const Color(0xffd7aa85));
  }
}
