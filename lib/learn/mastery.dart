import 'package:flutter/material.dart';

import '../data/cases.dart';
import '../l10n/lang.dart';
import '../models/case_model.dart';
import '../state/app_state.dart';

/// Scam families shown in Knowledge Mastery. Cases are grouped by category;
/// the two genuine-message categories share one group on purpose, because
/// "recognising what is real" is one skill.
enum MasteryGroup {
  phishing(Icons.phishing, L('Pancingan data', 'Phishing'), [Category.phishing]),
  parcel(Icons.local_shipping_outlined, L('Penghantaran parcel', 'Parcel delivery'), [Category.parcel]),
  job(Icons.work_outline, L('Tawaran kerja', 'Job scams'), [Category.job]),
  shopping(Icons.shopping_bag_outlined, L('Beli-belah palsu', 'Fake shopping'), [Category.shopping]),
  impersonation(Icons.theater_comedy_outlined, L('Penyamaran', 'Impersonation'), [Category.impersonation]),
  romance(Icons.favorite_border, L('Penipuan percintaan', 'Romance scams'), [Category.romance]),
  investment(Icons.trending_up, L('Penipuan pelaburan', 'Investment scams'), [Category.investment]),
  otp(Icons.password, L('OTP dan pengambilalihan akaun', 'OTP and account takeover'), [Category.otp]),
  legit(Icons.verified_outlined, L('Mengenal mesej yang sah', 'Recognising genuine messages'), [
    Category.legit,
    Category.interview,
  ]);

  const MasteryGroup(this.icon, this.name, this.categories);

  final IconData icon;
  final L name;
  final List<Category> categories;
}

enum MasteryLevel {
  starting(L('Baru bermula', 'Just starting')),
  growing(L('Berkembang', 'Growing')),
  skilled(L('Mahir', 'Skilled')),
  expert(L('Pakar', 'Expert'));

  const MasteryLevel(this.label);
  final L label;

  /// Same thresholds as the case stars: 40, 70 and 90.
  static MasteryLevel forAverage(int average) {
    if (average >= 90) return expert;
    if (average >= 70) return skilled;
    if (average >= 40) return growing;
    return starting;
  }
}

/// One line of Knowledge Mastery. Every number is plain arithmetic on the
/// player's own results, so it can be explained in one sentence:
/// - average: the mean of the best scores of the group's cases, counting a
///   case that has not been played as 0;
/// - accuracy: right verdicts divided by the attempts whose verdict was
///   recorded (null until there is one; attempts from before V2 have none).
class MasteryRow {
  const MasteryRow({
    required this.group,
    required this.cases,
    required this.solved,
    required this.average,
    required this.accuracy,
  });

  final MasteryGroup group;
  final List<ScamCase> cases;
  final int solved;
  final int average;
  final int? accuracy;

  MasteryLevel get level => MasteryLevel.forAverage(average);
}

List<MasteryRow> masteryRows(CaseProgress Function(ScamCase) progressOf) {
  final rows = <MasteryRow>[];
  for (final g in MasteryGroup.values) {
    final cases = allCases.where((c) => g.categories.contains(c.category)).toList();
    if (cases.isEmpty) continue;
    var sum = 0;
    var solved = 0;
    var judged = 0;
    var correct = 0;
    for (final c in cases) {
      final p = progressOf(c);
      sum += p.completed ? p.bestScore : 0;
      if (p.completed) solved++;
      judged += p.judgedAttempts;
      correct += p.correctVerdicts.clamp(0, p.judgedAttempts);
    }
    rows.add(
      MasteryRow(
        group: g,
        cases: cases,
        solved: solved,
        average: (sum / cases.length).round(),
        accuracy: judged == 0 ? null : (100 * correct / judged).round(),
      ),
    );
  }
  return rows;
}
