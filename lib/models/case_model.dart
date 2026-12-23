import 'package:flutter/material.dart';

import '../l10n/lang.dart';
import '../learn/tactics.dart';

enum Category {
  parcel(L('Penipuan Penghantaran Parcel', 'Parcel Delivery Scam'), Icons.local_shipping_outlined),
  job(L('Penipuan Tawaran Kerja', 'Job Scam'), Icons.work_outline),
  phishing(L('Pancingan Data', 'Phishing'), Icons.phishing),
  shopping(L('Beli-belah Palsu', 'Fake Online Shopping'), Icons.shopping_bag_outlined),
  impersonation(L('Penyamaran Identiti', 'Impersonation Scam'), Icons.theater_comedy_outlined),
  investment(L('Penipuan Pelaburan', 'Investment Scam'), Icons.trending_up),
  otp(L('Kecurian Kod OTP', 'OTP Theft'), Icons.password),
  romance(L('Penipuan Percintaan', 'Romance Scam'), Icons.favorite_border),
  loan(L('Pinjaman Segera Palsu', 'Fake Instant Loan'), Icons.request_quote_outlined),
  apk(L('Fail APK Berbahaya', 'Malicious APK File'), Icons.android_outlined),
  // Named neutrally on purpose: the label must not give the verdict away.
  legit(L('Notifikasi Bank', 'Bank Alert'), Icons.notifications_none_rounded),
  interview(L('Emel Temu Duga', 'Interview Email'), Icons.mark_email_unread_outlined);

  const Category(this.label, this.icon);

  final L label;
  final IconData icon;
}

enum Difficulty { easy, medium, hard }

enum ClueKind { redFlag, goodSign }

/// Something worth noticing in the evidence. Several segments may point at the
/// same clue (e.g. a button and the URL shown under it).
class Clue {
  const Clue({
    required this.id,
    required this.kind,
    required this.label,
    required this.explanation,
    required this.hint,
  });

  final String id;
  final ClueKind kind;
  final L label;
  final L explanation;
  final L hint;
}

/// A tappable piece of evidence text. Either points at a [Clue] or is a normal
/// part of the message, optionally with a [note] explaining why it isn't a
/// warning sign on its own.
class Seg {
  Seg(this.text, {this.clue, this.note, this.linkDomain, this.linkUrl}) : uid = _next++;

  static int _next = 0;

  final int uid;
  final L text;
  final String? clue;
  final L? note;

  /// For links: the part of the address that decides where it really goes
  /// (e.g. "parcel-verify.xyz"). Links are simulated and never opened.
  final String? linkDomain;

  /// Full address when the visible text is not the address (e.g. a button).
  final String? linkUrl;

  bool get isLink => linkDomain != null;

  /// The address shown when the player inspects this link.
  String linkAddress(Lang lang) => linkUrl ?? text.of(lang);
}

// ---------------------------------------------------------------------------
// Evidence artifacts: what the player examines.
// ---------------------------------------------------------------------------

/// What the player is looking at. Says nothing about whether it is genuine.
enum EvidenceKind { sms, chat, call, email, website }

sealed class Artifact {
  const Artifact(this.tabLabel);
  final L tabLabel;

  EvidenceKind get kind;

  /// Every tappable segment in this artifact.
  Iterable<Seg> get segs;
}

/// [call] shows a phone call as a transcript: the caller's lines are incoming.
enum ChatStyle { sms, messenger, call }

class ChatMessage {
  const ChatMessage({required this.segs, this.incoming = true, this.time = ''});
  final List<Seg> segs;
  final bool incoming;
  final String time;
}

class ChatArtifact extends Artifact {
  const ChatArtifact({
    required L tabLabel,
    required this.style,
    required this.contact,
    required this.contactSub,
    required this.messages,
    this.dayLabel,
  }) : super(tabLabel);

  final ChatStyle style;
  final Seg contact;
  final Seg? contactSub;
  final List<ChatMessage> messages;
  final L? dayLabel;

