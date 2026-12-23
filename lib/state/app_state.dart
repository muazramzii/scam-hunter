import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/cases.dart';
import '../l10n/lang.dart';
import '../learn/challenge.dart';
import '../logic/progression.dart';
import '../logic/scoring.dart';
import '../mascot/celebration.dart';
import '../models/case_model.dart';

int _asInt(Object? v, [int fallback = 0]) => v is num ? v.toInt() : fallback;

/// The details of the most recent attempt at a case, for the Evidence Journal.
/// Only language-independent ids and numbers are stored, never translated text,
/// so switching language can never break a saved journal.
class LastAttempt {
  const LastAttempt({
    required this.foundClueIds,
    required this.falseFlags,
    required this.hintsUsed,
    required this.verdictCorrect,
    required this.actionIndex,
    required this.score,
  });

  final List<String> foundClueIds;
  final int falseFlags;
  final int hintsUsed;
  final bool verdictCorrect;
  final int actionIndex;
  final int score;

  Map<String, dynamic> toJson() => {
    'f': foundClueIds,
    'x': falseFlags,
    'h': hintsUsed,
    'v': verdictCorrect,
    'a': actionIndex,
    's': score,
  };

  /// Returns null when the data is damaged, so the journal simply shows less.
  static LastAttempt? fromJson(Object? j) {
    if (j is! Map) return null;
    final found = j['f'];
    if (found is! List) return null;
    return LastAttempt(
      foundClueIds: [
        for (final id in found)
          if (id is String) id,
      ],
      falseFlags: _asInt(j['x']),
      hintsUsed: _asInt(j['h']),
      verdictCorrect: j['v'] == true,
      actionIndex: _asInt(j['a']),
      score: _asInt(j['s']),
    );
  }
}

class CaseProgress {
  const CaseProgress({
    this.bestScore = 0,
    this.stars = 0,
    this.completed = false,
    this.attempts = 0,
    this.correctVerdicts = 0,
    this.judgedAttempts = 0,
    this.last,
  });

  final int bestScore;
  final int stars;
  final bool completed;
  final int attempts;

  /// Attempts where the scam-or-legitimate verdict was right (for mastery).
  final int correctVerdicts;

  /// Attempts whose verdict was recorded. Attempts made before V2 did not
  /// record it, so accuracy is only worked out from these.
  final int judgedAttempts;

  /// null for cases played before V2 and for damaged data.
  final LastAttempt? last;

  Map<String, dynamic> toJson() => {
    'b': bestScore,
    's': stars,
    'c': completed,
    'a': attempts,
    'cv': correctVerdicts,
    'jv': judgedAttempts,
    if (last != null) 'l': last!.toJson(),
  };

  factory CaseProgress.fromJson(Map<String, dynamic> j) => CaseProgress(
    bestScore: _asInt(j['b']).clamp(0, 100),
    stars: _asInt(j['s']).clamp(0, 3),
    completed: j['c'] == true,
    attempts: _asInt(j['a']).clamp(0, 1000000),
    correctVerdicts: _asInt(j['cv']).clamp(0, 1000000),
    judgedAttempts: _asInt(j['jv']).clamp(0, 1000000),
    last: LastAttempt.fromJson(j['l']),
  );
}

/// Local stats for Quick Scan. No XP or coins: it never touches progression.
class QuickScanStats {
  const QuickScanStats({
    this.rounds = 0,
    this.cleanRounds = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.sessions = 0,
  });

  final int rounds;

  /// Rounds with the right verdict and the safest action.
  final int cleanRounds;
  final int streak;
  final int bestStreak;
  final int sessions;

  Map<String, dynamic> toJson() => {'r': rounds, 'c': cleanRounds, 's': streak, 'b': bestStreak, 'n': sessions};

  factory QuickScanStats.fromJson(Object? j) {
    if (j is! Map) return const QuickScanStats();
    return QuickScanStats(
      rounds: _asInt(j['r']).clamp(0, 1000000),
      cleanRounds: _asInt(j['c']).clamp(0, 1000000),
      streak: _asInt(j['s']).clamp(0, 1000000),
      bestStreak: _asInt(j['b']).clamp(0, 1000000),
      sessions: _asInt(j['n']).clamp(0, 1000000),
    );
  }
}

/// Local stats for the Detective Challenge. It never gives XP or coins.
class ChallengeStats {
  const ChallengeStats({this.runs = 0, this.bestPercent = 0, this.bestStreak = 0, this.lastPercent = 0});

