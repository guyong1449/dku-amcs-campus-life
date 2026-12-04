import '../engine/scheduler.dart';
import 'campus_relationship.dart';

enum CampusPhase {
  enroll,
  plan,
  message,
  receipt,
  sessionEnd,
  track,
  summer,
  finale
}

class CampusRun {
  CampusRun(this.seed, {this.demo = false});

  CampusRun.fresh(this.seed) : demo = false {
    study = 60;
    dailyLife = 60;
    sanity = 60;
  }

  // Old careers retain their original score scales and route progress.
  int? dailyLife;
  int get sanityMax => dailyLife == null ? 8 : 100;
  int get lowSanity => dailyLife == null ? 3 : 38;

  static const minEnergy = 4;
  static const maxEnergy = 8;
  final int seed;
  final bool demo;
  String studentName = '';
  String? researchTopic;
  String? mentorCourse;
  String? mentorName;
  Map<String, List<CampusRelationshipEpisode>> studentHistory = {};
  final Map<String, RelationshipCopy> professorEncounters = {};

  void recordProfessor(CampusRelationshipEpisode? event) {
    if (event != null && event.bond == CampusBond.mentor) {
      professorEncounters['$round/${event.id}'] = event.contact;
    }
  }

  void _restoreProfessors(Map<String, dynamic> json) {
    final saved = json['professorEncounters'];
    if (saved is Map) {
      for (final row in saved.entries) {
        if (row.value case [final String en, final String zh]) {
          professorEncounters[row.key as String] = (en, zh);
        }
      }
    } else {
      // Older saves retained the event ID, but only custom events kept a name snapshot.
      for (final id in ['profCoffee', 'profLunch']) {
        if (memories.contains('event:$id') || memories.contains('met:$id')) {
          professorEncounters['legacy/$id'] =
              completedCustomInvites[id]?.contact ?? contact(CampusBond.mentor);
        }
      }
      for (final event in completedCustomInvites.values) {
        recordProfessor(event);
      }
    }
    recordProfessor(pendingRelationship);
  }

  bool get hasResearchMentor =>
      memories.contains('lab:joined') &&
      (memories.contains('lab:mentorActive') ||
          memories.contains('lab:compared') ||
          memories.contains('lab:shared'));

  RelationshipCopy contact(CampusBond bond) {
    if (bond != CampusBond.mentor || !memories.contains('lab:joined')) {
      return relationships.contact(bond);
    }
    if (mentorName case final String name) return (name, name);
    if (mentorCourse case final String course) {
      return ('$course instructor', '$course 任课老师');
    }
    return ('Research mentor', '科研导师');
  }

  CampusRelationshipEpisode? facultyRequest;
  CampusRelationships relationships = CampusRelationships();
  CampusRelationshipEpisode? pendingRelationship;
  // Custom invitation titles can change in settings after an invitation is taken.
  Map<String, CampusRelationshipEpisode> completedCustomInvites = {};
  int relationshipChange = 0;
  int session = 0;
  int week = 0;
  CampusPhase phase = CampusPhase.enroll;
  String? track;
  String? targetCourse;
  String goal = 'balanced';
  String grading = 'balanced';
  SchedulingStrategy strategy = SchedulingStrategy.fcfs;
  int energy = maxEnergy;
  int sanity = 5;
  int study = 65;
  List<int> recentStudy = [];
  int? requiredProgress;
  bool deferredLab = false;
  Map<String, dynamic>? checkpoint;
  int research = 0;
  int life = 0;
  int pe = 0;
  bool doingPe = false;
  String? waitlist;
  bool rushWaitlist = false;
  String? backup;
  String? fullCourse;
  List<String> courses = [];
  Map<String, int> progress = {};
  Map<String, int> transcript = {};
  List<String> memories = [];
  List<String> schedule = [];
  String? messageId;
  int? messageAp;
  String? reply;
  List<(String, String, int)> ledger = [];
  Map<String, int>? lastMetricChange;

  int get romanceScore => (relationships.points(CampusBond.romance) +
          studentHistory.values
              .expand((events) => events)
              .where((e) => e.bond == CampusBond.romance)
              .fold<int>(0, (n, e) => n + e.affinity))
      .clamp(0, 99);

