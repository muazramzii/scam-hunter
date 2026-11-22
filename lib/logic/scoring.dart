import '../models/case_model.dart';

/// Outcome of one attempt at a case.
class CaseResult {
  const CaseResult({
    required this.caseId,
    required this.foundClueIds,
    required this.falseFlags,
    required this.hintsUsed,
    required this.verdictCorrect,
    required this.actionIndex,
    required this.breakdown,
  });

  final String caseId;
  final Set<String> foundClueIds;
  final int falseFlags;
  final int hintsUsed;
  final bool verdictCorrect;
  final int actionIndex;
  final ScoreBreakdown breakdown;

  int get score => breakdown.total;
  int get stars => starsFor(score);
}

class ScoreBreakdown {
  const ScoreBreakdown({
    required this.evidence,
    required this.verdict,
    required this.action,
    required this.penalty,
  });

  final int evidence;
  final int verdict;
  final int action;
  final int penalty;

  int get total => (evidence + verdict + action - penalty).clamp(0, 100);
}

class Scoring {
  static const evidenceMax = 50;
  static const verdictPoints = 25;
  static const bestActionPoints = 25;
  static const okayActionPoints = 12;
  static const falseFlagPenalty = 3;
  static const maxFalseFlagPenalty = 15;
  static const hintPenalty = 5;
}

ScoreBreakdown scoreAttempt({
  required ScamCase scamCase,
  required int foundCount,
  required int falseFlags,
  required int hintsUsed,
  required bool verdictCorrect,
  required ActionQuality actionQuality,
}) {
  final total = scamCase.clues.length;
  final evidence = total == 0 ? Scoring.evidenceMax : (Scoring.evidenceMax * foundCount / total).round();
  final action = switch (actionQuality) {
    ActionQuality.best => Scoring.bestActionPoints,
    ActionQuality.okay => Scoring.okayActionPoints,
    ActionQuality.bad => 0,
  };
  final flagPenalty = (falseFlags * Scoring.falseFlagPenalty).clamp(0, Scoring.maxFalseFlagPenalty);
  return ScoreBreakdown(
    evidence: evidence,
    verdict: verdictCorrect ? Scoring.verdictPoints : 0,
    action: action,
    penalty: flagPenalty + hintsUsed * Scoring.hintPenalty,
  );
}

int starsFor(int score) {
  if (score >= 90) return 3;
  if (score >= 70) return 2;
  if (score >= 40) return 1;
  return 0;
}