  final int runs;

  /// Best score as a percentage, so runs with different numbers of cases compare fairly.
  final int bestPercent;
  final int bestStreak;
  final int lastPercent;

  Map<String, dynamic> toJson() => {'n': runs, 'b': bestPercent, 's': bestStreak, 'l': lastPercent};

  factory ChallengeStats.fromJson(Object? j) {
    if (j is! Map) return const ChallengeStats();
    return ChallengeStats(
      runs: _asInt(j['n']).clamp(0, 1000000),
      bestPercent: _asInt(j['b']).clamp(0, 100),
      bestStreak: _asInt(j['s']).clamp(0, 1000000),
      lastPercent: _asInt(j['l']).clamp(0, 100),
    );
  }
}

/// What a submitted attempt earned, shown on the result screen.
class RewardSummary {
  const RewardSummary({
    required this.xpGained,
    required this.coinsGained,
    required this.levelBefore,
    required this.levelAfter,
    required this.newAchievements,
    required this.missionCompleted,
    required this.firstClear,
    this.chapterCompleted,
  });

  final int xpGained;
  final int coinsGained;
  final int levelBefore;
  final int levelAfter;
  final List<Achievement> newAchievements;
  final bool missionCompleted;
  final bool firstClear;

  /// The chapter this attempt finished for the first time, if any.
  final Chapter? chapterCompleted;

  bool get leveledUp => levelAfter > levelBefore;
}