  Set<String> get visibleMetrics => dailyLife == null
      ? metrics.keys.toSet()
      : {
          'academic',
          'life',
          'sanity',
          if (courses.isNotEmpty ||
              transcript.isNotEmpty ||
              phase != CampusPhase.enroll)
            'energy',
          if (research > 0) 'research',
          if (romanceScore > 0 || memories.contains('bond:romance')) 'romance'
        };
  Map<String, int> get metrics => {
        'romance': romanceScore,
        'research': research,
        'life': dailyLife ?? life,
        'academic': study,
        'energy': energy,
        'sanity': sanity,
      };

  Map<String, int> get settledChanges =>
      lastMetricChange ??
      {
        for (final key in metrics.keys)
          key: ledger
              .where((row) => row.$2 == key)
              .fold(0, (a, row) => a + row.$3),
      };

  int get year => session ~/ 4 + 1;
  int get term => session ~/ 2;
  int get round => session * 2 + week + 1;

  List<String> get pendingDeadlines => [
        for (final item in memories)
          if (item.startsWith('deadline:') &&
              !memories.contains('cleared:${item.substring(9)}'))
            item.substring(9),
      ];

  static String? validStudentName(Object? value) {
    return relationshipText(value, 24);
  }

  factory CampusRun.fromJson(Map<String, dynamic> json) =>
      CampusRun(json['seed'] as int, demo: json['demo'] == true)
        ..studentName = validStudentName(json['studentName']) ?? ''
        ..researchTopic = relationshipText(json['researchTopic'], 80)
        ..mentorCourse = relationshipText(json['mentorCourse'], 32)
        ..mentorName = relationshipText(json['mentorName'], 24)
        ..relationships = CampusRelationships.fromJson(json['relationships'])
        ..studentHistory = {
          for (final entry in (json['studentHistory'] as Map? ?? {}).entries)
            if (entry.value is List)
              entry.key as String: [
                for (final raw in entry.value as List)
                  if (CampusRelationshipEpisode.fromJson(raw)
                      case final episode?)
                    episode
              ],
        }
        ..pendingRelationship =
            CampusRelationshipEpisode.fromJson(json['pendingRelationship'])
        ..completedCustomInvites = {
          if (json['completedCustomInvites'] is Map)
            for (final item in (json['completedCustomInvites'] as Map).values)
              if (CampusRelationshipEpisode.fromJson(item) case final episode?)
                episode.id: episode,
        }
        ..relationshipChange = json['relationshipChange'] as int? ?? 0
        ..session = json['session'] as int
        ..week = json['week'] as int
        ..phase = CampusPhase.values.byName(json['phase'] as String)
        ..track = json['track'] as String?
        ..targetCourse = json['targetCourse'] as String?
        ..goal = json['goal'] as String? ?? 'balanced'
        ..grading = json['grading'] as String? ?? 'balanced'
        ..strategy =
            SchedulingStrategy.values.byName(json['strategy'] as String)
        ..energy = _restoredEnergy(json)
        ..dailyLife = (json['dailyLife'] as int?)?.clamp(0, 100)
        ..sanity = (json['sanity'] as int? ?? 5)
            .clamp(0, json['dailyLife'] == null ? 8 : 100)
        ..facultyRequest =
            CampusRelationshipEpisode.fromJson(json['facultyRequest'])
        ..research = json['research'] as int
        ..life = json['life'] as int
        ..pe = json['pe'] as int
        ..doingPe = json['doingPe'] == true
        ..rushWaitlist = json['rushWaitlist'] == true
        ..waitlist = json['waitlist'] as String?
        ..backup = json['backup'] as String?
        ..fullCourse = json['fullCourse'] as String?
        ..courses = List<String>.from(json['courses'] as List)
        ..progress = Map<String, int>.from(json['progress'] as Map)
        ..transcript = Map<String, int>.from(json['transcript'] as Map)
        ..study = (json['study'] as int? ?? _restoredStudy(json)).clamp(0, 100)
        ..recentStudy = List<int>.from(json['recentStudy'] as List? ?? const [])
        ..requiredProgress = json['requiredProgress'] as int?
        ..deferredLab = json['deferredLab'] == true
        ..checkpoint = (json['checkpoint'] as Map?)?.cast<String, dynamic>()
        ..memories = [
          ...List<String>.from(json['memories'] as List),
          if (json['experimentVersion'] == null &&
              (json['memories'] as List).any((m) => const {
                    'lab:pilot',
                    'sample',
                    'replicatedSample',
                    'lab:shared',
                    'labEvidence'
                  }.contains(m)))
            'lab:baseline',
          if (json['experimentVersion'] == null &&
              (json['memories'] as List).any((m) => const {
                    'replicatedSample',
                    'lab:shared',
                    'researchShared',
                    'poster'
                  }.contains(m)))
            'lab:compared',
          if (json['experimentVersion'] == null &&
              (json['memories'] as List).contains('met:dateInvite'))
            'met:dateMeet',
          if (json['labRouteVersion'] == null &&
              (json['memories'] as List).contains('labEvidence') &&
              !(json['memories'] as List).contains('lab:joined'))
            'lab:joined'
        ]
        ..schedule = List<String>.from(json['schedule'] as List)
        ..messageId = json['messageId'] as String?
        ..messageAp = json['messageAp'] as int?
        ..reply = json['reply'] as String?
        ..lastMetricChange =
            (json['lastMetricChange'] as Map?)?.cast<String, int>()
        ..ledger = [
          for (final row in json['ledger'] as List)
            ((row as List)[0] as String, row[1] as String, row[2] as int),
        ]
        .._restoreProfessors(json);

