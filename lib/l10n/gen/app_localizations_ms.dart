// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get appName => 'Scam Hunter';

  @override
  String get tagline => 'Siasat. Kenal pasti. Kekal selamat.';

  @override
  String get continueLabel => 'Teruskan';

  @override
  String get cancel => 'Batal';

  @override
  String get save => 'Simpan';

  @override
  String get done => 'Selesai';

  @override
  String coinsCount(int n) {
    return '$n syiling';
  }

  @override
  String levelN(int n) {
    return 'Tahap $n';
  }

  @override
  String levelLine(int level, String title) {
    return 'Tahap $level · $title';
  }

  @override
  String xpProgress(int current, int target) {
    return '$current / $target XP';
  }

  @override
  String get languageHint => 'Anda boleh menukar bahasa bila-bila masa dalam Profil.';

  @override
  String get nameTitle => 'Apa nama samaran anda?';

  @override
  String get nameHint => 'Gunakan nama samaran sahaja. Jangan masukkan nama penuh atau maklumat peribadi.';

  @override
  String get nameLabel => 'Nama samaran';

  @override
  String get skip => 'Langkau';

  @override
  String get startPlaying => 'Mula bermain';

  @override
  String get defaultName => 'Penyiasat';

  @override
  String get navHome => 'Utama';

  @override
  String get navCases => 'Kes';

  @override
  String get navProfile => 'Profil';

  @override
  String greetingMorning(String name) {
    return 'Selamat pagi, $name';
  }

  @override
  String greetingNoon(String name) {
    return 'Selamat tengah hari, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Selamat petang, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Selamat malam, $name';
  }

  @override
  String xpToNext(int n) {
    return '$n XP lagi ke tahap seterusnya';
  }

  @override
  String caseOf(int n, int total) {
    return 'Kes $n daripada $total';
  }

  @override
  String get startInvestigation => 'Mula siasatan';

  @override
  String get allSolvedTitle => 'Semua kes telah diselesaikan';

  @override
  String get allSolvedBody => 'Main semula mana-mana kes untuk menandakan lebih banyak bukti dan meningkatkan markah.';

  @override
  String get browseCases => 'Lihat semua kes';

  @override
  String get reviewHeading => 'Layak dicuba semula';

  @override
  String get dailyChallenge => 'Cabaran harian';

  @override
  String get claimReward => 'Tuntut 20 syiling dan 30 XP';

  @override
  String get rewardClaimed => 'Ganjaran hari ini sudah dituntut';

  @override
  String get rewardPending => 'Ganjaran: 20 syiling dan 30 XP';

  @override
  String get statCases => 'kes selesai';

  @override
  String get statEvidence => 'tanda amaran ditemui';

  @override
  String get statAchievements => 'pencapaian';

  @override
  String get casesTitle => 'Fail kes';

  @override
  String get filterAll => 'Semua';

  @override
  String get filterOpen => 'Belum selesai';

  @override
  String get filterSolved => 'Selesai';

  @override
  String lockedHint(String n) {
    return 'Selesaikan kes $n untuk membuka';
  }

  @override
  String bestScore(int score) {
    return 'Terbaik $score';
  }

  @override
  String get notPlayed => 'Belum dimainkan';

  @override
  String chapterHeading(int number, String title) {
    return 'Bab $number · $title';
  }

  @override
  String chapterProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String chapterProgressLabel(int done, int total) {
    return '$done daripada $total kes selesai';
  }

  @override
  String chapterSoon(int number) {
    return 'Bab $number · Akan datang';
  }

  @override
  String get emptyFilter => 'Tiada kes dalam senarai ini.';

  @override
  String caseNumber(String n) {
    return 'Kes $n';
  }

  @override
  String get difficultyEasy => 'Mudah';

  @override
  String get difficultyMedium => 'Sederhana';

  @override
  String get difficultyHard => 'Sukar';

  @override
  String get background => 'Latar belakang';

  @override
  String get objective => 'Objektif';

  @override
  String get howToPlay => 'Cara bermain';

  @override
  String get howTo1 => 'Baca bukti dengan teliti. Ketik ayat atau bahagian yang menarik perhatian anda.';

  @override
  String get howTo2 => 'Bukti penting akan ditandakan dengan nombor. Mengetik bahagian yang biasa menolak 3 markah.';

  @override
  String get howTo3 => 'Buat kesimpulan, scam atau sah, kemudian pilih tindakan yang paling selamat.';

  @override
  String evidenceProgress(int found, int total) {
    return 'Bukti $found daripada $total';
  }

  @override
  String get instructionIdle =>
      'Ketik apa-apa yang kelihatan mencurigakan, atau yang menunjukkan mesej ini boleh dipercayai.';

  @override
  String get redFlag => 'Tanda amaran';

  @override
  String get trustSign => 'Tanda boleh dipercayai';

  @override
  String get notSuspiciousTitle => 'Tiada yang mencurigakan di sini';

  @override
  String penaltyPoints(int n) {
    return '−$n markah';
  }

  @override
  String get alreadyChecked => 'Anda sudah memeriksa bahagian ini.';

  @override
  String get realDestination => 'Destinasi sebenar';

  @override
  String get linkSimulated => 'Simulasi. Pautan ini tidak dibuka.';

  @override
  String get hint => 'Petunjuk';

  @override
  String get hintFree => 'Petunjuk pertama dalam setiap kes adalah percuma.';

  @override
  String hintCost(int cost, int balance) {
    return 'Petunjuk ini berharga $cost syiling. Baki anda $balance syiling.';
  }

  @override
  String get hintPenalty => 'Setiap petunjuk menolak 5 markah.';

  @override
  String get useHint => 'Guna petunjuk';

  @override
  String get notEnoughCoins => 'Syiling tidak mencukupi untuk petunjuk.';

  @override
  String get noMoreHints => 'Anda sudah menemui semua bukti.';

  @override
  String get makeDecision => 'Buat keputusan';

  @override
  String get leaveTitle => 'Keluar dari siasatan?';

  @override
  String get leaveBody => 'Kemajuan kes ini tidak akan disimpan.';

  @override
  String get leave => 'Keluar';

  @override
  String get stay => 'Teruskan siasatan';

  @override
  String get decisionTitle => 'Keputusan anda';

  @override
  String get yourEvidence => 'Bukti yang anda tandakan';

  @override
  String get noEvidenceYet =>
      'Belum ada bukti ditandakan. Anda masih boleh membuat keputusan, atau kembali untuk menyiasat.';

  @override
  String get verdictQuestion => 'Scam atau sah?';

  @override
  String get verdictScam => 'Scam';

  @override
  String get verdictScamSub => 'Ia cuba menipu';

  @override
  String get verdictLegit => 'Sah';

  @override
  String get verdictLegitSub => 'Ia boleh dipercayai';

  @override
  String get actionQuestion => 'Apakah tindakan paling selamat?';

  @override
  String get checkAnswer => 'Semak jawapan';

  @override
  String get stampQuestion => 'SCAM?';

  @override
  String get stampScam => 'SCAM!';

  @override
  String get stampLegit => 'SAH!';

  @override
  String get outcomeCorrectScam => 'Tepat. Ini scam.';

  @override
  String get outcomeCorrectLegit => 'Tepat. Mesej ini sah.';

  @override
  String get outcomeWrongScam => 'Sebenarnya, ini scam.';

  @override
  String get outcomeWrongLegit => 'Sebenarnya, mesej ini sah.';

  @override
  String get scoreOutOf => 'daripada 100';

  @override
  String get breakdownEvidence => 'Bukti';

  @override
  String get breakdownVerdict => 'Kesimpulan';

  @override
  String get breakdownAction => 'Tindakan';

  @override
  String get breakdownDeductions => 'Potongan';

  @override
  String xpEarned(int n) {
    return '+$n XP';
  }

  @override
  String coinsEarned(int n) {
    return '+$n syiling';
  }

  @override
  String get noNewXp => 'Tiada XP tambahan. Atasi markah terbaik anda untuk mendapat lebih.';

  @override
  String levelUp(int n, String title) {
    return 'Naik ke Tahap $n: $title.';
  }

  @override
  String achievementUnlocked(String title) {
    return 'Pencapaian baharu: $title';
  }

  @override
  String chapterComplete(int number, String title) {
    return 'Bab $number selesai: $title';
  }

  @override
  String get missionDone => 'Cabaran harian selesai. Tuntut ganjaran di halaman utama.';

  @override
  String get whatYouFound => 'Apa yang anda temui';

  @override
  String get whatYouMissed => 'Yang terlepas';

  @override
  String get why => 'Kenapa';

  @override
  String get yourAction => 'Tindakan anda';

  @override
  String get bestAction => 'Tindakan terbaik';

  @override
  String get safetyLesson => 'Pelajaran keselamatan';

  @override
  String get tryAgain => 'Cuba lagi';

  @override
  String get nextCase => 'Kes seterusnya';

  @override
  String get alsoRemember => 'Ingat juga';

  @override
  String get backHome => 'Kembali ke utama';

  @override
  String get disclaimer =>
      'Scam Hunter ialah bahan pendidikan dan bukan pengganti laporan kepada pihak berkuasa. Jika anda telah menjadi mangsa, hubungi bank anda dan National Scam Response Centre (NSRC) di talian 997 dengan segera.';

  @override
  String get profileTitle => 'Profil';

  @override
  String get editName => 'Tukar nama samaran';

  @override
  String get progressSection => 'Kemajuan';

  @override
  String get rowCasesSolved => 'Kes selesai';

  @override
  String get rowEvidence => 'Tanda amaran ditemui';

  @override
  String get rowTotalXp => 'Jumlah XP';

  @override
  String get rowCoins => 'Syiling';

  @override
  String get achievementsSection => 'Pencapaian';

  @override
  String get caseRecordSection => 'Rekod kes';

  @override
  String get avatarSection => 'Avatar';

  @override
  String avatarCost(int n) {
    return '$n syiling';
  }

  @override
  String avatarUnlockBody(int cost, int balance) {
    return 'Buka avatar ini dengan $cost syiling? Baki anda $balance syiling.';
  }

  @override
  String avatarTooExpensive(int cost, int balance) {
    return 'Anda perlukan $cost syiling. Baki anda $balance.';
  }

  @override
  String get unlock => 'Buka';

  @override
  String get selected => 'Dipilih';

  @override
  String get settingsSection => 'Tetapan';

  @override
  String get language => 'Bahasa';

  @override
  String get sound => 'Kesan bunyi';

  @override
  String get music => 'Muzik latar';

  @override
  String get musicSub => 'Muzik tenang yang berulang semasa anda bermain.';

  @override
  String get vibration => 'Getaran';

  @override
  String get accessibilitySection => 'Kebolehcapaian';

  @override
  String get reduceMotion => 'Kurangkan animasi';

  @override
  String get reduceMotionSub => 'Peralihan dan kesan berlaku serta-merta.';

  @override
  String get largerText => 'Teks lebih besar';

  @override
  String get largerTextSub => 'Besarkan semua teks dalam aplikasi.';

  @override
  String get aboutSection => 'Maklumat';

  @override
  String get aboutApp => 'Tentang Scam Hunter';

  @override
  String get resetProgress => 'Set semula kemajuan';

  @override
  String get resetConfirmTitle => 'Set semula semua kemajuan?';

  @override
  String get resetConfirmBody =>
      'XP, syiling, avatar, pencapaian dan rekod kes akan dipadam. Bahasa dan nama samaran dikekalkan. Tindakan ini tidak boleh dibatalkan.';

  @override
  String get reset => 'Set semula';

  @override
  String version(String v) {
    return 'Versi $v';
  }

  @override
  String get aboutBody =>
      'Scam Hunter mengajar cara mengenal pasti penipuan dalam talian melalui kes simulasi. Semua nama, nombor, pautan dan syarikat dalam permainan ini adalah rekaan.';

  @override
  String get privacyTitle => 'Privasi';

  @override
  String get privacyNote =>
      'Semua data disimpan dalam peranti anda sahaja. Aplikasi ini tidak mengumpul atau menghantar maklumat peribadi.';

  @override
  String get licences => 'Lesen sumber terbuka';

  @override
  String get storySkip => 'Langkau';

  @override
  String get storyNext => 'Seterusnya';

  @override
  String get storyDone => 'Selesai';

  @override
  String get storyReplay => 'Tonton cerita semula';

  @override
  String storyPanel(int n, int total) {
    return 'Panel $n daripada $total';
  }

  @override
  String get tilikName => 'TILIK';

  @override
  String get tilikSays => 'TILIK berkata';

  @override
  String get tilikShow => 'Tunjukkan TILIK';

  @override
  String get tilikHide => 'Sembunyikan TILIK';

  @override
  String get companion => 'Rakan TILIK';

  @override
  String get companionSub => 'TILIK memberi komen ringkas semasa anda menyiasat.';

  @override
  String get storyIntros => 'Cerita komik';

  @override
  String get storyIntrosSub => 'Tunjukkan cerita pendek sebelum setiap kes.';

  @override
  String get audioSection => 'Bunyi';

  @override
  String get voice => 'Suara TILIK';

  @override
  String get voiceSub => 'Siulan pendek TILIK. Setiap baris ada kapsyen.';

  @override
  String get volume => 'Kelantangan';

  @override
  String volumePercent(int p) {
    return '$p%';
  }

  @override
  String get previewLabel => 'Dengar contoh';

  @override
  String get previewEffect => 'Kesan';

  @override
  String get previewVoice => 'Suara';

  @override
  String get previewMusic => 'Muzik';

  @override
  String get navLearn => 'Belajar';

  @override
  String get learnTitle => 'Belajar';

  @override
  String get learnIntro => 'Latihan pantas, rekod bukti anda dan panduan keselamatan, semuanya tanpa internet.';

  @override
  String get quickScanTitle => 'Imbasan Pantas';

  @override
  String get quickScanSub =>
      '3 mesej pendek daripada kes yang anda sudah selesaikan. Ketepatan lebih penting daripada kelajuan.';

  @override
  String get quickScanLocked => 'Selesaikan satu kes dahulu untuk membuka Imbasan Pantas.';

  @override
  String get quickScanStart => 'Mula imbasan';

  @override
  String quickScanRound(int n, int total) {
    return 'Pusingan $n daripada $total';
  }

  @override
  String get quickScanCheck => 'Semak jawapan';

  @override
  String get quickScanNext => 'Pusingan seterusnya';

  @override
  String get quickScanFinish => 'Lihat ringkasan';

  @override
  String get quickScanSummary => 'Ringkasan imbasan';

  @override
  String quickScanResult(int n, int total) {
    return '$n daripada $total pusingan tepat sepenuhnya';
  }

  @override
  String quickScanStreak(int n) {
    return 'Rentetan terbaik: $n';
  }

  @override
  String quickScanSessions(int n) {
    return 'Imbasan selesai: $n';
  }

  @override
  String get quickScanAgain => 'Imbas lagi';

  @override
  String get quickScanNoXp => 'Imbasan Pantas tidak memberi XP atau syiling. Ia hanya untuk berlatih.';

  @override
  String get verdictRight => 'Keputusan tepat';

  @override
  String get verdictWrong => 'Keputusan belum tepat';

  @override
  String get actionRight => 'Tindakan paling selamat';

  @override
  String get actionWrong => 'Ada tindakan yang lebih selamat';

  @override
  String get journalTitle => 'Jurnal Bukti';

  @override
  String journalCount(int n) {
    return '$n kes direkodkan';
  }

  @override
  String get journalEmpty => 'Selesaikan satu kes dan butirannya akan muncul di sini.';

  @override
  String get journalNoDetails => 'Kes ini dimainkan sebelum jurnal wujud. Main semula untuk merekod butirannya.';

  @override
  String get journalBest => 'Skor terbaik';

  @override
  String get journalLast => 'Percubaan terakhir';

  @override
  String journalAttempts(int n) {
    return 'Percubaan: $n';
  }

  @override
  String get journalVerdict => 'Keputusan anda';

  @override
  String journalDecoys(int n) {
    return 'Bahagian biasa yang diketik: $n';
  }

  @override
  String journalHints(int n) {
    return 'Petunjuk digunakan: $n';
  }

  @override
  String get journalHigher => 'Skor terbaik anda lebih tinggi daripada percubaan terakhir.';

  @override
  String get journalSame => 'Percubaan terakhir ialah skor terbaik anda.';

  @override
  String get journalEvidence => 'Bukti';

  @override
  String get masteryTitle => 'Penguasaan Ilmu';

  @override
  String get masterySub => 'Skor anda mengikut jenis scam.';

  @override
  String get masteryFootnote =>
      'Ini ringkasan skor anda sendiri, bukan ukuran saintifik. Nombor itu ialah purata skor terbaik anda bagi kes dalam kumpulan itu, dan kes yang belum dimainkan dikira 0.';

  @override
  String masteryDetail(int avg, int solved, int total) {
    return 'Purata skor terbaik $avg/100 · $solved daripada $total kes';
  }

  @override
  String masteryAccuracy(int p) {
    return 'Ketepatan keputusan $p%';
  }

  @override
  String get anatomyTitle => 'Anatomi Scam';

  @override
  String get anatomySub => '8 cara penipu mempengaruhi perasaan anda.';

  @override
  String get anatomyExample => 'Contoh';

  @override
  String anatomySeen(String cases) {
    return 'Dalam kes: $cases';
  }

  @override
  String get anatomyCase => 'Taktik dalam kes ini';

  @override
  String get kitTitle => 'Kit Bertahan';

  @override
  String get kitSub => 'Panduan luar talian: sebelum dan selepas scam.';

  @override
  String kitReviewed(String date) {
    return 'Disemak terakhir $date. Nombor dan prosedur rasmi boleh berubah, jadi sahkan di saluran rasmi bank atau pihak berkuasa.';
  }

  @override
  String get kitSteps => 'Langkah-langkah';

  @override
  String get tacticAppeared => 'Bagaimana ia muncul dalam kes ini';

  @override
  String get tacticWhy => 'Kenapa ia berkesan';

  @override
  String get tacticSpot => 'Cara mengenalinya';

  @override
  String get anatomyIntro =>
      'Penipu memakai beberapa helah yang sama berulang kali. Kenali polanya, bukan hanya satu contoh.';

  @override
  String anatomyCases(String cases) {
    return 'Dalam kes: $cases';
  }

  @override
  String get anatomyNone => 'Belum dilihat dalam kes yang tersedia.';

  @override
  String get journalShowAll => 'Semua bukti kes ini';

  @override
  String get journalMistake => 'Kenapa jawapan itu belum tepat';

  @override
  String get journalLessons => 'Pelajaran keselamatan';

  @override
  String get journalOpen => 'Buka kes ini semula';

  @override
  String get kitEmergencyHint => 'Langkah pertama jika wang sudah dipindahkan';

  @override
  String get kitGuides => 'Panduan';

  @override
  String get challengeTitle => 'Cabaran Detektif';

  @override
  String get challengeSub =>
      '5 kes secara rawak daripada kes yang anda sudah selesaikan. Skor dan rentetan disimpan pada telefon ini.';

  @override
  String get challengeLocked =>
      'Selesaikan sekurang-kurangnya 2 kes dahulu, termasuk bagi yang sah, untuk membuka Cabaran Detektif.';

  @override
  String get challengeStart => 'Mula cabaran';

  @override
  String get challengeIntroTilik => 'Lima kes, tanpa tekanan masa. Ketepatan mengatasi kelajuan.';

  @override
  String challengeRound(int n, int total) {
    return 'Kes $n daripada $total';
  }

  @override
  String challengePoints(int n) {
    return '$n mata';
  }

  @override
  String challengeScore(int n, int total) {
    return 'Skor: $n daripada $total';
  }

  @override
  String challengeBest(int p) {
    return 'Skor terbaik: $p%';
  }

  @override
  String challengeStreak(int n) {
    return 'Rentetan sempurna terbaik: $n';
  }

  @override
  String challengeRuns(int n) {
    return 'Cabaran selesai: $n';
  }

  @override
  String get challengeSummary => 'Keputusan cabaran';

  @override
  String get challengeNewBest => 'Skor terbaik baharu!';

  @override
  String get challengeAgain => 'Cabar lagi';

  @override
  String get challengeNoRewards => 'Cabaran Detektif tidak memberi XP atau syiling, supaya kes pertama tetap bermakna.';

  @override
  String get challengeRules =>
      'Setiap kes: 1 mata untuk keputusan yang tepat dan 1 mata untuk tindakan paling selamat. Kes dengan kedua-duanya tepat menambah rentetan.';

  @override
  String get challengeCaseExplain => 'Kenapa';
}
