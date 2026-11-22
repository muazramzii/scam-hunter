import 'package:flutter/foundation.dart';

import '../models/case_model.dart';

enum TapOutcome { foundClue, alreadyFound, miss, alreadyChecked }

/// The latest thing that happened, shown in the finding tray.
sealed class TrayEvent {
  const TrayEvent(this.stamp);
  final int stamp;
}

class FoundEvent extends TrayEvent {
  const FoundEvent(super.stamp, this.clue, this.seg);
  final Clue clue;
  final Seg seg;
}

class MissEvent extends TrayEvent {
  const MissEvent(super.stamp, this.seg);
  final Seg seg;
}

class RepeatEvent extends TrayEvent {
  const RepeatEvent(super.stamp);
}

class HintEvent extends TrayEvent {
  const HintEvent(super.stamp, this.clue);
  final Clue clue;
}

/// Tracks one attempt at examining a case's evidence.
class InvestigationController extends ChangeNotifier {
  InvestigationController(this.scamCase);

  final ScamCase scamCase;

  final List<String> _foundOrder = [];
  final Set<int> _checkedDecoys = {};
  int _falseFlags = 0;
  int _hintsUsed = 0;
  String? _hintClueId;
  TrayEvent? _event;
  int _stamp = 0;

  List<String> get foundOrder => List.unmodifiable(_foundOrder);
  Set<String> get found => _foundOrder.toSet();
  int get foundCount => _foundOrder.length;
  int get totalClues => scamCase.clues.length;
  int get falseFlags => _falseFlags;
  int get hintsUsed => _hintsUsed;
  String? get hintClueId => _hintClueId;
  bool get allFound => foundCount == totalClues;
  TrayEvent? get event => _event;

  bool isFound(String clueId) => _foundOrder.contains(clueId);
  bool isCheckedDecoy(Seg seg) => _checkedDecoys.contains(seg.uid);

  /// 1-based order in which the clue was found; this is its evidence number.
  int numberOf(String clueId) => _foundOrder.indexOf(clueId) + 1;

  /// The clue found most recently, used to animate its mark once.
  String? get latestClueId => _event is FoundEvent ? (_event as FoundEvent).clue.id : null;

  TapOutcome tap(Seg seg) {
    final clueId = seg.clue;
    if (clueId != null) {
      if (isFound(clueId)) {
        _emit(RepeatEvent(++_stamp));
        return TapOutcome.alreadyFound;
      }
      _foundOrder.add(clueId);
      if (_hintClueId == clueId) _hintClueId = null;
      _emit(FoundEvent(++_stamp, scamCase.clue(clueId), seg));
      return TapOutcome.foundClue;
    }
    if (_checkedDecoys.contains(seg.uid)) {
      _emit(RepeatEvent(++_stamp));
      return TapOutcome.alreadyChecked;
    }
    _checkedDecoys.add(seg.uid);
    _falseFlags++;
    _emit(MissEvent(++_stamp, seg));
    return TapOutcome.miss;
  }

  /// The clue a hint would point at next, or null if everything is found.
  Clue? get nextHintClue {
    for (final c in scamCase.clues) {
      if (!isFound(c.id)) return c;
    }
    return null;
  }

  void useHint(Clue clue) {
    _hintsUsed++;
    _hintClueId = clue.id;
    _emit(HintEvent(++_stamp, clue));
  }

  void _emit(TrayEvent e) {
    _event = e;
    notifyListeners();
  }
}
