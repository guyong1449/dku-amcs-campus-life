part of 'campus_event_scene.dart';

extension _DiningArt on _EventPainter {
  void _drawCampusDish(Canvas c, String dish, double t, double x, double fx) {
    final bob = math.sin(t * math.pi * 8) * .7;
    final pulse = math.sin(t * math.pi * 6);
    // Shared narrow cafe table; its top is the food contact plane.
    box(c, 117, 116, 66, 12, 2, const Color(0xffa06f48));
    box(c, 119, 116, 62, 3, 1, const Color(0xffd9aa6f));
    line(c, 121, 127, 120, 144, const Color(0xff80583d), 2.5);
    line(c, 179, 127, 180, 144, const Color(0xff80583d), 2.5);

    // Small, high window/display on the back wall identifies the venue.
    box(c, 126, 80, 48, 23, 2, const Color(0xffb28a62));
    box(c, 129, 83, 42, 17, 1, const Color(0xffb8d9d6));
    line(c, 150, 83, 150, 100, const Color(0xfff5e7c8), 1.5);
    final displayColor = switch (dish) {
      'chicken' => const Color(0xffd9903b),
      'salad' => const Color(0xff6e9b5b),
      'noodles' || 'pasta' => const Color(0xffc98d42),
      'sandwich' => const Color(0xffbd8050),
      _ => const Color(0xff895c4b),
    };
    oval(c, 139, 94, 15, 5, displayColor);
    oval(c, 160, 94, 13, 5, const Color(0xffe4bd70));

    // Each motion stays close to the hand resting just above the tabletop.
    final handY = 126 - bob;
    if (dish == 'chicken') {
      // Sauce dish sits by the nearer diner; fingers make a small dipping tap.
      oval(c, x + 19, 122, 9, 3, const Color(0xfff1dfbd));
      oval(c, x + 19, 121.5, 6.5, 1.8, const Color(0xffb84935));
      for (var i = 0; i < 3; i++) {
        final cx = 143.0 + i * 7;
        final cy = 120.5 + (i == 1 ? -1 : 1);
        final leg = Path()
          ..moveTo(cx - 5, cy + 1)
          ..quadraticBezierTo(cx - 4, cy - 5, cx + 1, cy - 5)
          ..quadraticBezierTo(cx + 5, cy - 4, cx + 4, cy)
          ..quadraticBezierTo(cx + 3, cy + 3, cx - 1, cy + 3)
          ..lineTo(cx - 5, cy + 1)
          ..close();
        fill(c, leg, const Color(0xffd99439));
        outline(c, leg, const Color(0xffa85d2d), .8);
        line(c, cx - 4, cy + 1, cx - 6, cy + 3, const Color(0xfff0dcb4), 1.6);
        line(c, cx - 6, cy + 3, cx - 7, cy + 2, const Color(0xfff0dcb4), 1.1);
        line(c, cx - 6, cy + 3, cx - 5.5, cy + 4.5, const Color(0xfff0dcb4), 1.1);
      }
      line(c, x + 7, handY, x + 9 + pulse * 2, 123, const Color(0xffd7aa85), 2.1);
      dot(c, x + 9 + pulse * 2, 123, 1.4, const Color(0xffd7aa85));
      return;
    }

    switch (dish) {
      case 'salad':
        oval(c, 150, 121, 27, 4, const Color(0xfff4ead2));
        oval(c, 150, 120, 23, 3.2, const Color(0xff83a95f));
        for (final p in [Offset(143, 119), Offset(151, 119), Offset(158, 120)]) {
          oval(c, p.dx, p.dy, 7, 2.6, const Color(0xffa8c875));
        }
        dot(c, 148, 119.5, 1.2, const Color(0xffd9684c));
        dot(c, 155, 120, 1.1, const Color(0xffffd36d));
        line(c, x + 7, handY, x + 9 + pulse * 2, 120, const Color(0xffc8ad7c), 1.2);
        line(c, x + 9 + pulse * 2, 120, x + 10 + pulse * 2, 117, const Color(0xffc8ad7c), 1.2);
        break;
      case 'noodles':
        oval(c, 150, 122, 26, 3, const Color(0xffc5d5d1));
        oval(c, 150, 120, 23, 5, const Color(0xfff4e6c8));
        for (var i = 0; i < 4; i++) {
          outline(c, Path()..moveTo(141 + i * 5.0, 120)..quadraticBezierTo(143 + i * 5.0, 115, 146 + i * 5.0, 120), const Color(0xffd6a74e), 1.2);
        }
        line(c, x + 8, handY, x + 10 + pulse * 2, 119, const Color(0xffb88d55), 1.1);
        line(c, x + 10 + pulse * 2, 119, x + 9 + pulse * 2, 116, const Color(0xffb88d55), 1.1);
        line(c, x + 12 + pulse * 2, 119, x + 11 + pulse * 2, 116, const Color(0xffb88d55), 1.1);
        break;
      case 'sandwich':
        final tri = Path()..moveTo(138, 122)..lineTo(150, 116 + bob)..lineTo(162, 122)..close();
        fill(c, tri, const Color(0xffe9bf79));
        outline(c, tri, const Color(0xffa96f42), 1.2);
        line(c, 141, 120, 159, 120, const Color(0xff6b9355), 1.4);
        line(c, 143, 121, 157, 121, const Color(0xffc94f41), 1.1);
        line(c, x + 8, handY, x + 10 + pulse * 2, 119, const Color(0xffd7aa85), 2);
        break;
      case 'steak':
        oval(c, 150, 121, 29, 4, const Color(0xfff0e5d0));
        oval(c, 150, 119.5, 17, 5, const Color(0xff865039));
        line(c, 144, 119, 156, 120, const Color(0xffd7a06d), 1.1);
        line(c, x + 7, handY, x + 9 + pulse * 2, 119, const Color(0xffa7a7a0), 1.3);
        line(c, x + 9 + pulse * 2, 119, x + 8 + pulse * 2, 116, const Color(0xffa7a7a0), 1.3);
        line(c, 159, 118, 164, 122, const Color(0xffbfc2bb), 1.5);
        line(c, 161, 117, 166, 121, const Color(0xffbfc2bb), 1.5);
        break;
      case 'pasta':
        oval(c, 150, 122, 27, 3, const Color(0xffc5d5d1));
        oval(c, 150, 120, 24, 5, const Color(0xffffe9bd));
        for (var i = 0; i < 4; i++) {
          outline(c, Path()..moveTo(140 + i * 5.0, 120)..cubicTo(139 + i * 5.0, 115, 151, 117, 145 + i * 4.0, 120), const Color(0xffd49c42), 1.2);
        }
        oval(c, 151, 118, 8, 3, const Color(0xffbd4937));
        dot(c, 149, 117.5, .8, const Color(0xffffd16c));
        line(c, x + 8, handY, x + 10 + pulse * 2, 119, const Color(0xffbfc2bb), 1.2);
        line(c, x + 10 + pulse * 2, 119, x + 11 + pulse * 2, 116, const Color(0xffbfc2bb), 1.2);
        break;
      default:
        // Unrecognized values retain a simple plated meal.
        oval(c, 150, 121, 26, 4, const Color(0xfff2e6ca));
        oval(c, 150, 119, 14, 4, const Color(0xffcf9851));
    }
    // A tiny wrist/fingertip gesture near the character; never spans the table.
    line(c, fx - 8, handY, fx - 10 - pulse * 2, 122, const Color(0xffd7aa85), 2);
    dot(c, fx - 10 - pulse * 2, 122, 1.4, const Color(0xffd7aa85));
  }
}
