/// Represents a course process in the DKU AMCS OS job queue.
class CourseProcess {
  final String id;
  final String code;
  final String name;
  final int credits;
  final int burstW;
  final int difficulty; // 1, 2, 3
  final bool isGroup;
  final bool isRequired;
  double progress; // 0..120
  int assignedAp; // 0..3
  int zeroStreak;
  int mlfqLevel; // 3 (high), 2 (mid), 1 (low)
  bool missedMidterm;
  double? midtermProgress;
  int laggingTurns;
  double targetMultiplier;

  CourseProcess({
    required this.id,
    required this.code,
    required this.name,
    required this.credits,
    required this.burstW,
    required this.difficulty,
    this.isGroup = false,
    this.isRequired = true,
    this.progress = 0,
    this.assignedAp = 0,
    this.zeroStreak = 0,
    int? mlfqLevel,
    this.missedMidterm = false,
    this.midtermProgress,
    this.laggingTurns = 0,
    this.targetMultiplier = 1,
  }) : mlfqLevel = mlfqLevel ??
            (credits * difficulty >= 12
                ? 3
                : (credits * difficulty >= 8 ? 2 : 1));

  double get efficiency =>
      difficulty == 1 ? 1.2 : (difficulty == 2 ? 1.0 : 0.8);

  CourseProcess copy() => CourseProcess(
        id: id,
        code: code,
        name: name,
        credits: credits,
        burstW: burstW,
        difficulty: difficulty,
        isGroup: isGroup,
        isRequired: isRequired,
        progress: progress,
        assignedAp: assignedAp,
        zeroStreak: zeroStreak,
        mlfqLevel: mlfqLevel,
        missedMidterm: missedMidterm,
        midtermProgress: midtermProgress,
        laggingTurns: laggingTurns,
        targetMultiplier: targetMultiplier,
      );

  factory CourseProcess.fromJson(Map<String, dynamic> json) => CourseProcess(
        id: json['id'] as String,
        code: json['code'] as String,
        name: json['name'] as String,
        credits: json['credits'] as int,
        burstW: json['burstW'] as int,
        difficulty: json['difficulty'] as int,
        isGroup: json['isGroup'] as bool? ?? false,
        isRequired: json['isRequired'] as bool? ?? true,
        progress: (json['progress'] as num?)?.toDouble() ?? 0,
        assignedAp: json['assignedAp'] as int? ?? 0,
        zeroStreak: json['zeroStreak'] as int? ?? 0,
        mlfqLevel: json['mlfqLevel'] as int?,
        missedMidterm: json['missedMidterm'] as bool? ?? false,
        midtermProgress: (json['midtermProgress'] as num?)?.toDouble(),
        laggingTurns: json['laggingTurns'] as int? ?? 0,
        targetMultiplier: (json['targetMultiplier'] as num?)?.toDouble() ?? 1,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'credits': credits,
        'burstW': burstW,
        'difficulty': difficulty,
        'isGroup': isGroup,
        'isRequired': isRequired,
        'progress': progress,
        'assignedAp': assignedAp,
        'zeroStreak': zeroStreak,
        'mlfqLevel': mlfqLevel,
        'missedMidterm': missedMidterm,
        'midtermProgress': midtermProgress,
        'laggingTurns': laggingTurns,
        'targetMultiplier': targetMultiplier,
      };
}
