import 'package:flutter/material.dart';

import '../l10n/lang.dart';

/// Offline safety guidance. It is bundled with the app, so it can be out of
/// date: contact details and procedures change. [kitLastReviewed] says when the
/// content was last checked against official sources, and the screen says so too.
///
/// Re-check before every release:
/// - NSRC hotline 997: runs 24 hours a day; a call to 997 counts as a police
///   report (checked 2026-11-22 against malaysia.gov.my and news reports from
///   March 2026; older 8am to 8pm information is out of date).
/// - Semak Mule (PDRM) for checking a phone number or bank account.
const String kitLastReviewed = '2026-11-22';

class KitGuide {
  const KitGuide({
    required this.id,
    required this.icon,
    required this.title,
    required this.summary,
    required this.steps,
  });

  final String id;
  final IconData icon;
  final L title;
  final L summary;
  final List<L> steps;
}

/// Shown first and always visible: what to do if money has already gone.
const kitEmergencyTitle = L('Sudah terkena scam?', 'Already caught by a scam?');
const kitEmergencySteps = <L>[
  L(
    'Hubungi NSRC di 997 dengan segera. Talian ini beroperasi 24 jam, dan panggilan ke 997 dikira sebagai laporan polis.',
    'Call the NSRC on 997 right away. The line runs 24 hours, and a call to 997 counts as a police report.',
  ),
  L(
    'Hubungi bank anda melalui nombor di belakang kad, dan minta akaun atau kad dibekukan.',
    'Call your bank on the number on the back of your card and ask for the account or card to be frozen.',
  ),
  L(
    'Semakin cepat anda menghubungi, semakin besar peluang wang disekat. Jangan tunggu.',
    'The faster you call, the better the chance the money can be stopped. Don\'t wait.',
  ),
];

