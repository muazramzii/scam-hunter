import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/data/cases.dart';
import 'package:scam_hunter/l10n/lang.dart';
import 'package:scam_hunter/logic/progression.dart';
import 'package:scam_hunter/logic/scoring.dart';
import 'package:scam_hunter/models/case_model.dart';
import 'package:scam_hunter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

CaseResult _result(
  ScamCase c, {
  int found = -1,
  bool verdict = true,
  ActionQuality action = ActionQuality.best,
  int hints = 0,
}) {
  final n = found < 0 ? c.clues.length : found;
  final b = scoreAttempt(
    scamCase: c,
    foundCount: n,
    falseFlags: 0,
    hintsUsed: hints,
    verdictCorrect: verdict,
    actionQuality: action,
  );
  return CaseResult(
    caseId: c.id,
    foundClueIds: c.clues.take(n).map((x) => x.id).toSet(),
    falseFlags: 0,
    hintsUsed: hints,
    verdictCorrect: verdict,
    actionIndex: c.actions.indexWhere((a) => a.quality == action),
    breakdown: b,
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('first case is unlocked, the rest unlock in order', () async {
    final app = await AppState.load();
    expect(app.isUnlocked(allCases[0]), isTrue);
    expect(app.isUnlocked(allCases[1]), isFalse);
    app.submitResult(allCases[0], _result(allCases[0], found: 1, verdict: false, action: ActionQuality.bad));
    expect(app.isUnlocked(allCases[1]), isTrue);
    expect(app.nextCase, allCases[1]);
  });

  test('rewards: first clear vs replay', () async {
    final app = await AppState.load();
    final c = allCases[0];
    final low = _result(c, found: 2, action: ActionQuality.okay);
    final r1 = app.submitResult(c, low);
    expect(r1.firstClear, isTrue);
    expect(r1.xpGained, low.score + Rewards.firstClearBonusXp);
    expect(r1.newAchievements, contains(Achievement.firstCase));

    // Same score again: nothing extra.
    final r2 = app.submitResult(c, low);
    expect(r2.xpGained, 0);
    expect(r2.coinsGained, 0);

    // Better score: only the improvement counts.
    final perfect = _result(c);
    final r3 = app.submitResult(c, perfect);
    expect(r3.xpGained, 100 - low.score);
    expect(r3.newAchievements, contains(Achievement.perfect));
    expect(app.progressFor(c).bestScore, 100);
    expect(app.progressFor(c).attempts, 3);
  });

  test('progress survives a restart and a language change', () async {
    final app = await AppState.load();
    app.setLang(Lang.en);
    app.submitResult(allCases[0], _result(allCases[0]));
    final xp = app.xp;
    app.setLang(Lang.ms);
    expect(app.xp, xp);
    await Future<void>.delayed(Duration.zero);

    final reloaded = await AppState.load();
    expect(reloaded.lang, Lang.ms);
    expect(reloaded.xp, xp);
    expect(reloaded.progressFor(allCases[0]).completed, isTrue);
    expect(reloaded.achievements, contains(Achievement.firstCase));
  });

  test('first hint is free, then costs coins', () async {
    final app = await AppState.load();
    final start = app.coins;
    expect(app.payForHint(hintsUsedSoFar: 0), isTrue);
    expect(app.coins, start);
    expect(app.payForHint(hintsUsedSoFar: 1), isTrue);
    expect(app.coins, start - Rewards.hintCost);
  });

  test('daily mission completes, can be claimed once and resets next day', () async {
    // Perfect runs satisfy every mission type, so this works whatever today's mission is.
    var now = DateTime(2026, 11, 16);
    final app = await AppState.load(clock: () => now);
    final mission = app.todaysMission;
    for (var i = 0; i < allCases.length && !app.canClaimMission; i++) {
      app.submitResult(allCases[i], _result(allCases[i]));
    }
    expect(app.missionProgress, mission.target);
    final coins = app.coins;
    app.claimMission();
    expect(app.coins, coins + Rewards.missionCoins);
    expect(app.missionClaimed, isTrue);
    app.claimMission();
    expect(app.coins, coins + Rewards.missionCoins);

    now = DateTime(2026, 11, 17);
    expect(app.missionClaimed, isFalse);
    expect(app.missionProgress, 0);
  });

  test('legit case verdict unlocks Calm Under Pressure; all cases unlock expert', () async {
    final app = await AppState.load();
    for (final c in allCases) {
      app.submitResult(c, _result(c));
    }
    expect(app.achievements, containsAll(Achievement.values));
  });

  test('solving the last case of a chapter reports the chapter once', () async {
    final app = await AppState.load();
    final first = chapters.first;
    final firstCases = casesIn(first);
    for (final c in firstCases.take(firstCases.length - 1)) {
      expect(app.submitResult(c, _result(c)).chapterCompleted, isNull);
    }
    final last = firstCases.last;
    expect(app.submitResult(last, _result(last)).chapterCompleted, first);
    // Replaying the case doesn't announce the chapter again.
    expect(app.submitResult(last, _result(last)).chapterCompleted, isNull);
    // The next chapter's first case is now open.
    expect(app.nextCase, casesIn(chapters[1]).first);
  });

  test('background music is off by default, saved, and survives a progress reset', () async {
    final app = await AppState.load();
    expect(app.music, isFalse);
    app.setMusic(true);
    await Future<void>.delayed(Duration.zero);
    final reloaded = await AppState.load();
    expect(reloaded.music, isTrue);
    reloaded.resetProgress();
    expect(reloaded.music, isTrue);
  });

  test('reset keeps language and nickname', () async {
    final app = await AppState.load();
    app.setLang(Lang.en);
    app.setName('Kucing');
    app.submitResult(allCases[0], _result(allCases[0]));
    app.resetProgress();
    expect(app.xp, 0);
    expect(app.casesCompleted, 0);
    expect(app.coins, Rewards.startingCoins);
    expect(app.lang, Lang.en);
    expect(app.name, 'Kucing');
  });
}
