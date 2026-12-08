import '../logic/scoring.dart';
import '../state/app_state.dart';
import 'celebration.dart';

/// A score at or above this is a high score (three stars).
const highScoreThreshold = 90;

/// Gap before a second celebration follows the first.
const celebrationGap = Duration(milliseconds: 350);

/// Works out which celebrations a finished case deserves.
///
/// [riskyAction] is true when the player chose the unsafe action: TILIK does not
/// cheer the case itself then, although a real milestone still counts.
///
/// Everything that can happen at once (a chapter, a level, an achievement, the
/// daily challenge, a high score, a plain success) is ranked by importance and
/// only the top one plays. A second one follows only when both are progress
/// milestones (for example a chapter and a level), so a reward is never
/// celebrated three ways at the same time. The other rewards still appear as
/// text on the result screen.
///
/// Ids tie each celebration to its real event: the same chapter, level,
/// achievement, day or attempt always gives the same id.
List<CelebrationEvent> celebrationsFor({
  required RewardSummary reward,
  required CaseResult result,
  required int attempts,
  required String today,
  Duration lead = Duration.zero,
  bool riskyAction = false,
}) {
  final found = <CelebrationEvent>[];
  final chapter = reward.chapterCompleted;
  if (chapter != null) {
    found.add(CelebrationEvent(kind: CelebrationKind.chapterComplete, id: 'chapter:${chapter.number}'));
  }
  if (reward.leveledUp) {
    found.add(CelebrationEvent(kind: CelebrationKind.levelUp, id: 'level:${reward.levelAfter}'));
  }
  if (reward.newAchievements.isNotEmpty) {
    found.add(
      CelebrationEvent(kind: CelebrationKind.achievement, id: 'achievement:${reward.newAchievements.first.name}'),
    );
  }
  if (reward.missionCompleted) {
    found.add(CelebrationEvent(kind: CelebrationKind.dailyChallenge, id: 'daily:$today'));
  }
  // A plain success needs the right verdict and an action that was not unsafe.
  if (result.verdictCorrect && !riskyAction) {
    final high = result.score >= highScoreThreshold;
    found.add(
      CelebrationEvent(
        kind: high ? CelebrationKind.highScore : CelebrationKind.caseComplete,
        id: 'case:${result.caseId}:$attempts',
      ),
    );
  }
  if (found.isEmpty) return const [];
  found.sort((a, b) => b.kind.index.compareTo(a.kind.index));
  final first = found.first;
  final out = [first.withLead(lead)];
  if (first.kind.isMilestone && found.length > 1 && found[1].kind.isMilestone) {
    out.add(found[1].withLead(celebrationGap));
  }
  return out;
}

/// The celebration for a level reached outside a case (claiming the daily reward).
CelebrationEvent levelUpEvent(int level) =>
    CelebrationEvent(kind: CelebrationKind.levelUp, id: 'level:$level', onHome: true);