/// Player profile, progress and settings, saved locally with
/// shared_preferences. Nothing leaves the device.
class AppState extends ChangeNotifier {
  AppState._(this._prefs, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final SharedPreferences _prefs;
  final DateTime Function() _clock;

  /// What TILIK is celebrating right now. Kept in memory only: it is about this session.
  final CelebrationController celebrations = CelebrationController();

  bool _homeGreeted = false;

  /// True the first time it is asked after the app starts, then false. TILIK's
  /// hello on Home uses it to play once per session, however often Home is
  /// rebuilt. In memory only, so the next session gets its own hello.
  bool takeHomeGreeting() {
    if (_homeGreeted) return false;
    return _homeGreeted = true;
  }

  static const _kLang = 'lang';
  static const _kName = 'name';
  static const _kOnboarded = 'onboarded';
  static const _kXp = 'xp';
  static const _kCoins = 'coins';
  static const _kAvatar = 'avatar';
  static const _kOwnedAvatars = 'ownedAvatars';
  static const _kProgress = 'progress';
  static const _kAchievements = 'achievements';
  static const _kRedFlags = 'redFlags';
  static const _kSound = 'sound';
  static const _kVibration = 'vibration';
  static const _kReduceMotion = 'reduceMotion';
  static const _kLargeText = 'largeText';
  static const _kMusic = 'music';
  static const _kMissionDate = 'missionDate';
  static const _kMissionProgress = 'missionProgress';
  static const _kMissionClaimed = 'missionClaimed';
  static const _kCompanion = 'companion';
  static const _kSchema = 'schema';
  static const _kQuickScan = 'quickScan';
  static const _kChallenge = 'challenge';
  static const _kVoice = 'voice';
  static const _kVolume = 'volume';
  static const _kStoryIntros = 'storyIntros';
  static const _kStorySeen = 'storySeen';

  Lang? _lang;
  String _name = '';
  bool _onboarded = false;
  int _xp = 0;
  int _coins = Rewards.startingCoins;
  String _avatarId = avatars.first.id;
  Set<String> _ownedAvatars = {};
  Map<String, CaseProgress> _progress = {};
  Set<Achievement> _achievements = {};
  int _totalRedFlags = 0;
  bool _sound = true;
  bool _vibration = true;
  bool _reduceMotion = false;
  bool _largeText = false;
  bool _music = false;
  String _missionDate = '';
  int _missionProgress = 0;
  bool _missionClaimed = false;
  bool _companion = true;
  bool _voice = true;
  double _volume = 1.0;
  bool _storyIntros = true;
  Set<String> _storySeen = {};
  QuickScanStats _quickScan = const QuickScanStats();
  ChallengeStats _challenge = const ChallengeStats();

  /// Version of the saved data. 1 = V1 (no version key), 2 = V2.
  static const schemaVersion = 2;

  /// The version found on disk when the app started (null for a fresh install).
  int? loadedSchema;

  static Future<AppState> load({DateTime Function()? clock}) async {
    final prefs = await SharedPreferences.getInstance();
    final s = AppState._(prefs, clock: clock);
    s._read();
    return s;
  }

  /// Reads one saved value. Anything missing, of the wrong type or otherwise
  /// damaged becomes [fallback]; a bad value must never stop the app starting.
  T _get<T>(T Function(SharedPreferences p) read, T fallback) {
    try {
      return read(_prefs);
    } catch (e) {
      debugPrint('Ignoring unreadable saved value: $e');
      return fallback;
    }
  }

  void _read() {
    loadedSchema = _get<int?>((p) => p.getInt(_kSchema), null);
    // V1 saves have no version key and the same shape minus the V2 additions,
    // which all default safely, so there is nothing to rewrite: they load as is.
    // A save from a newer version is read best-effort and never downgraded.
    final langCode = _get<String?>((p) => p.getString(_kLang), null);
    _lang = langCode == null ? null : Lang.fromCode(langCode);
    _name = _get<String?>((p) => p.getString(_kName), null) ?? '';
    _onboarded = _get<bool?>((p) => p.getBool(_kOnboarded), null) ?? false;
    _xp = (_get<int?>((p) => p.getInt(_kXp), null) ?? 0).clamp(0, 100000000);
    _coins = (_get<int?>((p) => p.getInt(_kCoins), null) ?? Rewards.startingCoins).clamp(0, 100000000);
    _avatarId = _get<String?>((p) => p.getString(_kAvatar), null) ?? avatars.first.id;
    _ownedAvatars = (_get<List<String>?>((p) => p.getStringList(_kOwnedAvatars), null) ?? const []).toSet();
    _progress = _readProgress();
    _achievements =
        (_get<List<String>?>((p) => p.getStringList(_kAchievements), null) ?? const [])
            .map((n) => Achievement.values.where((a) => a.name == n))
            .expand((e) => e)
            .toSet();
    _totalRedFlags = (_get<int?>((p) => p.getInt(_kRedFlags), null) ?? 0).clamp(0, 100000000);
    _sound = _get<bool?>((p) => p.getBool(_kSound), null) ?? true;
    _vibration = _get<bool?>((p) => p.getBool(_kVibration), null) ?? true;
    _reduceMotion = _get<bool?>((p) => p.getBool(_kReduceMotion), null) ?? false;
    _largeText = _get<bool?>((p) => p.getBool(_kLargeText), null) ?? false;
    _music = _get<bool?>((p) => p.getBool(_kMusic), null) ?? false;
    _missionDate = _get<String?>((p) => p.getString(_kMissionDate), null) ?? '';
    _missionProgress = _get<int?>((p) => p.getInt(_kMissionProgress), null) ?? 0;
    _missionClaimed = _get<bool?>((p) => p.getBool(_kMissionClaimed), null) ?? false;
    _companion = _get<bool?>((p) => p.getBool(_kCompanion), null) ?? true;
    _voice = _get<bool?>((p) => p.getBool(_kVoice), null) ?? true;
    final vol = _get<double?>((p) => p.getDouble(_kVolume), null) ?? 1.0;
    _volume = vol.isNaN || vol < 0 || vol > 1 ? 1.0 : vol;
    _storyIntros = _get<bool?>((p) => p.getBool(_kStoryIntros), null) ?? true;
    _storySeen = (_get<List<String>?>((p) => p.getStringList(_kStorySeen), null) ?? const []).toSet();
    _quickScan = _readQuickScan();
    _challenge = _readChallenge();
  }

  ChallengeStats _readChallenge() {
    final raw = _get<String?>((p) => p.getString(_kChallenge), null);
    if (raw == null) return const ChallengeStats();
    try {
      return ChallengeStats.fromJson(jsonDecode(raw));
    } on FormatException {
      return const ChallengeStats();
    }
  }

  /// Case progress is one JSON value. If it is damaged as a whole, the player
  /// starts that part fresh; if only one case is damaged, the others survive.
  Map<String, CaseProgress> _readProgress() {
    final raw = _get<String?>((p) => p.getString(_kProgress), null);
    if (raw == null) return {};
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return {};
      final result = <String, CaseProgress>{};
      map.forEach((k, v) {
        if (k is String && v is Map && allCases.any((c) => c.id == k)) {
          try {
            result[k] = CaseProgress.fromJson(Map<String, dynamic>.from(v));
          } catch (e) {
            debugPrint('Skipping damaged progress for $k: $e');
          }
        }
      });
      return result;
    } on FormatException {
      return {};
    }
  }

