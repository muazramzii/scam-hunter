import 'package:flutter/foundation.dart';

import '../l10n/lang.dart';

/// The moments TILIK celebrates, from the smallest to the biggest. The order is
/// the priority: when several happen at once, the later one wins.
enum CelebrationKind {
  caseComplete(L('Kes selesai! Kerja yang hebat!', 'Case closed! Great work!')),
  highScore(L('Skor cemerlang! Tahniah!', 'Brilliant score! Congratulations!')),
  dailyChallenge(L('Cabaran harian selesai!', 'Daily challenge done!')),
  achievement(L('Pencapaian baharu!', 'New achievement!')),
  levelUp(L('Naik tahap! Anda makin tajam.', 'Level up! You\'re getting sharper.')),
  chapterComplete(L('Bab selesai! Bersedia untuk seterusnya?', 'Chapter complete! Ready for the next one?'));

  const CelebrationKind(this.caption);

  /// Shown beside TILIK, so the celebration never depends on the picture alone.
  final L caption;

  /// Bigger moments get a larger and longer celebration.
  bool get strong => index >= CelebrationKind.highScore.index && this != CelebrationKind.dailyChallenge;

  /// Progress milestones that may follow each other in one sequence.
  bool get isMilestone =>
      this == CelebrationKind.achievement || this == CelebrationKind.levelUp || this == CelebrationKind.chapterComplete;
}

/// One celebration to play. [id] says which real event it belongs to, so the
/// same event can never play twice. [lead] is the wait before it starts.
/// [onHome] events play in Home's daily challenge card; the others play beside
/// TILIK on the result screen.
class CelebrationEvent {
  const CelebrationEvent({required this.kind, required this.id, this.lead = Duration.zero, this.onHome = false});

  final CelebrationKind kind;
  final String id;
  final Duration lead;
  final bool onHome;

  CelebrationEvent withLead(Duration d) => CelebrationEvent(kind: kind, id: id, lead: d, onHome: onHome);
}

/// Holds what is playing and what is waiting. It remembers every event it has
/// accepted for the rest of the session, so rebuilds, returning to a screen or
/// a repeated request cannot replay a celebration.
class CelebrationController extends ChangeNotifier {
  final Set<String> _accepted = {};
  final List<CelebrationEvent> _queue = [];
  CelebrationEvent? _active;

  /// The celebration being played now, or null.
  CelebrationEvent? get active => _active;

  int get waiting => _queue.length;

  bool hasAccepted(String id) => _accepted.contains(id);

  /// Queues events that have not been accepted before. Returns how many were new.
  int enqueue(Iterable<CelebrationEvent> events) {
    var added = 0;
    for (final e in events) {
      if (!_accepted.add(e.id)) continue;
      _queue.add(e);
      added++;
    }
    if (added > 0 && _active == null) _startNext();
    return added;
  }

  /// The player calls this when an event has finished playing.
  void finish(String id) {
    if (_active?.id != id) return;
    _active = null;
    _startNext();
  }

  /// Stops everything. Events already accepted stay accepted, so they do not
  /// come back later.
  void cancel() {
    if (_active == null && _queue.isEmpty) return;
    _queue.clear();
    _active = null;
    notifyListeners();
  }

  /// Forgets what has been accepted (after the player resets their progress).
  void reset() {
    _accepted.clear();
    cancel();
  }

  void _startNext() {
    if (_queue.isEmpty) {
      notifyListeners();
      return;
    }
    _active = _queue.removeAt(0);
    notifyListeners();
  }
}
