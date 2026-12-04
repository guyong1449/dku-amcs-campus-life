part of 'campus_event_scene.dart';

const campusEntranceEnd = .29;

// Keep one route for the entire playback. A shuffled bag varies consecutive
// events without using the simulation's RNG or changing their outcomes.
enum CampusEntrance {
  leftTogether,
  rightTogether,
  meetAcross,
  waitForFriend,
  joinFriend,
  fromBack,
  turnIn;

  double get walkDirection =>
      switch (this) { rightTogether || joinFriend || turnIn => -1, _ => 1 };

  Offset position(double time,
      {required Offset target, required bool companion}) {
    if (time >= campusEntranceEnd) return target;
    final stagger = companion &&
            (this == leftTogether || this == rightTogether || this == fromBack)
        ? .045
        : 0.0;
    final u = Curves.easeInOut.transform(
        ((time - stagger) / (campusEntranceEnd - stagger)).clamp(0.0, 1.0));
    // Start marks are inside the clipped 300 x 128 stage, including the avatar's width.
    final start = switch (this) {
      leftTogether => Offset(companion ? 22 : 57, companion ? 127 : 141),
      rightTogether => Offset(companion ? 277 : 243, companion ? 131 : 142),
      meetAcross => Offset(companion ? 273 : 27, target.dy),
      waitForFriend => companion ? const Offset(274, 127) : target,
      joinFriend => companion ? target : const Offset(28, 147),
      fromBack => Offset(companion ? 182 : 131, companion ? 117 : 121),
      turnIn => Offset(companion ? 249 : 206, companion ? 145 : 124),
    };
    if (start == target) return target;
    final bend = switch (this) {
      turnIn => Offset(companion ? 16 : 27, -7),
      fromBack => Offset(companion ? 9 : -12, -3),
      _ => Offset(0, companion ? -2 : 2)
    };
    return Offset.lerp(start, target, u)! + bend * math.sin(math.pi * u);
  }

  bool facing(double time, {required bool companion, required bool atRest}) {
    if (time >= campusEntranceEnd) return atRest;
    return switch (this) {
      leftTogether => true,
      rightTogether || turnIn => false,
      meetAcross => !companion,
      waitForFriend => companion ? false : atRest,
      joinFriend => companion ? atRest : true,
      fromBack => atRest
    };
  }
}

final _motionRandom = math.Random();
final _entrances = <CampusEntrance>[];
CampusEntrance? _lastEntrance;
CampusEntrance _nextCampusEntrance() {
  if (_entrances.isEmpty) {
    _entrances.addAll(CampusEntrance.values.toList()..shuffle(_motionRandom));
    if (_entrances.last == _lastEntrance) {
      _entrances.insert(0, _entrances.removeLast());
    }
  }
  return _lastEntrance = _entrances.removeLast();
}
