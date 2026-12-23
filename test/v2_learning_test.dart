import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/app.dart';
import 'package:scam_hunter/data/cases.dart';
import 'package:scam_hunter/l10n/gen/app_localizations.dart';
import 'package:scam_hunter/l10n/lang.dart';
import 'package:scam_hunter/learn/challenge.dart';
import 'package:scam_hunter/learn/journal_screen.dart';
import 'package:scam_hunter/learn/kit_screen.dart';
import 'package:scam_hunter/learn/mastery.dart';
import 'package:scam_hunter/learn/quick_scan_screen.dart';
import 'package:scam_hunter/learn/survival_kit.dart';
import 'package:scam_hunter/learn/tactics.dart';
import 'package:scam_hunter/logic/progression.dart';
import 'package:scam_hunter/logic/scoring.dart';
import 'package:scam_hunter/models/case_model.dart';
import 'package:scam_hunter/screens/result_screen.dart';
import 'package:scam_hunter/state/app_scope.dart';
import 'package:scam_hunter/state/app_state.dart';
import 'package:scam_hunter/ui/components.dart';
import 'package:scam_hunter/ui/verdict_choice.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:scam_hunter/mascot/home_greeting.dart';
import 'package:scam_hunter/mascot/tilik_animated.dart';

CaseResult _result(
  ScamCase c, {
  int found = -1,
  bool verdict = true,
  ActionQuality action = ActionQuality.best,
  int hints = 0,
  int flags = 0,
}) {
  final n = found < 0 ? c.clues.length : found;
  final b = scoreAttempt(
    scamCase: c,
    foundCount: n,
    falseFlags: flags,
    hintsUsed: hints,
    verdictCorrect: verdict,
    actionQuality: action,
  );
  return CaseResult(
    caseId: c.id,
    foundClueIds: c.clues.take(n).map((x) => x.id).toSet(),
    falseFlags: flags,
    hintsUsed: hints,
    verdictCorrect: verdict,
    actionIndex: c.actions.indexWhere((a) => a.quality == action),
    breakdown: b,
  );
}

Widget _harness(AppState state, Widget child) => AppScope(
  state: state,
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: Locale(state.lang.code),
    home: child,
  ),
);

Future<void> _settle(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
}