const List<KitGuide> kitGuides = [
  KitGuide(
    id: 'links',
    icon: Icons.link_off_rounded,
    title: L('Mengenal pautan palsu', 'Spotting fake links'),
    summary: L(
      'Baca alamat dari kanan ke kiri sebelum "/".',
      'Read the address before the first "/", from right to left.',
    ),
    steps: [
      L(
        'Cari bahagian terakhir sebelum "/" pertama. Itulah laman sebenar, contohnya "verify-id.top".',
        'Find the last part before the first "/". That is the real site, for example "verify-id.top".',
      ),
      L(
        'Nama bank atau kurier di bahagian depan alamat hanyalah hiasan. Sesiapa boleh menaipnya.',
        'A bank or courier name at the start of an address is decoration. Anyone can type it.',
      ),
      L(
        'Jangan tekan pautan dalam mesej yang tidak diminta. Buka aplikasi rasmi atau taip sendiri alamat laman itu.',
        'Don\'t tap links in messages you didn\'t ask for. Open the official app or type the site address yourself.',
      ),
      L(
        'Pautan pendek dan kod QR dalam mesej asing juga berisiko. Anda tidak nampak ke mana ia pergi.',
        'Short links and QR codes in messages from strangers are risky too. You can\'t see where they go.',
      ),
    ],
  ),
  KitGuide(
    id: 'otp',
    icon: Icons.password,
    title: L('Melindungi OTP dan TAC', 'Protecting your OTP and TAC'),
    summary: L(
      'Kod itu ialah kunci akaun anda. Jangan berikan kepada sesiapa.',
      'That code is the key to your account. Never give it to anyone.',
    ),
    steps: [
      L(
        'Bank, polis, kurier dan kawan yang sebenar tidak akan meminta OTP atau TAC anda.',
        'A real bank, police officer, courier or friend will never ask for your OTP or TAC.',
      ),
      L(
        'Jika anda menerima kod yang tidak diminta, seseorang sedang cuba masuk ke akaun anda. Jangan kongsi, dan semak aplikasi rasmi.',
        'If you get a code you didn\'t request, someone is trying to get into your account. Don\'t share it, and check the official app.',
      ),
      L(
        'Baca mesej kod dengan teliti: ia biasanya menyebut tujuannya dan amaran supaya tidak berkongsi.',
        'Read the code message carefully: it usually names its purpose and warns you not to share it.',
      ),
    ],
  ),
  KitGuide(
    id: 'verify',
    icon: Icons.verified_user_outlined,
    title: L('Mengesahkan pemanggil atau organisasi', 'Verifying a caller or organisation'),
    summary: L(
      'Letak telefon, dan hubungi semula melalui nombor yang anda cari sendiri.',
      'Hang up and call back using a number you found yourself.',
    ),
    steps: [
      L(
        'Jangan percaya nama atau nombor yang dipaparkan. Nombor pemanggil boleh dipalsukan.',
        'Don\'t trust a displayed name or number. Caller numbers can be faked.',
      ),
      L(
        'Letak telefon, kemudian hubungi organisasi itu melalui nombor di laman rasmi, di belakang kad atau di penyata.',
        'Hang up, then contact the organisation on the number from its official site, your card or a statement.',
      ),
      L(
        'Pegawai sebenar tidak meminta anda memindahkan wang ke "akaun selamat" dan tidak melarang anda memberitahu keluarga.',
        'A real officer never asks you to move money to a "safe account" and never forbids you from telling family.',
      ),
      L(
        'Jika anda takut, itulah masa terbaik untuk berhenti dan bertanya kepada orang yang dipercayai.',
        'If you feel scared, that is the best moment to stop and ask someone you trust.',
      ),
    ],
  ),
  KitGuide(
    id: 'apk',
    icon: Icons.android_outlined,
    title: L('Mengelak fail APK yang mencurigakan', 'Avoiding suspicious APK files'),
    summary: L(
      'Pasang aplikasi hanya daripada kedai aplikasi rasmi.',
      'Install apps only from the official app store.',
    ),
    steps: [
      L(
        'Fail APK yang dihantar melalui mesej atau pautan boleh mengawal telefon anda dan membaca kod OTP.',
        'An APK file sent by message or link can take over your phone and read your OTP codes.',
      ),
      L(
        'Jangan benarkan "pasang daripada sumber tidak dikenali" untuk permintaan orang yang tidak anda kenal.',
        'Don\'t allow "install from unknown sources" for a request from someone you don\'t know.',
      ),
      L(
        'Jika sudah memasang aplikasi yang meragukan, hubungi bank anda dan minta bantuan segera. Nyahpasang aplikasi itu dan hubungi 997.',
        'If you already installed a doubtful app, contact your bank at once and ask for help. Uninstall the app and call 997.',
      ),
    ],
  ),
  KitGuide(
    id: 'mule',
    icon: Icons.manage_accounts_outlined,
    title: L('Mengenal rekrut akaun keldai', 'Recognising money mule recruitment'),
    summary: L(
      'Jangan benarkan sesiapa menggunakan akaun bank atau IC anda.',
      'Never let anyone use your bank account or IC.',
    ),
    steps: [
      L(
        'Tawaran "kerja mudah" yang meminta akaun bank, kad atau salinan IC mungkin untuk memindahkan wang haram.',
        'An "easy job" that asks for your bank account, card or IC copy may be for moving illegal money.',
      ),
      L(
        'Anda yang boleh disiasat, bukan penipu itu, kerana akaun itu atas nama anda.',
        'You can be investigated, not the scammer, because the account is in your name.',
      ),
      L(
        'Menjual atau meminjamkan akaun bank ialah kesalahan. Tolak tawaran seperti itu dan laporkan.',
        'Selling or lending a bank account is an offence. Refuse such offers and report them.',
      ),
    ],
  ),
  KitGuide(
    id: 'after',
    icon: Icons.emergency_outlined,
    title: L('Jika wang sudah dipindahkan', 'If money has already been transferred'),
    summary: L('Bertindak dalam jam pertama. Tiap minit penting.', 'Act in the first hour. Every minute counts.'),
    steps: [
      L(
        'Hubungi 997 (NSRC) dengan segera. Panggilan ke 997 dikira sebagai laporan polis.',
        'Call 997 (NSRC) immediately. A call to 997 counts as a police report.',
      ),
      L(
        'Hubungi bank anda dan minta transaksi dikesan dan akaun dibekukan.',
        'Call your bank and ask for the transaction to be traced and the account frozen.',
      ),
      L(
        'Beritahu butiran: jumlah, masa, nama bank penerima dan nombor akaun yang anda ingat.',
        'Give the details: the amount, the time, the receiving bank and the account number you remember.',
      ),
      L(
        'Jangan membalas atau menghubungi scammer lagi, dan jangan bayar sesiapa yang menawarkan "mendapatkan semula wang" anda.',
        'Don\'t reply to or contact the scammer again, and don\'t pay anyone who offers to "recover your money".',
      ),
    ],
  ),
  KitGuide(
    id: 'evidence',
    icon: Icons.folder_copy_outlined,
    title: L('Menyimpan bukti', 'Preserving evidence'),
    summary: L(
      'Jangan padam apa-apa. Bukti membantu pihak berkuasa.',
      'Don\'t delete anything. Evidence helps the authorities.',
    ),
    steps: [
      L(
        'Ambil tangkapan skrin mesej, profil, pautan, nombor telefon dan nombor akaun.',
        'Take screenshots of the messages, the profile, the links, the phone numbers and the account numbers.',
      ),
      L('Simpan resit pemindahan dan penyata bank.', 'Keep the transfer receipt and the bank statement.'),
      L(
        'Jangan padam perbualan atau sekat akaun itu sebelum bukti disimpan.',
        'Don\'t delete the chat or block the account before the evidence is saved.',
      ),
      L(
        'Catat masa kejadian dan apa yang berlaku mengikut urutan.',
        'Write down when it happened and what happened, in order.',
      ),
    ],
  ),
  KitGuide(
    id: 'report',
    icon: Icons.local_police_outlined,
    title: L('Menghubungi bank dan pihak berkuasa', 'Contacting the bank and the authorities'),
    summary: L('Siapa yang dihubungi, dan apa yang perlu dikatakan.', 'Who to contact, and what to say.'),
    steps: [
      L(
        'NSRC 997 untuk melaporkan scam dan menyekat wang. Talian ini 24 jam.',
        'NSRC 997 to report a scam and block funds. The line is open 24 hours.',
      ),
      L(
        'Bank anda, melalui nombor di belakang kad, untuk membekukan kad dan akaun.',
        'Your bank, on the number on the back of your card, to freeze the card and account.',
      ),
      L(
        'Portal Semak Mule (PDRM) untuk menyemak nombor telefon atau akaun yang mencurigakan sebelum membayar.',
        'The PDRM Semak Mule portal to check a suspicious phone number or account before paying.',
      ),
      L(
        'Sahkan nombor dan prosedur terkini melalui laman rasmi, kerana maklumat boleh berubah.',
        'Confirm the current numbers and procedures on the official sites, because they can change.',
      ),
    ],
  ),
];
