import '../l10n/lang.dart';
import 'tilik_expression.dart';

/// Things that happen in the game that TILIK, the sound and the UI can react
/// to. Reactions are driven by these events, never by widget rebuilds.
enum GameEvent {
  welcome,
  caseStarted,
  evidenceOpened,
  firstClueFound,
  clueFound,
  goodSignFound,
  decoySelected,
  hintUsed,
  allEvidenceFound,
  verdictCorrect,
  verdictIncorrect,
  actionBest,
  actionOkay,
  actionBad,
  caseCompleted,
  levelUp,
  achievementUnlocked,
  chapterCompleted,
}

/// The short spoken lines TILIK can say. Each has a caption, so the game never
/// depends on sound.
enum TilikVoice {
  letsInvestigate(L('Jom siasat!', 'Let\'s investigate!')),
  checkLink(L('Cuba periksa pautan ini.', 'Check this link.')),
  goodFind(L('Bagus, jumpa petunjuk!', 'Good find!')),
  neverShareOtp(L('Jangan kongsi OTP.', 'Never share your OTP.')),
  verifyFirst(L('Semak dahulu, jangan panik.', 'Verify first. Don\'t panic.')),
  caseClosed(L('Kes selesai!', 'Case closed!'));

  const TilikVoice(this.caption);
  final L caption;
}

/// What TILIK shows and says for one event.
class MascotReaction {
  const MascotReaction(this.expression, this.line, {this.voice});

  final TilikExpression expression;
  final L line;

  /// Optional spoken version of the reaction.
  final TilikVoice? voice;

  /// TILIK looking at the evidence with the player. The quietest reaction: every
  /// other one may interrupt it, and it interrupts none of them.
  bool get isThinking => expression == TilikExpression.thinking;
}

/// What TILIK says on Home. A new player is welcomed to the game; a returning
/// one gets the [GameEvent.welcome] line instead. Both end on [homeRestLine],
/// which stays in the bubble.
const homeHelloLine = L('Hai, Penyiasat!', 'Hey, Investigator!');
const homeWelcomeLine = L('Selamat datang ke Scam Hunter!', 'Welcome to Scam Hunter!');
const homeRestLine = L('Jom siasat kes hari ini!', 'Let\'s investigate today\'s case!');

