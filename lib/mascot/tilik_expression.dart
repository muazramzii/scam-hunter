import '../l10n/lang.dart';

/// The 12 poses of TILIK, the Malayan tapir detective. Each one is drawn as
/// vector art by [TilikPainter], so there is always a static version even when
/// animation is switched off or fails.
enum TilikExpression {
  idle('tilik_idle', L('TILIK berdiri dengan tenang', 'TILIK stands calmly')),
  happy('tilik_happy', L('TILIK tersenyum', 'TILIK smiles')),
  thinking('tilik_thinking', L('TILIK sedang berfikir', 'TILIK is thinking')),
  suspicious('tilik_suspicious', L('TILIK menyedari sesuatu yang tidak kena', 'TILIK notices something off')),
  surprised('tilik_surprised', L('TILIK terkejut', 'TILIK is surprised')),
  warning('tilik_warning', L('TILIK mengangkat tangan sebagai amaran', 'TILIK raises a hand to warn you')),
  foundClue('tilik_found_clue', L('TILIK menunjuk satu petunjuk', 'TILIK points at a clue')),
  hint('tilik_hint', L('TILIK memberi petunjuk', 'TILIK gives a hint')),
  encouraging('tilik_encouraging', L('TILIK memberi semangat', 'TILIK encourages you')),
  celebrating('tilik_celebrating', L('TILIK meraikan kejayaan', 'TILIK celebrates')),
  proud('tilik_proud', L('TILIK berbangga', 'TILIK is proud')),
  legitimate('tilik_legitimate', L('TILIK mengesahkan mesej ini sah', 'TILIK confirms the message is genuine'));

  const TilikExpression(this.id, this.description);

  /// Stable asset-style id from the V2 blueprint.
  final String id;

  /// Spoken to screen readers, so the mascot is never silent for them.
  final L description;

  /// An unknown id (for example from a future version) falls back to [idle].
  static TilikExpression fromId(String? id) =>
      TilikExpression.values.firstWhere((e) => e.id == id, orElse: () => TilikExpression.idle);
}
