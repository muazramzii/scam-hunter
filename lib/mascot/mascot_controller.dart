import 'package:flutter/foundation.dart';

import '../models/case_model.dart' show EvidenceKind;
import 'mascot_reactions.dart';
import 'tilik_expression.dart';

/// Holds what TILIK is currently showing and saying.
///
/// Events cycle through each event's lines, so a player who finds six clues
/// does not read the same sentence six times, and the same line is never shown
/// twice in a row.
class MascotController extends ChangeNotifier {
  MascotController({GameEvent? start}) {
    if (start != null) onEvent(start);
  }

  final Map<GameEvent, int> _used = {};
  MascotReaction? _current;
  GameEvent? _lastEvent;
  int _stamp = 0;

  /// The reaction being shown, or null before anything has happened.
  MascotReaction? get reaction => _current;

  TilikExpression get expression => _current?.expression ?? TilikExpression.idle;

  /// Increases with every new reaction; lets widgets animate once per reaction.
  int get stamp => _stamp;

  /// The [stamp] of the last reaction TILIK acted out. Kept here rather than in
  /// the widget that shows him, so a reaction is not repeated when that widget is
  /// built anew (the player went to the decision page and came back).
  int shownStamp = 0;

  GameEvent? get lastEvent => _lastEvent;

  /// How many times each event has been handled (used by tests and variety).
  int countOf(GameEvent e) => _used[e] ?? 0;

  /// The player opened a piece of evidence of this [kind] for the first time.
  MascotReaction onEvidence(EvidenceKind kind) => _react(GameEvent.evidenceOpened, kind.index);

  /// Picks the reaction for [event] and notifies listeners. Returns it.
  MascotReaction onEvent(GameEvent event) => _react(event, _used[event] ?? 0);

  MascotReaction _react(GameEvent event, int wanted) {
    final options = mascotReactions[event]!;
    var index = wanted % options.length;
    // Never repeat the line that is already on screen.
    if (options.length > 1 && _current != null && options[index].line.ms == _current!.line.ms) {
      index = (index + 1) % options.length;
    }
    _used[event] = countOf(event) + 1;
    final pick = options[index];
    _current = pick;
    _lastEvent = event;
    _stamp++;
    notifyListeners();
    return pick;
  }
}
