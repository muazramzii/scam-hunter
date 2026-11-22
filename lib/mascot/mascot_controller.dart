import 'package:flutter/foundation.dart';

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

  GameEvent? get lastEvent => _lastEvent;

  /// How many times each event has been handled (used by tests and variety).
  int countOf(GameEvent e) => _used[e] ?? 0;

  /// Picks the reaction for [event] and notifies listeners. Returns it.
  MascotReaction onEvent(GameEvent event) {
    final options = mascotReactions[event]!;
    final n = _used[event] ?? 0;
    var index = n % options.length;
    // Never repeat the line that is already on screen.
    if (options.length > 1 && _current != null && options[index].line.ms == _current!.line.ms) {
      index = (index + 1) % options.length;
    }
    _used[event] = n + 1;
    final pick = options[index];
    _current = pick;
    _lastEvent = event;
    _stamp++;
    notifyListeners();
    return pick;
  }
}
