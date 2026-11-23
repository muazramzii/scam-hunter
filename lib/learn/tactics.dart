import 'package:flutter/material.dart';

import '../l10n/lang.dart';

/// The ways scammers try to steer a person's feelings so they act before they
/// think. Shown after each case and in Scam Anatomy, so the player learns the
/// pattern and not just the one example.
///
/// Which tactics a case uses, and which of its clues show each one, is stored
/// once on the case (ScamCase.tacticClues). This enum only holds what is true of
/// the tactic everywhere.
enum Tactic {
  urgency(
    Icons.timer_outlined,
    L('Desakan masa', 'Urgency'),
    L(
      'Anda diberi masa sangat singkat supaya tidak sempat menyemak.',
      'You get very little time, so you can\'t stop to check.',
    ),
    L('"Tindakan dalam 12 jam atau parcel dipulangkan."', '"Act within 12 hours or the parcel is returned."'),
    L(
      'Apabila terdesak, otak memilih jalan paling pantas dan berhenti menyoal. Penipu mahu anda bertindak dahulu dan berfikir kemudian.',
      'Under pressure the brain takes the fastest route and stops questioning. Scammers want you to act first and think later.',
    ),
    L(
      'Mana-mana mesej yang menetapkan had masa ketat patut membuat anda berhenti sebentar. Pihak yang sah jarang menuntut tindakan dalam beberapa jam melalui SMS.',
      'Any message with a tight deadline is a cue to pause. Genuine organisations rarely demand action within hours by text.',
    ),
  ),
  fear(
    Icons.warning_amber_rounded,
    L('Menakutkan', 'Fear'),
    L(
      'Ancaman seperti akaun disekat atau ditangkap membuat anda panik.',
      'Threats such as a blocked account or an arrest make you panic.',
    ),
    L('"Akaun anda akan disekat dalam 24 jam."', '"Your account will be suspended within 24 hours."'),
    L(
      'Ketakutan menutup pemikiran yang tenang. Orang yang takut menurut arahan sesiapa yang kelihatan berkuasa.',
      'Fear shuts down calm thinking. A frightened person follows whoever seems to be in charge.',
    ),
    L(
      'Jika mesej atau panggilan membuat jantung anda berdebar, itulah tanda untuk letak telefon dan menyemak sendiri melalui saluran rasmi.',
      'If a message or call makes your heart race, that is the cue to put the phone down and check yourself through official channels.',
    ),
  ),
  greed(
    Icons.savings_outlined,
    L('Terlalu bagus untuk jadi benar', 'Too good to be true'),
    L(
      'Untung besar atau harga luar biasa murah menarik anda untuk membayar dahulu.',
      'Huge profit or a surprisingly low price lures you into paying first.',
    ),
    L('"Untung 30% seminggu tanpa risiko."', '"30% profit a week with no risk."'),
    L(
      'Harapan mendapat ganjaran besar membuat kita mengabaikan tanda amaran dan sanggup mengambil risiko.',
      'The hope of a big reward makes us overlook warning signs and accept risk.',
    ),
    L(
      'Tanya diri sendiri: kenapa orang asing menawarkan ini kepada saya? Pulangan yang dijamin dan harga yang mustahil ialah tanda utama.',
      'Ask yourself: why is a stranger offering this to me? Guaranteed returns and impossible prices are the main sign.',
    ),
  ),
  authority(
    Icons.badge_outlined,
    L('Menyamar pihak berkuasa', 'Pretending to be an authority'),
    L(
      'Penipu mengaku sebagai bank, polis, kurier atau majikan supaya anda patuh.',
      'Scammers claim to be a bank, the police, a courier or an employer so you comply.',
    ),
    L('"Saya Inspektor dari Bukit Aman."', '"I am an inspector from police headquarters."'),
    L(
      'Kita dilatih untuk mempercayai dan mematuhi pihak berkuasa, jadi nama dan pangkat yang kelihatan rasmi menurunkan kewaspadaan.',
      'We are taught to trust and obey authority, so an official-sounding name or rank lowers our guard.',
    ),
    L(
      'Nama, logo dan pangkat boleh ditiru oleh sesiapa. Letak telefon dan hubungi organisasi itu melalui nombor rasmi yang anda cari sendiri.',
      'Names, logos and ranks can be copied by anyone. Hang up and contact the organisation on an official number you find yourself.',
    ),
  ),
  trust(
    Icons.handshake_outlined,
    L('Mengeksploitasi kepercayaan', 'Exploiting trust'),
    L(
      'Mereka menggunakan kawan, kekasih atau kenalan supaya anda berasa selamat.',
      'They use a friend, partner or acquaintance so you feel safe.',
    ),
    L('"Hai, ini saya, tersilap hantar kod kepada awak."', '"Hi, it\'s me, I sent you a code by mistake."'),
    L(
      'Kita lebih mudah membantu orang yang kita sayang atau percayai, dan kurang menyemak permintaan mereka.',
      'We help people we love or trust more readily, and check their requests less.',
    ),
    L(
      'Nombor baharu, permintaan wang atau kod, dan alasan untuk tidak bertemu atau menelefon ialah tanda. Sahkan dengan menelefon orang itu pada nombor lama.',
      'A new number, a request for money or codes, and excuses not to meet or call are the signs. Confirm by calling the person on their old number.',
    ),
  ),
  secrecy(
    Icons.visibility_off_outlined,
    L('Disuruh berahsia', 'Told to keep it secret'),
    L(
      'Anda dilarang memberitahu keluarga atau kawan, kerana mereka akan nampak penipuannya.',
      'You are told not to tell family or friends, because they would spot the scam.',
    ),
    L('"Jangan beritahu sesiapa, termasuk keluarga anda."', '"Don\'t tell anyone, including your family."'),
    L(
      'Rahsia memutuskan anda daripada orang yang boleh menegur. Tanpa pandangan kedua, penipu lebih mudah mengawal.',
      'Secrecy cuts you off from people who could object. Without a second opinion the scammer stays in control.',
    ),
    L(
      'Permintaan yang sah tidak memerlukan rahsia. Jika anda diminta berahsia, ceritakan kepada orang yang dipercayai.',
      'A genuine request never needs secrecy. If you are asked to keep quiet, tell someone you trust.',
    ),
  ),
  socialProof(
    Icons.groups_outlined,
    L('Bukti sosial palsu', 'Fake social proof'),
    L(
      'Ulasan, testimoni dan ahli kumpulan yang diatur supaya ia nampak ramai percaya.',
      'Staged reviews, testimonials and group members make it look like many people trust it.',
    ),
    L('"Saya baru keluarkan RM12,000 hari ini!"', '"I just withdrew RM12,000 today!"'),
    L(
      'Kita menganggap sesuatu selamat jika ramai orang kelihatan menggunakannya, dan kita meniru orang lain.',
      'We assume something is safe if many people seem to use it, and we copy others.',
    ),
    L(
      'Ulasan yang pendek dan serupa, dan kumpulan yang penuh dengan kejayaan, boleh diatur. Cari maklumat bebas, dan semak lesen.',
      'Short, similar reviews and groups full of success stories can be staged. Look for independent information and check licences.',
    ),
  ),
  technical(
    Icons.link_off_rounded,
    L('Penipuan teknikal', 'Technical deception'),
    L(
      'Pautan, alamat email atau laman yang menyerupai yang sebenar, tetapi alamatnya berbeza.',
      'Links, email addresses or sites that look real, but the address is different.',
    ),
    L('"bankmutiara.com.my.secure-login.verify-id.top"', '"bankmutiara.com.my.secure-login.verify-id.top"'),
    L(
      'Mata kita membaca nama yang dikenali di depan alamat dan berhenti, jadi kita tidak nampak bahagian yang menentukan laman sebenar.',
      'Our eyes read the familiar name at the start of an address and stop, so we miss the part that decides the real site.',
    ),
    L(
      'Baca alamat sebelum "/" pertama dari kanan ke kiri. Taip sendiri alamat laman rasmi atau gunakan aplikasi rasmi.',
      'Read the address before the first "/" from right to left. Type the official site address yourself or use the official app.',
    ),
  );

  const Tactic(this.icon, this.name, this.summary, this.example, this.why, this.spot);

  final IconData icon;
  final L name;
  final L summary;

  /// A short fictional example line.
  final L example;

  /// Why the tactic works on people.
  final L why;

  /// How to recognise it in real life.
  final L spot;
}

/// Said wherever tactics are listed: one sign is not proof.
const tacticsCaution = L(
  'Satu tanda sahaja tidak membuktikan sesuatu itu scam. Mesej yang sah juga kadang-kadang menakutkan atau mendesak. Yang penting ialah menyemak melalui saluran rasmi.',
  'One sign alone doesn\'t prove something is a scam. Genuine messages can also be alarming or urgent. What matters is checking through official channels.',
);

/// Shown for genuine messages, which use none of these tactics to steer you.
const noTacticsNote = L(
  'Mesej ini memberitahu, bukan memanipulasi. Ia tidak menekan anda, tidak meminta rahsia dan menunjuk kepada saluran rasmi.',
  'This message informs rather than manipulates. It doesn\'t pressure you, ask for secrets, and points to official channels.',
);
