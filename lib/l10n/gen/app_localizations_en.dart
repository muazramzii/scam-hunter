// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Scam Hunter';

  @override
  String get tagline => 'Investigate. Spot it. Stay safe.';

  @override
  String get continueLabel => 'Continue';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get done => 'Done';

  @override
  String coinsCount(int n) {
    return '$n coins';
  }

  @override
  String levelN(int n) {
    return 'Level $n';
  }

  @override
  String levelLine(int level, String title) {
    return 'Level $level · $title';
  }

  @override
  String xpProgress(int current, int target) {
    return '$current / $target XP';
  }

  @override
  String get languageHint => 'You can change the language anytime in Profile.';

  @override
  String get nameTitle => 'What should we call you?';

  @override
  String get nameHint => 'Use a nickname only. Don\'t enter your full name or other personal details.';

  @override
  String get nameLabel => 'Nickname';

  @override
  String get skip => 'Skip';

  @override
  String get startPlaying => 'Start playing';

  @override
  String get defaultName => 'Investigator';

  @override
  String get navHome => 'Home';

  @override
  String get navCases => 'Cases';

  @override
  String get navProfile => 'Profile';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingNoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String xpToNext(int n) {
    return '$n XP to the next level';
  }

  @override
  String caseOf(int n, int total) {
    return 'Case $n of $total';
  }

  @override
  String get startInvestigation => 'Start investigation';

  @override
  String get allSolvedTitle => 'Every case is solved';

  @override
  String get allSolvedBody => 'Replay any case to mark more evidence and raise your score.';

  @override
  String get browseCases => 'Browse all cases';

  @override
  String get reviewHeading => 'Worth another look';

  @override
  String get dailyChallenge => 'Daily challenge';

  @override
  String get claimReward => 'Claim 20 coins and 30 XP';

  @override
  String get rewardClaimed => 'Today\'s reward is claimed';

  @override
  String get rewardPending => 'Reward: 20 coins and 30 XP';

  @override
  String get statCases => 'cases solved';

  @override
  String get statEvidence => 'red flags found';

  @override
  String get statAchievements => 'achievements';

  @override
  String get casesTitle => 'Case files';

  @override
  String get filterAll => 'All';

  @override
  String get filterOpen => 'To solve';

  @override
  String get filterSolved => 'Solved';

  @override
  String lockedHint(String n) {
    return 'Solve case $n to unlock';
  }

  @override
  String bestScore(int score) {
    return 'Best $score';
  }

  @override
  String get notPlayed => 'Not played yet';

  @override
  String chapterHeading(int number, String title) {
    return 'Chapter $number · $title';
  }

  @override
  String chapterProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String chapterProgressLabel(int done, int total) {
    return '$done of $total cases solved';
  }

  @override
  String chapterSoon(int number) {
    return 'Chapter $number · Coming soon';
  }

  @override
  String get emptyFilter => 'No cases in this list.';

  @override
  String caseNumber(String n) {
    return 'Case $n';
  }

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String get background => 'Background';

  @override
  String get objective => 'Objective';

  @override
  String get howToPlay => 'How to play';

  @override
  String get howTo1 => 'Read the evidence carefully. Tap any sentence or part that catches your eye.';

  @override
  String get howTo2 => 'Important evidence gets a numbered mark. Tapping a normal part costs 3 points.';

  @override
  String get howTo3 => 'Give your verdict, scam or legit, then choose the safest action.';

  @override
  String evidenceProgress(int found, int total) {
    return '$found of $total found';
  }

  @override
  String get instructionIdle =>
      'Tap anything that looks suspicious, or anything that shows the message can be trusted.';

  @override
  String get redFlag => 'Red flag';

  @override
  String get trustSign => 'Trust sign';

  @override
  String get notSuspiciousTitle => 'Nothing suspicious here';

  @override
  String penaltyPoints(int n) {
    return '−$n points';
  }

  @override
  String get alreadyChecked => 'You already checked this part.';

  @override
  String get realDestination => 'Real destination';

  @override
  String get linkSimulated => 'Simulation. This link was not opened.';

  @override
  String get hint => 'Hint';

  @override
  String get hintFree => 'The first hint in each case is free.';

  @override
  String hintCost(int cost, int balance) {
    return 'This hint costs $cost coins. You have $balance.';
  }

  @override
  String get hintPenalty => 'Each hint costs 5 points.';

  @override
  String get useHint => 'Use hint';

  @override
  String get notEnoughCoins => 'Not enough coins for a hint.';

  @override
  String get noMoreHints => 'You\'ve found all the evidence.';

  @override
  String get makeDecision => 'Make decision';

  @override
  String get leaveTitle => 'Leave the investigation?';

  @override
  String get leaveBody => 'Progress on this case won\'t be saved.';

  @override
  String get leave => 'Leave';

  @override
  String get stay => 'Keep investigating';

  @override
  String get decisionTitle => 'Your decision';

  @override
  String get yourEvidence => 'Evidence you marked';

  @override
  String get noEvidenceYet => 'You haven\'t marked any evidence. You can still decide, or go back and investigate.';

  @override
  String get verdictQuestion => 'Scam or legit?';

  @override
  String get verdictScam => 'Scam';

  @override
  String get verdictScamSub => 'It\'s trying to deceive';

  @override
  String get verdictLegit => 'Legit';

  @override
  String get verdictLegitSub => 'It can be trusted';

  @override
  String get actionQuestion => 'What\'s the safest thing to do?';

  @override
  String get checkAnswer => 'Check answer';

  @override
  String get stampQuestion => 'SCAM?';

  @override
  String get stampScam => 'SCAM!';

  @override
  String get stampLegit => 'LEGIT!';

  @override
  String get outcomeCorrectScam => 'Correct. This is a scam.';

  @override
  String get outcomeCorrectLegit => 'Correct. This message is genuine.';

  @override
  String get outcomeWrongScam => 'Actually, this was a scam.';

  @override
  String get outcomeWrongLegit => 'Actually, this message was genuine.';

  @override
  String get scoreOutOf => 'out of 100';

  @override
  String get breakdownEvidence => 'Evidence';

  @override
  String get breakdownVerdict => 'Verdict';

  @override
  String get breakdownAction => 'Action';

  @override
  String get breakdownDeductions => 'Deductions';

  @override
  String xpEarned(int n) {
    return '+$n XP';
  }

  @override
  String coinsEarned(int n) {
    return '+$n coins';
  }

  @override
  String get noNewXp => 'No extra XP. Beat your best score to earn more.';

  @override
  String levelUp(int n, String title) {
    return 'Up to Level $n: $title.';
  }

  @override
  String achievementUnlocked(String title) {
    return 'New achievement: $title';
  }

  @override
  String chapterComplete(int number, String title) {
    return 'Chapter $number complete: $title';
  }

  @override
  String get missionDone => 'Daily challenge complete. Claim your reward on the home screen.';

  @override
  String get whatYouFound => 'What you found';

  @override
  String get whatYouMissed => 'What you missed';

  @override
  String get why => 'Why';

  @override
  String get yourAction => 'Your action';

  @override
  String get bestAction => 'Best action';

  @override
  String get safetyLesson => 'Safety lesson';

  @override
  String get tryAgain => 'Try again';

  @override
  String get nextCase => 'Next case';

  @override
  String get alsoRemember => 'Also remember';

  @override
  String get backHome => 'Back to home';

  @override
  String get disclaimer =>
      'Scam Hunter is educational material, not a substitute for reporting to the authorities. If you have been scammed, contact your bank and the National Scam Response Centre (NSRC) at 997 immediately.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get editName => 'Edit nickname';

  @override
  String get progressSection => 'Progress';

  @override
  String get rowCasesSolved => 'Cases solved';

  @override
  String get rowEvidence => 'Red flags found';

  @override
  String get rowTotalXp => 'Total XP';

  @override
  String get rowCoins => 'Coins';

  @override
  String get achievementsSection => 'Achievements';

  @override
  String get caseRecordSection => 'Case record';

  @override
  String get avatarSection => 'Avatar';

  @override
  String avatarCost(int n) {
    return '$n coins';
  }

  @override
  String avatarUnlockBody(int cost, int balance) {
    return 'Unlock this avatar for $cost coins? You have $balance.';
  }

  @override
  String avatarTooExpensive(int cost, int balance) {
    return 'You need $cost coins. You have $balance.';
  }

  @override
  String get unlock => 'Unlock';

  @override
  String get selected => 'Selected';

  @override
  String get settingsSection => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get sound => 'Sound effects';

  @override
  String get music => 'Background music';

  @override
  String get musicSub => 'A calm loop that plays while you use the app.';

  @override
  String get vibration => 'Vibration';

  @override
  String get accessibilitySection => 'Accessibility';

  @override
  String get reduceMotion => 'Reduce motion';

  @override
  String get reduceMotionSub => 'Transitions and effects happen instantly.';

  @override
  String get largerText => 'Larger text';

  @override
  String get largerTextSub => 'Make all text in the app bigger.';

  @override
  String get aboutSection => 'About';

  @override
  String get aboutApp => 'About Scam Hunter';

  @override
  String get resetProgress => 'Reset progress';

  @override
  String get resetConfirmTitle => 'Reset all progress?';

  @override
  String get resetConfirmBody =>
      'XP, coins, avatars, achievements and case records will be deleted. Language and nickname are kept. This can\'t be undone.';

  @override
  String get reset => 'Reset';

  @override
  String version(String v) {
    return 'Version $v';
  }

  @override
  String get aboutBody =>
      'Scam Hunter teaches you to spot online scams through simulated cases. All names, numbers, links and companies in this game are fictional.';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyNote =>
      'All data stays on your device. This app doesn\'t collect or send any personal information.';

  @override
  String get licences => 'Open-source licences';

  @override
  String get storySkip => 'Skip';

  @override
  String get storyNext => 'Next';

  @override
  String get storyDone => 'Done';

  @override
  String get storyReplay => 'Watch the story again';

  @override
  String storyPanel(int n, int total) {
    return 'Panel $n of $total';
  }

  @override
  String get tilikName => 'TILIK';

  @override
  String get tilikSays => 'TILIK says';

  @override
  String get tilikShow => 'Show TILIK';

  @override
  String get tilikHide => 'Hide TILIK';

  @override
  String get companion => 'TILIK companion';

  @override
  String get companionSub => 'TILIK adds short comments while you investigate.';

  @override
  String get storyIntros => 'Comic stories';

  @override
  String get storyIntrosSub => 'Show a short story before each case.';

  @override
  String get audioSection => 'Sound';

  @override
  String get voice => 'TILIK\'s voice';

  @override
  String get voiceSub => 'Short TILIK whistles. Every line has a caption.';

  @override
  String get volume => 'Volume';

  @override
  String volumePercent(int p) {
    return '$p%';
  }

  @override
  String get previewLabel => 'Hear a sample';

  @override
  String get previewEffect => 'Effect';

  @override
  String get previewVoice => 'Voice';

  @override
  String get previewMusic => 'Music';

  @override
  String get navLearn => 'Learn';

  @override
  String get learnTitle => 'Learn';

  @override
  String get learnIntro => 'Quick practice, your evidence record and safety guides, all without internet.';

  @override
  String get quickScanTitle => 'Quick Scan';

  @override
  String get quickScanSub => '3 short messages from cases you have solved. Accuracy matters more than speed.';

  @override
  String get quickScanLocked => 'Solve one case first to unlock Quick Scan.';

  @override
  String get quickScanStart => 'Start scan';

  @override
  String quickScanRound(int n, int total) {
    return 'Round $n of $total';
  }

  @override
  String get quickScanCheck => 'Check answer';

  @override
  String get quickScanNext => 'Next round';

  @override
  String get quickScanFinish => 'See summary';

  @override
  String get quickScanSummary => 'Scan summary';

  @override
  String quickScanResult(int n, int total) {
    return '$n of $total rounds fully correct';
  }

  @override
  String quickScanStreak(int n) {
    return 'Best streak: $n';
  }

  @override
  String quickScanSessions(int n) {
    return 'Scans completed: $n';
  }

  @override
  String get quickScanAgain => 'Scan again';

  @override
  String get quickScanNoXp => 'Quick Scan gives no XP or coins. It is just for practice.';

  @override
  String get verdictRight => 'Right verdict';

  @override
  String get verdictWrong => 'Not quite the right verdict';

  @override
  String get actionRight => 'The safest action';

  @override
  String get actionWrong => 'There was a safer action';

  @override
  String get journalTitle => 'Evidence Journal';

  @override
  String journalCount(int n) {
    return '$n cases recorded';
  }

  @override
  String get journalEmpty => 'Solve a case and its details will appear here.';

  @override
  String get journalNoDetails =>
      'This case was played before the journal existed. Play it again to record its details.';

  @override
  String get journalBest => 'Best score';

  @override
  String get journalLast => 'Last attempt';

  @override
  String journalAttempts(int n) {
    return 'Attempts: $n';
  }

  @override
  String get journalVerdict => 'Your verdict';

  @override
  String journalDecoys(int n) {
    return 'Normal parts tapped: $n';
  }

  @override
  String journalHints(int n) {
    return 'Hints used: $n';
  }

  @override
  String get journalHigher => 'Your best score is higher than your last attempt.';

  @override
  String get journalSame => 'Your last attempt is your best score.';

  @override
  String get journalEvidence => 'Evidence';

  @override
  String get masteryTitle => 'Knowledge Mastery';

  @override
  String get masterySub => 'Your scores by type of scam.';

  @override
  String get masteryFootnote =>
      'This is a summary of your own scores, not a scientific measure. The number is the average of your best scores for the cases in that group, and cases not played yet count as 0.';

  @override
  String masteryDetail(int avg, int solved, int total) {
    return 'Average best score $avg/100 · $solved of $total cases';
  }

  @override
  String masteryAccuracy(int p) {
    return 'Verdict accuracy $p%';
  }

  @override
  String get anatomyTitle => 'Scam Anatomy';

  @override
  String get anatomySub => '8 ways scammers work on your feelings.';

  @override
  String get anatomyExample => 'Example';

  @override
  String anatomySeen(String cases) {
    return 'In cases: $cases';
  }

  @override
  String get anatomyCase => 'Tactics in this case';

  @override
  String get kitTitle => 'Survival Kit';

  @override
  String get kitSub => 'Offline guides: before and after a scam.';

  @override
  String kitReviewed(String date) {
    return 'Last reviewed $date. Official numbers and procedures can change, so confirm on your bank\'s or the authorities\' official channels.';
  }

  @override
  String get kitSteps => 'Steps';

  @override
  String get tacticAppeared => 'How it appeared in this case';

  @override
  String get tacticWhy => 'Why it works';

  @override
  String get tacticSpot => 'How to spot it';

  @override
  String get anatomyIntro =>
      'Scammers use the same few tricks again and again. Learn the pattern, not just one example.';

  @override
  String anatomyCases(String cases) {
    return 'In cases: $cases';
  }

  @override
  String get anatomyNone => 'Not seen in the available cases yet.';

  @override
  String get journalShowAll => 'All the evidence in this case';

  @override
  String get journalMistake => 'Why that answer wasn\'t quite right';

  @override
  String get journalLessons => 'Safety lessons';

  @override
  String get journalOpen => 'Open this case again';

  @override
  String get kitEmergencyHint => 'The first steps if money has already been transferred';

  @override
  String get kitGuides => 'Guides';

  @override
  String get challengeTitle => 'Detective Challenge';

  @override
  String get challengeSub =>
      '5 random cases from the ones you have solved. Your score and streak are saved on this phone.';

  @override
  String get challengeLocked =>
      'Solve at least 2 cases first, including a genuine one, to unlock the Detective Challenge.';

  @override
  String get challengeStart => 'Start challenge';

  @override
  String get challengeIntroTilik => 'Five cases, no time pressure. Accuracy beats speed.';

  @override
  String challengeRound(int n, int total) {
    return 'Case $n of $total';
  }

  @override
  String challengePoints(int n) {
    return '$n points';
  }

  @override
  String challengeScore(int n, int total) {
    return 'Score: $n out of $total';
  }

  @override
  String challengeBest(int p) {
    return 'Best score: $p%';
  }

  @override
  String challengeStreak(int n) {
    return 'Best perfect streak: $n';
  }

  @override
  String challengeRuns(int n) {
    return 'Challenges completed: $n';
  }

  @override
  String get challengeSummary => 'Challenge result';

  @override
  String get challengeNewBest => 'New best score!';

  @override
  String get challengeAgain => 'Challenge again';

  @override
  String get challengeNoRewards =>
      'The Detective Challenge gives no XP or coins, so your first clear stays meaningful.';

  @override
  String get challengeRules =>
      'Each case: 1 point for the right verdict and 1 point for the safest action. A case with both right adds to your streak.';

  @override
  String get challengeCaseExplain => 'Why';
}
