import 'dart:convert';
import 'dart:io';

import 'package:dku_amcs_os_simulator/domain/engine/campus_catalog.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_engine.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_expression.dart';
import 'package:dku_amcs_os_simulator/domain/engine/campus_requirements.dart';
import 'package:dku_amcs_os_simulator/domain/engine/game_engine.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_appearance.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_relationship.dart';
import 'package:dku_amcs_os_simulator/domain/models/campus_run.dart';
import 'package:dku_amcs_os_simulator/domain/models/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dku_amcs_os_simulator/domain/engine/amcs_courses.dart';

void main() {
  final catalog = GameCatalog(File('assets/curriculum.json').readAsStringSync(),
      File('assets/events.json').readAsStringSync());
  final engine = GameEngine(catalog, 42);
  GameSave send(GameSave save, String action, [Json args = const {}]) =>
      engine.apply(save, GameAction.campus, {'action': action, ...args});

  GameSave replay(GameSave state) =>
      GameSave.fromJson(jsonDecode(jsonEncode(state.toJson())) as Json);

  test(
      'official courses are searchable across tracks, and PE uses no regular credits',
      () {
    expect(amcsCourses.length, 51);
    expect(amcsCourses.values.every((c) => c.credits == 4), isTrue);
    expect(amcsCourses['MATH413']!.codes, contains('COMPSCI 413'));
    final run = CampusRun(3);
    expect(campusOffer(run).locked, contains('MATH413'));
    expect(campusSessionLimit(run), 8);
    expect(campusLoad(catalog, ['CS101', 'EAP101A', 'WRIT', 'PE']), 8);
    run.session = 1;
    expect(campusSessionLimit(run), 10);
    expect(campusLoad(catalog, ['CS201', 'MATH105', 'EAP101B', 'PE']), 10);
  });

  test(
      'homework takes care of itself; course pressure builds when midterms and lab overlap',
      () {
    final run = CampusRun(5)
      ..courses = ['CS306', 'CS101']
      ..session = 1;
    final rest = List.filled(8, 'rest');
    final normal = CampusEngine.tasks(run);
    expect(
        normal.where((t) => t.course != null).every((t) => t.ap == 1), isTrue);
    expect(CampusEngine.outcome(run, normal, rest),
        contains(('routine:course:CS306', 'academic', 2)));
    expect(
        CampusEngine.outcome(run, normal, rest)
            .any((r) => r.$1.startsWith('late:')),
        isFalse);
    run.week = 1;
    expect(campusPeak(run), isFalse);
    run.memories.add('lab:joined');
    expect(campusPeak(run), isTrue);
    run.memories.add('lab:shared');
    final peak = CampusEngine.tasks(run);
    expect(peak.map((t) => t.id), contains('labUpdate'));
    expect(peak.firstWhere((t) => t.course == 'CS306').ap,
        greaterThan(peak.firstWhere((t) => t.course == 'CS101').ap));
    expect(CampusEngine.outcome(run, peak, rest),
        contains(('late:course:CS306', 'academic', -2)));
    run.courses = ['CS306'];
    expect(campusPeak(run), isFalse);
  });

  test(
      'the research chain is played in order; a declined invitation stays available',
      () {
    final save = GameSave();
    final run = save.campus = CampusRun(3)
      ..phase = CampusPhase.plan
      ..courses = ['CS101']
      ..progress = {'CS101': 65};
    for (final (id, flag) in [
      ('contact', 'lab:contact'),
      ('visit', 'lab:joined'),
      ('pilot', 'lab:pilot'),
      ('share', 'lab:shared')
    ]) {
      run.phase = CampusPhase.plan;
      run.messageId = null;
      run.schedule = [];
      final t = CampusEngine.tasks(run).singleWhere((t) => t.id == id);
      final picked = CampusEngine.fitSelections(run, {id: t.ap})!;
      send(save, 'run', {'strategy': 'fcfs', 'draft': picked.draft});
      if (run.phase == CampusPhase.message) {
        send(save, 'reply',
            {'reply': 'skip', 'draft': CampusEngine.suggested(run, 'skip')});
      }
      expect(replay(save).campus!.memories, contains(flag));
    }
    expect(run.memories, containsAll(['labEvidence', 'researchShared']));
    expect(campusStoryTasks(run).any((t) => t.metric == 'research'), isFalse);
  });

  test('a full primary course requires another pick or a backup', () {
    final save = send(GameSave(), 'start', {'seed': 43});
    final run = save.campus!;
    send(save, 'enroll', {'main': 'CS101'});
    expect(run.phase, CampusPhase.enroll);
    expect(replay(save).campus!.fullCourse, 'CS101');
    expect(run.courses, isEmpty);
    send(save, 'enroll', {'main': 'CS101', 'backup': 'MATH105'});
    expect(run.courses.first, 'MATH105');
    expect(run.waitlist, 'CS101');
    send(save, 'swap', {'swap': true});
    expect(run.courses.first, 'CS101');
    expect(run.waitlist, isNull);
  });

  test('only seats actually captured in open windows can be enrolled', () {
    final save = send(GameSave(), 'start', {'seed': 43});
    final args = {
      'main': 'CS101',
      'requests': ['CS101', 'MATH105'],
      'captures': {'CS101': 3, 'MATH105': 0}
    };
    expect(
        () => send(save, 'enroll', {
              ...args,
              'captures': {'CS101': 0}
            }),
        throwsFormatException);
    expect(() => send(save, 'enroll', {...args, 'main': 'STAT102'}),
        throwsFormatException);
    expect(() => send(save, 'enroll', {...args, 'companion': 'MATH105'}),
        throwsFormatException);
    expect(save.campus!.phase, CampusPhase.enroll);
    send(save, 'enroll', args);
    expect(replay(save).campus!.courses, ['CS101', 'EAP101A', 'WRIT']);
    expect(save.campus!.waitlist, isNull);
  });

  test(
      'where a second major seat fits, a compatible captured course replaces the suggested pairing',
      () {
    final save = GameSave();
    final run = save.campus = CampusRun(43)
      ..session = 2
      ..transcript = {
        'CCORE101': 85,
        'MATH105': 85,
        'EAP101A': 80,
        'EAP101B': 85
      };
    final offer = campusOffer(run);
    const major = 'MATH201';
    expect(campusSeatPlan(run, offer, major), [major, 'EAP102A']);
    final peer = offer.choices.firstWhere((id) =>
        id != offer.plans[major]!.last &&
        campusSeatPlan(run, offer, major, companion: id) != null);
    final crowded = CampusEngine.fullSection(run, offer);
    final requests = [major, peer];
    send(save, 'enroll', {
      'main': major,
      'companion': peer,
      'requests': requests,
      'captures': {
        for (final (i, id) in requests.indexed)
          id: List.generate(campusSeatSeconds, (i) => i)
              .firstWhere((t) => campusSeatOpen(i, t, crowded: id == crowded))
      }
    });
    expect(run.courses, [major, 'EAP102A', peer]);
  });

  test('action slots and bounded stats agree between forecast and settlement',
      () {
    final save = GameSave();
    final run = save.campus = CampusRun(43)
      ..phase = CampusPhase.plan
      ..session = 1
      ..week = 1
      ..courses = ['CS101', 'EAP101A']
      ..progress = {'CS101': 65, 'EAP101A': 80}
      ..energy = 5
      ..sanity = 0
      ..study = 99;
    final tasks = CampusEngine.tasks(run);
    final draft = [
      'course:CS101',
      'course:CS101',
      'course:CS101',
      'course:EAP101A'
    ];
    final schedule = CampusEngine.arrange(tasks, draft, capacity: run.energy);
    expect(schedule, hasLength(5));
    final preview = CampusEngine.metricChanges(
        run, CampusEngine.outcome(run, tasks, schedule));
    send(save, 'run', {'draft': draft, 'strategy': 'fcfs'});
    expect(run.phase, CampusPhase.receipt);
    expect(run.energy, 5 + preview['energy']!);
    expect(run.sanity, preview['sanity']);
    expect(run.study, 99 + preview['academic']!);
    expect(preview['academic'], lessThan(0));
    expect(replay(save).campus!.settledChanges, preview);
    final legacy = run.toJson()
      ..remove('study')
      ..remove('sanity')
      ..remove('lastMetricChange');
    final restored = CampusRun.fromJson(legacy);
    expect(restored.study, inInclusiveRange(0, 100));
    expect(restored.sanity, 5);
  });

  test('stats and saved results route to seven distinct endings', () {
    final run = CampusRun(43)..track = 'cs';
    expect(campusEnding(catalog, run), CampusEnding.open);
    run
      ..research = 24
      ..memories = ['replicatedSample', 'researchShared']
      ..goal = 'research';
    expect(campusEnding(catalog, run), CampusEnding.research);
    run
      ..goal = 'life'
      ..life = 24
      ..memories.addAll(['holiday', 'roommate', 'lifeFollowUp']);
    expect(campusEnding(catalog, run), CampusEnding.life);
    run
      ..goal = 'gpa'
      ..study = 88
      ..transcript = {'CS306': 95};
    expect(campusEnding(catalog, run), CampusEnding.academic);
    run.goal = 'balanced';
    expect(campusEnding(catalog, run), CampusEnding.balanced);
    run.memories.addAll(['deadline:1', 'deadline:2']);
    expect(campusEnding(catalog, run), CampusEnding.unfinished);
    run.sanity = 2;
    expect(campusEnding(catalog, run), CampusEnding.recovery);
    run
      ..sanity = 8
      ..energy = CampusRun.minEnergy;
    expect(campusEnding(catalog, run), CampusEnding.recovery);
  });

  test('student name survives reload and remains separate from the player', () {
    final save = send(
        GameSave()..nickname = 'Player', 'start', {'studentName': ' 林小满 '});
    expect(replay(save).campus!.studentName, '林小满');
    expect(save.nickname, 'Player');
    expect(() => send(save, 'nameStudent', {'studentName': ' '}),
        throwsFormatException);
    send(save, 'nameStudent', {'studentName': '林同学'});
    expect(replay(save).campus!.studentName, '林同学');
  });

  test('an older demo preview starts with the full budget after reload', () {
    final demo = CampusRun(43, demo: true)
      ..phase = CampusPhase.plan
      ..energy = 5
      ..courses = ['CS306'];
    expect(CampusRun.fromJson(demo.toJson()).energy, CampusRun.maxEnergy);
  });

  test('required work carries across weeks and can be replayed or made up', () {
    final save = send(GameSave(), 'start', {'seed': 43});
    final run = save.campus!
      ..session = 1
      ..memories.add('lab:joined');
    final offer = campusOffer(run);
    send(save, 'enroll',
        {'main': offer.choices.first, 'backup': offer.choices[1]});
    final course = 'course:${run.courses.first}';
    void play(GameSave state, List<String> draft) {
      send(state, 'run', {'strategy': 'fcfs', 'draft': draft});
      final active = state.campus!;
      if (active.phase == CampusPhase.message) {
        send(state, 'reply',
            {'reply': 'skip', 'draft': CampusEngine.suggested(active, 'skip')});
      }
    }

    play(save, [course]);
    expect(run.requiredProgress, 1);
    send(save, 'next');
    play(save, []);
    expect(run.requiredProgress, 1);
    expect(run.pendingDeadlines, ['1']);
    expect(run.ledger, contains(('deadline:checkpoint', 'sanity', -1)));

    final alternate = replay(save);
    send(alternate, 'rewind');
    expect(alternate.campus!.requiredProgress, 1);
    expect(alternate.campus!.pendingDeadlines, isEmpty);
    play(alternate, [course, course, course]);
    expect(alternate.campus!.requiredProgress, 3);
    expect(alternate.campus!.pendingDeadlines, isEmpty);
    expect(alternate.campus!.ledger, contains(('sanity:combo', 'sanity', 1)));

    send(save, 'next', {'quick': true});
    final nextOffer = campusOffer(run);
    send(save, 'enroll',
        {'main': nextOffer.choices.first, 'backup': nextOffer.choices[1]});
    expect(
        CampusEngine.tasks(run).map((task) => task.id), contains('makeup:1'));
    play(save, []);
    expect(run.pendingDeadlines, contains('1'));
    expect(run.ledger, contains(('pending:makeup:1', 'academic', 0)));
    send(save, 'next');
    final state = replay(save);
    final newWeek = state.campus!;
    final plan = CampusEngine.fitSelections(newWeek, {'makeup:1': 2})!;
    play(state, plan.draft);
    expect(newWeek.pendingDeadlines, isNot(contains('1')));
    expect(newWeek.memories, contains('cleared:1'));
    expect(newWeek.ledger, contains(('makeup:1', 'academic', 5)));
  });

  test('lab rolls over once, survives reload and then expires', () {
    final save = send(GameSave(), 'start', {'seed': 43});
    final run = save.campus!
      ..session = 1
      ..memories.add('lab:joined');
    final offer = campusOffer(run);
    send(save, 'enroll',
        {'main': offer.choices.first, 'backup': offer.choices[1]});

    send(save, 'run', {'strategy': 'fcfs', 'draft': <String>[]});
    send(save, 'reply', {'reply': 'skip', 'draft': <String>[]});
    expect(run.ledger, contains(('carry:plannedLab', 'research', 0)));
    expect(run.ledger.any((row) => row.$1.startsWith('late:course:')), isFalse);
    send(save, 'next');
    final resumed = replay(save);
    expect(resumed.campus!.deferredLab, isTrue);
    expect(CampusEngine.tasks(resumed.campus!).map((task) => task.id),
        containsAll(['plannedLab', 'sortRush']));

    final completing = replay(resumed);
    final plan =
        CampusEngine.fitSelections(completing.campus!, {'plannedLab': 2})!;
    send(completing, 'run', {'strategy': 'fcfs', 'draft': plan.draft});
    expect(completing.campus!.ledger, contains(('plannedLab', 'research', 8)));
    expect(completing.campus!.deferredLab, isFalse);

    send(resumed, 'run', {'strategy': 'fcfs', 'draft': <String>[]});
    expect(
        resumed.campus!.ledger,
        containsAll([
          ('expired:plannedLab', 'research', 0),
          ('expired:sortRush', 'life', 0),
        ]));
    expect(resumed.campus!.deferredLab, isFalse);
  });

  test('an older pending makeup opens once and clears exactly one submission',
      () {
    final prior = CampusRun(43)
      ..courses = ['CS101']
      ..phase = CampusPhase.message
      ..memories = ['deadline:0', 'deadline:1']
      ..messageId = 'makeupReview'
      ..schedule = List.filled(8, restTask.id);
    final oldJson = prior.toJson()..remove('requiredProgress');
    final run = CampusRun.fromJson(oldJson);
    expect(run.deferredLab, isFalse);
    final work = CampusEngine.tasks(run, includeMessage: true).map((t) => t.id);
    expect(work, containsAll(['makeupReview', 'makeup:1']));
    expect(work, isNot(contains('makeup:0')));
    final plan = CampusEngine.fitSelections(run, {'makeupReview': 2})!;
    send(GameSave()..campus = run, 'reply',
        {'reply': 'take', 'draft': plan.draft});
    expect(run.pendingDeadlines, ['1']);
  });

  test('fit keeps selected tasks whole and honors fixed event times', () {
    final run = CampusRun(43, demo: true)
      ..phase = CampusPhase.plan
      ..courses = ['CS101'];
    final plan =
        CampusEngine.fitSelections(run, {'social': 2, 'course:CS101': 3})!;
    expect(plan.schedule, [
      'course:CS101',
      'course:CS101',
      'course:CS101',
      'rest',
      'switch:social',
      'social',
      'social',
      'rest',
    ]);
    run
      ..phase = CampusPhase.message
      ..messageId = 'demoLab'
      ..schedule = plan.schedule;
    expect(
        CampusEngine.fitSelections(
            run, {'social': 2, 'demoLab': 2, 'course:CS101': 3}),
        isNull);
    final sample =
        CampusEngine.fitSelections(run, {'course:CS101': 3, 'demoLab': 1})!;
    expect(sample.schedule.take(2), CampusEngine.locked(run));
    expect(sample.schedule.where((id) => id == 'demoLab'), hasLength(1));
  });

  test(
      'sorting and music reward completed activities once and expire next week',
      () {
    for (final (session, week, task, answers) in [
      (1, 1, sortTask, [2, 2, 2, 2, 3, 3, 3, 3, 0, 0, 0, 0]),
      (5, 0, musicTask, [1, 2, 3]),
    ]) {
      final save = GameSave();
      final run = save.campus = CampusRun(43)
        ..phase = CampusPhase.plan
        ..session = session
        ..week = week
        ..courses = ['CS101']
        ..progress = {'CS101': 65};
      final skipped = replay(save);
      void pick(GameSave state, List<String> draft) {
        send(state, 'run', {'strategy': 'fcfs', 'draft': draft});
        if (state.campus!.phase == CampusPhase.message) {
          send(state, 'reply', {
            'reply': 'skip',
            'draft': CampusEngine.suggested(state.campus!, 'skip')
          });
        }
      }

      pick(skipped, []);
      expect(campusMiniGameFor(skipped.campus!), isNull);
      expect(() => send(skipped, 'activity', {'id': task.id, 'moves': answers}),
          throwsFormatException);
      pick(save, [task.id]);
      expect(campusMiniGameFor(run)?.id, task.id);
      final before = run.life;
      send(save, 'activity', {'id': task.id, 'moves': answers});
      send(save, 'activity', {'id': task.id, 'moves': answers});
      expect(run.life, before + 3);
      expect(replay(save).campus!.memories,
          contains('activity:${task.id}:${run.round}'));
      send(save, 'next', {'quick': true});
      expect(campusMiniGameFor(run), isNull);
    }
  });

  test(
      'campus activities, class problems and technical problems use different triggers',
      () {
    final study = CampusRun(43)..week = 1;
    expect(campusMessage(study).id, 'group');
    expect(campusMessage(study).task.metric, 'academic');
    expect(campusMessage(study).canSample, isFalse);
    final afterClass = CampusRun(43)
      ..session = 2
      ..week = 1
      ..schedule = ['course:CS201'];
    expect(campusMessage(afterClass).id, 'lessonOffline');
    afterClass.session = 4;
    afterClass.schedule = ['plannedLab'];
    expect(campusMessage(afterClass).id, 'cloudHold');
    afterClass.schedule = [];
    afterClass.memories = ['keepsake:cultureBooth'];
    expect(campusMessage(afterClass).id, 'cultureAfterparty');
    afterClass
      ..session = 6
      ..memories = ['labEvidence'];
    expect(campusMessage(afterClass).id, 'hackSprint');
  });

  test(
      'relationship settings persist and a pending custom event keeps its original terms',
      () {
    var save = send(GameSave(), 'start');
    final run = save.campus!
      ..session = 1
      ..phase = CampusPhase.plan
      ..courses = ['CS101']
      ..progress = {'CS101': 65};
    final settings = {
      'enabled': ['friendship'],
      'contacts': {'friendship': '阿洛'},
      'custom': {
        'bond': 'friendship',
        'title': '一起拼桌',
        'message': '午饭时还有座。',
        'action': '坐过去聊天',
        'affinity': 3
      },
    };
    send(save, 'relationships', {'settings': settings});
    send(save, 'run', {
      'strategy': 'fcfs',
      'draft': ['course:CS101']
    });
    final id = run.messageId!;
    expect(campusMessage(run).relationship!.title.$1, '一起拼桌');
    send(save, 'relationships', {
      'settings': {
        'enabled': [],
        'contacts': {'friendship': '新名字'}
      }
    });
    save = replay(save);
    expect(campusMessage(save.campus!).relationship!.contact.$1, '阿洛');
    send(save, 'reply', {
      'reply': 'take',
      'draft': [id, id]
    });
    final album = replay(save).campus!..pendingRelationship = null;
    expect(campusSharedEpisodes(album, CampusBond.friendship).single.title.$1,
        '一起拼桌');
    expect(campusSharedEpisodes(album, CampusBond.mentor), isEmpty);
    expect(replay(save).campus!.relationships.points(CampusBond.friendship), 3);
    expect(save.campus!.relationshipChange, 3);
    expect(
        () => send(save, 'reply', {
              'reply': 'take',
              'draft': [id, id]
            }),
        throwsFormatException);
  });

  test('a completed friendship event enables its follow-up invitation', () {
    final save = send(GameSave(), 'start');
    final run = save.campus!
      ..session = 1
      ..phase = CampusPhase.plan
      ..courses = ['CS101']
      ..progress = {'CS101': 65};
    send(save, 'run', {
      'strategy': 'fcfs',
      'draft': ['course:CS101']
    });
    expect(run.messageId, 'friendTea');
    send(save, 'reply', {
      'reply': 'take',
      'draft': ['friendTea', 'friendTea']
    });
    expect(run.relationships.points(CampusBond.friendship), 2);
    final next = replay(save).campus!
      ..session = 2
      ..phase = CampusPhase.plan
      ..messageId = null
      ..messageAp = null
      ..pendingRelationship = null;
    expect(campusMessage(next).id, 'friendProject');
  });

  for (final character in CampusCharacter.values) {
    test(
        '${character.name}: all 36 original expressions are labeled and reachable',
        () {
      final faces = campusExpressionsFor(character);
      expect(faces, hasLength(36));
      expect(faces.map((face) => face.asset).toSet(), hasLength(36));
      for (final face in faces) {
        expect(
            File('assets/ui/avd/${character.assetPrefix}${face.asset}.png')
                .existsSync(),
            isTrue,
            reason: face.name);
        expect(campusExpressionContexts(face, character: character), isNotEmpty,
            reason: face.name);
      }
      final seen = {
        campusFinaleExpression(reached: true),
        campusFinaleExpression(reached: false),
      };
      for (final id in campusEventTitles.keys) {
        final demo = id == 'demoLab';
        final run = CampusRun(43, demo: demo)
          ..phase = CampusPhase.message
          ..courses = ['CS306']
          ..progress = {'CS306': 65}
          ..schedule = ['course:CS306', 'course:CS306']
          ..messageId = id;
        final pending = GameSave();
        if (demo) {
          pending.campusDemo = run;
        } else {
          pending.campus = run;
        }
        final task = campusMessage(run).task;
        expect(task.id, id);
        seen.add(campusOpeningExpression(id, character: character));
        for (final (reply, draft) in [
          ('skip', const <String>[]),
          ('take', const <String>[]),
          ('take', List.filled(task.ap, id)),
          if (task.sampleAllowed && task.ap > 1) ('sample', [id]),
        ]) {
          final save = replay(pending);
          send(save, 'reply', {'demo': demo, 'reply': reply, 'draft': draft});
          final settled = (demo ? save.campusDemo : save.campus)!;
          expect(settled.phase, CampusPhase.receipt);
          seen.add(campusReceiptExpression(settled, character: character));
        }
      }
      expect(seen, unorderedEquals(faces));
    });
  }

  test('the wardrobe exposes every original hoodie overlay and scarf', () {
    final hoodies =
        CampusHoodie.values.where((item) => item != CampusHoodie.cocoa);
    final scarves =
        CampusScarf.values.where((item) => item != CampusScarf.none);
    expect(hoodies, hasLength(11));
    expect(scarves, hasLength(23));
    for (final layer in [
      ...hoodies.map((item) => item.layer),
      ...scarves.map((item) => item.layer)
    ]) {
      expect(File('assets/ui/avd/$layer.png').existsSync(), isTrue,
          reason: layer);
    }
  });

  test(
      'a normal late assignment stays mild and a missed event needs an attempt',
      () {
    final run = CampusRun(43)..ledger = [('late:course:CS306', 'academic', -6)];
    expect(campusReceiptExpression(run), CampusExpression.resignedSmile);
    run
      ..messageId = 'shuttle'
      ..reply = 'skip';
    expect(campusReceiptExpression(run), CampusExpression.resignedSmile);
    run.reply = 'take';
    expect(campusReceiptExpression(run), CampusExpression.sad);
    run.ledger.add(('shuttle', 'life', 8));
    expect(campusReceiptExpression(run), CampusExpression.happySmile);
  });

  test('worksheet CS 306 gate uses prior CS 201 and a real CS 205 slot', () {
    final save = send(GameSave(), 'start', {'seed': 43});
    final run = save.campus!
      ..session = 6
      ..track = 'cs';
    run.transcript.addAll({
      'CCORE101': 91,
      'CCORE201': 94,
      'EAP101A': 84,
      'EAP101B': 86,
      'EAP102A': 84,
      'EAP102B': 88
    });
    expect(campusOffer(run).locked, contains('CS306'));
    expect(
        () => send(save, 'enroll', {'main': 'CS306'}), throwsFormatException);
    run.transcript['CS201'] = 60;
    expect(campusOffer(run).plans['CS306'], ['CS306', 'CS205']);
    expect(campusOffer(run).locked, contains('CS311'));
    send(save, 'enroll', {'main': 'CS306', 'backup': 'CS310'});
    expect(run.courses, ['CS306', 'CS205']);
    expect(
        run.courses.fold(0, (sum, id) => sum + campusCredits(catalog, id)), 8);
    final resumed = replay(save).campus!;
    expect(resumed.courses, run.courses);
  });

  test('worksheet handles OR, AND, corequisites, anti-requisites and aliases',
      () {
    final run = CampusRun(43)..session = 0;
    expect(campusOffer(run).choices, contains('CS101'));
    expect(campusOffer(run).locked, contains('PHYS121'));
    expect(campusGates(run, 'CS201'), isEmpty);
    expect(campusGates(run, 'CS203', ['MATH202']), isEmpty);
    expect(campusGates(run, 'CS308', ['CS201']), hasLength(2));
    run.transcript
        .addAll({'CS201': 90, 'MATH101': 90, 'MATH206': 90, 'STAT102': 95});
    expect(campusGates(run, 'PHYS121'), isEmpty);
    expect(campusGates(run, 'CS308'), isEmpty);
    expect(campusGates(run, 'CS101').map((gate) => gate.kind),
        everyElement(GateKind.excluded));
    expect(campusGates(run, 'MATH302'), hasLength(2));
    expect(campusGates(run, 'CCORE202').map((gate) => gate.kind),
        contains(GateKind.year));
    run.transcript.addAll({'MATH201': 88, 'MATH202': 91, 'MATH405': 88});
    expect(campusGates(run, 'MATH302'), isEmpty);
    expect(campusGates(run, 'CS309').map((gate) => gate.kind),
        [GateKind.excluded]);
  });

  for (final track in ['cs', 'math']) {
    test('$track reaches junior fall with 20 receipts, two summers and Core 3',
        () {
      var save = send(GameSave(), 'start', {'seed': 43, 'goal': 'gpa'});
      var receipts = 0;
      var holidays = 0;
      var registrations = 0;
      var actionSlots = 0;
      final eventTypes = <String>{};
      while (save.campus!.phase != CampusPhase.finale) {
        final run = save.campus!;
        switch (run.phase) {
          case CampusPhase.enroll:
            registrations++;
            final offer = campusOffer(run);
            send(save, 'enroll', {
              'main': offer.choices.first,
              'backup': offer.choices.skip(1).firstOrNull,
              'grading': 'projects'
            });
            if (run.waitlist != null) {
              send(save, 'swap', {'swap': CampusEngine.seatOpens(run)});
            }
            final credits =
                run.courses.fold(0, (n, id) => n + campusCredits(catalog, id));
            expect(credits, run.session == 0 ? 8 : inInclusiveRange(8, 10));
          case CampusPhase.plan:
            actionSlots = run.energy;
            final draft =
                CampusEngine.auto(run, CampusEngine.tasks(run), run.strategy);
            send(save, 'run', {'draft': draft, 'strategy': run.strategy.name});
          case CampusPhase.message:
            final event = campusMessage(run);
            eventTypes.add(event.id);
            final before = [...run.schedule];
            final draft = CampusEngine.suggested(run, 'skip');
            send(save, 'reply', {'draft': draft, 'reply': 'skip'});
            expect(run.schedule, orderedEquals(before));
          case CampusPhase.receipt:
            receipts++;
            expect(run.schedule, hasLength(actionSlots));
            expect(run.ledger, isNotEmpty);
            send(save, 'next', {'quick': track == 'math'});
          case CampusPhase.sessionEnd:
            send(save, 'next');
          case CampusPhase.track:
            send(save, 'track', {'track': track});
          case CampusPhase.summer:
            holidays++;
            send(save, 'summer', {'path': 'personal', 'showcase': true});
          case CampusPhase.finale:
            fail('Loop already ended');
        }
        save = replay(save);
      }
      final finished = save.campus!;
      expect(receipts, 20);
      expect(holidays, 2);
      expect(registrations, 10);
      expect(finished.session, 9);
      expect(finished.track, track);
      expect(finished.pe, 8);
      expect(eventTypes.length, greaterThan(8));
      for (final id in [
        'CCORE101',
        'CCORE201',
        'CCORE202',
        'EAP101A',
        'EAP101B',
        'EAP102A',
        'EAP102B'
      ]) {
        expect(finished.transcript[id], greaterThanOrEqualTo(60), reason: id);
      }
    });
  }

  test('demo routes reproduce all totals without replacing the campus run', () {
    var save = send(GameSave(), 'start', {'goal': 'research'});
    for (final (reply, expected) in [
      ('skip', [12, 0, 8, 0, 2]),
      ('take', [12, 10, 0, 0, 1]),
      ('sample', [-2, 0, 8, 0, 0])
    ]) {
      send(save, 'start', {'demo': true});
      var demo = save.campusDemo!;
      send(save, 'run', {
        'demo': true,
        'strategy': 'fcfs',
        'draft':
            CampusEngine.auto(demo, CampusEngine.tasks(demo), demo.strategy)
      });
      save = replay(save);
      demo = save.campusDemo!;
      send(save, 'reply', {
        'demo': true,
        'reply': reply,
        'draft': CampusEngine.suggested(demo, reply)
      });
      expect(demo.phase, CampusPhase.receipt);
      final values = [
        for (final metric in [
          'academic',
          'research',
          'life',
          'energy',
          'sanity'
        ])
          demo.ledger
              .where((row) => row.$2 == metric)
              .fold(0, (sum, row) => sum + row.$3)
      ];
      expect(values, expected);
      expect(CampusEngine.canTakeSummerPath(demo, 'srs'), reply == 'take');
      expect(CampusEngine.canTakeSummerPath(demo, 'intern'), reply != 'take');
      expect(campusResearchSlots(demo, 2), reply == 'sample' ? 1 : 2);
      expect(
          () =>
              send(save, 'reply', {'demo': true, 'reply': reply, 'draft': []}),
          throwsFormatException);
      expect(save.campus!.goal, 'research');
      expect(save.campus!.phase, CampusPhase.enroll);
    }
  });

  test('the demo keeps the chosen plan and sampling reserves only one slot',
      () {
    final save = send(GameSave(), 'start', {'demo': true});
    final demo = save.campusDemo!;
    send(save, 'run', {
      'demo': true,
      'strategy': 'fcfs',
      'draft': ['course:CS306', 'course:CS306', 'course:CS306'],
    });
    expect(CampusEngine.suggested(demo, 'sample'), isNot(contains('social')));
    final draft = ['demoLab', 'demoLab', 'course:CS306'];
    final work = CampusEngine.tasks(demo, includeMessage: true);
    final preview = CampusEngine.outcome(
        demo, work, CampusEngine.replySchedule(demo, 'sample', work, draft));
    send(save, 'reply', {'demo': true, 'reply': 'sample', 'draft': draft});
    expect(demo.ledger, preview);
    expect(demo.schedule.where((id) => id == 'demoLab'), hasLength(1));
    expect(demo.memories, contains('sample'));
    expect(CampusEngine.canTakeSummerPath(demo, 'intern'), isFalse);
    expect(CampusEngine.canTakeSummerPath(demo, 'srs'), isFalse);
  });

  test('the laundry event survives reload and rewards only completed choices',
      () {
    final save = send(GameSave(), 'start', {'seed': 43});
    send(save, 'enroll', {'main': 'MATH105', 'pe': false});
    final run = save.campus!;
    send(save, 'run', {
      'draft': CampusEngine.auto(run, CampusEngine.tasks(run), run.strategy),
      'strategy': run.strategy.name,
    });
    expect(run.messageId, 'washerUnion');
    expect(run.messageAp, 1);
    for (final (reply, complete) in [('take', true), ('skip', false)]) {
      final copy = replay(save);
      final pending = copy.campus!;
      expect(campusMessage(pending).title.$1, contains('took my money'));
      send(copy, 'reply',
          {'reply': reply, 'draft': CampusEngine.suggested(pending, reply)});
      expect(pending.ledger.contains(('washerUnion', 'life', 5)), complete);
      expect(pending.memories.contains('keepsake:washerUnion'), complete);
      expect(pending.memories, contains('event:washerUnion'));
    }
  });

  test('saving a research sample cuts the next 2-slot research task to 1 slot',
      () {
    var save = send(GameSave(), 'start', {'seed': 43, 'goal': 'research'});
    send(save, 'enroll', {'main': 'MATH105', 'pe': false});
    var run = save.campus!;
    // Round 1: laundry event (skip)
    send(save, 'run', {
      'draft': CampusEngine.auto(run, CampusEngine.tasks(run), run.strategy),
      'strategy': run.strategy.name,
    });
    send(save, 'reply', {
      'reply': 'skip',
      'draft': CampusEngine.suggested(run, 'skip'),
    });
    send(save, 'next', {'quick': true});

    // Round 2: research route gets gpuAuction (2 slots) -> save a sample
    send(save, 'run', {
      'draft': CampusEngine.auto(run, CampusEngine.tasks(run), run.strategy),
      'strategy': run.strategy.name,
    });
    expect(run.messageId, 'gpuAuction');
    expect(run.messageAp, 2);
    final withoutSample = replay(save);
    send(withoutSample, 'reply', {
      'reply': 'skip',
      'draft': CampusEngine.suggested(withoutSample.campus!, 'skip'),
    });
    send(save, 'reply', {
      'reply': 'sample',
      'draft': CampusEngine.suggested(run, 'sample'),
    });
    expect(run.memories, contains('sample'));
    expect(run.ledger.any((row) => row.$1 == 'sample:gpuAuction'), isTrue);

    CampusRun nextResearch(GameSave state) {
      final current = state.campus!;
      for (var step = 0; step < 25; step++) {
        switch (current.phase) {
          case CampusPhase.receipt:
            send(state, 'next', {'quick': true});
          case CampusPhase.enroll:
            final offer = campusOffer(current);
            send(state, 'enroll', {
              'main': offer.choices.first,
              'backup': offer.choices.skip(1).firstOrNull
            });
          case CampusPhase.plan:
            send(state, 'run', {
              'strategy': current.strategy.name,
              'draft': CampusEngine.auto(
                  current, CampusEngine.tasks(current), current.strategy),
            });
          case CampusPhase.message:
            if (campusMessage(current).task.metric == 'research') {
              return current;
            }
            send(state, 'reply', {
              'reply': 'skip',
              'draft': CampusEngine.suggested(current, 'skip')
            });
          default:
            fail('Unexpected phase ${current.phase}');
        }
      }
      fail('No research interruption after the sample week');
    }

    final control = nextResearch(withoutSample);
    final boostedRun = nextResearch(save);
    expect(campusMessage(boostedRun).task.metric, 'research');
    expect(control.messageAp, 2);
    expect(boostedRun.messageAp, 1);
    final reloaded = replay(save).campus!;
    expect(reloaded.messageId, boostedRun.messageId);
    expect(reloaded.messageAp, 1);
    expect(campusSampleBoosted(reloaded, campusMessage(reloaded)), isTrue);
    send(save, 'reply', {
      'reply': 'take',
      'draft': CampusEngine.suggested(boostedRun, 'take'),
    });
    expect(boostedRun.memories, contains('replicatedSample'));
  });

  test('staffing the expo unlocks a saved invite to the last game night', () {
    final save = send(GameSave(), 'start', {'goal': 'life', 'seed': 43});
    final run = save.campus!
      ..session = 1
      ..courses = ['CS101']
      ..progress = {'CS101': 65}
      ..phase = CampusPhase.plan
      ..memories = ['event:expo', 'keepsake:expo', 'event:gpuAuction'];
    send(save, 'run', {
      'strategy': 'fcfs',
      'draft': ['course:CS101']
    });
    final resumed = replay(save).campus!;
    expect(resumed.messageId, 'farewell');
    expect(campusMessage(resumed).message.$1, contains('helped at the expo'));
    expect(campusDistinctLifeStories(resumed), ['tabletop']);
    run.memories.remove('keepsake:expo');
    run.messageId = null;
    expect(campusMessage(run).id, isNot('farewell'));
  });

  test('four routes evaluate prereq gates, progress milestones and bonus', () {
    final gpaRun = CampusRun(43)
      ..goal = 'gpa'
      ..study = 90
      ..track = 'cs'
      ..session = 6
      ..transcript = {'CS101': 92, 'MATH105': 90};
    final beforeUnlock = campusRouteSummary(catalog, gpaRun);
    expect(beforeUnlock.targetCourse, 'CS306');
    expect(beforeUnlock.missingPrereqs, contains('CS 201'));
    expect(beforeUnlock.reached, isFalse);

    gpaRun.transcript.addAll({'CS201': 92, 'CS205': 90});
    expect(campusRouteSummary(catalog, gpaRun).reached, isFalse);
    gpaRun.transcript.addAll({'CS201': 92, 'CS205': 90, 'CS306': 94});
    final afterUnlock = campusRouteSummary(catalog, gpaRun);
    expect(afterUnlock.missingPrereqs, isEmpty);
    expect(afterUnlock.reached, isTrue);

    final researchRun = CampusRun(43)
      ..goal = 'research'
      ..research = 28
      ..memories = ['sample', 'summerSrs', 'poster'];
    expect(campusRouteSummary(catalog, researchRun).reached, isTrue);
    researchRun
      ..research = 35
      ..memories.remove('poster');
    expect(campusRouteSummary(catalog, researchRun).reached, isFalse);

    final lifeRun = CampusRun(43)
      ..goal = 'life'
      ..life = 26
      ..memories = [
        'roommate',
        'holiday',
        'keepsake:washerUnion',
        'lifeFollowUp'
      ];
    expect(campusRouteSummary(catalog, lifeRun).reached, isTrue);
    lifeRun
      ..life = 40
      ..memories.addAll(['board:1', 'keepsake:expo'])
      ..memories.remove('lifeFollowUp');
    expect(campusRouteSummary(catalog, lifeRun).reached, isFalse);

    final balancedRun = CampusRun(43)
      ..goal = 'balanced'
      ..track = 'math'
      ..research = 12
      ..life = 12
      ..transcript = {'MATH308': 91}
      ..memories = ['project', 'roommate', 'sample'];
    final balanced = campusRouteSummary(catalog, balancedRun);
    expect(balanced.reached, isTrue);
    expect(balanced.bonus, isNotEmpty);
    balancedRun.sanity = 4;
    expect(campusRouteSummary(catalog, balancedRun).reached, isFalse);
  });

  test('GPA target course belongs to the chosen track and survives reload', () {
    final save = send(GameSave(), 'start', {'goal': 'gpa'});
    save.campus!.phase = CampusPhase.track;
    expect(
        () => send(save, 'track', {'track': 'math', 'targetCourse': 'CS306'}),
        throwsFormatException);
    send(save, 'track', {'track': 'math', 'targetCourse': 'MATH303'});
    expect(campusTargetCourse(replay(save).campus!), 'MATH303');
    final legacy = save.campus!.toJson()..remove('targetCourse');
    expect(campusTargetCourse(CampusRun.fromJson(legacy)), 'MATH308');
  });

  test('appearance is saved at start and can change without resetting campus',
      () {
    final save = send(GameSave(), 'start', {
      'goal': 'research',
      'appearance': {'hoodie': 'forest', 'scarf': 'caramel'},
    });
    final first = replay(save);
    expect(first.appearance.toJson(),
        {'character': 'brunet', 'hoodie': 'forest', 'scarf': 'caramel'});
    final before = first.campus!.toJson();
    engine.apply(first, GameAction.appearance, {
      'appearance': {
        'character': 'bubblegum',
        'hoodie': 'blue',
        'scarf': 'black'
      },
    });
    final updated = replay(first);
    expect(updated.appearance.toJson(),
        {'character': 'bubblegum', 'hoodie': 'blue', 'scarf': 'black'});
    expect(updated.campus!.toJson(), before);
    final legacy = GameSave.fromJson(updated.toJson()..remove('appearance'));
    expect(legacy.appearance.toJson(),
        {'character': 'brunet', 'hoodie': 'cocoa', 'scarf': 'none'});
  });
}