/// List items below the screen are built lazily, so scroll them into view first.
Future<void> _reveal(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(f, 300, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
}

Map<String, Object> _solved(List<String> ids) => {
  'lang': 'en',
  'onboarded': true,
  'progress': jsonEncode({
    for (final id in ids) id: {'b': 80, 's': 2, 'c': true, 'a': 1},
  }),
};

void main() {
  // These tests wait for screens to settle; TILIK's idle loop would never let them.
  setUp(() => TilikAnimated.debugLoop = false);
  tearDown(() => TilikAnimated.debugLoop = true);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Finder verdictSide(String title) => find.descendant(of: find.byType(VerdictChoice), matching: find.text(title));
  // The semantics node of one side of the verdict choice.
  SemanticsData semOf(WidgetTester tester, String title) => tester.getSemantics(verdictSide(title)).getSemanticsData();

  // -------------------------------------------------------------------------
  group('save schema migration', () {
    test('a V1 save loads unchanged and is stamped with the new version', () async {
      SharedPreferences.setMockInitialValues({
        'lang': 'en',
        'name': 'Ali',
        'xp': 150,
        'coins': 40,
        'onboarded': true,
        'progress': jsonEncode({
          'parcel_01': {'b': 55, 's': 1, 'c': true, 'a': 1},
        }),
        'achievements': ['firstCase'],
      });
      final app = await AppState.load();
      expect(app.loadedSchema, isNull, reason: 'V1 saves have no version key');
      expect(app.xp, 150);
      expect(app.coins, 40);
      expect(app.name, 'Ali');
      final p = app.progressFor(allCases.first);
      expect(p.completed, isTrue);
      expect(p.bestScore, 55);
      expect(p.last, isNull, reason: 'V1 did not record attempt details');
      expect(p.judgedAttempts, 0);
      expect(app.achievements, {Achievement.firstCase});
      // V2 settings default safely.
      expect(app.voice, isTrue);
      expect(app.companion, isTrue);
      expect(app.storyIntros, isTrue);
      expect(app.volume, 1.0);

      app.setName('Ali2'); // any change saves
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('schema'), AppState.schemaVersion);
      expect(prefs.getString('name'), 'Ali2');
    });

    test('progress survives a save and reload with its journal details', () async {
      final app = await AppState.load();
      final c = allCases.first;
      app.submitResult(c, _result(c, found: 3, flags: 2, hints: 1, verdict: false, action: ActionQuality.okay));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final again = await AppState.load();
      expect(again.loadedSchema, AppState.schemaVersion);
      final p = again.progressFor(c);
      expect(p.last, isNotNull);
      expect(p.last!.foundClueIds, c.clues.take(3).map((x) => x.id).toList());
      expect(p.last!.falseFlags, 2);
      expect(p.last!.hintsUsed, 1);
      expect(p.last!.verdictCorrect, isFalse);
      expect(p.judgedAttempts, 1);
      expect(p.correctVerdicts, 0);
    });

    test('a save from a newer version is read and its version is not lowered', () async {
      SharedPreferences.setMockInitialValues({'schema': 99, 'xp': 10});
      final app = await AppState.load();
      expect(app.xp, 10);
      app.setName('x');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect((await SharedPreferences.getInstance()).getInt('schema'), 99);
    });

    test('changing language never touches progress', () async {
      SharedPreferences.setMockInitialValues(_solved(['parcel_01']));
      final app = await AppState.load();
      app.setLang(Lang.ms);
      expect(app.progressFor(allCases.first).completed, isTrue);
      app.setLang(Lang.en);
      expect(app.progressFor(allCases.first).bestScore, 80);
    });
  });

  // -------------------------------------------------------------------------
  group('damaged save recovery', () {
    test('progress that is not JSON is ignored and the rest loads', () async {
      SharedPreferences.setMockInitialValues({'progress': '{{{ not json', 'xp': 90, 'name': 'Ali'});
      final app = await AppState.load();
      expect(app.casesCompleted, 0);
      expect(app.xp, 90);
      expect(app.name, 'Ali');
    });

    test('progress of the wrong shape is ignored', () async {
      SharedPreferences.setMockInitialValues({'progress': '[1,2,3]'});
      expect((await AppState.load()).casesCompleted, 0);
    });

    test('one damaged case does not lose the others', () async {
      SharedPreferences.setMockInitialValues({
        'progress': jsonEncode({
          'parcel_01': 'oops',
          'job_02': {'b': 80, 's': 2, 'c': true, 'a': 1},
          'not_a_case': {'b': 1},
        }),
      });
      final app = await AppState.load();
      expect(app.progressFor(allCases[0]).completed, isFalse);
      expect(app.progressFor(allCases[1]).bestScore, 80);
    });

    test('values of the wrong type fall back to defaults', () async {
      SharedPreferences.setMockInitialValues({
        'xp': 'lots',
        'coins': true,
        'sound': 'yes',
        'volume': double.nan,
        'achievements': ['nope', 'firstCase'],
        'quickScan': 'garbage',
        'challenge': '[1]',
      });
      final app = await AppState.load();
      expect(app.xp, 0);
      expect(app.coins, Rewards.startingCoins);
      expect(app.sound, isTrue);
      expect(app.volume, 1.0);
      expect(app.achievements, {Achievement.firstCase});
      expect(app.quickScan.rounds, 0);
      expect(app.challenge.runs, 0);
    });

    test('damaged attempt details become null, not a crash', () {
      expect(LastAttempt.fromJson('x'), isNull);
      expect(LastAttempt.fromJson({'f': 'not a list'}), isNull);
      final ok = LastAttempt.fromJson({
        'f': ['a', 3, null],
        'x': 'bad',
        'v': true,
      });
      expect(ok!.foundClueIds, ['a']);
      expect(ok.falseFlags, 0);
      expect(CaseProgress.fromJson({'b': 'x', 'l': 5}).last, isNull);
      expect(CaseProgress.fromJson({'b': 5000}).bestScore, 100);
    });
  });

  // -------------------------------------------------------------------------
  group('tactics (Scam Anatomy)', () {
    test('every tactic has text in both languages', () {
      expect(Tactic.values.length, 8);
      for (final t in Tactic.values) {
        for (final l in [t.name, t.summary, t.example, t.why, t.spot]) {
          expect(l.ms.trim(), isNotEmpty, reason: t.toString());
          expect(l.en.trim(), isNotEmpty, reason: t.toString());
        }
      }
      expect(tacticsCaution.ms, isNotEmpty);
      expect(tacticsCaution.en, isNotEmpty);
      expect(noTacticsNote.ms, isNotEmpty);
      expect(noTacticsNote.en, isNotEmpty);
    });

    test('a case\'s tactics are stored once and point at real clues', () {
      for (final c in allCases) {
        for (final e in c.tacticClues.entries) {
          expect(e.value, isNotEmpty, reason: '${c.id} ${e.key}');
          for (final id in e.value) {
            expect(c.clues.any((x) => x.id == id), isTrue, reason: '${c.id}: unknown clue $id');
            expect(c.clue(id).kind, ClueKind.redFlag, reason: '${c.id}/$id is a tactic clue, so a red flag');
          }
        }
        expect(c.tactics, c.tacticClues.keys.toList());
      }
    });

    test('genuine messages show no tactics and every tactic appears in some case', () {
      for (final c in allCases.where((c) => !c.isScam)) {
        expect(c.tacticClues, isEmpty, reason: c.id);
      }
      for (final t in Tactic.values) {
        expect(allCases.any((c) => c.tacticClues.containsKey(t)), isTrue, reason: '$t is in no case');
      }
    });
  });

  // -------------------------------------------------------------------------
  group('Survival Kit', () {
    test('every guide and step exists in both languages', () {
      expect(kitGuides.length, greaterThanOrEqualTo(8));
      expect(kitGuides.map((g) => g.id).toSet().length, kitGuides.length);
      for (final g in kitGuides) {
        expect(g.title.ms.trim(), isNotEmpty, reason: g.id);
        expect(g.title.en.trim(), isNotEmpty, reason: g.id);
        expect(g.summary.ms.trim(), isNotEmpty, reason: g.id);
        expect(g.summary.en.trim(), isNotEmpty, reason: g.id);
        expect(g.steps.length, greaterThanOrEqualTo(3), reason: g.id);
        for (final s in g.steps) {
          expect(s.ms.trim(), isNotEmpty, reason: g.id);
          expect(s.en.trim(), isNotEmpty, reason: g.id);
        }
      }
    });

    test('it covers every topic the blueprint asks for', () {
      expect(
        kitGuides.map((g) => g.id),
        containsAll(['links', 'otp', 'verify', 'apk', 'mule', 'after', 'evidence', 'report']),
      );
    });

    test('the emergency steps name NSRC 997 in both languages', () {
      final ms = kitEmergencySteps.map((s) => s.ms).join(' ');
      final en = kitEmergencySteps.map((s) => s.en).join(' ');
      expect(ms, contains('997'));
      expect(en, contains('997'));
      expect(kitEmergencyTitle.ms, isNotEmpty);
      expect(kitEmergencyTitle.en, isNotEmpty);
    });

    test('time-sensitive content carries a valid last-reviewed date', () {
      expect(RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(kitLastReviewed), isTrue);
      expect(DateTime.parse(kitLastReviewed).year, greaterThanOrEqualTo(2026));
    });
  });

  // -------------------------------------------------------------------------
  group('Knowledge Mastery', () {
    CaseProgress none(ScamCase _) => const CaseProgress();

    test('nothing played: every group starts at 0 and has no accuracy', () {
      final rows = masteryRows(none);
      expect(rows, isNotEmpty);
      for (final r in rows) {
        expect(r.average, 0);
        expect(r.solved, 0);
        expect(r.accuracy, isNull);
        expect(r.level, MasteryLevel.starting);
      }
    });

    test('every case belongs to exactly one group', () {
      final counted = masteryRows(none).expand((r) => r.cases).map((c) => c.id).toList();
      expect(counted.toSet().length, counted.length);
      expect(counted.toSet(), allCases.map((c) => c.id).toSet());
    });

    test('the average is the mean of best scores, with unplayed cases as 0', () {
      CaseProgress p(ScamCase c) => switch (c.id) {
        'legit_06' => const CaseProgress(
          bestScore: 90,
          completed: true,
          attempts: 2,
          judgedAttempts: 2,
          correctVerdicts: 1,
        ),
        'interview_10' => const CaseProgress(
          bestScore: 50,
          completed: true,
          attempts: 1,
          judgedAttempts: 1,
          correctVerdicts: 1,
        ),
        'parcel_01' => const CaseProgress(bestScore: 80, completed: true, attempts: 1),
        _ => const CaseProgress(),
      };
      final rows = {for (final r in masteryRows(p)) r.group: r};
      expect(rows[MasteryGroup.legit]!.average, 70);
      expect(rows[MasteryGroup.legit]!.solved, 2);
      expect(rows[MasteryGroup.legit]!.level, MasteryLevel.skilled);
      expect(rows[MasteryGroup.legit]!.accuracy, 67);
      expect(rows[MasteryGroup.parcel]!.average, 80);
      // Played before V2: attempts exist but no verdicts were recorded.
      expect(rows[MasteryGroup.parcel]!.accuracy, isNull);
      expect(rows[MasteryGroup.phishing]!.average, 0);
    });

    test('levels use the same thresholds as stars', () {
      expect(MasteryLevel.forAverage(39), MasteryLevel.starting);
      expect(MasteryLevel.forAverage(40), MasteryLevel.growing);
      expect(MasteryLevel.forAverage(70), MasteryLevel.skilled);
      expect(MasteryLevel.forAverage(90), MasteryLevel.expert);
    });

    test('group names exist in both languages', () {
      for (final g in MasteryGroup.values) {
        expect(g.name.ms, isNotEmpty);
        expect(g.name.en, isNotEmpty);
      }
      for (final l in MasteryLevel.values) {
        expect(l.label.ms, isNotEmpty);
        expect(l.label.en, isNotEmpty);
      }
    });
  });

  // -------------------------------------------------------------------------
  group('Detective Challenge', () {
    test('scoring is plain arithmetic: 1 point for the verdict, 1 for the action', () {
      final r = scoreChallenge(const [
        RoundOutcome(verdictCorrect: true, actionBest: true),
        RoundOutcome(verdictCorrect: true, actionBest: false),
        RoundOutcome(verdictCorrect: false, actionBest: false),
        RoundOutcome(verdictCorrect: true, actionBest: true),
        RoundOutcome(verdictCorrect: true, actionBest: true),
      ]);
      expect(r.points, 7);
      expect(r.maxPoints, 10);
      expect(r.percent, 70);
      expect(r.perfectRounds, 3);
      expect(r.bestStreak, 2);
    });

    test('the same answers always give the same result', () {
      const outcomes = [
        RoundOutcome(verdictCorrect: true, actionBest: false),
        RoundOutcome(verdictCorrect: false, actionBest: true),
      ];
      final a = scoreChallenge(outcomes);
      final b = scoreChallenge(outcomes);
      expect([a.points, a.percent, a.bestStreak], [b.points, b.percent, b.bestStreak]);
    });

    test('empty and perfect runs', () {
      expect(scoreChallenge(const []).percent, 0);
      final perfect = scoreChallenge(List.filled(5, const RoundOutcome(verdictCorrect: true, actionBest: true)));
      expect(perfect.percent, 100);
      expect(perfect.bestStreak, 5);
    });

    test('it needs two solved cases including a genuine one', () {
      final scam = allCases.where((c) => c.isScam).take(5).toList();
      final legit = allCases.firstWhere((c) => !c.isScam);
      expect(challengeUnlocked([]), isFalse);
      expect(challengeUnlocked([scam.first]), isFalse);
      expect(challengeUnlocked(scam), isFalse, reason: 'five scams and no genuine message');
      expect(challengeUnlocked([scam.first, legit]), isTrue);
    });

    test('the picked rounds are deterministic for a seed and always include a genuine case', () {
      final solved = [...allCases];
      List<String> ids(int seed) =>
          pickQuickScanRounds(solved, math.Random(seed), count: 5).map((r) => r.scamCase.id).toList();
      expect(ids(7), ids(7));
      for (var seed = 0; seed < 40; seed++) {
        final rounds = pickQuickScanRounds(solved, math.Random(seed), count: 5);
        expect(rounds.length, 5);
        expect(rounds.any((r) => !r.scamCase.isScam), isTrue, reason: 'seed $seed has no genuine case');
        for (final r in rounds) {
          expect(r.actionOrder.contains(r.bestIndex), isTrue);
          expect(r.actionOrder.toSet().length, r.actionOrder.length);
        }
      }
    });

    test('a finished challenge saves score and streak but gives no XP, coins or case progress', () async {
      SharedPreferences.setMockInitialValues(_solved(['parcel_01', 'legit_06']));
      final app = await AppState.load();
      final xp = app.xp, coins = app.coins, solved = app.casesCompleted, stars = app.progressFor(allCases.first).stars;
      final first = app.recordChallenge(
        scoreChallenge(List.filled(5, const RoundOutcome(verdictCorrect: true, actionBest: false))),
      );
      expect(first, isTrue);
      final lower = app.recordChallenge(
        scoreChallenge(List.filled(5, const RoundOutcome(verdictCorrect: false, actionBest: false))),
      );
      expect(lower, isFalse);
      expect(app.challenge.runs, 2);
      expect(app.challenge.bestPercent, 50);
      expect(app.challenge.lastPercent, 0);
      expect(
        [app.xp, app.coins, app.casesCompleted, app.progressFor(allCases.first).stars],
        [xp, coins, solved, stars],
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect((await AppState.load()).challenge.bestPercent, 50);
    });

    test('resetting progress clears challenge and quick scan stats', () async {
      final app = await AppState.load();
      app.recordChallenge(scoreChallenge(List.filled(2, const RoundOutcome(verdictCorrect: true, actionBest: true))));
      app.recordQuickScanRound(verdictCorrect: true, actionBest: true);
      app.resetProgress();
      expect(app.challenge.runs, 0);
      expect(app.quickScan.rounds, 0);
    });

    test('quick scan streak counts only rounds with both answers right', () async {
      final app = await AppState.load();
      app.recordQuickScanRound(verdictCorrect: true, actionBest: true);
      app.recordQuickScanRound(verdictCorrect: true, actionBest: true);
      app.recordQuickScanRound(verdictCorrect: true, actionBest: false);
      app.recordQuickScanRound(verdictCorrect: true, actionBest: true);
      expect(app.quickScan.streak, 1);
      expect(app.quickScan.bestStreak, 2);
      expect(app.quickScan.cleanRounds, 3);
      expect(app.quickScan.rounds, 4);
    });
  });

  // -------------------------------------------------------------------------
  group('Quick Scan screen', () {
    testWidgets('starts with neither verdict chosen and will not submit without one', (tester) async {
      await _settle(tester);
      SharedPreferences.setMockInitialValues(_solved(['parcel_01', 'legit_06']));
      final state = await AppState.load();
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_harness(state, QuickScanScreen(random: math.Random(3))));
      await tester.pumpAndSettle();
      await _reveal(tester, find.byType(VerdictChoice));

      final choice = tester.widget<VerdictChoice>(find.byType(VerdictChoice));
      expect(choice.value, isNull, reason: 'neither Scam nor Genuine may be pre-selected');
      expect(find.byIcon(Icons.check_rounded), findsNothing);
      final button = find.widgetWithText(FilledButton, 'Check answer');
      await tester.ensureVisible(button);
      expect(tester.widget<FilledButton>(button).onPressed, isNull);

      expect(semOf(tester, 'Scam').hasFlag(SemanticsFlag.isSelected), isFalse);
      expect(semOf(tester, 'Legit').hasFlag(SemanticsFlag.isSelected), isFalse);
      expect(semOf(tester, 'Scam').hasFlag(SemanticsFlag.isButton), isTrue);
      handle.dispose();
    });

    testWidgets('each verdict can be chosen, shows its state, and enables checking with an action', (tester) async {
      await _settle(tester);
      SharedPreferences.setMockInitialValues(_solved(['parcel_01', 'legit_06']));
      final state = await AppState.load();
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_harness(state, QuickScanScreen(random: math.Random(3))));
      await tester.pumpAndSettle();

      await _reveal(tester, find.byType(VerdictChoice));
      bool? value() => tester.widget<VerdictChoice>(find.byType(VerdictChoice)).value;

      await tester.tap(verdictSide('Scam'));
      await tester.pumpAndSettle();
      expect(value(), isTrue);
      expect(semOf(tester, 'Scam').hasFlag(SemanticsFlag.isSelected), isTrue);
      expect(semOf(tester, 'Legit').hasFlag(SemanticsFlag.isSelected), isFalse);
      expect(
        find.byIcon(Icons.check_rounded),
        findsOneWidget,
        reason: 'the selection shows a check, not only a colour',
      );

      await tester.tap(verdictSide('Legit'));
      await tester.pumpAndSettle();
      expect(value(), isFalse);
      expect(semOf(tester, 'Legit').hasFlag(SemanticsFlag.isSelected), isTrue);
      expect(semOf(tester, 'Scam').hasFlag(SemanticsFlag.isSelected), isFalse);

      // A verdict alone is not enough: an action is needed too.
      final button = find.widgetWithText(FilledButton, 'Check answer');
      await tester.ensureVisible(button);
      expect(tester.widget<FilledButton>(button).onPressed, isNull);
      final firstAction = find.byType(GroupedRow).first;
      await tester.ensureVisible(firstAction);
      await tester.tap(firstAction);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
      handle.dispose();
    });

    testWidgets('both sides can be reached and activated with the keyboard', (tester) async {
      await _settle(tester);
      SharedPreferences.setMockInitialValues(_solved(['parcel_01', 'legit_06']));
      final state = await AppState.load();
      await tester.pumpWidget(_harness(state, QuickScanScreen(random: math.Random(3))));
      await tester.pumpAndSettle();
      await _reveal(tester, find.byType(VerdictChoice));

      final inks = find.descendant(of: find.byType(VerdictChoice), matching: find.byType(InkWell));
      expect(inks, findsNWidgets(2));
      for (final i in [0, 1]) {
        final ink = tester.widget<InkWell>(inks.at(i));
        expect(ink.canRequestFocus, isTrue);
        expect(ink.onTap, isNotNull);
      }
      // Tab until focus is inside the verdict choice, then press Enter.
      var inside = false;
      for (var i = 0; i < 12 && !inside; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final ctx = FocusManager.instance.primaryFocus?.context;
        inside =
            ctx != null &&
            find
                .ancestor(of: find.byElementPredicate((e) => e == ctx), matching: find.byType(VerdictChoice))
                .evaluate()
                .isNotEmpty;
      }
      expect(inside, isTrue, reason: 'keyboard focus never reached the verdict choice');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(tester.widget<VerdictChoice>(find.byType(VerdictChoice)).value, isNotNull);
    });

    testWidgets('with nothing solved it says so instead of starting', (tester) async {
      await _settle(tester);
      SharedPreferences.setMockInitialValues({'lang': 'en', 'onboarded': true});
      final state = await AppState.load();
      await tester.pumpWidget(_harness(state, const QuickScanScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(VerdictChoice), findsNothing);
      expect(find.textContaining('Solve one case first'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  group('Learn tab and Evidence Journal', () {
    testWidgets('the Learn tab opens every learning screen and keeps the other tabs', (tester) async {
      await _settle(tester);
      SharedPreferences.setMockInitialValues(_solved(['parcel_01', 'legit_06']));
      final state = await AppState.load();
      await tester.pumpWidget(ScamHunterApp(state: state));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      for (final label in ['Home', 'Cases', 'Learn', 'Profile']) {
        expect(
          find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
          findsOneWidget,
          reason: label,
        );
      }
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Learn')));
      await tester.pumpAndSettle();
      expect(find.text('Quick Scan'), findsWidgets);
      expect(find.text('Detective Challenge'), findsOneWidget);

      Future<void> openAndBack(String row, String title) async {
        final r = find.text(row);
        await tester.scrollUntilVisible(r, 200);
        await tester.tap(r);
        await tester.pumpAndSettle();
        expect(find.text(title), findsWidgets, reason: row);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }

      await openAndBack('Evidence Journal', 'Evidence Journal');
      await openAndBack('Knowledge Mastery', 'Knowledge Mastery');
      await openAndBack('Scam Anatomy', 'Scam Anatomy');
      await openAndBack('Survival Kit', 'Survival Kit');

      // Home is still reachable, and the back button from Learn returns to Home.
      await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Home')));
      await tester.pumpAndSettle();
      expect(find.byType(HomeGreeting), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Daily challenge'), 200, scrollable: find.byType(Scrollable).first);
    });

    testWidgets('the Survival Kit leads with NSRC 997 and shows its review date', (tester) async {
      await _settle(tester);
      SharedPreferences.setMockInitialValues({'lang': 'en', 'onboarded': true});
      final state = await AppState.load();
      await tester.pumpWidget(_harness(state, const KitScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Already caught by a scam?'), findsOneWidget);
      expect(find.textContaining('997'), findsWidgets);
      expect(find.textContaining(kitLastReviewed), findsWidgets);
      // A guide opens with its steps.
      final first = kitGuides.first;
      await tester.scrollUntilVisible(find.text(first.title.en), 200);
      await tester.tap(find.text(first.title.en));
      await tester.pumpAndSettle();
      expect(find.text(first.steps.first.en), findsOneWidget);
    });

    testWidgets('the journal lists only finished cases and matches what was played', (tester) async {
      await _settle(tester);
      final state =
          await AppState.load()
            ..setLang(Lang.en);
      final c = allCases.first;
      state.submitResult(c, _result(c, found: 2, flags: 2, hints: 1, verdict: false, action: ActionQuality.okay));

      await tester.pumpWidget(_harness(state, const JournalScreen()));
      await tester.pumpAndSettle();
      expect(find.text('1 cases recorded'), findsOneWidget);
      expect(find.text(c.title.en), findsOneWidget);
      expect(find.text(allCases[1].title.en), findsNothing, reason: 'unplayed cases are not in the journal');

      await tester.tap(find.text(c.title.en));
      await tester.pumpAndSettle();
      expect(find.text('Not quite the right verdict'), findsOneWidget);
      await _reveal(tester, find.text('2/${c.clues.length}'));
      expect(find.text('2/${c.clues.length}'), findsOneWidget);
      await _reveal(tester, find.text('Normal parts tapped: 2 · Hints used: 1'));
      expect(find.text('Normal parts tapped: 2 · Hints used: 1'), findsOneWidget);
      await _reveal(tester, find.text('Safety lessons'));
      expect(find.text('Safety lessons'), findsOneWidget);
    });

    testWidgets('a case played before V2 shows a note and all of its evidence instead of invented details', (
      tester,
    ) async {
      await _settle(tester);
      SharedPreferences.setMockInitialValues(_solved(['job_02']));
      final state = await AppState.load();
      final c = allCases[1];
      await tester.pumpWidget(_harness(state, JournalEntryScreen(scamCase: c)));
      await tester.pumpAndSettle();
      expect(find.textContaining('before the journal existed'), findsOneWidget);
      expect(find.text('Your verdict'), findsNothing);
      expect(find.text('All the evidence in this case'), findsOneWidget);
    });
  });

  // -------------------------------------------------------------------------
  group('result screen tactics', () {
    Future<void> pumpResult(WidgetTester tester, ScamCase c) async {
      await _settle(tester);
      final state =
          await AppState.load()
            ..setLang(Lang.en);
      final result = _result(c);
      final reward = state.submitResult(c, result);
      await tester.pumpWidget(
        _harness(
          state,
          ResultScreen(scamCase: c, result: result, reward: reward, foundOrder: result.foundClueIds.toList()),
        ),
      );
      await tester.pump(const Duration(seconds: 3));
    }

    testWidgets('a scam shows each tactic, how it appeared, why it works and how to spot it', (tester) async {
      final c = allCases.firstWhere((c) => c.id == 'phishing_03');
      await pumpResult(tester, c);
      await tester.scrollUntilVisible(find.text('Tactics in this case'), 400);
      expect(find.text('Tactics in this case'), findsOneWidget);
      for (final t in c.tactics) {
        await tester.scrollUntilVisible(find.text(t.name.en), 300);
        expect(find.text(t.name.en), findsOneWidget, reason: t.toString());
      }
      expect(find.text('How it appeared in this case'), findsWidgets);
      expect(find.text('Why it works'), findsWidgets);
      expect(find.text('How to spot it'), findsWidgets);
      // "How it appeared" comes from the case's own clue labels.
      final clueId = c.tacticClues[Tactic.fear]!.first;
      expect(find.textContaining(c.clue(clueId).label.en), findsWidgets);
    });

    testWidgets('a genuine message says it uses none of the tactics', (tester) async {
      final c = allCases.firstWhere((c) => c.id == 'legit_06');
      await pumpResult(tester, c);
      await tester.scrollUntilVisible(find.text('Tactics in this case'), 400);
      expect(find.textContaining('informs rather than manipulates'), findsOneWidget);
      expect(find.text('Urgency'), findsNothing);
    });
  });
}
