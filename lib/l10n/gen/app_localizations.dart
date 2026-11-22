import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ms.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ms')
  ];

  /// No description provided for @appName.
  ///
  /// In ms, this message translates to:
  /// **'Scam Hunter'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In ms, this message translates to:
  /// **'Siasat. Kenal pasti. Kekal selamat.'**
  String get tagline;

  /// No description provided for @continueLabel.
  ///
  /// In ms, this message translates to:
  /// **'Teruskan'**
  String get continueLabel;

  /// No description provided for @cancel.
  ///
  /// In ms, this message translates to:
  /// **'Batal'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ms, this message translates to:
  /// **'Simpan'**
  String get save;

  /// No description provided for @done.
  ///
  /// In ms, this message translates to:
  /// **'Selesai'**
  String get done;

  /// No description provided for @coinsCount.
  ///
  /// In ms, this message translates to:
  /// **'{n} syiling'**
  String coinsCount(int n);

  /// No description provided for @levelN.
  ///
  /// In ms, this message translates to:
  /// **'Tahap {n}'**
  String levelN(int n);

  /// No description provided for @levelLine.
  ///
  /// In ms, this message translates to:
  /// **'Tahap {level} · {title}'**
  String levelLine(int level, String title);

  /// No description provided for @xpProgress.
  ///
  /// In ms, this message translates to:
  /// **'{current} / {target} XP'**
  String xpProgress(int current, int target);

  /// No description provided for @languageHint.
  ///
  /// In ms, this message translates to:
  /// **'Anda boleh menukar bahasa bila-bila masa dalam Profil.'**
  String get languageHint;

  /// No description provided for @nameTitle.
  ///
  /// In ms, this message translates to:
  /// **'Apa nama samaran anda?'**
  String get nameTitle;

  /// No description provided for @nameHint.
  ///
  /// In ms, this message translates to:
  /// **'Gunakan nama samaran sahaja. Jangan masukkan nama penuh atau maklumat peribadi.'**
  String get nameHint;

  /// No description provided for @nameLabel.
  ///
  /// In ms, this message translates to:
  /// **'Nama samaran'**
  String get nameLabel;

  /// No description provided for @skip.
  ///
  /// In ms, this message translates to:
  /// **'Langkau'**
  String get skip;

  /// No description provided for @startPlaying.
  ///
  /// In ms, this message translates to:
  /// **'Mula bermain'**
  String get startPlaying;

  /// No description provided for @defaultName.
  ///
  /// In ms, this message translates to:
  /// **'Penyiasat'**
  String get defaultName;

  /// No description provided for @navHome.
  ///
  /// In ms, this message translates to:
  /// **'Utama'**
  String get navHome;

  /// No description provided for @navCases.
  ///
  /// In ms, this message translates to:
  /// **'Kes'**
  String get navCases;

  /// No description provided for @navProfile.
  ///
  /// In ms, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @greetingMorning.
  ///
  /// In ms, this message translates to:
  /// **'Selamat pagi, {name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingNoon.
  ///
  /// In ms, this message translates to:
  /// **'Selamat tengah hari, {name}'**
  String greetingNoon(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In ms, this message translates to:
  /// **'Selamat petang, {name}'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In ms, this message translates to:
  /// **'Selamat malam, {name}'**
  String greetingEvening(String name);

  /// No description provided for @xpToNext.
  ///
  /// In ms, this message translates to:
  /// **'{n} XP lagi ke tahap seterusnya'**
  String xpToNext(int n);

  /// No description provided for @caseOf.
  ///
  /// In ms, this message translates to:
  /// **'Kes {n} daripada {total}'**
  String caseOf(int n, int total);

  /// No description provided for @startInvestigation.
  ///
  /// In ms, this message translates to:
  /// **'Mula siasatan'**
  String get startInvestigation;

  /// No description provided for @allSolvedTitle.
  ///
  /// In ms, this message translates to:
  /// **'Semua kes telah diselesaikan'**
  String get allSolvedTitle;

  /// No description provided for @allSolvedBody.
  ///
  /// In ms, this message translates to:
  /// **'Main semula mana-mana kes untuk menandakan lebih banyak bukti dan meningkatkan markah.'**
  String get allSolvedBody;

  /// No description provided for @browseCases.
  ///
  /// In ms, this message translates to:
  /// **'Lihat semua kes'**
  String get browseCases;

  /// No description provided for @reviewHeading.
  ///
  /// In ms, this message translates to:
  /// **'Layak dicuba semula'**
  String get reviewHeading;

  /// No description provided for @dailyChallenge.
  ///
  /// In ms, this message translates to:
  /// **'Cabaran harian'**
  String get dailyChallenge;

  /// No description provided for @claimReward.
  ///
  /// In ms, this message translates to:
  /// **'Tuntut 20 syiling dan 30 XP'**
  String get claimReward;

  /// No description provided for @rewardClaimed.
  ///
  /// In ms, this message translates to:
  /// **'Ganjaran hari ini sudah dituntut'**
  String get rewardClaimed;

  /// No description provided for @rewardPending.
  ///
  /// In ms, this message translates to:
  /// **'Ganjaran: 20 syiling dan 30 XP'**
  String get rewardPending;

  /// No description provided for @statCases.
  ///
  /// In ms, this message translates to:
  /// **'kes selesai'**
  String get statCases;

  /// No description provided for @statEvidence.
  ///
  /// In ms, this message translates to:
  /// **'tanda amaran ditemui'**
  String get statEvidence;

  /// No description provided for @statAchievements.
  ///
  /// In ms, this message translates to:
  /// **'pencapaian'**
  String get statAchievements;

  /// No description provided for @casesTitle.
  ///
  /// In ms, this message translates to:
  /// **'Fail kes'**
  String get casesTitle;

  /// No description provided for @filterAll.
  ///
  /// In ms, this message translates to:
  /// **'Semua'**
  String get filterAll;

  /// No description provided for @filterOpen.
  ///
  /// In ms, this message translates to:
  /// **'Belum selesai'**
  String get filterOpen;

  /// No description provided for @filterSolved.
  ///
  /// In ms, this message translates to:
  /// **'Selesai'**
  String get filterSolved;

  /// No description provided for @lockedHint.
  ///
  /// In ms, this message translates to:
  /// **'Selesaikan kes {n} untuk membuka'**
  String lockedHint(String n);

  /// No description provided for @bestScore.
  ///
  /// In ms, this message translates to:
  /// **'Terbaik {score}'**
  String bestScore(int score);

  /// No description provided for @notPlayed.
  ///
  /// In ms, this message translates to:
  /// **'Belum dimainkan'**
  String get notPlayed;

  /// No description provided for @chapterHeading.
  ///
  /// In ms, this message translates to:
  /// **'Bab {number} · {title}'**
  String chapterHeading(int number, String title);

  /// No description provided for @chapterProgress.
  ///
  /// In ms, this message translates to:
  /// **'{done}/{total}'**
  String chapterProgress(int done, int total);

  /// No description provided for @chapterProgressLabel.
  ///
  /// In ms, this message translates to:
  /// **'{done} daripada {total} kes selesai'**
  String chapterProgressLabel(int done, int total);

  /// No description provided for @chapterSoon.
  ///
  /// In ms, this message translates to:
  /// **'Bab {number} · Akan datang'**
  String chapterSoon(int number);

  /// No description provided for @emptyFilter.
  ///
  /// In ms, this message translates to:
  /// **'Tiada kes dalam senarai ini.'**
  String get emptyFilter;

  /// No description provided for @caseNumber.
  ///
  /// In ms, this message translates to:
  /// **'Kes {n}'**
  String caseNumber(String n);

  /// No description provided for @difficultyEasy.
  ///
  /// In ms, this message translates to:
  /// **'Mudah'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In ms, this message translates to:
  /// **'Sederhana'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In ms, this message translates to:
  /// **'Sukar'**
  String get difficultyHard;

  /// No description provided for @background.
  ///
  /// In ms, this message translates to:
  /// **'Latar belakang'**
  String get background;

  /// No description provided for @objective.
  ///
  /// In ms, this message translates to:
  /// **'Objektif'**
  String get objective;

  /// No description provided for @howToPlay.
  ///
  /// In ms, this message translates to:
  /// **'Cara bermain'**
  String get howToPlay;

  /// No description provided for @howTo1.
  ///
  /// In ms, this message translates to:
  /// **'Baca bukti dengan teliti. Ketik ayat atau bahagian yang menarik perhatian anda.'**
  String get howTo1;

  /// No description provided for @howTo2.
  ///
  /// In ms, this message translates to:
  /// **'Bukti penting akan ditandakan dengan nombor. Mengetik bahagian yang biasa menolak 3 markah.'**
  String get howTo2;

  /// No description provided for @howTo3.
  ///
  /// In ms, this message translates to:
  /// **'Buat kesimpulan, scam atau sah, kemudian pilih tindakan yang paling selamat.'**
  String get howTo3;

  /// No description provided for @evidenceProgress.
  ///
  /// In ms, this message translates to:
  /// **'Bukti {found} daripada {total}'**
  String evidenceProgress(int found, int total);

  /// No description provided for @instructionIdle.
  ///
  /// In ms, this message translates to:
  /// **'Ketik apa-apa yang kelihatan mencurigakan, atau yang menunjukkan mesej ini boleh dipercayai.'**
  String get instructionIdle;

  /// No description provided for @redFlag.
  ///
  /// In ms, this message translates to:
  /// **'Tanda amaran'**
  String get redFlag;

  /// No description provided for @trustSign.
  ///
  /// In ms, this message translates to:
  /// **'Tanda boleh dipercayai'**
  String get trustSign;

  /// No description provided for @notSuspiciousTitle.
  ///
  /// In ms, this message translates to:
  /// **'Tiada yang mencurigakan di sini'**
  String get notSuspiciousTitle;

  /// No description provided for @penaltyPoints.
  ///
  /// In ms, this message translates to:
  /// **'−{n} markah'**
  String penaltyPoints(int n);

  /// No description provided for @alreadyChecked.
  ///
  /// In ms, this message translates to:
  /// **'Anda sudah memeriksa bahagian ini.'**
  String get alreadyChecked;

  /// No description provided for @realDestination.
  ///
  /// In ms, this message translates to:
  /// **'Destinasi sebenar'**
  String get realDestination;

  /// No description provided for @linkSimulated.
  ///
  /// In ms, this message translates to:
  /// **'Simulasi. Pautan ini tidak dibuka.'**
  String get linkSimulated;

  /// No description provided for @hint.
  ///
  /// In ms, this message translates to:
  /// **'Petunjuk'**
  String get hint;

  /// No description provided for @hintFree.
  ///
  /// In ms, this message translates to:
  /// **'Petunjuk pertama dalam setiap kes adalah percuma.'**
  String get hintFree;

  /// No description provided for @hintCost.
  ///
  /// In ms, this message translates to:
  /// **'Petunjuk ini berharga {cost} syiling. Baki anda {balance} syiling.'**
  String hintCost(int cost, int balance);

  /// No description provided for @hintPenalty.
  ///
  /// In ms, this message translates to:
  /// **'Setiap petunjuk menolak 5 markah.'**
  String get hintPenalty;

  /// No description provided for @useHint.
  ///
  /// In ms, this message translates to:
  /// **'Guna petunjuk'**
  String get useHint;

  /// No description provided for @notEnoughCoins.
  ///
  /// In ms, this message translates to:
  /// **'Syiling tidak mencukupi untuk petunjuk.'**
  String get notEnoughCoins;

  /// No description provided for @noMoreHints.
  ///
  /// In ms, this message translates to:
  /// **'Anda sudah menemui semua bukti.'**
  String get noMoreHints;

  /// No description provided for @makeDecision.
  ///
  /// In ms, this message translates to:
  /// **'Buat keputusan'**
  String get makeDecision;

  /// No description provided for @leaveTitle.
  ///
  /// In ms, this message translates to:
  /// **'Keluar dari siasatan?'**
  String get leaveTitle;

  /// No description provided for @leaveBody.
  ///
  /// In ms, this message translates to:
  /// **'Kemajuan kes ini tidak akan disimpan.'**
  String get leaveBody;

  /// No description provided for @leave.
  ///
  /// In ms, this message translates to:
  /// **'Keluar'**
  String get leave;

  /// No description provided for @stay.
  ///
  /// In ms, this message translates to:
  /// **'Teruskan siasatan'**
  String get stay;

  /// No description provided for @decisionTitle.
  ///
  /// In ms, this message translates to:
  /// **'Keputusan anda'**
  String get decisionTitle;

  /// No description provided for @yourEvidence.
  ///
  /// In ms, this message translates to:
  /// **'Bukti yang anda tandakan'**
  String get yourEvidence;

  /// No description provided for @noEvidenceYet.
  ///
  /// In ms, this message translates to:
  /// **'Belum ada bukti ditandakan. Anda masih boleh membuat keputusan, atau kembali untuk menyiasat.'**
  String get noEvidenceYet;

  /// No description provided for @verdictQuestion.
  ///
  /// In ms, this message translates to:
  /// **'Scam atau sah?'**
  String get verdictQuestion;

  /// No description provided for @verdictScam.
  ///
  /// In ms, this message translates to:
  /// **'Scam'**
  String get verdictScam;

  /// No description provided for @verdictScamSub.
  ///
  /// In ms, this message translates to:
  /// **'Ia cuba menipu'**
  String get verdictScamSub;

  /// No description provided for @verdictLegit.
  ///
  /// In ms, this message translates to:
  /// **'Sah'**
  String get verdictLegit;

  /// No description provided for @verdictLegitSub.
  ///
  /// In ms, this message translates to:
  /// **'Ia boleh dipercayai'**
  String get verdictLegitSub;

  /// No description provided for @actionQuestion.
  ///
  /// In ms, this message translates to:
  /// **'Apakah tindakan paling selamat?'**
  String get actionQuestion;

  /// No description provided for @checkAnswer.
  ///
  /// In ms, this message translates to:
  /// **'Semak jawapan'**
  String get checkAnswer;

  /// No description provided for @stampQuestion.
  ///
  /// In ms, this message translates to:
  /// **'SCAM?'**
  String get stampQuestion;

  /// No description provided for @stampScam.
  ///
  /// In ms, this message translates to:
  /// **'SCAM!'**
  String get stampScam;

  /// No description provided for @stampLegit.
  ///
  /// In ms, this message translates to:
  /// **'SAH!'**
  String get stampLegit;

  /// No description provided for @outcomeCorrectScam.
  ///
  /// In ms, this message translates to:
  /// **'Tepat. Ini scam.'**
  String get outcomeCorrectScam;

  /// No description provided for @outcomeCorrectLegit.
  ///
  /// In ms, this message translates to:
  /// **'Tepat. Mesej ini sah.'**
  String get outcomeCorrectLegit;

  /// No description provided for @outcomeWrongScam.
  ///
  /// In ms, this message translates to:
  /// **'Sebenarnya, ini scam.'**
  String get outcomeWrongScam;

  /// No description provided for @outcomeWrongLegit.
  ///
  /// In ms, this message translates to:
  /// **'Sebenarnya, mesej ini sah.'**
  String get outcomeWrongLegit;

  /// No description provided for @scoreOutOf.
  ///
  /// In ms, this message translates to:
  /// **'daripada 100'**
  String get scoreOutOf;

  /// No description provided for @breakdownEvidence.
  ///
  /// In ms, this message translates to:
  /// **'Bukti'**
  String get breakdownEvidence;

  /// No description provided for @breakdownVerdict.
  ///
  /// In ms, this message translates to:
  /// **'Kesimpulan'**
  String get breakdownVerdict;

  /// No description provided for @breakdownAction.
  ///
  /// In ms, this message translates to:
  /// **'Tindakan'**
  String get breakdownAction;

  /// No description provided for @breakdownDeductions.
  ///
  /// In ms, this message translates to:
  /// **'Potongan'**
  String get breakdownDeductions;

  /// No description provided for @xpEarned.
  ///
  /// In ms, this message translates to:
  /// **'+{n} XP'**
  String xpEarned(int n);

  /// No description provided for @coinsEarned.
  ///
  /// In ms, this message translates to:
  /// **'+{n} syiling'**
  String coinsEarned(int n);

  /// No description provided for @noNewXp.
  ///
  /// In ms, this message translates to:
  /// **'Tiada XP tambahan. Atasi markah terbaik anda untuk mendapat lebih.'**
  String get noNewXp;

  /// No description provided for @levelUp.
  ///
  /// In ms, this message translates to:
  /// **'Naik ke Tahap {n}: {title}.'**
  String levelUp(int n, String title);

  /// No description provided for @achievementUnlocked.
  ///
  /// In ms, this message translates to:
  /// **'Pencapaian baharu: {title}'**
  String achievementUnlocked(String title);

  /// No description provided for @chapterComplete.
  ///
  /// In ms, this message translates to:
  /// **'Bab {number} selesai: {title}'**
  String chapterComplete(int number, String title);

  /// No description provided for @missionDone.
  ///
  /// In ms, this message translates to:
  /// **'Cabaran harian selesai. Tuntut ganjaran di halaman utama.'**
  String get missionDone;

  /// No description provided for @whatYouFound.
  ///
  /// In ms, this message translates to:
  /// **'Apa yang anda temui'**
  String get whatYouFound;

  /// No description provided for @whatYouMissed.
  ///
  /// In ms, this message translates to:
  /// **'Yang terlepas'**
  String get whatYouMissed;

  /// No description provided for @why.
  ///
  /// In ms, this message translates to:
  /// **'Kenapa'**
  String get why;

  /// No description provided for @yourAction.
  ///
  /// In ms, this message translates to:
  /// **'Tindakan anda'**
  String get yourAction;

  /// No description provided for @bestAction.
  ///
  /// In ms, this message translates to:
  /// **'Tindakan terbaik'**
  String get bestAction;

  /// No description provided for @safetyLesson.
  ///
  /// In ms, this message translates to:
  /// **'Pelajaran keselamatan'**
  String get safetyLesson;

  /// No description provided for @tryAgain.
  ///
  /// In ms, this message translates to:
  /// **'Cuba lagi'**
  String get tryAgain;

  /// No description provided for @nextCase.
  ///
  /// In ms, this message translates to:
  /// **'Kes seterusnya'**
  String get nextCase;

  /// No description provided for @alsoRemember.
  ///
  /// In ms, this message translates to:
  /// **'Ingat juga'**
  String get alsoRemember;

  /// No description provided for @backHome.
  ///
  /// In ms, this message translates to:
  /// **'Kembali ke utama'**
  String get backHome;

  /// No description provided for @disclaimer.
  ///
  /// In ms, this message translates to:
  /// **'Scam Hunter ialah bahan pendidikan dan bukan pengganti laporan kepada pihak berkuasa. Jika anda telah menjadi mangsa, hubungi bank anda dan National Scam Response Centre (NSRC) di talian 997 dengan segera.'**
  String get disclaimer;

  /// No description provided for @profileTitle.
  ///
  /// In ms, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @editName.
  ///
  /// In ms, this message translates to:
  /// **'Tukar nama samaran'**
  String get editName;

  /// No description provided for @progressSection.
  ///
  /// In ms, this message translates to:
  /// **'Kemajuan'**
  String get progressSection;

  /// No description provided for @rowCasesSolved.
  ///
  /// In ms, this message translates to:
  /// **'Kes selesai'**
  String get rowCasesSolved;

  /// No description provided for @rowEvidence.
  ///
  /// In ms, this message translates to:
  /// **'Tanda amaran ditemui'**
  String get rowEvidence;

  /// No description provided for @rowTotalXp.
  ///
  /// In ms, this message translates to:
  /// **'Jumlah XP'**
  String get rowTotalXp;

  /// No description provided for @rowCoins.
  ///
  /// In ms, this message translates to:
  /// **'Syiling'**
  String get rowCoins;

  /// No description provided for @achievementsSection.
  ///
  /// In ms, this message translates to:
  /// **'Pencapaian'**
  String get achievementsSection;

  /// No description provided for @caseRecordSection.
  ///
  /// In ms, this message translates to:
  /// **'Rekod kes'**
  String get caseRecordSection;

  /// No description provided for @avatarSection.
  ///
  /// In ms, this message translates to:
  /// **'Avatar'**
  String get avatarSection;

  /// No description provided for @avatarCost.
  ///
  /// In ms, this message translates to:
  /// **'{n} syiling'**
  String avatarCost(int n);

  /// No description provided for @avatarUnlockBody.
  ///
  /// In ms, this message translates to:
  /// **'Buka avatar ini dengan {cost} syiling? Baki anda {balance} syiling.'**
  String avatarUnlockBody(int cost, int balance);

  /// No description provided for @avatarTooExpensive.
  ///
  /// In ms, this message translates to:
  /// **'Anda perlukan {cost} syiling. Baki anda {balance}.'**
  String avatarTooExpensive(int cost, int balance);

  /// No description provided for @unlock.
  ///
  /// In ms, this message translates to:
  /// **'Buka'**
  String get unlock;

  /// No description provided for @selected.
  ///
  /// In ms, this message translates to:
  /// **'Dipilih'**
  String get selected;

  /// No description provided for @settingsSection.
  ///
  /// In ms, this message translates to:
  /// **'Tetapan'**
  String get settingsSection;

  /// No description provided for @language.
  ///
  /// In ms, this message translates to:
  /// **'Bahasa'**
  String get language;

  /// No description provided for @sound.
  ///
  /// In ms, this message translates to:
  /// **'Kesan bunyi'**
  String get sound;

  /// No description provided for @music.
  ///
  /// In ms, this message translates to:
  /// **'Muzik latar'**
  String get music;

  /// No description provided for @musicSub.
  ///
  /// In ms, this message translates to:
  /// **'Muzik tenang yang berulang semasa anda bermain.'**
  String get musicSub;

  /// No description provided for @vibration.
  ///
  /// In ms, this message translates to:
  /// **'Getaran'**
  String get vibration;

  /// No description provided for @accessibilitySection.
  ///
  /// In ms, this message translates to:
  /// **'Kebolehcapaian'**
  String get accessibilitySection;

  /// No description provided for @reduceMotion.
  ///
  /// In ms, this message translates to:
  /// **'Kurangkan animasi'**
  String get reduceMotion;

  /// No description provided for @reduceMotionSub.
  ///
  /// In ms, this message translates to:
  /// **'Peralihan dan kesan berlaku serta-merta.'**
  String get reduceMotionSub;

  /// No description provided for @largerText.
  ///
  /// In ms, this message translates to:
  /// **'Teks lebih besar'**
  String get largerText;

  /// No description provided for @largerTextSub.
  ///
  /// In ms, this message translates to:
  /// **'Besarkan semua teks dalam aplikasi.'**
  String get largerTextSub;

  /// No description provided for @aboutSection.
  ///
  /// In ms, this message translates to:
  /// **'Maklumat'**
  String get aboutSection;

  /// No description provided for @aboutApp.
  ///
  /// In ms, this message translates to:
  /// **'Tentang Scam Hunter'**
  String get aboutApp;

  /// No description provided for @resetProgress.
  ///
  /// In ms, this message translates to:
  /// **'Set semula kemajuan'**
  String get resetProgress;

  /// No description provided for @resetConfirmTitle.
  ///
  /// In ms, this message translates to:
  /// **'Set semula semua kemajuan?'**
  String get resetConfirmTitle;

  /// No description provided for @resetConfirmBody.
  ///
  /// In ms, this message translates to:
  /// **'XP, syiling, avatar, pencapaian dan rekod kes akan dipadam. Bahasa dan nama samaran dikekalkan. Tindakan ini tidak boleh dibatalkan.'**
  String get resetConfirmBody;

  /// No description provided for @reset.
  ///
  /// In ms, this message translates to:
  /// **'Set semula'**
  String get reset;

  /// No description provided for @version.
  ///
  /// In ms, this message translates to:
  /// **'Versi {v}'**
  String version(String v);

  /// No description provided for @aboutBody.
  ///
  /// In ms, this message translates to:
  /// **'Scam Hunter mengajar cara mengenal pasti penipuan dalam talian melalui kes simulasi. Semua nama, nombor, pautan dan syarikat dalam permainan ini adalah rekaan.'**
  String get aboutBody;

  /// No description provided for @privacyTitle.
  ///
  /// In ms, this message translates to:
  /// **'Privasi'**
  String get privacyTitle;

  /// No description provided for @privacyNote.
  ///
  /// In ms, this message translates to:
  /// **'Semua data disimpan dalam peranti anda sahaja. Aplikasi ini tidak mengumpul atau menghantar maklumat peribadi.'**
  String get privacyNote;

  /// No description provided for @licences.
  ///
  /// In ms, this message translates to:
  /// **'Lesen sumber terbuka'**
  String get licences;

  /// No description provided for @storySkip.
  ///
  /// In ms, this message translates to:
  /// **'Langkau'**
  String get storySkip;

  /// No description provided for @storyNext.
  ///
  /// In ms, this message translates to:
  /// **'Seterusnya'**
  String get storyNext;

  /// No description provided for @storyDone.
  ///
  /// In ms, this message translates to:
  /// **'Selesai'**
  String get storyDone;

  /// No description provided for @storyReplay.
  ///
  /// In ms, this message translates to:
  /// **'Tonton cerita semula'**
  String get storyReplay;

  /// No description provided for @storyPanel.
  ///
  /// In ms, this message translates to:
  /// **'Panel {n} daripada {total}'**
  String storyPanel(int n, int total);

  /// No description provided for @tilikName.
  ///
  /// In ms, this message translates to:
  /// **'TILIK'**
  String get tilikName;

  /// No description provided for @tilikSays.
  ///
  /// In ms, this message translates to:
  /// **'TILIK berkata'**
  String get tilikSays;

  /// No description provided for @tilikShow.
  ///
  /// In ms, this message translates to:
  /// **'Tunjukkan TILIK'**
  String get tilikShow;

  /// No description provided for @tilikHide.
  ///
  /// In ms, this message translates to:
  /// **'Sembunyikan TILIK'**
  String get tilikHide;

  /// No description provided for @companion.
  ///
  /// In ms, this message translates to:
  /// **'Rakan TILIK'**
  String get companion;

  /// No description provided for @companionSub.
  ///
  /// In ms, this message translates to:
  /// **'TILIK memberi komen ringkas semasa anda menyiasat.'**
  String get companionSub;

  /// No description provided for @storyIntros.
  ///
  /// In ms, this message translates to:
  /// **'Cerita komik'**
  String get storyIntros;

  /// No description provided for @storyIntrosSub.
  ///
  /// In ms, this message translates to:
  /// **'Tunjukkan cerita pendek sebelum setiap kes.'**
  String get storyIntrosSub;

  /// No description provided for @audioSection.
  ///
  /// In ms, this message translates to:
  /// **'Bunyi'**
  String get audioSection;

  /// No description provided for @voice.
  ///
  /// In ms, this message translates to:
  /// **'Suara TILIK'**
  String get voice;

  /// No description provided for @voiceSub.
  ///
  /// In ms, this message translates to:
  /// **'Siulan pendek TILIK. Setiap baris ada kapsyen.'**
  String get voiceSub;

  /// No description provided for @volume.
  ///
  /// In ms, this message translates to:
  /// **'Kelantangan'**
  String get volume;

  /// No description provided for @volumePercent.
  ///
  /// In ms, this message translates to:
  /// **'{p}%'**
  String volumePercent(int p);

  /// No description provided for @previewLabel.
  ///
  /// In ms, this message translates to:
  /// **'Dengar contoh'**
  String get previewLabel;

  /// No description provided for @previewEffect.
  ///
  /// In ms, this message translates to:
  /// **'Kesan'**
  String get previewEffect;

  /// No description provided for @previewVoice.
  ///
  /// In ms, this message translates to:
  /// **'Suara'**
  String get previewVoice;

  /// No description provided for @previewMusic.
  ///
  /// In ms, this message translates to:
  /// **'Muzik'**
  String get previewMusic;

  /// No description provided for @navLearn.
  ///
  /// In ms, this message translates to:
  /// **'Belajar'**
  String get navLearn;

  /// No description provided for @learnTitle.
  ///
  /// In ms, this message translates to:
  /// **'Belajar'**
  String get learnTitle;

  /// No description provided for @learnIntro.
  ///
  /// In ms, this message translates to:
  /// **'Latihan pantas, rekod bukti anda dan panduan keselamatan, semuanya tanpa internet.'**
  String get learnIntro;

  /// No description provided for @quickScanTitle.
  ///
  /// In ms, this message translates to:
  /// **'Imbasan Pantas'**
  String get quickScanTitle;

  /// No description provided for @quickScanSub.
  ///
  /// In ms, this message translates to:
  /// **'3 mesej pendek daripada kes yang anda sudah selesaikan. Ketepatan lebih penting daripada kelajuan.'**
  String get quickScanSub;

  /// No description provided for @quickScanLocked.
  ///
  /// In ms, this message translates to:
  /// **'Selesaikan satu kes dahulu untuk membuka Imbasan Pantas.'**
  String get quickScanLocked;

  /// No description provided for @quickScanStart.
  ///
  /// In ms, this message translates to:
  /// **'Mula imbasan'**
  String get quickScanStart;

  /// No description provided for @quickScanRound.
  ///
  /// In ms, this message translates to:
  /// **'Pusingan {n} daripada {total}'**
  String quickScanRound(int n, int total);

  /// No description provided for @quickScanCheck.
  ///
  /// In ms, this message translates to:
  /// **'Semak jawapan'**
  String get quickScanCheck;

  /// No description provided for @quickScanNext.
  ///
  /// In ms, this message translates to:
  /// **'Pusingan seterusnya'**
  String get quickScanNext;

  /// No description provided for @quickScanFinish.
  ///
  /// In ms, this message translates to:
  /// **'Lihat ringkasan'**
  String get quickScanFinish;

  /// No description provided for @quickScanSummary.
  ///
  /// In ms, this message translates to:
  /// **'Ringkasan imbasan'**
  String get quickScanSummary;

  /// No description provided for @quickScanResult.
  ///
  /// In ms, this message translates to:
  /// **'{n} daripada {total} pusingan tepat sepenuhnya'**
  String quickScanResult(int n, int total);

  /// No description provided for @quickScanStreak.
  ///
  /// In ms, this message translates to:
  /// **'Rentetan terbaik: {n}'**
  String quickScanStreak(int n);

  /// No description provided for @quickScanSessions.
  ///
  /// In ms, this message translates to:
  /// **'Imbasan selesai: {n}'**
  String quickScanSessions(int n);

  /// No description provided for @quickScanAgain.
  ///
  /// In ms, this message translates to:
  /// **'Imbas lagi'**
  String get quickScanAgain;

  /// No description provided for @quickScanNoXp.
  ///
  /// In ms, this message translates to:
  /// **'Imbasan Pantas tidak memberi XP atau syiling. Ia hanya untuk berlatih.'**
  String get quickScanNoXp;

  /// No description provided for @verdictRight.
  ///
  /// In ms, this message translates to:
  /// **'Keputusan tepat'**
  String get verdictRight;

  /// No description provided for @verdictWrong.
  ///
  /// In ms, this message translates to:
  /// **'Keputusan belum tepat'**
  String get verdictWrong;

  /// No description provided for @actionRight.
  ///
  /// In ms, this message translates to:
  /// **'Tindakan paling selamat'**
  String get actionRight;

  /// No description provided for @actionWrong.
  ///
  /// In ms, this message translates to:
  /// **'Ada tindakan yang lebih selamat'**
  String get actionWrong;

  /// No description provided for @journalTitle.
  ///
  /// In ms, this message translates to:
  /// **'Jurnal Bukti'**
  String get journalTitle;

  /// No description provided for @journalCount.
  ///
  /// In ms, this message translates to:
  /// **'{n} kes direkodkan'**
  String journalCount(int n);

  /// No description provided for @journalEmpty.
  ///
  /// In ms, this message translates to:
  /// **'Selesaikan satu kes dan butirannya akan muncul di sini.'**
  String get journalEmpty;

  /// No description provided for @journalNoDetails.
  ///
  /// In ms, this message translates to:
  /// **'Kes ini dimainkan sebelum jurnal wujud. Main semula untuk merekod butirannya.'**
  String get journalNoDetails;

  /// No description provided for @journalBest.
  ///
  /// In ms, this message translates to:
  /// **'Skor terbaik'**
  String get journalBest;

  /// No description provided for @journalLast.
  ///
  /// In ms, this message translates to:
  /// **'Percubaan terakhir'**
  String get journalLast;

  /// No description provided for @journalAttempts.
  ///
  /// In ms, this message translates to:
  /// **'Percubaan: {n}'**
  String journalAttempts(int n);

  /// No description provided for @journalVerdict.
  ///
  /// In ms, this message translates to:
  /// **'Keputusan anda'**
  String get journalVerdict;

  /// No description provided for @journalDecoys.
  ///
  /// In ms, this message translates to:
  /// **'Bahagian biasa yang diketik: {n}'**
  String journalDecoys(int n);

  /// No description provided for @journalHints.
  ///
  /// In ms, this message translates to:
  /// **'Petunjuk digunakan: {n}'**
  String journalHints(int n);

  /// No description provided for @journalHigher.
  ///
  /// In ms, this message translates to:
  /// **'Skor terbaik anda lebih tinggi daripada percubaan terakhir.'**
  String get journalHigher;

  /// No description provided for @journalSame.
  ///
  /// In ms, this message translates to:
  /// **'Percubaan terakhir ialah skor terbaik anda.'**
  String get journalSame;

  /// No description provided for @journalEvidence.
  ///
  /// In ms, this message translates to:
  /// **'Bukti'**
  String get journalEvidence;

  /// No description provided for @masteryTitle.
  ///
  /// In ms, this message translates to:
  /// **'Penguasaan Ilmu'**
  String get masteryTitle;

  /// No description provided for @masterySub.
  ///
  /// In ms, this message translates to:
  /// **'Skor anda mengikut jenis scam.'**
  String get masterySub;

  /// No description provided for @masteryFootnote.
  ///
  /// In ms, this message translates to:
  /// **'Ini ringkasan skor anda sendiri, bukan ukuran saintifik. Nombor itu ialah purata skor terbaik anda bagi kes dalam kumpulan itu, dan kes yang belum dimainkan dikira 0.'**
  String get masteryFootnote;

  /// No description provided for @masteryDetail.
  ///
  /// In ms, this message translates to:
  /// **'Purata skor terbaik {avg}/100 · {solved} daripada {total} kes'**
  String masteryDetail(int avg, int solved, int total);

  /// No description provided for @masteryAccuracy.
  ///
  /// In ms, this message translates to:
  /// **'Ketepatan keputusan {p}%'**
  String masteryAccuracy(int p);

  /// No description provided for @anatomyTitle.
  ///
  /// In ms, this message translates to:
  /// **'Anatomi Scam'**
  String get anatomyTitle;

  /// No description provided for @anatomySub.
  ///
  /// In ms, this message translates to:
  /// **'8 cara penipu mempengaruhi perasaan anda.'**
  String get anatomySub;

  /// No description provided for @anatomyExample.
  ///
  /// In ms, this message translates to:
  /// **'Contoh'**
  String get anatomyExample;

  /// No description provided for @anatomySeen.
  ///
  /// In ms, this message translates to:
  /// **'Dalam kes: {cases}'**
  String anatomySeen(String cases);

  /// No description provided for @anatomyCase.
  ///
  /// In ms, this message translates to:
  /// **'Taktik dalam kes ini'**
  String get anatomyCase;

  /// No description provided for @kitTitle.
  ///
  /// In ms, this message translates to:
  /// **'Kit Bertahan'**
  String get kitTitle;

  /// No description provided for @kitSub.
  ///
  /// In ms, this message translates to:
  /// **'Panduan luar talian: sebelum dan selepas scam.'**
  String get kitSub;

  /// No description provided for @kitReviewed.
  ///
  /// In ms, this message translates to:
  /// **'Disemak terakhir {date}. Nombor dan prosedur rasmi boleh berubah, jadi sahkan di saluran rasmi bank atau pihak berkuasa.'**
  String kitReviewed(String date);

  /// No description provided for @kitSteps.
  ///
  /// In ms, this message translates to:
  /// **'Langkah-langkah'**
  String get kitSteps;

  /// No description provided for @tacticAppeared.
  ///
  /// In ms, this message translates to:
  /// **'Bagaimana ia muncul dalam kes ini'**
  String get tacticAppeared;

  /// No description provided for @tacticWhy.
  ///
  /// In ms, this message translates to:
  /// **'Kenapa ia berkesan'**
  String get tacticWhy;

  /// No description provided for @tacticSpot.
  ///
  /// In ms, this message translates to:
  /// **'Cara mengenalinya'**
  String get tacticSpot;

  /// No description provided for @anatomyIntro.
  ///
  /// In ms, this message translates to:
  /// **'Penipu memakai beberapa helah yang sama berulang kali. Kenali polanya, bukan hanya satu contoh.'**
  String get anatomyIntro;

  /// No description provided for @anatomyCases.
  ///
  /// In ms, this message translates to:
  /// **'Dalam kes: {cases}'**
  String anatomyCases(String cases);

  /// No description provided for @anatomyNone.
  ///
  /// In ms, this message translates to:
  /// **'Belum dilihat dalam kes yang tersedia.'**
  String get anatomyNone;

  /// No description provided for @journalShowAll.
  ///
  /// In ms, this message translates to:
  /// **'Semua bukti kes ini'**
  String get journalShowAll;

  /// No description provided for @journalMistake.
  ///
  /// In ms, this message translates to:
  /// **'Kenapa jawapan itu belum tepat'**
  String get journalMistake;

  /// No description provided for @journalLessons.
  ///
  /// In ms, this message translates to:
  /// **'Pelajaran keselamatan'**
  String get journalLessons;

  /// No description provided for @journalOpen.
  ///
  /// In ms, this message translates to:
  /// **'Buka kes ini semula'**
  String get journalOpen;

  /// No description provided for @kitEmergencyHint.
  ///
  /// In ms, this message translates to:
  /// **'Langkah pertama jika wang sudah dipindahkan'**
  String get kitEmergencyHint;

  /// No description provided for @kitGuides.
  ///
  /// In ms, this message translates to:
  /// **'Panduan'**
  String get kitGuides;

  /// No description provided for @challengeTitle.
  ///
  /// In ms, this message translates to:
  /// **'Cabaran Detektif'**
  String get challengeTitle;

  /// No description provided for @challengeSub.
  ///
  /// In ms, this message translates to:
  /// **'5 kes secara rawak daripada kes yang anda sudah selesaikan. Skor dan rentetan disimpan pada telefon ini.'**
  String get challengeSub;

  /// No description provided for @challengeLocked.
  ///
  /// In ms, this message translates to:
  /// **'Selesaikan sekurang-kurangnya 2 kes dahulu, termasuk bagi yang sah, untuk membuka Cabaran Detektif.'**
  String get challengeLocked;

  /// No description provided for @challengeStart.
  ///
  /// In ms, this message translates to:
  /// **'Mula cabaran'**
  String get challengeStart;

  /// No description provided for @challengeIntroTilik.
  ///
  /// In ms, this message translates to:
  /// **'Lima kes, tanpa tekanan masa. Ketepatan mengatasi kelajuan.'**
  String get challengeIntroTilik;

  /// No description provided for @challengeRound.
  ///
  /// In ms, this message translates to:
  /// **'Kes {n} daripada {total}'**
  String challengeRound(int n, int total);

  /// No description provided for @challengePoints.
  ///
  /// In ms, this message translates to:
  /// **'{n} mata'**
  String challengePoints(int n);

  /// No description provided for @challengeScore.
  ///
  /// In ms, this message translates to:
  /// **'Skor: {n} daripada {total}'**
  String challengeScore(int n, int total);

  /// No description provided for @challengeBest.
  ///
  /// In ms, this message translates to:
  /// **'Skor terbaik: {p}%'**
  String challengeBest(int p);

  /// No description provided for @challengeStreak.
  ///
  /// In ms, this message translates to:
  /// **'Rentetan sempurna terbaik: {n}'**
  String challengeStreak(int n);

  /// No description provided for @challengeRuns.
  ///
  /// In ms, this message translates to:
  /// **'Cabaran selesai: {n}'**
  String challengeRuns(int n);

  /// No description provided for @challengeSummary.
  ///
  /// In ms, this message translates to:
  /// **'Keputusan cabaran'**
  String get challengeSummary;

  /// No description provided for @challengeNewBest.
  ///
  /// In ms, this message translates to:
  /// **'Skor terbaik baharu!'**
  String get challengeNewBest;

  /// No description provided for @challengeAgain.
  ///
  /// In ms, this message translates to:
  /// **'Cabar lagi'**
  String get challengeAgain;

  /// No description provided for @challengeNoRewards.
  ///
  /// In ms, this message translates to:
  /// **'Cabaran Detektif tidak memberi XP atau syiling, supaya kes pertama tetap bermakna.'**
  String get challengeNoRewards;

  /// No description provided for @challengeRules.
  ///
  /// In ms, this message translates to:
  /// **'Setiap kes: 1 mata untuk keputusan yang tepat dan 1 mata untuk tindakan paling selamat. Kes dengan kedua-duanya tepat menambah rentetan.'**
  String get challengeRules;

  /// No description provided for @challengeCaseExplain.
  ///
  /// In ms, this message translates to:
  /// **'Kenapa'**
  String get challengeCaseExplain;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ms'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'ms': return AppLocalizationsMs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