  @override
  EvidenceKind get kind => switch (style) {
    ChatStyle.sms => EvidenceKind.sms,
    ChatStyle.messenger => EvidenceKind.chat,
    ChatStyle.call => EvidenceKind.call,
  };

  /// The player's own (outgoing) messages aren't tappable.
  @override
  Iterable<Seg> get segs => [
    contact,
    if (contactSub != null) contactSub!,
    for (final m in messages)
      if (m.incoming) ...m.segs,
  ];
}

enum BlockType { heading, text, small, button, quote, banner }

class Block {
  const Block(this.type, this.segs);
  final BlockType type;
  final List<Seg> segs;
}

class EmailArtifact extends Artifact {
  const EmailArtifact({
    required L tabLabel,
    required this.fromName,
    required this.fromAddress,
    required this.to,
    required this.subject,
    required this.body,
    this.time = '',
  }) : super(tabLabel);

  final Seg fromName;
  final Seg fromAddress;
  final Seg to;
  final List<Seg> subject;
  final List<Block> body;
  final String time;

  @override
  EvidenceKind get kind => EvidenceKind.email;

  @override
  Iterable<Seg> get segs => [fromName, fromAddress, to, ...subject, for (final b in body) ...b.segs];
}

class WebArtifact extends Artifact {
  const WebArtifact({
    required L tabLabel,
    required this.url,
    required this.siteName,
    required this.body,
    this.isApp = false,
  }) : super(tabLabel);

  final Seg url;
  final L siteName;
  final List<Block> body;

  /// Rendered as an app screen (no address bar) rather than a browser.
  final bool isApp;

  @override
  EvidenceKind get kind => EvidenceKind.website;

  @override
  Iterable<Seg> get segs => [if (!isApp) url, for (final b in body) ...b.segs];
}

// ---------------------------------------------------------------------------

enum ActionQuality { best, okay, bad }

class ActionOption {
  const ActionOption(this.text, this.quality, this.feedback);
  final L text;
  final ActionQuality quality;
  final L feedback;
}

class ScamCase {
  const ScamCase({
    required this.id,
    required this.number,
    required this.category,
    required this.difficulty,
    required this.title,
    required this.summary,
    required this.background,
    required this.objective,
    required this.artifacts,
    required this.clues,
    required this.isScam,
    required this.verdictExplanation,
    required this.actions,
    required this.tips,
    this.tacticClues = const {},
  });

  final String id;
  final int number;
  final Category category;
  final Difficulty difficulty;
  final L title;
  final L summary;
  final L background;
  final L objective;
  final List<Artifact> artifacts;
  final List<Clue> clues;
  final bool isScam;
  final L verdictExplanation;
  final List<ActionOption> actions;
  final List<L> tips;

  /// The manipulation tactics this case shows, each with the ids of the clues
  /// where it appears. Empty for genuine messages. This is the only place a
  /// case's tactics are recorded.
  final Map<Tactic, List<String>> tacticClues;

  List<Tactic> get tactics => tacticClues.keys.toList();

  Clue clue(String id) => clues.firstWhere((c) => c.id == id);

  int get redFlagCount => clues.where((c) => c.kind == ClueKind.redFlag).length;

  /// Every tappable segment across all artifacts.
  Iterable<Seg> get allSegs => artifacts.expand((a) => a.segs);

  /// Index of the first artifact containing a segment for [clueId].
  int artifactIndexFor(String clueId) {
    final i = artifacts.indexWhere((a) => a.segs.any((s) => s.clue == clueId));
    return i < 0 ? 0 : i;
  }
}

/// A category shown in the case list as "coming soon".
class UpcomingCase {
  const UpcomingCase(this.category);
  final Category category;
}

/// A group of cases played in order. A chapter opens when the last case of
/// the previous chapter is solved, because cases unlock one after another.
class Chapter {
  const Chapter({required this.number, required this.title, required this.summary, required this.caseIds});

  final int number;
  final L title;
  final L summary;
  final List<String> caseIds;
}
