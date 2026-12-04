part of 'campus_event_scene.dart';

// Keep furniture behind the action plane. The foreground is reserved for the
// choreography's chairs, actors and props, including the computer being used.
extension _CampusLearningSpaces on _EventPainter {
  void _drawCampusSpace(Canvas c, CampusSetting room) {
    const plaster = Color(0xffe7e7dc),
        timber = Color(0xffbb926e),
        edge = Color(0xff756659),
        glass = Color(0xffc1dadd),
        metal = Color(0xff667b7b),
        mint = Color(0xff83a299),
        linen = Color(0xffeee6d2),
        slate = Color(0xff43565a),
        carpet = Color(0xffbcc4b7),
        forest = Color(0xff729582),
        ochre = Color(0xffd3aa69),
        rose = Color(0xffbd8d84);
    void rect(double x, double y, double w, double h, Color col,
            [double rad = 0]) =>
        box(c, x, y, w, h, rad, col);
    void panel(
        double x, double y, double w, double h, Color frame, Color inside) {
      rect(x, y, w, h, frame, 1.2);
      rect(x + 2, y + 2, w - 4, h - 4, inside, .6);
    }

    void glazing(double x, double y, double w, double h, int bays) {
      rect(x, y, w, h, glass);
      for (var i = 0; i < bays; i++) {
        final gx = x + w * i / bays;
        oval(
            c, gx + w / bays * .52, y + h * .79, w / bays * .92, h * .30, mint);
        rect(gx, y, 2, h, plaster);
      }
      rect(x, y + h * .43, w, 1.4, plaster);
      rect(x, y + h - 3, w, 3, metal);
    }

    void desk(double x, double y, double w, [Color color = timber]) {
      rect(x, y, w, 3, color, 1);
      for (final foot in [x + 3, x + w - 5]) {
        rect(foot, y + 3, 2, 10, metal);
      }
    }

    void chair(double x, double y, [Color color = mint]) {
      rect(x, y, 10, 8, color, 2);
      rect(x - 1, y + 8, 12, 2, edge, 1);
      rect(x + 1, y + 10, 1.5, 4, metal);
      rect(x + 8, y + 10, 1.5, 4, metal);
    }

    void bookcase(double x, double y, double w, double h) {
      rect(x, y, w, h, timber);
      for (var j = 0; j < 3; j++) {
        final yy = y + 2 + j * (h - 3) / 3;
        rect(x + 2, yy, w - 4, (h - 6) / 3, edge);
        for (var i = 0; i < (w - 6) ~/ 4; i++) {
          final ht = (h - 6) / 3 - 2 - (i + j) % 3;
          rect(x + 3 + i * 4, yy + (h - 6) / 3 - ht, 2.7, ht,
              [linen, mint, rose, ochre][(i + j) % 4]);
        }
      }
    }

    void pendant(double x, double y, Color tone) {
      line(c, x, 34, x, y, metal, .9);
      fill(
          c,
          Path()
            ..moveTo(x - 7, y + 5)
            ..lineTo(x - 3, y)
            ..lineTo(x + 3, y)
            ..lineTo(x + 7, y + 5)
            ..close(),
          tone);
      rect(x - 4, y + 5, 8, 1.4, linen, 1);
    }

    void tree(double x, double y, double scale) {
      c.save();
      c.translate(x, y);
      c.scale(scale);
      line(c, 0, 0, 0, -27, edge, 3);
      line(c, 0, -17, -7, -25, edge, 1.6);
      oval(c, -3, -34, 26, 28, forest);
      oval(c, 4, -37, 18, 22, mint);
      c.restore();
    }

    void board(double x, double y, double w, double h) {
      panel(x, y, w, h, metal, linen);
      for (var i = 0; i < 3; i++) {
        rect(x + 6, y + 6 + i * 4, w * (.45 - i * .07), 1.2, metal);
      }
      for (var i = 0; i < 4; i++) {
        rect(x + w * .59 + i * w * .076, y + h - 6 - i * 2.0, 3, 3.0 + i * 2,
            mint);
      }
    }

    void plant(double x, double y) {
      rect(x - 4, y, 8, 6, rose, 1);
      line(c, x, y, x, y - 10, forest, 1);
      oval(c, x - 3, y - 7, 6, 4, forest);
      oval(c, x + 2, y - 10, 6, 4, mint);
    }

    void indoor([Color floor = carpet]) {
      rect(0, 34, 300, 78, plaster);
      rect(0, 108, 300, 54, floor);
      rect(0, 106, 300, 3, edge);
    }

    void outdoors() {
      rect(0, 34, 300, 77, glass);
      rect(0, 89, 300, 73, const Color(0xffb2c49d));
      rect(0, 109, 300, 53, const Color(0xffd8ceba));
      rect(0, 107, 300, 2, linen);
      for (final x in [32.0, 160.0, 276.0]) {
        line(c, x, 110, x - 16, 162, const Color(0xffc8bda9), .7);
      }
    }

    switch (room) {
      case CampusSetting.tieredHall:
        indoor(const Color(0xffbfa690));
        board(111, 42, 100, 30);
        for (var row = 0; row < 3; row++) {
          final y = 73.0 + row * 10;
          rect(0, y + 6, 300, 4, timber);
          for (var i = 0; i < 14; i++) {
            if (i == 6 || i == 7) continue;
            rect(i * 22.0 + 2, y - 4, 14, 9, const Color(0xff839995), 2);
            rect(i * 22.0, y + 3, 19, 2, edge);
          }
          rect(135 - row * 1.2, y + 5, 30 + row * 2.4, 2, linen);
        }
      case CampusSetting.seminarRoom:
        indoor();
        glazing(12, 42, 62, 45, 2);
        board(98, 46, 92, 34);
        for (final x in [47.0, 95.0, 145.0, 202.0]) {
          chair(x, 86, ochre);
        }
        desk(35, 96, 99);
        desk(143, 96, 83);
        panel(254, 44, 32, 61, edge, linen);
      case CampusSetting.facultyOffice:
        indoor();
        bookcase(13, 45, 64, 60);
        glazing(106, 42, 71, 46, 3);
        panel(202, 47, 21, 15, timber, linen);
        panel(230, 47, 18, 15, timber, linen);
        desk(186, 90, 83);
        chair(223, 78);
        plant(263, 84);
        for (var i = 0; i < 3; i++) {
          rect(190, 88 - i * 2.0, 21 - i * 2, 2, [mint, linen, rose][i]);
        }
      case CampusSetting.cubicles:
        indoor();
        glazing(24, 40, 252, 31, 7);
        for (var i = 0; i < 4; i++) {
          final x = 8.0 + i * 72;
          rect(x, 74, 69, 21, const Color(0xff9baeae), 1);
          rect(x, 73, 69, 2, metal);
          rect(x + 5, 78, 7, 6, linen);
          rect(x + 16, 78, 6, 5, ochre);
          desk(x + 2, 94, 61);
          rect(x + 61, 83, 5, 22, metal);
          chair(x + 17, 95, slate);
        }
      case CampusSetting.atrium:
        indoor(linen);
        glazing(30, 34, 238, 67, 9);
        for (final x in [16.0, 87.0, 206.0, 276.0]) {
          rect(x, 34, 5, 68, plaster);
        }
        for (final y in [52.0, 76.0]) {
          rect(0, y, 84, 5, timber);
          rect(210, y, 90, 5, timber);
          for (final x in [4.0, 26.0, 48.0, 70.0, 215.0, 240.0, 266.0, 292.0]) {
            rect(x, y - 9, 1.2, 9, metal);
          }
          line(c, 0, y - 9, 83, y - 9, metal, 1);
          line(c, 210, y - 9, 300, y - 9, metal, 1);
        }
        for (var i = 0; i < 6; i++) {
          rect(114 + i * 4, 95 - i * 4, 90 - i * 8, 4, timber);
        }
      case CampusSetting.readingWindows:
        indoor();
        glazing(0, 34, 300, 58, 10);
        for (final x in [14.0, 107.0, 200.0]) {
          desk(x, 93, 86, linen);
          chair(x + 10, 97);
          chair(x + 55, 97);
          pendant(x + 41, 52, ochre);
        }
      case CampusSetting.teamStudy:
        indoor();
        panel(9, 39, 282, 65, metal, const Color(0xffdfe9df));
        board(116, 48, 69, 23);
        oval(c, 116, 86, 88, 12, timber);
        for (final x in [77.0, 107.0, 142.0]) {
          chair(x, 88);
        }
        rect(176, 41, 3, 61, metal);
        rect(231, 41, 3, 61, metal);
        rect(187, 72, 2, 10, edge);
        for (final x in [12.0, 178.0, 234.0]) {
          rect(x, 79, 52, 3, const Color(0xffb7d3cf));
        }
      case CampusSetting.digitalHub:
        indoor();
        glazing(15, 35, 270, 48, 8);
        for (final x in [21.0, 88.0, 166.0, 231.0]) {
          desk(x - 6, 89, 61, linen);
          panel(x, 67, 35, 20, slate, metal);
          rect(x + 15, 86, 4, 3, metal);
          chair(x + 9, 96, slate);
        }
      case CampusSetting.printCorner:
        indoor();
        panel(179, 42, 99, 49, timber, linen);
        for (var i = 0; i < 3; i++) {
          rect(184 + i * 30, 46, 24, 38, [mint, rose, ochre][i]);
          rect(188 + i * 30, 52, 14, 2, linen);
        }
        rect(22, 72, 107, 28, metal, 4);
        rect(25, 68, 103, 8, slate, 2);
        rect(33, 77, 76, 4, edge);
        rect(41, 81, 62, 18, linen);
        rect(48, 84, 28, 4, mint);
        for (final x in [29.0, 116.0]) {
          rect(x, 99, 4, 7, slate);
        }
      case CampusSetting.mediaBooth:
        indoor();
        rect(30, 38, 245, 66, slate);
        for (var i = 0; i < 24; i++) {
          rect(34 + i * 10, 41, 4, 59, metal);
        }
        panel(133, 45, 89, 40, edge, const Color(0xffacc6cb));
        desk(46, 93, 205);
        rect(67, 78, 6, 13, slate, 3);
        line(c, 70, 90, 70, 94, linen, 1);
        chair(171, 92, ochre);
      case CampusSetting.coveredWalk:
        outdoors();
        glazing(0, 57, 92, 40, 4);
        for (var i = 0; i < 7; i++) {
          final x = i * 48.0;
          rect(x, 44, 3, 62, metal);
          line(c, x, 44, x + 24, 34, metal, 2);
        }
        rect(0, 41, 300, 4, slate);
        rect(0, 55, 300, 2, plaster);
        tree(264, 101, .65);
      case CampusSetting.catLane:
        outdoors();
        rect(0, 67, 300, 30, const Color(0xffd7cfbc));
        rect(0, 66, 300, 3, timber);
        for (final x in [17.0, 52.0, 97.0, 253.0, 288.0]) {
          tree(x, 106, .9 + (x % 3) * .12);
        }
        for (final x in [74.0, 164.0, 272.0]) {
          oval(c, x, 104, 28, 7, forest);
        }
        oval(c, 158, 146, 7, 2, ochre);
      case CampusSetting.treeAvenue:
        outdoors();
        for (var i = 0; i < 5; i++) {
          final d = i * 18.0;
          tree(7 + d, 104 - i * 4.0, 1.25 - i * .17);
          tree(293 - d, 104 - i * 4.0, 1.25 - i * .17);
        }
        fill(
            c,
            Path()
              ..moveTo(129, 87)
              ..lineTo(168, 87)
              ..lineTo(241, 111)
              ..lineTo(49, 111)
              ..close(),
            const Color(0xffd8ceba));
      case CampusSetting.roofGarden:
        outdoors();
        glazing(0, 73, 300, 18, 9);
        for (final x in [9.0, 84.0, 218.0]) {
          rect(x, 93, 58, 9, timber);
          for (var i = 0; i < 5; i++) {
            oval(c, x + 6 + i * 11, 91, 15, 9, forest);
          }
        }
        oval(c, 174, 87, 34, 5, mint);
        line(c, 174, 89, 174, 103, metal, 1.8);
        chair(149, 91);
        chair(188, 91);
      case CampusSetting.posterHall:
        indoor(linen);
        for (var i = 0; i < 5; i++) {
          final x = 9.0 + i * 58;
          panel(x, 45, 47, 47, timber, linen);
          rect(x + 5, 50, 37, 5, [mint, ochre, rose][i % 3]);
          for (var k = 0; k < 4; k++) {
            rect(x + 6, 62 + k * 4, 15 - k * 1.7, 1, metal);
          }
          rect(x + 26, 63, 13, 13, [rose, mint, ochre][i % 3]);
          rect(x + 21, 92, 3, 14, edge);
        }
      case CampusSetting.innovationStudio:
        indoor();
        panel(14, 43, 100, 45, edge, timber);
        for (var j = 0; j < 4; j++) {
          for (var i = 0; i < 12; i++) {
            dot(c, 21 + i * 7, 49 + j * 9, .75, edge);
          }
        }
        for (final x in [32.0, 58.0, 82.0]) {
          line(c, x, 54, x, 70, metal, 2);
          rect(x - 3, 51, 9, 4, slate, 1);
        }
        desk(149, 94, 129);
        panel(173, 58, 47, 35, slate, glass);
        line(c, 180, 66, 213, 66, metal, 1);
        rect(195, 67, 4, 8, slate);
        rect(187, 84, 19, 5, ochre);
      case CampusSetting.backstage:
        indoor(edge);
        rect(0, 34, 300, 70, const Color(0xff615263));
        for (var i = 0; i < 7; i++) {
          rect(i * 8.0, 34, 7, 67 - i % 3 * 2, const Color(0xff99646f), 2);
        }
        panel(152, 48, 84, 39, timber, glass);
        for (final x in [156.0, 177.0, 199.0, 227.0]) {
          dot(c, x, 49, 2, linen);
        }
        desk(143, 92, 104);
        line(c, 66, 63, 121, 63, metal, 2);
        for (final x in [72.0, 88.0, 105.0]) {
          rect(x, 66, 12, 24, rose, 3);
        }
      case CampusSetting.sportsLawn:
        outdoors();
        rect(0, 75, 300, 29, const Color(0xff9bb692));
        for (var i = 0; i < 4; i++) {
          line(c, 0, 96 - i * 4.0, 300, 96 - i * 4.0, linen, .7);
        }
        fill(
            c,
            Path()
              ..moveTo(15, 73)
              ..lineTo(51, 54)
              ..lineTo(90, 73)
              ..close(),
            mint);
        line(c, 20, 73, 20, 106, metal, 1.6);
        line(c, 84, 73, 84, 106, metal, 1.6);
        desk(24, 90, 55);
        for (var i = 0; i < 6; i++) {
          rect(29 + i * 7, 84, 3, 6, glass, 1);
        }
      case CampusSetting.campusGate:
        outdoors();
        glazing(155, 53, 145, 42, 6);
        rect(10, 47, 104, 6, metal);
        for (final x in [17.0, 53.0, 92.0]) {
          rect(x, 53, 3, 47, plaster);
        }
        panel(39, 73, 41, 24, edge, linen);
        rect(45, 79, 25, 2, metal);
        rect(45, 84, 18, 1.5, metal);
        tree(126, 100, .8);
      case CampusSetting.readingSteps:
        indoor(linen);
        glazing(7, 34, 286, 47, 8);
        for (var i = 0; i < 5; i++) {
          final x = 12.0 + i * 13, y = 96.0 - i * 7;
          rect(x, y, 193 - i * 23, 7, timber);
          rect(x, y, 193 - i * 23, 1.3, linen);
        }
        for (final x in [40.0, 102.0, 140.0]) {
          rect(x, 87, 15, 4, rose, 2);
        }
        bookcase(226, 66, 59, 36);
      case CampusSetting.teaRoom:
        indoor();
        glazing(12, 42, 278, 47, 6);
        for (final x in [34.0, 83.0, 132.0, 181.0, 230.0]) {
          pendant(x, 47 + (x % 3) * 2, linen);
        }
        desk(35, 92, 78, edge);
        desk(178, 92, 78, edge);
        for (final x in [42.0, 88.0, 184.0, 232.0]) {
          chair(x, 96, timber);
        }
        for (final x in [65.0, 210.0]) {
          oval(c, x, 89, 9, 6, metal);
          rect(x + 7, 88, 3, 4, linen);
        }
      default:
        throw StateError('Unsupported campus room: $room');
    }
  }
}