  QuickScanStats _readQuickScan() {
    final raw = _get<String?>((p) => p.getString(_kQuickScan), null);
    if (raw == null) return const QuickScanStats();
    try {
      return QuickScanStats.fromJson(jsonDecode(raw));
    } on FormatException {
      return const QuickScanStats();
    }
  }

  /// Writes everything. Case progress and the journal share one value, and
  /// the schema version is written last, so a half-finished save can never
  /// claim to be a newer format than it is.
  Future<void> _save() async {
    final p = _prefs;
    try {
      await Future.wait([
        if (_lang != null) p.setString(_kLang, _lang!.code),
        p.setString(_kName, _name),
        p.setBool(_kOnboarded, _onboarded),
        p.setInt(_kXp, _xp),
        p.setInt(_kCoins, _coins),
        p.setString(_kAvatar, _avatarId),
        p.setStringList(_kOwnedAvatars, _ownedAvatars.toList()),
        p.setString(_kProgress, jsonEncode(_progress.map((k, v) => MapEntry(k, v.toJson())))),
        p.setStringList(_kAchievements, _achievements.map((a) => a.name).toList()),
        p.setInt(_kRedFlags, _totalRedFlags),
        p.setBool(_kSound, _sound),
        p.setBool(_kVibration, _vibration),
        p.setBool(_kReduceMotion, _reduceMotion),
        p.setBool(_kLargeText, _largeText),
        p.setBool(_kMusic, _music),
        p.setString(_kMissionDate, _missionDate),
        p.setInt(_kMissionProgress, _missionProgress),
        p.setBool(_kMissionClaimed, _missionClaimed),
        p.setBool(_kCompanion, _companion),
        p.setBool(_kVoice, _voice),
        p.setDouble(_kVolume, _volume),
        p.setBool(_kStoryIntros, _storyIntros),
        p.setStringList(_kStorySeen, _storySeen.toList()),
        p.setString(_kQuickScan, jsonEncode(_quickScan.toJson())),
        p.setString(_kChallenge, jsonEncode(_challenge.toJson())),
      ]);
      final newest = (loadedSchema ?? 0) > schemaVersion ? loadedSchema! : schemaVersion;
      await p.setInt(_kSchema, newest);
    } catch (e) {
      debugPrint('Could not save progress: $e');
    }
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  // ---- Language & profile -------------------------------------------------

  bool get hasChosenLanguage => _lang != null;
  Lang get lang => _lang ?? Lang.ms;
  bool get onboarded => _onboarded;

  /// Changing language never touches progress.
  void setLang(Lang l) {
    _lang = l;
    _changed();
  }

  String get name => _name;
  void setName(String n) {
    _name = n.trim();
    _changed();
  }

  void completeOnboarding() {
    _onboarded = true;
    _changed();
  }

  int get xp => _xp;
  int get level => levelForXp(_xp);
  int get coins => _coins;

  AvatarItem get avatar => avatarById(_avatarId);
  bool ownsAvatar(AvatarItem a) => a.cost == 0 || _ownedAvatars.contains(a.id);

  /// Buys (if needed) and selects an avatar. Returns false if coins are short.
  bool selectAvatar(AvatarItem a) {
    if (!ownsAvatar(a)) {
      if (_coins < a.cost) return false;
      _coins -= a.cost;
      _ownedAvatars.add(a.id);
    }
    _avatarId = a.id;
    _changed();
    return true;
  }

  // ---- Settings ------------------------------------------------------------

  bool get sound => _sound;
  bool get vibration => _vibration;
  bool get reduceMotion => _reduceMotion;

  void setSound(bool v) {
    _sound = v;
    _changed();
  }

  void setVibration(bool v) {
    _vibration = v;
    _changed();
  }

  void setReduceMotion(bool v) {
    _reduceMotion = v;
    _changed();
  }

  bool get largeText => _largeText;
  void setLargeText(bool v) {
    _largeText = v;
    _changed();
  }

  /// Ambient music. Off by default: many players are on a bus or in class.
  bool get music => _music;
  void setMusic(bool v) {
    _music = v;
    _changed();
  }

  /// TILIK's spoken lines (short whistles, always captioned). Independent of
  /// sound effects and music.
  bool get voice => _voice;
  void setVoice(bool v) {
    _voice = v;
    _changed();
  }

  /// Master volume for effects, voice and music, 0 to 1.
  double get volume => _volume;
  void setVolume(double v) {
    _volume = v.clamp(0.0, 1.0);
    _changed();
  }

  /// TILIK's "says" bubble during investigations.
  bool get companion => _companion;
  void setCompanion(bool v) {
    _companion = v;
    _changed();
  }

  /// Comic story before each case. Players can also skip any single story.
  bool get storyIntros => _storyIntros;
  void setStoryIntros(bool v) {
    _storyIntros = v;
    _changed();
  }

  /// Whether this case's story has already been shown (or skipped).
  bool hasSeenStory(ScamCase c) => _storySeen.contains(c.id);
  void markStorySeen(ScamCase c) {
    if (_storySeen.add(c.id)) _changed();
  }

  /// Completed cases that still have room to improve, weakest first.
  List<ScamCase> get casesToReview {
    final done =
        allCases.where((c) => progressFor(c).completed && progressFor(c).bestScore < 90).toList()
          ..sort((a, b) => progressFor(a).bestScore.compareTo(progressFor(b).bestScore));
    return done.take(2).toList();
  }

  // ---- Cases -----------------------------------------------------------------

  CaseProgress progressFor(ScamCase c) => _progress[c.id] ?? const CaseProgress();

  bool isUnlocked(ScamCase c) {
    final i = allCases.indexOf(c);
    if (i <= 0) return true;
    return progressFor(allCases[i - 1]).completed;
  }

  int get casesCompleted => allCases.where((c) => progressFor(c).completed).length;

  /// The first unlocked case that hasn't been solved yet, or null if all are done.
  ScamCase? get nextCase {
    for (final c in allCases) {
      if (isUnlocked(c) && !progressFor(c).completed) return c;
    }
    return null;
  }

  ScamCase? caseAfter(ScamCase c) {
    final i = allCases.indexOf(c);
    return i >= 0 && i + 1 < allCases.length ? allCases[i + 1] : null;
  }

  int get totalRedFlags => _totalRedFlags;
  Set<Achievement> get achievements => Set.unmodifiable(_achievements);

  /// Pays for a hint. The first hint of each attempt is free.
  bool payForHint({required int hintsUsedSoFar}) {
    if (hintsUsedSoFar == 0) return true;
    if (_coins < Rewards.hintCost) return false;
    _coins -= Rewards.hintCost;
    _changed();
    return true;
  }

  RewardSummary submitResult(ScamCase c, CaseResult r) {
    _rollMissionIfNewDay();
    final levelBefore = level;
    final prev = progressFor(c);
    final firstClear = !prev.completed;

    final xpGained = firstClear ? r.score + Rewards.firstClearBonusXp : max(0, r.score - prev.bestScore);
    final coinsGained =
        firstClear ? r.stars * Rewards.coinsPerStar : max(0, r.stars - prev.stars) * Rewards.coinsPerStar;

    _xp += xpGained;
    _coins += coinsGained;
    _progress[c.id] = CaseProgress(
      bestScore: max(prev.bestScore, r.score),
      stars: max(prev.stars, r.stars),
      completed: true,
      attempts: prev.attempts + 1,
      correctVerdicts: prev.correctVerdicts + (r.verdictCorrect ? 1 : 0),
      judgedAttempts: prev.judgedAttempts + 1,
      last: LastAttempt(
        foundClueIds: r.foundClueIds.toList(),
        falseFlags: r.falseFlags,
        hintsUsed: r.hintsUsed,
        verdictCorrect: r.verdictCorrect,
        actionIndex: r.actionIndex,
        score: r.score,
      ),
    );

    final redFound = r.foundClueIds.where((id) => c.clue(id).kind == ClueKind.redFlag).length;
    _totalRedFlags += redFound;

    // Daily mission
    var missionCompleted = false;
    final mission = todaysMission;
    if (!_missionClaimed && _missionProgress < mission.target) {
      final add = switch (mission) {
        MissionType.findRedFlags => redFound,
        MissionType.completeCase => 1,
        MissionType.noHints => r.hintsUsed == 0 ? 1 : 0,
        MissionType.correctVerdicts => r.verdictCorrect ? 1 : 0,
      };
      _missionProgress = min(mission.target, _missionProgress + add);
      missionCompleted = _missionProgress >= mission.target;
    }

    // Achievements
    final before = Set.of(_achievements);
    _achievements.add(Achievement.firstCase);
    if (_totalRedFlags >= Achievement.scamSpotterTarget) _achievements.add(Achievement.scamSpotter);
    if (r.score >= 100) _achievements.add(Achievement.perfect);
    if (!c.isScam && r.verdictCorrect) _achievements.add(Achievement.notFooled);
    if (allCases.every((x) => progressFor(x).stars >= 2)) _achievements.add(Achievement.expert);
    final newAchievements = Achievement.values.where((a) => _achievements.contains(a) && !before.contains(a)).toList();

    final chapter = chapterFor(c);
    final chapterDone = firstClear && casesIn(chapter).every((x) => progressFor(x).completed);

    _changed();
    return RewardSummary(
      xpGained: xpGained,
      coinsGained: coinsGained,
      levelBefore: levelBefore,
      levelAfter: level,
      newAchievements: newAchievements,
      missionCompleted: missionCompleted,
      firstClear: firstClear,
      chapterCompleted: chapterDone ? chapter : null,
    );
  }

  // ---- Daily mission ----------------------------------------------------------

  void _rollMissionIfNewDay() {
    final today = dateKey(_clock());
    if (_missionDate != today) {
      _missionDate = today;
      _missionProgress = 0;
      _missionClaimed = false;
    }
  }

  MissionType get todaysMission => MissionType.forDate(_clock());

  int get missionProgress {
    _rollMissionIfNewDay();
    return _missionProgress;
  }

  bool get missionClaimed {
    _rollMissionIfNewDay();
    return _missionClaimed;
  }

  bool get canClaimMission => !missionClaimed && missionProgress >= todaysMission.target;

  void claimMission() {
    if (!canClaimMission) return;
    _missionClaimed = true;
    _coins += Rewards.missionCoins;
    _xp += Rewards.missionXp;
    _changed();
  }

  // ---- Quick Scan ----------------------------------------------------------

  QuickScanStats get quickScan => _quickScan;

  /// One Quick Scan round. A round is "clean" with the right verdict and the
  /// safest action; speed plays no part, so guessing can't be rewarded.
  void recordQuickScanRound({required bool verdictCorrect, required bool actionBest}) {
    final clean = verdictCorrect && actionBest;
    final streak = clean ? _quickScan.streak + 1 : 0;
    _quickScan = QuickScanStats(
      rounds: _quickScan.rounds + 1,
      cleanRounds: _quickScan.cleanRounds + (clean ? 1 : 0),
      streak: streak,
      bestStreak: max(_quickScan.bestStreak, streak),
      sessions: _quickScan.sessions,
    );
    _changed();
  }

  void completeQuickScanSession() {
    _quickScan = QuickScanStats(
      rounds: _quickScan.rounds,
      cleanRounds: _quickScan.cleanRounds,
      streak: _quickScan.streak,
      bestStreak: _quickScan.bestStreak,
      sessions: _quickScan.sessions + 1,
    );
    _changed();
  }

  // ---- Detective Challenge --------------------------------------------------

  ChallengeStats get challenge => _challenge;

  /// Saves a finished challenge. Returns true when it is a new best score.
  /// XP, coins and case progress are deliberately untouched.
  bool recordChallenge(ChallengeResult r) {
    final newBest = r.percent > _challenge.bestPercent;
    _challenge = ChallengeStats(
      runs: _challenge.runs + 1,
      bestPercent: newBest ? r.percent : _challenge.bestPercent,
      bestStreak: r.bestStreak > _challenge.bestStreak ? r.bestStreak : _challenge.bestStreak,
      lastPercent: r.percent,
    );
    _changed();
    return newBest;
  }

  // ---- Reset -------------------------------------------------------------------

  /// Clears game progress. Language, nickname and settings are kept.
  void resetProgress() {
    celebrations.reset();
    _xp = 0;
    _coins = Rewards.startingCoins;
    _avatarId = avatars.first.id;
    _ownedAvatars = {};
    _progress = {};
    _achievements = {};
    _totalRedFlags = 0;
    _missionDate = '';
    _missionProgress = 0;
    _missionClaimed = false;
    _storySeen = {};
    _quickScan = const QuickScanStats();
    _challenge = const ChallengeStats();
    _changed();
  }
}
