import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/cases.dart';
import '../l10n/lang.dart';
import '../logic/progression.dart';
import '../logic/scoring.dart';
import '../models/case_model.dart';

class CaseProgress {
  const CaseProgress({this.bestScore = 0, this.stars = 0, this.completed = false, this.attempts = 0});

  final int bestScore;
  final int stars;
  final bool completed;
  final int attempts;

  Map<String, dynamic> toJson() => {'b': bestScore, 's': stars, 'c': completed, 'a': attempts};

  factory CaseProgress.fromJson(Map<String, dynamic> j) => CaseProgress(
        bestScore: j['b'] as int? ?? 0,
        stars: j['s'] as int? ?? 0,
        completed: j['c'] as bool? ?? false,
        attempts: j['a'] as int? ?? 0,
      );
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

  static Future<AppState> load({DateTime Function()? clock}) async {
    final prefs = await SharedPreferences.getInstance();
    final s = AppState._(prefs, clock: clock);
    s._read();
    return s;
  }

  void _read() {
    final p = _prefs;
    final langCode = p.getString(_kLang);
    _lang = langCode == null ? null : Lang.fromCode(langCode);
    _name = p.getString(_kName) ?? '';
    _onboarded = p.getBool(_kOnboarded) ?? false;
    _xp = p.getInt(_kXp) ?? 0;
    _coins = p.getInt(_kCoins) ?? Rewards.startingCoins;
    _avatarId = p.getString(_kAvatar) ?? avatars.first.id;
    _ownedAvatars = (p.getStringList(_kOwnedAvatars) ?? const []).toSet();
    _progress = {};
    final raw = p.getString(_kProgress);
    if (raw != null) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        map.forEach((k, v) => _progress[k] = CaseProgress.fromJson(v as Map<String, dynamic>));
      } on FormatException {
        _progress = {};
      }
    }
    _achievements = (p.getStringList(_kAchievements) ?? const [])
        .map((n) => Achievement.values.where((a) => a.name == n))
        .expand((e) => e)
        .toSet();
    _totalRedFlags = p.getInt(_kRedFlags) ?? 0;
    _sound = p.getBool(_kSound) ?? true;
    _vibration = p.getBool(_kVibration) ?? true;
    _reduceMotion = p.getBool(_kReduceMotion) ?? false;
    _largeText = p.getBool(_kLargeText) ?? false;
    _music = p.getBool(_kMusic) ?? false;
    _missionDate = p.getString(_kMissionDate) ?? '';
    _missionProgress = p.getInt(_kMissionProgress) ?? 0;
    _missionClaimed = p.getBool(_kMissionClaimed) ?? false;
    _companion = p.getBool(_kCompanion) ?? true;
    _voice = p.getBool(_kVoice) ?? true;
    _volume = (p.getDouble(_kVolume) ?? 1.0).clamp(0.0, 1.0);
    _storyIntros = p.getBool(_kStoryIntros) ?? true;
    _storySeen = (p.getStringList(_kStorySeen) ?? const []).toSet();
  }

  Future<void> _save() async {
    final p = _prefs;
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
    ]);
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
    final done = allCases.where((c) => progressFor(c).completed && progressFor(c).bestScore < 90).toList()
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
    final coinsGained = firstClear
        ? r.stars * Rewards.coinsPerStar
        : max(0, r.stars - prev.stars) * Rewards.coinsPerStar;

    _xp += xpGained;
    _coins += coinsGained;
    _progress[c.id] = CaseProgress(
      bestScore: max(prev.bestScore, r.score),
      stars: max(prev.stars, r.stars),
      completed: true,
      attempts: prev.attempts + 1,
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

  // ---- Reset -------------------------------------------------------------------

  /// Clears game progress. Language, nickname and settings are kept.
  void resetProgress() {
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
    _changed();
  }
}
