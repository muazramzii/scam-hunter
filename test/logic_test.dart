import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/data/cases.dart';
import 'package:scam_hunter/logic/investigation.dart';
import 'package:scam_hunter/logic/progression.dart';
import 'package:scam_hunter/logic/scoring.dart';
import 'package:scam_hunter/models/case_model.dart';

void main() {
  final c = allCases.first;

  group('scoring', () {
    test('perfect run scores 100 and 3 stars', () {
      final b = scoreAttempt(
        scamCase: c,
        foundCount: c.clues.length,
        falseFlags: 0,
        hintsUsed: 0,
        verdictCorrect: true,
        actionQuality: ActionQuality.best,
      );
      expect(b.total, 100);
      expect(starsFor(b.total), 3);
    });

    test('penalties are capped and the total never goes below 0', () {
      final b = scoreAttempt(
        scamCase: c,
        foundCount: 0,
        falseFlags: 50,
        hintsUsed: 3,
        verdictCorrect: false,
        actionQuality: ActionQuality.bad,
      );
      expect(b.penalty, Scoring.maxFalseFlagPenalty + 3 * Scoring.hintPenalty);
      expect(b.total, 0);
      expect(starsFor(b.total), 0);
    });

    test('okay action earns partial points', () {
      final b = scoreAttempt(
        scamCase: c,
        foundCount: c.clues.length,
        falseFlags: 0,
        hintsUsed: 0,
        verdictCorrect: true,
        actionQuality: ActionQuality.okay,
      );
      expect(b.total, 50 + 25 + Scoring.okayActionPoints);
    });
  });

  group('levels', () {
    test('thresholds', () {
      expect(levelForXp(0), 1);
      expect(levelForXp(99), 1);
      expect(levelForXp(100), 2);
      expect(levelForXp(249), 2);
      expect(levelForXp(250), 3);
      expect(levelForXp(1800), 10);
      expect(xpToNextLevel(200), 50);
      expect(levelProgress(175), closeTo(0.5, 1e-9));
    });

    test('levels keep going past 10 with the top title', () {
      expect(levelForXp(2099), 10);
      expect(levelForXp(2100), 11);
      expect(levelTitle(10).en, 'Anti-Scam Legend');
      expect(levelTitle(14).en, 'Anti-Scam Legend');
    });

    test('every level up to 10 has its own title', () {
      final titles = {for (var l = 1; l <= 10; l++) levelTitle(l).en};
      expect(titles.length, 10);
    });
  });

  group('investigation', () {
    test('finding clues, misses and repeats', () {
      final ctrl = InvestigationController(c);
      final clueSeg = c.allSegs.firstWhere((s) => s.clue != null);
      final decoy = c.allSegs.firstWhere((s) => s.clue == null);

      expect(ctrl.tap(clueSeg), TapOutcome.foundClue);
      expect(ctrl.tap(clueSeg), TapOutcome.alreadyFound);
      expect(ctrl.tap(decoy), TapOutcome.miss);
      expect(ctrl.tap(decoy), TapOutcome.alreadyChecked);
      expect(ctrl.foundCount, 1);
      expect(ctrl.falseFlags, 1);
    });

    test('hint points at an unfound clue and clears once found', () {
      final ctrl = InvestigationController(c);
      final clue = ctrl.nextHintClue!;
      ctrl.useHint(clue);
      expect(ctrl.hintClueId, clue.id);
      ctrl.tap(c.allSegs.firstWhere((s) => s.clue == clue.id));
      expect(ctrl.hintClueId, isNull);
      expect(ctrl.nextHintClue?.id, isNot(clue.id));
    });
  });

  test('daily mission rotates by date', () {
    final a = MissionType.forDate(DateTime(2026, 11, 15));
    final b = MissionType.forDate(DateTime(2026, 11, 16));
    expect(a, isNot(b));
    expect(MissionType.forDate(DateTime(2026, 11, 15, 23, 59)), a);
  });
}
