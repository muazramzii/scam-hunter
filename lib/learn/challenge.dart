/// What happened in one round of Quick Scan or the Detective Challenge.
class RoundOutcome {
  const RoundOutcome({required this.verdictCorrect, required this.actionBest});

  final bool verdictCorrect;
  final bool actionBest;

  /// 1 point for the verdict and 1 for the safest action.
  int get points => (verdictCorrect ? 1 : 0) + (actionBest ? 1 : 0);

  /// Both right: the round counts toward the streak.
  bool get perfect => verdictCorrect && actionBest;
}

/// The result of a whole Detective Challenge. Pure arithmetic on the outcomes:
/// the same answers always give the same result, and time plays no part.
class ChallengeResult {
  const ChallengeResult({
    required this.points,
    required this.maxPoints,
    required this.percent,
    required this.perfectRounds,
    required this.bestStreak,
  });

  final int points;
  final int maxPoints;

  /// points / maxPoints, rounded to a whole number.
  final int percent;
  final int perfectRounds;

  /// The longest run of consecutive perfect rounds in this challenge.
  final int bestStreak;
}

ChallengeResult scoreChallenge(List<RoundOutcome> rounds) {
  var points = 0;
  var perfect = 0;
  var streak = 0;
  var best = 0;
  for (final r in rounds) {
    points += r.points;
    if (r.perfect) {
      perfect++;
      streak++;
      if (streak > best) best = streak;
    } else {
      streak = 0;
    }
  }
  final max = rounds.length * 2;
  return ChallengeResult(
    points: points,
    maxPoints: max,
    percent: max == 0 ? 0 : (100 * points / max).round(),
    perfectRounds: perfect,
    bestStreak: best,
  );
}
