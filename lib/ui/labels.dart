import '../l10n/gen/app_localizations.dart';
import '../models/case_model.dart';

String difficultyLabel(AppLocalizations s, Difficulty d) => switch (d) {
      Difficulty.easy => s.difficultyEasy,
      Difficulty.medium => s.difficultyMedium,
      Difficulty.hard => s.difficultyHard,
    };

/// "03" style case number.
String caseNo(int n) => n.toString().padLeft(2, '0');