/// Reactions per event, in the order they are used so the same line is not
/// repeated on every tap. All lines are supportive: a mistake is a learning
/// moment, never something to be ashamed of.
const Map<GameEvent, List<MascotReaction>> mascotReactions = {
  GameEvent.welcome: [
    MascotReaction(
      TilikExpression.happy,
      L('Hai, Penyiasat! Sedia untuk kes hari ini?', 'Hey, Investigator! Ready for today\'s case?'),
    ),
  ],
  GameEvent.caseStarted: [
    MascotReaction(
      TilikExpression.idle,
      L('Jom siasat! Ketik apa yang meragukan.', 'Let\'s investigate! Tap what looks doubtful.'),
      voice: TilikVoice.letsInvestigate,
    ),
  ],
  // One line per kind of evidence, in the order of EvidenceKind: SMS, chat,
  // call, email, website. The kind is all that decides the line, so TILIK never
  // hints at the verdict.
  GameEvent.evidenceOpened: [
    MascotReaction(TilikExpression.thinking, L('Cuba baca dengan teliti.', 'Read it carefully.')),
    MascotReaction(TilikExpression.thinking, L('Apa yang kamu perasan?', 'What do you notice?')),
    MascotReaction(TilikExpression.thinking, L('Hmm... mari kita periksa.', 'Hmm... let\'s take a closer look.')),
    MascotReaction(TilikExpression.thinking, L('Setiap bukti perlu diperiksa.', 'Every piece of evidence matters.')),
    MascotReaction(TilikExpression.thinking, L('Jangan terburu-buru membuat keputusan.', 'Don\'t rush your decision.')),
  ],
  GameEvent.firstClueFound: [
    MascotReaction(
      TilikExpression.foundClue,
      L('Bagus! Kita jumpa satu petunjuk.', 'Nice! We found a clue.'),
      voice: TilikVoice.goodFind,
    ),
  ],
  GameEvent.clueFound: [
    MascotReaction(TilikExpression.suspicious, L('Hmm, yang itu memang mencurigakan.', 'Hmm, that one is suspicious.')),
    MascotReaction(TilikExpression.happy, L('Mata yang tajam! Teruskan.', 'Sharp eyes! Keep going.')),
    MascotReaction(TilikExpression.foundClue, L('Satu lagi petunjuk dijumpai.', 'Another clue found.')),
  ],
  GameEvent.goodSignFound: [
    MascotReaction(
      TilikExpression.legitimate,
      L('Tanda yang baik. Ini menyokong mesej yang sah.', 'A good sign. This supports a genuine message.'),
    ),
  ],
  GameEvent.decoySelected: [
    MascotReaction(
      TilikExpression.encouraging,
      L(
        'Nampak pelik, tetapi ini belum cukup untuk buktikan ia scam.',
        'It looks unusual, but that alone doesn\'t prove it\'s a scam.',
      ),
    ),
    MascotReaction(
      TilikExpression.encouraging,
      L('Tak mengapa. Cuba bahagian lain.', 'That\'s okay. Try another part.'),
    ),
  ],
  GameEvent.hintUsed: [
    MascotReaction(
      TilikExpression.hint,
      L('Cuba periksa bahagian ini dengan lebih dekat.', 'Take a closer look at this part.'),
    ),
  ],
  GameEvent.allEvidenceFound: [
    MascotReaction(
      TilikExpression.proud,
      L('Semua bukti sudah dijumpai. Bersedia membuat keputusan?', 'All the evidence is found. Ready to decide?'),
    ),
  ],
  GameEvent.verdictCorrect: [
    MascotReaction(
      TilikExpression.happy,
      L('Tepat sekali! Bukti menyokong keputusan itu.', 'Exactly! The evidence supports that decision.'),
    ),
  ],
  GameEvent.verdictIncorrect: [
    MascotReaction(
      TilikExpression.encouraging,
      L('Tak mengapa. Mari kita lihat bukti sekali lagi.', 'That\'s okay. Let\'s look at the evidence again.'),
      voice: TilikVoice.verifyFirst,
    ),
  ],
  GameEvent.actionBest: [
    MascotReaction(
      TilikExpression.celebrating,
      L('Kes selesai! Kerja yang hebat!', 'Case closed! Great work!'),
      voice: TilikVoice.caseClosed,
    ),
  ],
  GameEvent.actionOkay: [
    MascotReaction(
      TilikExpression.encouraging,
      L('Selamat, tetapi ada pilihan yang lebih baik.', 'Safe, but there is a better option.'),
    ),
  ],
  GameEvent.actionBad: [
    MascotReaction(
      TilikExpression.encouraging,
      L('Tak mengapa. Mari lihat pilihan yang lebih selamat.', 'That\'s okay. Let\'s look at a safer option.'),
    ),
  ],
  GameEvent.caseCompleted: [
    MascotReaction(
      TilikExpression.celebrating,
      L('Kes selesai! Kerja yang hebat!', 'Case closed! Great work!'),
      voice: TilikVoice.caseClosed,
    ),
  ],
  GameEvent.levelUp: [
    MascotReaction(
      TilikExpression.proud,
      L('Naik tahap! Anda makin tajam menyiasat.', 'Level up! You\'re getting sharper.'),
    ),
  ],
  GameEvent.achievementUnlocked: [
    MascotReaction(TilikExpression.proud, L('Pencapaian baharu! Tahniah!', 'New achievement! Congratulations!')),
  ],
  GameEvent.chapterCompleted: [
    MascotReaction(
      TilikExpression.celebrating,
      L('Bab selesai! Bersedia untuk yang seterusnya?', 'Chapter complete! Ready for the next one?'),
    ),
  ],
};