  static int _restoredStudy(Map<String, dynamic> json) {
    final grades = (json['progress'] as Map).isNotEmpty
        ? json['progress'] as Map
        : json['transcript'] as Map;
    if (grades.isEmpty) return 65;
    return (grades.values.cast<int>().reduce((a, b) => a + b) / grades.length)
        .round();
  }

  static int _restoredEnergy(Map<String, dynamic> json) {
    if (json['demo'] == true && json['phase'] == 'plan') return maxEnergy;
    if (json['study'] == null && json['phase'] == 'message') {
      return (json['schedule'] as List).length.clamp(minEnergy, maxEnergy);
    }
    return (json['energy'] as int).clamp(minEnergy, maxEnergy);
  }

  Map<String, dynamic> toJson({bool includeCheckpoint = true}) => {
        'seed': seed,
        'demo': demo,
        'studentName': studentName,
        'researchTopic': researchTopic,
        'mentorCourse': mentorCourse,
        'mentorName': mentorName,
        if (studentHistory.isNotEmpty)
          'studentHistory': {
            for (final e in studentHistory.entries)
              e.key: [for (final item in e.value) item.toJson()]
          },
        if (dailyLife != null) 'dailyLife': dailyLife,
        if (facultyRequest != null) 'facultyRequest': facultyRequest!.toJson(),
        'professorEncounters': {
          for (final entry in professorEncounters.entries)
            entry.key: [entry.value.$1, entry.value.$2]
        },
        'relationships': relationships.toJson(),
        'pendingRelationship': pendingRelationship?.toJson(),
        if (completedCustomInvites.isNotEmpty)
          'completedCustomInvites': completedCustomInvites
              .map((key, value) => MapEntry(key, value.toJson())),
        'relationshipChange': relationshipChange,
        'session': session,
        'week': week,
        'phase': phase.name,
        'track': track,
        'targetCourse': targetCourse,
        'goal': goal,
        'grading': grading,
        'strategy': strategy.name,
        'energy': energy,
        'sanity': sanity,
        'study': study,
        'recentStudy': recentStudy,
        'requiredProgress': requiredProgress,
        if (deferredLab) 'deferredLab': true,
        if (includeCheckpoint) 'checkpoint': checkpoint,
        'research': research,
        'life': life,
        'pe': pe,
        'doingPe': doingPe,
        'waitlist': waitlist,
        if (rushWaitlist) 'rushWaitlist': true,
        'backup': backup,
        'fullCourse': fullCourse,
        'courses': courses,
        'progress': progress,
        'transcript': transcript,
        'labRouteVersion': 1,
        'experimentVersion': 1,
        'memories': memories,
        'schedule': schedule,
        'messageId': messageId,
        'messageAp': messageAp,
        'reply': reply,
        'lastMetricChange': lastMetricChange,
        'ledger': [
          for (final (label, metric, value) in ledger) [label, metric, value]
        ],
      };
}
