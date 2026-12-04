import 'dart:math';

import 'package:flutter/material.dart';

import '../language.dart';
import '../theme.dart';

class CampusDeskHero extends StatelessWidget {
  const CampusDeskHero({super.key});

  @override
  Widget build(BuildContext context) => Panel(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(17)),
              child: SizedBox(
                height: 133,
                child: CustomPaint(painter: _DeskPainter()),
              ),
            ),
            const Divider(height: 1, color: cardLine),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.gameTitle,
                      style:
                          Theme.of(context).textTheme.headlineSmall!.copyWith(
                                color: gameInk,
                                fontFamily: 'CampusRounded',
                                fontWeight: FontWeight.w900,
                                height: 1.13,
                              )),
                  const SizedBox(height: 7),
                  const GameText('把四年学业交给你的调度器。分配时间片、处理校园事件，走完 CS 或 MATH 路线。',
                      style: TextStyle(color: softInk, height: 1.4)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 7,
                    runSpacing: 6,
                    children: [
                      _DeskTag(context.choose('8 terms', '8 学期'), panelLift),
                      _DeskTag(context.choose('32 rounds', '32 回合'),
                          const Color(0xfff1e4c3)),
                      _DeskTag(context.choose('4 strategies', '4 种策略'),
                          const Color(0xffefdcd1)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _DeskTag extends StatelessWidget {
  const _DeskTag(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
            color: color,
            border: Border.all(color: cardLine),
            borderRadius: BorderRadius.circular(7)),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12,
                    color: gameInk,
                    fontWeight: FontWeight.w700))),
      );
}

class _DeskPainter extends CustomPainter {
  const _DeskPainter();
  static const stroke = Color(0xff546555);
  static const pack = Color(0xff96ad92);
  static const clay = Color(0xffc88169);
  static const note = Color(0xffe3c57e);
  static const book = Color(0xff91a8b5);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xffe8e8d4));
    final scale = min(size.width / 316, size.height / 128);
    canvas.save();
    canvas.translate(
        (size.width - 316 * scale) / 2, (size.height - 128 * scale) / 2);
    canvas.scale(scale);
    final ink = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final fill = Paint();
    void tile(
        double x, double y, double w, double h, double radius, Color color) {
      final shape = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, w, h), Radius.circular(radius));
      canvas.drawRRect(shape, fill..color = color);
      canvas.drawRRect(shape, ink);
    }

    void rule(double x, double y, double length, Color color) {
      canvas.drawLine(
          Offset(x, y),
          Offset(x + length, y),
          Paint()
            ..color = color
            ..strokeWidth = 2);
    }

    for (var y = 10; y < 125; y += 14) {
      for (var x = 6; x < 315; x += 14) {
        canvas.drawCircle(Offset(x.toDouble(), y.toDouble()), 1,
            fill..color = const Color(0xffd4d5bc));
      }
    }
    canvas.drawOval(const Rect.fromLTWH(18, 94, 281, 21),
        fill..color = const Color(0xffd6d6bd));

    // Backpack and pocket.
    tile(49, 23, 22, 14, 6, panelInk);
    tile(32, 34, 58, 63, 13, pack);
    tile(40, 65, 42, 22, 6, clay);
    rule(48, 73, 25, panelInk);
    canvas.drawCircle(const Offset(60, 53), 4, fill..color = panelInk);

    // Books and a pinned sticky note.
    tile(116, 77, 83, 23, 5, book);
    tile(121, 69, 82, 17, 4, panelInk);
    rule(132, 75, 55, cardLine);
    canvas.save();
    canvas.translate(141, 35);
    canvas.rotate(-0.13);
    tile(0, 0, 45, 37, 4, note);
    rule(8, 15, 28, stroke);
    rule(8, 23, 19, stroke);
    canvas.restore();
    canvas.drawCircle(const Offset(158, 32), 4, fill..color = clay);

    // Four pieces in the same arrangement as the scheduler tray.
    tile(230, 35, 62, 63, 9, const Color(0xfff0e6ce));
    final colors = [clay, pack, note, panelInk];
    for (var i = 0; i < colors.length; i++) {
      tile(238 + (i % 2) * 24, 43 + (i ~/ 2) * 24, 21, 21, 4, colors[i]);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
