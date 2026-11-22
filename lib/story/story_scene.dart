import '../l10n/lang.dart';
import '../mascot/tilik_expression.dart';

/// What the comic panel shows. Panels are drawn in code from the same
/// ink-and-flat-colour language as the rest of the app.
enum PanelArt { sms, chat, email, shop, bank, call, group, portal }

/// One comic panel of a case introduction.
class StoryScene {
  const StoryScene({
    required this.id,
    required this.art,
    required this.narration,
    this.dialogue,
    this.mascot = TilikExpression.idle,
    this.suggestedDuration = const Duration(seconds: 6),
    this.skippable = true,
  });

  final String id;
  final PanelArt art;

  /// The caption box: one short narrative beat.
  final L narration;

  /// TILIK's line. When null, TILIK does not appear in this panel.
  final L? dialogue;

  final TilikExpression mascot;

  /// About how long the panel takes to read. Used for pacing checks only; the
  /// player always advances themselves.
  final Duration suggestedDuration;

  /// Every scene can be skipped. The flag exists so a future scene could opt out
  /// for accessibility reasons, but none does.
  final bool skippable;

  /// Everything a screen reader needs for this panel.
  String semanticText(Lang lang, String tilikName) {
    final d = dialogue;
    return d == null ? narration.of(lang) : '${narration.of(lang)} $tilikName: ${d.of(lang)}';
  }
}
