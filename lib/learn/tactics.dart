import 'package:flutter/material.dart';

import '../l10n/lang.dart';

/// The ways scammers try to steer a person's feelings so they act before they
/// think. Shown after each case ("Scam Anatomy"), so the player learns the
/// pattern and not just the one example.
enum Tactic {
  urgency(
    Icons.timer_outlined,
    L('Desakan masa', 'Urgency'),
    L('Anda diberi masa sangat singkat supaya tidak sempat menyemak.', 'You get very little time, so you can\'t stop to check.'),
    L('"Tindakan dalam 12 jam atau parcel dipulangkan."', '"Act within 12 hours or the parcel is returned."'),
  ),
  fear(
    Icons.warning_amber_rounded,
    L('Menakutkan', 'Fear'),
    L('Ancaman seperti akaun disekat atau ditangkap membuat anda panik.', 'Threats such as a blocked account or an arrest make you panic.'),
    L('"Akaun anda akan disekat dalam 24 jam."', '"Your account will be suspended within 24 hours."'),
  ),
  greed(
    Icons.savings_outlined,
    L('Terlalu bagus untuk jadi benar', 'Too good to be true'),
    L('Untung besar atau harga luar biasa murah menarik anda untuk membayar dahulu.', 'Huge profit or a surprisingly low price lures you into paying first.'),
    L('"Untung 30% seminggu tanpa risiko."', '"30% profit a week with no risk."'),
  ),
  authority(
    Icons.badge_outlined,
    L('Menyamar pihak berkuasa', 'Pretending to be an authority'),
    L('Penipu mengaku sebagai bank, polis, kurier atau majikan supaya anda patuh.', 'Scammers claim to be a bank, the police, a courier or an employer so you comply.'),
    L('"Saya Inspektor dari Bukit Aman."', '"I am an inspector from police headquarters."'),
  ),
  trust(
    Icons.handshake_outlined,
    L('Mengeksploitasi kepercayaan', 'Exploiting trust'),
    L('Mereka menggunakan kawan, kekasih atau kenalan supaya anda berasa selamat.', 'They use a friend, partner or acquaintance so you feel safe.'),
    L('"Hai, ini saya, tersilap hantar kod kepada awak."', '"Hi, it\'s me, I sent you a code by mistake."'),
  ),
  secrecy(
    Icons.visibility_off_outlined,
    L('Disuruh berahsia', 'Told to keep it secret'),
    L('Anda dilarang memberitahu keluarga atau kawan, kerana mereka akan nampak penipuannya.', 'You are told not to tell family or friends, because they would spot the scam.'),
    L('"Jangan beritahu sesiapa, termasuk keluarga anda."', '"Don\'t tell anyone, including your family."'),
  ),
  socialProof(
    Icons.groups_outlined,
    L('Bukti sosial palsu', 'Fake social proof'),
    L('Ulasan, testimoni dan ahli kumpulan yang diatur supaya ia nampak ramai percaya.', 'Staged reviews, testimonials and group members make it look like many people trust it.'),
    L('"Saya baru keluarkan RM12,000 hari ini!"', '"I just withdrew RM12,000 today!"'),
  ),
  technical(
    Icons.link_off_rounded,
    L('Penipuan teknikal', 'Technical deception'),
    L('Pautan, alamat email atau laman yang menyerupai yang sebenar, tetapi alamatnya berbeza.', 'Links, email addresses or sites that look real, but the address is different.'),
    L('"bankmutiara.com.my.secure-login.verify-id.top"', '"bankmutiara.com.my.secure-login.verify-id.top"'),
  );

  const Tactic(this.icon, this.name, this.summary, this.example);

  final IconData icon;
  final L name;
  final L summary;

  /// A short fictional example line.
  final L example;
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
