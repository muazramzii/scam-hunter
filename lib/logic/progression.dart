import 'package:flutter/material.dart';

import '../l10n/lang.dart';

// ---------------------------------------------------------------------------
// Levels
// ---------------------------------------------------------------------------

/// XP needed to reach each level from 1 to 10. Ten cases give up
/// to 1,200 XP, so a good first run lands around level 7 and the last levels
/// come from daily challenges and replays for a better score.
const _levelXp = [0, 100, 250, 400, 600, 800, 1000, 1250, 1500, 1800];

/// Levels past the table keep going, 300 XP apart, with the top title.
const _xpPerLevelAfterTable = 300;

/// XP needed to reach [level].
int xpForLevel(int level) {
  if (level <= 1) return 0;
  if (level <= _levelXp.length) return _levelXp[level - 1];
  return _levelXp.last + (level - _levelXp.length) * _xpPerLevelAfterTable;
}

int levelForXp(int xp) {
  var level = 1;
  while (xp >= xpForLevel(level + 1)) {
    level++;
  }
  return level;
}

/// Progress through the current level, 0..1.
double levelProgress(int xp) {
  final level = levelForXp(xp);
  final start = xpForLevel(level);
  final end = xpForLevel(level + 1);
  return (xp - start) / (end - start);
}

int xpToNextLevel(int xp) => xpForLevel(levelForXp(xp) + 1) - xp;

const _titles = [
  L('Pelatih', 'Trainee'),
  L('Penyiasat Muda', 'Junior Investigator'),
  L('Penyiasat', 'Investigator'),
  L('Detektif', 'Detective'),
  L('Detektif Kanan', 'Senior Detective'),
  L('Inspektor Siber', 'Cyber Inspector'),
  L('Pemburu Scam', 'Scam Hunter'),
  L('Pemburu Elit', 'Elite Hunter'),
  L('Pakar Forensik', 'Forensics Expert'),
  L('Legenda Anti-Scam', 'Anti-Scam Legend'),
];

L levelTitle(int level) => _titles[(level - 1).clamp(0, _titles.length - 1)];

// ---------------------------------------------------------------------------
// Rewards
// ---------------------------------------------------------------------------

class Rewards {
  static const firstClearBonusXp = 20;
  static const coinsPerStar = 10;
  static const hintCost = 10;
  static const startingCoins = 30;
  static const missionCoins = 20;
  static const missionXp = 30;
}

// ---------------------------------------------------------------------------
// Achievements
// ---------------------------------------------------------------------------

enum Achievement {
  firstCase(
    L('Kes Pertama Selesai', 'First Case Completed'),
    L('Selesaikan kes pertama anda.', 'Solve your first case.'),
    Icons.flag_outlined,
  ),
  scamSpotter(
    L('Pengesan Scam', 'Scam Spotter'),
    L('Temui 15 tanda amaran secara keseluruhan.', 'Find 15 red flags in total.'),
    Icons.search,
  ),
  perfect(
    L('Siasatan Sempurna', 'Perfect Investigation'),
    L('Dapatkan 100 markah dalam satu kes.', 'Score 100 on a case.'),
    Icons.workspace_premium_outlined,
  ),
  notFooled(
    L('Tidak Mudah Panik', 'Calm Under Pressure'),
    L('Kenal pasti dengan betul mesej yang sah.', 'Correctly identify a legitimate message.'),
    Icons.verified_outlined,
  ),
  expert(
    L('Pakar Keselamatan Digital', 'Digital Safety Expert'),
    L('Selesaikan semua kes dengan markah sekurang-kurangnya 70.', 'Solve every case with a score of at least 70.'),
    Icons.shield_outlined,
  );

  const Achievement(this.title, this.description, this.icon);

  final L title;
  final L description;
  final IconData icon;

  static const scamSpotterTarget = 15;
}

// ---------------------------------------------------------------------------
// Daily missions
// ---------------------------------------------------------------------------

enum MissionType {
  findRedFlags(
    3,
    L('Temui 3 tanda amaran dalam mana-mana kes.', 'Find 3 red flags in any case.'),
  ),
  completeCase(
    1,
    L('Selesaikan 1 kes hari ini.', 'Solve 1 case today.'),
  ),
  noHints(
    1,
    L('Selesaikan 1 kes tanpa menggunakan petunjuk.', 'Solve 1 case without using a hint.'),
  ),
  correctVerdicts(
    2,
    L('Beri kesimpulan yang tepat dalam 2 kes.', 'Give the correct verdict in 2 cases.'),
  );

  const MissionType(this.target, this.description);

  final int target;
  final L description;

  /// The mission of the day rotates deterministically by date.
  static MissionType forDate(DateTime date) {
    final day = DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(2026)).inDays;
    return MissionType.values[day % MissionType.values.length];
  }
}

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

// ---------------------------------------------------------------------------
// Avatars (cosmetic, bought with coins)
// ---------------------------------------------------------------------------

/// Avatars differ by glyph only; colour stays reserved for evidence and action.
class AvatarItem {
  const AvatarItem(this.id, this.icon, this.cost);
  final String id;
  final IconData icon;
  final int cost;
}

const avatars = <AvatarItem>[
  AvatarItem('detective', Icons.person_search_rounded, 0),
  AvatarItem('shield', Icons.shield_rounded, 0),
  AvatarItem('fingerprint', Icons.fingerprint_rounded, 30),
  AvatarItem('radar', Icons.radar_rounded, 50),
  AvatarItem('eye', Icons.visibility_rounded, 80),
  AvatarItem('lock', Icons.lock_rounded, 120),
];

AvatarItem avatarById(String id) => avatars.firstWhere((a) => a.id == id, orElse: () => avatars.first);
