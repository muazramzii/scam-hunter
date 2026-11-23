import '../l10n/lang.dart';
import '../learn/tactics.dart';
import '../models/case_model.dart';

part 'cases_chapter3.dart';

// All names, numbers, links, banks and companies below are fictional.
// Phone numbers are partly masked on purpose so none of them is a real number.

Seg _s(String ms, String en, {String? clue, L? note, String? link, String? href}) =>
    Seg(L(ms, en), clue: clue, note: note, linkDomain: link, linkUrl: href);

/// Same text in both languages (URLs, numbers, brand names).
Seg _same(String text, {String? clue, L? note, String? link}) =>
    Seg(L(text, text), clue: clue, note: note, linkDomain: link);

const _noteBrand = L(
  'Nama syarikat boleh ditulis oleh sesiapa sahaja. Ia bukan bukti sah atau palsu.',
  'Anyone can type a company name. It doesn\'t prove the message is real or fake.',
);

// ---------------------------------------------------------------------------
// Case 01 · Parcel delivery scam (SMS) · Easy
// ---------------------------------------------------------------------------

final _case01 = ScamCase(
  id: 'parcel_01',
  number: 1,
  category: Category.parcel,
  difficulty: Difficulty.easy,
  tacticClues: const {
    Tactic.urgency: ['urgency'],
    Tactic.technical: ['fake_link', 'foreign_number'],
  },
  title: const L('Parcel Tertahan', 'The Stuck Parcel'),
  summary: const L('SMS mendakwa parcel anda tidak dapat dihantar.', 'A text claims your parcel can\'t be delivered.'),
  background: const L(
    'Aina sedang menunggu kasut yang dibelinya dalam talian minggu lalu. Pagi ini, dia menerima SMS daripada nombor yang tidak dikenali tentang parcelnya. '
        'Dia hampir menekan pautan itu, tetapi meminta anda menyemaknya dahulu.',
    'Aina is waiting for shoes she bought online last week. This morning she got a text from an unknown number about her parcel. '
        'She almost tapped the link, but asked you to check it first.',
  ),
  objective: const L(
    'Kenal pasti tanda-tanda amaran dalam SMS ini dan tentukan tindakan paling selamat untuk Aina.',
    'Find the warning signs in this text and decide the safest thing for Aina to do.',
  ),
  artifacts: [
    ChatArtifact(
      tabLabel: const L('SMS', 'SMS'),
      style: ChatStyle.sms,
      contact: _same('+855 9x-xxx-0192', clue: 'foreign_number'),
      contactSub: _s(
        'Bukan dalam kenalan',
        'Not in contacts',
        note: const L(
          'Ramai penghantar sah juga tiada dalam kenalan anda.',
          'Many genuine senders aren\'t in your contacts either.',
        ),
      ),
      dayLabel: const L('Hari ini', 'Today'),
      messages: [
        ChatMessage(
          time: '09:12',
          segs: [
            _same('KilatPos: ', note: _noteBrand),
            _s(
              'Parcel anda TIDAK DAPAT DIHANTAR kerana alamat tidak lengkap. ',
              'Your parcel CANNOT BE DELIVERED due to an incomplete address. ',
              clue: 'generic',
            ),
            _s(
              'Kemas kini dalam masa 12 jam atau parcel akan dipulangkan kepada penghantar. ',
              'Update within 12 hours or the parcel will be returned to the sender. ',
              clue: 'urgency',
            ),
            _s('Bayar caj penghantaran semula RM1.99 di: ', 'Pay a RM1.99 redelivery fee at: ', clue: 'small_fee'),
            _same('kilatpos-my.parcel-verify.xyz/update', clue: 'fake_link', link: 'parcel-verify.xyz'),
          ],
        ),
        ChatMessage(
          time: '09:13',
          segs: [
            _s(
              'Sila masukkan nama penuh, alamat dan butiran kad bank untuk pengesahan.',
              'Please enter your full name, address and bank card details for verification.',
              clue: 'card_details',
            ),
          ],
        ),
        ChatMessage(
          time: '09:20',
          incoming: false,
          segs: [_s('Eh, betul ke ni? Kasut saya ke?', 'Wait, is this real? Is it my shoes?')],
        ),
      ],
    ),
  ],
  clues: const [
    Clue(
      id: 'foreign_number',
      kind: ClueKind.redFlag,
      label: L('Nombor luar negara', 'Foreign phone number'),
      explanation: L(
        'Kod +855 ialah nombor luar negara. Syarikat kurier tempatan tidak menghantar notifikasi daripada nombor peribadi luar negara.',
        '+855 is an overseas number. A local courier wouldn\'t send delivery notices from a foreign personal number.',
      ),
      hint: L('Lihat siapa yang menghantar SMS ini.', 'Look at who sent this text.'),
    ),
    Clue(
      id: 'generic',
      kind: ClueKind.redFlag,
      label: L('Tiada nombor tracking atau nama', 'No tracking number or name'),
      explanation: L(
        'Mesej tidak menyebut nama anda, nombor tracking atau kedai. Scammer menghantar mesej umum yang sama kepada ribuan orang.',
        'It doesn\'t mention your name, a tracking number or the shop. Scammers send the same generic text to thousands of people.',
      ),
      hint: L('Adakah mesej ini menyebut parcel yang mana?', 'Does the message say which parcel it is?'),
    ),
    Clue(
      id: 'urgency',
      kind: ClueKind.redFlag,
      label: L('Desakan masa', 'Time pressure'),
      explanation: L(
        'Had masa "12 jam" dicipta supaya anda panik dan bertindak tanpa berfikir.',
        'The "12 hours" deadline is there to make you panic and act without thinking.',
      ),
      hint: L('Cari ayat yang membuat anda rasa tergesa-gesa.', 'Find the sentence that makes you feel rushed.'),
    ),
    Clue(
      id: 'small_fee',
      kind: ClueKind.redFlag,
      label: L('Bayaran kecil yang pelik', 'Odd small fee'),
      explanation: L(
        'Jumlah kecil seperti RM1.99 dipilih supaya anda tidak curiga. Tujuan sebenar ialah mencuri butiran kad anda.',
        'A tiny amount like RM1.99 is chosen so you won\'t worry about it. The real goal is to steal your card details.',
      ),
      hint: L('Kenapa kurier minta bayaran melalui SMS?', 'Why would a courier ask for payment by text?'),
    ),
    Clue(
      id: 'fake_link',
      kind: ClueKind.redFlag,
      label: L('Pautan palsu', 'Fake link'),
      explanation: L(
        'Alamat sebenar laman ini ialah "parcel-verify.xyz", bukan laman rasmi kurier. Nama jenama di depan pautan hanyalah samaran.',
        'The real address is "parcel-verify.xyz", not the courier\'s official site. The brand name at the start is just a disguise.',
      ),
      hint: L(
        'Baca pautan dengan teliti, terutamanya bahagian sebelum "/".',
        'Read the link carefully, especially the part before the "/".',
      ),
    ),
    Clue(
      id: 'card_details',
      kind: ClueKind.redFlag,
      label: L('Minta butiran kad bank', 'Asks for bank card details'),
      explanation: L(
        'Kurier tidak memerlukan butiran kad bank anda untuk mengesahkan alamat. Ini tanda jelas pancingan data.',
        'A courier never needs your bank card to confirm an address. This is a clear sign of phishing.',
      ),
      hint: L('Apa maklumat yang diminta dalam mesej kedua?', 'What information does the second message ask for?'),
    ),
  ],
  isScam: true,
  verdictExplanation: const L(
    'Ini scam penghantaran parcel. Ia menggunakan nombor luar negara, mesej umum, desakan masa dan pautan palsu untuk mencuri butiran kad bank.',
    'This is a parcel delivery scam. It uses a foreign number, a generic message, time pressure and a fake link to steal bank card details.',
  ),
  actions: const [
    ActionOption(
      L(
        'Tekan pautan tetapi isi alamat sahaja, tanpa butiran kad.',
        'Tap the link but only fill in the address, not the card details.',
      ),
      ActionQuality.bad,
      L(
        'Membuka pautan palsu pun berisiko. Laman itu boleh merekod maklumat anda atau meminta anda memuat turun aplikasi berbahaya.',
        'Even opening a fake link is risky. The page can record what you type or push you to install a harmful app.',
      ),
    ),
    ActionOption(
      L(
        'Jangan tekan pautan. Semak status parcel dengan nombor tracking daripada kedai, melalui aplikasi atau laman rasmi kurier. Kemudian padam dan sekat nombor itu.',
        'Don\'t tap the link. Check the parcel using the tracking number from the shop, in the courier\'s official app or website. Then delete and block the number.',
      ),
      ActionQuality.best,
      L(
        'Tepat! Anda menyemak melalui saluran rasmi yang anda cari sendiri, bukan pautan yang diberikan.',
        'Exactly! You checked through an official channel you found yourself, not the link you were given.',
      ),
    ),
    ActionOption(
      L('Balas SMS itu untuk bertanya sama ada ia benar.', 'Reply to the text to ask whether it\'s real.'),
      ActionQuality.bad,
      L(
        'Membalas memberitahu scammer nombor anda aktif, dan anda akan menerima lebih banyak mesej penipuan.',
        'Replying tells the scammer your number is active, so you\'ll get even more scam messages.',
      ),
    ),
    ActionOption(
      L('Padam dan sekat nombor itu sahaja.', 'Just delete and block the number.'),
      ActionQuality.okay,
      L(
        'Selamat, tetapi lebih baik juga semak parcel sebenar melalui saluran rasmi supaya anda tahu status sebenarnya.',
        'Safe, but it\'s better to also check your real parcel through the official channel so you know its actual status.',
      ),
    ),
  ],
  tips: const [
    L(
      'Syarikat kurier tidak meminta butiran kad bank melalui pautan SMS.',
      'Couriers don\'t ask for bank card details through SMS links.',
    ),
    L(
      'Jejak parcel menggunakan nombor tracking daripada kedai, dalam aplikasi atau laman rasmi kurier.',
      'Track parcels with the tracking number from the shop, in the courier\'s official app or website.',
    ),
    L(
      'Baca alamat pautan dengan teliti. Bahagian sebelum "/" pertama menunjukkan laman sebenar.',
      'Read link addresses carefully. The part before the first "/" shows the real site.',
    ),
    L(
      'Jika anda telah memasukkan butiran kad, hubungi bank anda dan NSRC di 997 dengan segera.',
      'If you already entered card details, call your bank and the NSRC at 997 immediately.',
    ),
  ],
);

// ---------------------------------------------------------------------------
// Case 02 · Job scam (messenger chat) · Easy
// ---------------------------------------------------------------------------

final _case02 = ScamCase(
  id: 'job_02',
  number: 2,
  category: Category.job,
  difficulty: Difficulty.easy,
  tacticClues: const {
    Tactic.greed: ['easy_task', 'high_pay'],
    Tactic.urgency: ['pressure'],
  },
  title: const L('Kerja Sambilan "Mudah"', 'The "Easy" Part-Time Job'),
  summary: const L('Tawaran kerja dari rumah dengan gaji lumayan.', 'A work-from-home offer with great pay.'),
  background: const L(
    'Danial, pelajar universiti, sedang mencari kerja sambilan untuk menampung yuran. Seorang "perekrut" menghubunginya melalui aplikasi mesej dengan tawaran yang kedengaran sangat menarik.',
    'Danial, a university student, is looking for part-time work to help pay his fees. A "recruiter" messaged him with an offer that sounds amazing.',
  ),
  objective: const L(
    'Siasat perbualan ini. Adakah tawaran kerja ini benar atau perangkap?',
    'Investigate this chat. Is this job offer real or a trap?',
  ),
  artifacts: [
    ChatArtifact(
      tabLabel: const L('Chat', 'Chat'),
      style: ChatStyle.messenger,
      contact: _s(
        'Cik Aina · HR Recruitment',
        'Ms Aina · HR Recruitment',
        note: const L('Gelaran "HR" boleh ditulis oleh sesiapa sahaja.', 'Anyone can call themselves "HR".'),
      ),
      contactSub: _same('+60 1x-xxx 7734'),
      dayLabel: const L('Hari ini', 'Today'),
      messages: [
        ChatMessage(
          time: '14:02',
          segs: [
            _s(
              'Hai! Saya Aina dari Agensi Bakat Gemilang. ',
              'Hi! I\'m Aina from Gemilang Talent Agency. ',
              note: _noteBrand,
            ),
            _s(
              'Nombor anda kami dapat daripada pangkalan data pencari kerja.',
              'We got your number from a job seekers database.',
              clue: 'unsolicited',
            ),
          ],
        ),
        ChatMessage(
          time: '14:02',
          segs: [
            _s(
              'Kami tawarkan kerja dari rumah: tekan "like" dan "follow" video di media sosial. ',
              'We offer work from home: just "like" and "follow" videos on social media. ',
              clue: 'easy_task',
            ),
            _s(
              'Gaji RM300 hingga RM800 sehari, tiada pengalaman diperlukan!',
              'Earn RM300 to RM800 a day, no experience needed!',
              clue: 'high_pay',
            ),
          ],
        ),
        ChatMessage(time: '14:05', incoming: false, segs: [_s('Bagaimana nak mula?', 'How do I start?')]),
        ChatMessage(
          time: '14:06',
          segs: [
            _s(
              'Mudah sahaja! Mula-mula bayar yuran pendaftaran RM150 untuk aktifkan akaun ahli. ',
              'Easy! First pay a RM150 registration fee to activate your member account. ',
              clue: 'upfront_fee',
            ),
            _s(
              'Tawaran ini untuk 5 orang sahaja hari ini 🔥',
              'This offer is only for 5 people today 🔥',
              clue: 'pressure',
            ),
          ],
        ),
        ChatMessage(
          time: '14:07',
          segs: [
            _s(
              'Hantar juga gambar IC depan dan belakang serta nombor akaun bank anda untuk bayaran gaji.',
              'Also send photos of the front and back of your IC and your bank account number for salary payments.',
              clue: 'ic_request',
            ),
          ],
        ),
      ],
    ),
  ],
  clues: const [
    Clue(
      id: 'unsolicited',
      kind: ClueKind.redFlag,
      label: L('Dihubungi tanpa memohon', 'Contacted without applying'),
      explanation: L(
        'Danial tidak pernah memohon kerja ini. Majikan sebenar jarang menghubungi orang secara rawak melalui aplikasi mesej.',
        'Danial never applied for this job. Real employers rarely message random people out of the blue.',
      ),
      hint: L('Bagaimana "perekrut" ini mendapat nombor Danial?', 'How did this "recruiter" get Danial\'s number?'),
    ),
    Clue(
      id: 'easy_task',
      kind: ClueKind.redFlag,
      label: L('Kerja terlalu mudah', 'Task is too easy'),
      explanation: L(
        'Menekan "like" bukan kerja sebenar. Tugasan mudah digunakan untuk menarik minat sebelum mangsa diminta membayar.',
        'Liking videos isn\'t a real job. Simple tasks are used to hook victims before asking them to pay.',
      ),
      hint: L('Apakah sebenarnya kerja yang ditawarkan?', 'What is the job, exactly?'),
    ),
    Clue(
      id: 'high_pay',
      kind: ClueKind.redFlag,
      label: L('Gaji tidak realistik', 'Unrealistic pay'),
      explanation: L(
        'RM300 hingga RM800 sehari tanpa pengalaman adalah terlalu indah untuk menjadi kenyataan.',
        'RM300 to RM800 a day with no experience is too good to be true.',
      ),
      hint: L('Bandingkan gaji dengan kerja yang perlu dibuat.', 'Compare the pay with the work involved.'),
    ),
    Clue(
      id: 'upfront_fee',
      kind: ClueKind.redFlag,
      label: L('Bayar untuk dapat kerja', 'Pay to get the job'),
      explanation: L(
        'Majikan yang sah membayar anda, bukan sebaliknya. Yuran pendaftaran ialah tanda utama scam kerja.',
        'Real employers pay you, not the other way round. A registration fee is a classic job scam sign.',
      ),
      hint: L('Siapa yang perlu membayar siapa?', 'Who is paying whom?'),
    ),
    Clue(
      id: 'pressure',
      kind: ClueKind.redFlag,
      label: L('Tawaran "terhad"', '"Limited" offer'),
      explanation: L(
        '"5 orang sahaja hari ini" mencipta rasa takut terlepas supaya anda tidak sempat berfikir.',
        '"Only 5 people today" creates fear of missing out so you don\'t stop to think.',
      ),
      hint: L(
        'Cari ayat yang mendesak Danial membuat keputusan cepat.',
        'Find the line that pushes Danial to decide fast.',
      ),
    ),
    Clue(
      id: 'ic_request',
      kind: ClueKind.redFlag,
      label: L('Minta salinan IC dan akaun bank', 'Asks for IC copy and bank account'),
      explanation: L(
        'Salinan IC dan akaun bank boleh disalah guna untuk mendaftar akaun keldai (mule account) atas nama anda. Anda boleh disiasat polis.',
        'IC copies and bank details can be misused to open mule accounts in your name, and you could end up investigated by police.',
      ),
      hint: L('Apa dokumen peribadi yang diminta?', 'What personal documents are requested?'),
    ),
  ],
  isScam: true,
  verdictExplanation: const L(
    'Ini scam tawaran kerja. Gaji tidak realistik, yuran pendaftaran dan permintaan salinan IC menunjukkan tujuannya ialah mengambil wang dan identiti anda.',
    'This is a job scam. Unrealistic pay, a registration fee and a request for your IC show the goal is to take your money and identity.',
  ),
  actions: const [
    ActionOption(
      L(
        'Bayar RM150 kerana jumlahnya kecil berbanding gaji.',
        'Pay the RM150 since it\'s small compared to the salary.',
      ),
      ActionQuality.bad,
      L(
        'Selepas bayaran pertama, scammer biasanya meminta lebih banyak "yuran" dan gaji tidak akan dibayar.',
        'After the first payment, scammers usually ask for more "fees", and no salary ever arrives.',
      ),
    ),
    ActionOption(
      L('Hantar gambar IC sahaja, tetapi jangan bayar.', 'Send only the IC photos, but don\'t pay.'),
      ActionQuality.bad,
      L(
        'Salinan IC boleh digunakan untuk membuka akaun bank atau talian telefon atas nama anda.',
        'An IC copy can be used to open bank accounts or phone lines in your name.',
      ),
    ),
    ActionOption(
      L('Minta temu duga di pejabat syarikat dahulu.', 'Ask for an interview at the company office first.'),
      ActionQuality.okay,
      L(
        'Lebih baik daripada membayar, tetapi scammer pandai memberi alasan. Ingat: kerja sebenar tidak memerlukan bayaran.',
        'Better than paying, but scammers are good at excuses. Remember: real jobs never charge you.',
      ),
    ),
    ActionOption(
      L(
        'Berhenti membalas, jangan bayar atau hantar dokumen. Sekat dan laporkan akaun itu, dan cari kerja melalui portal kerjaya yang dipercayai.',
        'Stop replying, don\'t pay or send documents. Block and report the account, and look for jobs through trusted job portals.',
      ),
      ActionQuality.best,
      L(
        'Tepat! Anda melindungi wang dan identiti anda, dan mencari kerja melalui saluran yang selamat.',
        'Exactly! You protected your money and identity, and looked for work through safe channels.',
      ),
    ),
  ],
  tips: const [
    L(
      'Majikan yang sah tidak meminta yuran untuk memberi kerja.',
      'Legitimate employers never charge you to get a job.',
    ),
    L(
      'Jangan sesekali hantar gambar IC atau butiran akaun bank kepada orang yang tidak dikenali.',
      'Never send IC photos or bank account details to strangers.',
    ),
    L(
      'Semak nama syarikat dalam rekod pendaftaran syarikat rasmi sebelum menerima tawaran.',
      'Check the company in the official business registry before accepting an offer.',
    ),
    L(
      'Akaun keldai ialah jenayah. Jangan benarkan orang lain menggunakan akaun bank anda.',
      'Mule accounts are a crime. Never let anyone else use your bank account.',
    ),
  ],
);

// ---------------------------------------------------------------------------
// Case 03 · Phishing email · Medium
// ---------------------------------------------------------------------------

final _case03 = ScamCase(
  id: 'phishing_03',
  number: 3,
  category: Category.phishing,
  difficulty: Difficulty.medium,
  tacticClues: const {
    Tactic.authority: ['sender_domain'],
    Tactic.fear: ['threat'],
    Tactic.urgency: ['threat'],
    Tactic.technical: ['bad_link'],
  },
  title: const L('Akaun Akan Disekat?', 'Account Suspended?'),
  summary: const L(
    'Email "bank" memberi amaran akaun anda akan disekat.',
    'A "bank" email warns your account will be blocked.',
  ),
  background: const L(
    'Encik Rahman menggunakan Bank Mutiara untuk menerima gaji. Malam ini dia menerima email yang kelihatan rasmi, lengkap dengan logo bank. '
        'Dia risau gajinya tidak dapat dikeluarkan.',
    'Mr Rahman uses Bank Mutiara to receive his salary. Tonight he got an official-looking email with the bank\'s logo. '
        'He\'s worried he won\'t be able to withdraw his salary.',
  ),
  objective: const L(
    'Periksa email ini dengan teliti. Laman rasmi Bank Mutiara ialah bankmutiara.com.my.',
    'Check this email carefully. Bank Mutiara\'s official website is bankmutiara.com.my.',
  ),
  artifacts: [
    EmailArtifact(
      tabLabel: const L('Email', 'Email'),
      time: '23:47',
      fromName: _s(
        'Keselamatan Bank Mutiara',
        'Bank Mutiara Security',
        note: const L(
          'Nama paparan email boleh ditukar kepada apa sahaja. Semak alamat email sebenar.',
          'The display name can be set to anything. Check the actual email address.',
        ),
      ),
      fromAddress: _same('security@bankmutiara-alert.support', clue: 'sender_domain'),
      to: _s('Penerima tidak didedahkan', 'Undisclosed recipients', clue: 'mass_mail'),
      subject: [
        _s(
          '[TINDAKAN SEGERA] Akaun anda akan DISEKAT dalam masa 24 jam',
          '[URGENT ACTION] Your account will be SUSPENDED within 24 hours',
          clue: 'threat',
        ),
      ],
      body: [
        Block(BlockType.banner, [
          _same(
            'BANK MUTIARA',
            note: const L('Logo dan warna jenama mudah disalin.', 'Logos and brand colours are easy to copy.'),
          ),
        ]),
        Block(BlockType.text, [_s('Pelanggan yang dihormati,', 'Dear valued customer,', clue: 'generic_greeting')]),
        Block(BlockType.text, [
          _s(
            'Kami telah mengesan aktiviti log masuk luar biasa pada akaun anda. ',
            'We detected unusual sign-in activity on your account. ',
            note: const L(
              'Bank memang menghantar amaran keselamatan. Ayat ini sahaja tidak membuktikan ia scam.',
              'Banks do send security alerts. This sentence alone doesn\'t prove it\'s a scam.',
            ),
          ),
          _s(
            'Untuk mengelakkan akaun disekat, sila sahkan identiti anda sekarang.',
            'To avoid suspension, please verify your identity now.',
          ),
        ]),
        Block(BlockType.button, [
          _s(
            'Sahkan Akaun Saya',
            'Verify My Account',
            clue: 'bad_link',
            link: 'verify-id.top',
            href: 'http://bankmutiara.com.my.secure-login.verify-id.top/login',
          ),
        ]),
        Block(BlockType.small, [
          _same('http://bankmutiara.com.my.secure-login.verify-id.top/login', clue: 'bad_link', link: 'verify-id.top'),
        ]),
        Block(BlockType.text, [
          _s(
            'Anda perlu menyediakan nombor kad, PIN dan kod TAC anda untuk proses pengesahan.',
            'You will need your card number, PIN and TAC code for verification.',
            clue: 'credentials',
          ),
        ]),
        Block(BlockType.text, [_s('Pasukan Keselamatan Bank Mutiara', 'Bank Mutiara Security Team')]),
        Block(BlockType.small, [
          _s(
            'Hak cipta © Bank Mutiara Berhad. Semua hak terpelihara.',
            'Copyright © Bank Mutiara Berhad. All rights reserved.',
            note: const L(
              'Notis hak cipta mudah disalin dan tidak membuktikan apa-apa.',
              'A copyright notice is easy to copy and proves nothing.',
            ),
          ),
        ]),
      ],
    ),
  ],
  clues: const [
    Clue(
      id: 'sender_domain',
      kind: ClueKind.redFlag,
      label: L('Alamat email palsu', 'Fake sender address'),
      explanation: L(
        'Email datang dari "bankmutiara-alert.support", bukan "bankmutiara.com.my". Scammer menggunakan domain yang hampir sama untuk menipu.',
        'It comes from "bankmutiara-alert.support", not "bankmutiara.com.my". Scammers use lookalike domains to fool you.',
      ),
      hint: L(
        'Bandingkan alamat pengirim dengan laman rasmi bank.',
        'Compare the sender\'s address with the bank\'s official site.',
      ),
    ),
    Clue(
      id: 'mass_mail',
      kind: ClueKind.redFlag,
      label: L('Dihantar secara beramai-ramai', 'Sent to many people'),
      explanation: L(
        '"Penerima tidak didedahkan" bermaksud email yang sama dihantar kepada ramai orang sekali gus.',
        '"Undisclosed recipients" means the same email was sent to lots of people at once.',
      ),
      hint: L('Kepada siapa email ini dihantar?', 'Who was this email sent to?'),
    ),
    Clue(
      id: 'threat',
      kind: ClueKind.redFlag,
      label: L('Ugutan dan desakan', 'Threat and urgency'),
      explanation: L(
        'Huruf besar, "TINDAKAN SEGERA" dan had 24 jam bertujuan membuat anda takut supaya bertindak tanpa menyemak.',
        'Capital letters, "URGENT ACTION" and a 24-hour deadline are meant to scare you into acting without checking.',
      ),
      hint: L('Lihat tajuk email.', 'Look at the subject line.'),
    ),
    Clue(
      id: 'generic_greeting',
      kind: ClueKind.redFlag,
      label: L('Sapaan umum', 'Generic greeting'),
      explanation: L(
        'Bank anda tahu nama anda. "Pelanggan yang dihormati" menunjukkan pengirim tidak tahu siapa anda.',
        'Your bank knows your name. "Dear valued customer" shows the sender doesn\'t know who you are.',
      ),
      hint: L('Bagaimana email ini memanggil Encik Rahman?', 'How does the email address Mr Rahman?'),
    ),
    Clue(
      id: 'bad_link',
      kind: ClueKind.redFlag,
      label: L('Pautan menyamar', 'Disguised link'),
      explanation: L(
        'Pautan ini bermula dengan "bankmutiara.com.my" tetapi laman sebenar ialah "verify-id.top". Bahagian terakhir sebelum "/" menentukan laman sebenar.',
        'The link starts with "bankmutiara.com.my" but the real site is "verify-id.top". The last part before the "/" decides where you really go.',
      ),
      hint: L('Baca keseluruhan pautan di bawah butang.', 'Read the full link under the button.'),
    ),
    Clue(
      id: 'credentials',
      kind: ClueKind.redFlag,
      label: L('Minta PIN dan TAC', 'Asks for PIN and TAC'),
      explanation: L(
        'Bank tidak akan meminta PIN, kata laluan atau kod TAC melalui email, SMS atau panggilan telefon.',
        'A bank will never ask for your PIN, password or TAC code by email, text or phone call.',
      ),
      hint: L('Apa maklumat yang diminta untuk "pengesahan"?', 'What does it ask for "verification"?'),
    ),
  ],
  isScam: true,
  verdictExplanation: const L(
    'Ini email pancingan data (phishing). Alamat pengirim dan pautan bukan milik bank, dan ia meminta PIN serta TAC yang tidak pernah diminta oleh bank.',
    'This is a phishing email. The sender and link don\'t belong to the bank, and it asks for a PIN and TAC that banks never ask for.',
  ),
  actions: const [
    ActionOption(
      L(
        'Tekan butang, tetapi tutup laman itu jika ia kelihatan palsu.',
        'Tap the button, but close the page if it looks fake.',
      ),
      ActionQuality.bad,
      L(
        'Laman phishing boleh kelihatan sama seperti laman sebenar. Anda mungkin tidak dapat membezakannya.',
        'Phishing pages can look identical to the real one. You may not be able to tell the difference.',
      ),
    ),
    ActionOption(
      L(
        'Jangan tekan pautan. Buka aplikasi rasmi bank atau taip alamat laman sendiri untuk menyemak akaun, dan laporkan email ini kepada bank.',
        'Don\'t tap the link. Open the bank\'s official app or type its address yourself to check the account, and report this email to the bank.',
      ),
      ActionQuality.best,
      L(
        'Tepat! Menyemak melalui saluran rasmi yang anda buka sendiri ialah cara paling selamat.',
        'Exactly! Checking through an official channel you open yourself is the safest way.',
      ),
    ),
    ActionOption(
      L('Padam email itu sahaja.', 'Just delete the email.'),
      ActionQuality.okay,
      L(
        'Selamat, tetapi melaporkannya kepada bank membantu mereka memberi amaran kepada pelanggan lain.',
        'Safe, but reporting it to the bank helps them warn other customers.',
      ),
    ),
    ActionOption(
      L(
        'Balas email untuk meminta bukti bahawa ia daripada bank.',
        'Reply to the email asking for proof that it\'s from the bank.',
      ),
      ActionQuality.bad,
      L(
        'Scammer akan membalas dengan "bukti" palsu dan terus memujuk anda.',
        'The scammer will reply with fake "proof" and keep pushing you.',
      ),
    ),
  ],
  tips: const [
    L(
      'Bank tidak pernah meminta PIN, kata laluan atau TAC melalui email, SMS atau panggilan.',
      'Banks never ask for your PIN, password or TAC by email, text or call.',
    ),
    L(
      'Semak alamat email pengirim, bukan hanya nama paparan.',
      'Check the sender\'s email address, not just the display name.',
    ),
    L(
      'Tekan lama pada pautan untuk melihat alamat sebenar sebelum membukanya.',
      'Long-press a link to see its real address before opening it.',
    ),
    L(
      'Untuk urusan bank, sentiasa gunakan aplikasi rasmi atau taip alamat laman sendiri.',
      'For banking, always use the official app or type the website address yourself.',
    ),
  ],
);

// ---------------------------------------------------------------------------
// Case 04 · Fake online shopping (web page) · Medium
// ---------------------------------------------------------------------------

final _case04 = ScamCase(
  id: 'shopping_04',
  number: 4,
  category: Category.shopping,
  difficulty: Difficulty.medium,
  tacticClues: const {
    Tactic.greed: ['too_cheap'],
    Tactic.urgency: ['countdown'],
    Tactic.socialProof: ['fake_reviews'],
    Tactic.technical: ['unofficial_site'],
  },
  title: const L('Telefon Murah Gila', 'The Too-Cheap Phone'),
  summary: const L('Iklan telefon flagship dengan diskaun 90%.', 'An ad for a flagship phone at 90% off.'),
  background: const L(
    'Mei Ling melihat iklan di media sosial untuk telefon Nova X12 Pro, telefon terbaru yang biasanya berharga hampir RM5,000. '
        'Iklan itu membawanya ke laman jualan ini.',
    'Mei Ling saw a social media ad for the Nova X12 Pro, a new phone that usually costs almost RM5,000. '
        'The ad took her to this sales page.',
  ),
  objective: const L(
    'Teliti laman jualan ini dan tentukan sama ada selamat untuk membeli.',
    'Examine this sales page and decide whether it\'s safe to buy.',
  ),
  artifacts: [
    WebArtifact(
      tabLabel: const L('Laman jualan', 'Sales page'),
      url: _same('nova-official-sale.shop/flash', clue: 'unofficial_site', link: 'nova-official-sale.shop'),
      siteName: const L('NOVA FLASH SALE', 'NOVA FLASH SALE'),
      body: [
        Block(BlockType.heading, [
          _same(
            'Nova X12 Pro 256GB',
            note: const L(
              'Nama produk sebenar sering digunakan untuk menarik pembeli.',
              'Real product names are often used to attract buyers.',
            ),
          ),
        ]),
        Block(BlockType.heading, [_s('RM499 (harga asal RM4,999)', 'RM499 (was RM4,999)', clue: 'too_cheap')]),
        Block(BlockType.banner, [_s('JUALAN TAMAT DALAM 09:59', 'SALE ENDS IN 09:59', clue: 'countdown')]),
        Block(BlockType.text, [
          _s(
            'Penghantaran percuma ke seluruh Malaysia. ',
            'Free delivery across Malaysia. ',
            note: const L(
              'Penghantaran percuma adalah perkara biasa dalam jualan sebenar.',
              'Free delivery is common in genuine sales too.',
            ),
          ),
          _s(
            'Waranti 1 tahun.',
            '1-year warranty.',
            note: const L(
              'Janji waranti mudah ditulis, tetapi ia bukan tanda amaran yang kuat.',
              'A warranty promise is easy to write, but not a strong warning sign.',
            ),
          ),
        ]),
        Block(BlockType.heading, [
          _s('Penilaian 5.0/5 (12,480 ulasan)', 'Rated 5.0/5 (12,480 reviews)', clue: 'fake_reviews'),
        ]),
        Block(BlockType.quote, [
          _s('"Barang sampai cepat!! Terbaik!!"', '"Fast delivery!! Best!!"', clue: 'fake_reviews'),
        ]),
        Block(BlockType.quote, [
          _s('"Terbaik!! Recommended seller!!"', '"Best!! Recommended seller!!"', clue: 'fake_reviews'),
        ]),
        Block(BlockType.text, [
          _s(
            'Bayaran: pindahan bank terus ke akaun peribadi atas nama "Rina S.". ',
            'Payment: direct bank transfer to a personal account under "Rina S.". ',
            clue: 'personal_account',
          ),
          _s(
            'COD dan e-dompet tidak diterima.',
            'Cash on delivery and e-wallets not accepted.',
            clue: 'personal_account',
          ),
        ]),
        Block(BlockType.text, [
          _s(
            'Hubungi kami: WhatsApp sahaja. Tiada alamat kedai.',
            'Contact us: WhatsApp only. No shop address.',
            clue: 'no_contact',
          ),
        ]),
        Block(BlockType.button, [_s('BELI SEKARANG', 'BUY NOW')]),
      ],
    ),
  ],
  clues: const [
    Clue(
      id: 'unofficial_site',
      kind: ClueKind.redFlag,
      label: L('Bukan laman rasmi', 'Not the official site'),
      explanation: L(
        'Perkataan "official" dalam alamat tidak menjadikannya rasmi. Domain ".shop" ini tiada kaitan dengan jenama Nova.',
        'Putting "official" in the address doesn\'t make it official. This ".shop" domain has nothing to do with the Nova brand.',
      ),
      hint: L('Lihat alamat laman di bahagian atas.', 'Look at the address bar at the top.'),
    ),
    Clue(
      id: 'too_cheap',
      kind: ClueKind.redFlag,
      label: L('Harga terlalu murah', 'Price too good to be true'),
      explanation: L(
        'Diskaun 90% untuk telefon baharu adalah tidak masuk akal. Harga yang terlalu murah ialah umpan utama scam beli-belah.',
        'A 90% discount on a brand-new phone makes no sense. A price that\'s too low is the main bait in shopping scams.',
      ),
      hint: L('Bandingkan harga jualan dengan harga asal.', 'Compare the sale price with the normal price.'),
    ),
    Clue(
      id: 'countdown',
      kind: ClueKind.redFlag,
      label: L('Jam undur palsu', 'Fake countdown'),
      explanation: L(
        'Jam undur menekan anda supaya membeli sebelum sempat menyemak. Pada laman scam, jam ini biasanya bermula semula setiap kali dibuka.',
        'A countdown pushes you to buy before you can check. On scam sites it usually restarts every time you open the page.',
      ),
      hint: L('Apa yang cuba membuat Mei Ling tergesa-gesa?', 'What is trying to rush Mei Ling?'),
    ),
    Clue(
      id: 'fake_reviews',
      kind: ClueKind.redFlag,
      label: L('Ulasan mencurigakan', 'Suspicious reviews'),
      explanation: L(
        'Ribuan ulasan 5 bintang dengan ayat pendek yang hampir sama biasanya ulasan palsu.',
        'Thousands of 5-star reviews with short, near-identical comments are usually fake.',
      ),
      hint: L('Baca ulasan pelanggan dengan teliti.', 'Read the customer reviews carefully.'),
    ),
    Clue(
      id: 'personal_account',
      kind: ClueKind.redFlag,
      label: L('Bayar ke akaun peribadi', 'Pay to a personal account'),
      explanation: L(
        'Kedai sah menerima pelbagai kaedah bayaran yang dilindungi. Pindahan terus ke akaun peribadi sukar dituntut semula jika ditipu.',
        'Real shops accept protected payment methods. A direct transfer to a personal account is very hard to get back if you\'re cheated.',
      ),
      hint: L('Bagaimana cara bayaran yang diterima?', 'How does the page want to be paid?'),
    ),
    Clue(
      id: 'no_contact',
      kind: ClueKind.redFlag,
      label: L('Tiada alamat atau syarikat', 'No address or company'),
      explanation: L(
        'Penjual yang sah memaparkan nama syarikat, alamat dan saluran sokongan. "WhatsApp sahaja" menyukarkan anda mengesan mereka.',
        'Genuine sellers show a company name, address and support channels. "WhatsApp only" makes them hard to trace.',
      ),
      hint: L('Bagaimana anda boleh menghubungi penjual ini?', 'How could you contact this seller?'),
    ),
  ],
  isScam: true,
  verdictExplanation: const L(
    'Ini laman beli-belah palsu. Harga yang mustahil, jam undur, ulasan palsu dan bayaran ke akaun peribadi ialah corak biasa scam beli-belah.',
    'This is a fake shopping page. An impossible price, a countdown, fake reviews and payment to a personal account are the usual pattern of shopping scams.',
  ),
  actions: const [
    ActionOption(
      L('Bayar cepat sebelum jualan tamat.', 'Pay quickly before the sale ends.'),
      ActionQuality.bad,
      L(
        'Inilah yang dimahukan scammer. Wang yang dipindahkan ke akaun peribadi hampir mustahil diperoleh semula.',
        'That\'s exactly what the scammer wants. Money sent to a personal account is almost impossible to recover.',
      ),
    ),
    ActionOption(
      L('Bayar separuh sebagai deposit dahulu.', 'Pay half as a deposit first.'),
      ActionQuality.bad,
      L(
        'Deposit tetap wang yang hilang. Scammer kemudian akan meminta baki atau "caj kastam".',
        'A deposit is still lost money. The scammer will then ask for the balance or "customs fees".',
      ),
    ),
    ActionOption(
      L('Minta penjual menghantar lebih banyak gambar telefon.', 'Ask the seller to send more photos of the phone.'),
      ActionQuality.okay,
      L(
        'Gambar mudah dicuri dari internet, jadi ia tidak membuktikan apa-apa. Lebih baik jangan berurusan langsung.',
        'Photos are easy to steal from the internet, so they prove nothing. It\'s better not to deal with them at all.',
      ),
    ),
    ActionOption(
      L(
        'Jangan beli. Beli hanya di kedai rasmi atau platform yang melindungi bayaran, dan semak nombor akaun penjual dalam semakan akaun mencurigakan polis.',
        'Don\'t buy. Shop only at official stores or platforms that protect your payment, and check the seller\'s account number with the police suspicious-account checker.',
      ),
      ActionQuality.best,
      L(
        'Tepat! Platform yang melindungi bayaran hanya melepaskan wang selepas barang diterima.',
        'Exactly! Platforms with payment protection only release your money after you receive the item.',
      ),
    ),
  ],
  tips: const [
    L(
      'Jika harga terlalu murah untuk dipercayai, ia mungkin scam.',
      'If a price is too good to be true, it probably is a scam.',
    ),
    L(
      'Beli di kedai rasmi atau platform yang menahan bayaran sehingga barang diterima.',
      'Buy from official stores or platforms that hold your payment until the item arrives.',
    ),
    L(
      'Elakkan pindahan terus ke akaun peribadi orang yang tidak dikenali.',
      'Avoid direct transfers to strangers\' personal accounts.',
    ),
    L(
      'Semak nombor akaun atau telefon penjual di portal Semak Mule (PDRM) sebelum membayar.',
      'Check the seller\'s account or phone number on the PDRM Semak Mule portal before paying.',
    ),
  ],
);

// ---------------------------------------------------------------------------
// Case 05 · OTP theft through a fake friend · Hard
// ---------------------------------------------------------------------------

final _case05 = ScamCase(
  id: 'otp_05',
  number: 5,
  category: Category.otp,
  difficulty: Difficulty.hard,
  tacticClues: const {
    Tactic.trust: ['unknown_number', 'asks_code'],
    Tactic.urgency: ['urgent'],
  },
  title: const L('Kawan Tersalah Taip', 'The Friend Who Mistyped'),
  summary: const L(
    '"Kawan" meminta kod 6 digit yang baru anda terima.',
    'A "friend" asks for the 6-digit code you just received.',
  ),
  background: const L(
    'Farah baru menerima SMS kod pengesahan daripada e-dompet DompetKu yang dia gunakan setiap hari. Seminit kemudian, mesej daripada nombor baharu muncul: '
        'seseorang yang mengaku sebagai kawannya, Hafiz.',
    'Farah just got a verification code by SMS from DompetKu, the e-wallet she uses every day. A minute later, a message arrives from a new number: '
        'someone saying he\'s her friend Hafiz.',
  ),
  objective: const L(
    'Periksa kedua-dua mesej. Tentukan apa yang sebenarnya berlaku dan apa yang Farah patut lakukan.',
    'Check both messages. Work out what\'s really going on and what Farah should do.',
  ),
  artifacts: [
    ChatArtifact(
      tabLabel: const L('SMS DompetKu', 'DompetKu SMS'),
      style: ChatStyle.sms,
      contact: _same(
        'DompetKu',
        note: const L(
          'Nama pengirim SMS boleh dipalsukan, jadi baca kandungannya.',
          'SMS sender names can be spoofed, so read the content.',
        ),
      ),
      contactSub: _s('Mesej perkhidmatan', 'Service message'),
      dayLabel: const L('Hari ini', 'Today'),
      messages: [
        ChatMessage(
          time: '20:31',
          segs: [
            _s('DompetKu: Kod pengesahan anda ialah 482913 ', 'DompetKu: Your verification code is 482913 '),
            _s('untuk LOG MASUK pada peranti baharu. ', 'to SIGN IN on a new device. ', clue: 'new_device'),
            _s(
              'JANGAN kongsi kod ini dengan sesiapa, termasuk kakitangan DompetKu.',
              'DO NOT share this code with anyone, including DompetKu staff.',
              clue: 'official_warning',
            ),
          ],
        ),
      ],
    ),
    ChatArtifact(
      tabLabel: const L('Chat "Hafiz"', '"Hafiz" chat'),
      style: ChatStyle.messenger,
      contact: _same('+60 1x-xxx 2290', clue: 'unknown_number'),
      contactSub: _s('Bukan dalam kenalan', 'Not in contacts'),
      dayLabel: const L('Hari ini', 'Today'),
      messages: [
        ChatMessage(
          time: '20:32',
          segs: [
            _s(
              'Farah, ni aku Hafiz. Aku tukar nombor baru. ',
              'Farah, it\'s me Hafiz. I changed my number. ',
              clue: 'unknown_number',
            ),
          ],
        ),
        ChatMessage(
          time: '20:32',
          segs: [
            _s(
              'Tadi aku tersalah taip nombor kau masa daftar akaun. Ada kod 6 digit masuk tak?',
              'I accidentally typed your number when signing up just now. Did you get a 6-digit code?',
              clue: 'asks_code',
            ),
          ],
        ),
        ChatMessage(
          time: '20:33',
          segs: [
            _s(
              'Tolong forward cepat, aku nak guna sekarang, urgent sangat 🙏 ',
              'Please forward it quick, I need it now, super urgent 🙏 ',
              clue: 'urgent',
            ),
            _s(
              'Jangan call ya, line aku teruk sekarang.',
              'Don\'t call though, my signal is really bad right now.',
              clue: 'no_call',
            ),
          ],
        ),
        ChatMessage(time: '20:34', incoming: false, segs: [_s('Eh kejap, kod apa ni?', 'Wait, what code is this?')]),
      ],
    ),
  ],
  clues: const [
    Clue(
      id: 'new_device',
      kind: ClueKind.redFlag,
      label: L('Log masuk pada peranti baharu', 'Sign-in on a new device'),
      explanation: L(
        'Kod ini untuk log masuk ke akaun DompetKu milik Farah pada peranti lain. Seseorang sedang cuba mengambil alih akaunnya, bukan mendaftar akaun sendiri.',
        'This code is for signing in to Farah\'s own DompetKu account on another device. Someone is trying to take over her account, not sign up for their own.',
      ),
      hint: L('Untuk apa sebenarnya kod ini?', 'What is this code actually for?'),
    ),
    Clue(
      id: 'official_warning',
      kind: ClueKind.goodSign,
      label: L('Amaran rasmi: jangan kongsi', 'Official warning: don\'t share'),
      explanation: L(
        'SMS ini sendiri memberi amaran supaya tidak berkongsi kod dengan sesiapa. Ini bertentangan terus dengan permintaan "Hafiz".',
        'The SMS itself warns you never to share the code with anyone. That directly contradicts what "Hafiz" is asking for.',
      ),
      hint: L('Baca ayat terakhir SMS DompetKu.', 'Read the last sentence of the DompetKu SMS.'),
    ),
    Clue(
      id: 'unknown_number',
      kind: ClueKind.redFlag,
      label: L('"Nombor baharu" tanpa bukti', '"New number" with no proof'),
      explanation: L(
        '"Aku tukar nombor baru" ialah taktik biasa penyamar. Farah tiada cara untuk tahu ini benar-benar Hafiz.',
        '"I changed my number" is a common impersonation trick. Farah has no way to know this is really Hafiz.',
      ),
      hint: L('Bagaimana Farah tahu ini benar-benar Hafiz?', 'How does Farah know this is really Hafiz?'),
    ),
    Clue(
      id: 'asks_code',
      kind: ClueKind.redFlag,
      label: L('Meminta kod OTP', 'Asks for the OTP code'),
      explanation: L(
        'Tiada sesiapa, walaupun kawan, yang perlu kod OTP anda. Kod ini ialah kunci akaun anda.',
        'Nobody, not even a friend, ever needs your OTP. That code is the key to your account.',
      ),
      hint: L('Apa yang "Hafiz" mahukan?', 'What does "Hafiz" want?'),
    ),
    Clue(
      id: 'urgent',
      kind: ClueKind.redFlag,
      label: L('Desakan segera', 'Rushing you'),
      explanation: L(
        'Kod OTP hanya sah beberapa minit, sebab itu scammer mendesak anda menghantarnya dengan cepat.',
        'OTP codes only last a few minutes, which is why scammers push you to send them fast.',
      ),
      hint: L('Cari ayat yang mendesak Farah.', 'Find the line that rushes Farah.'),
    ),
    Clue(
      id: 'no_call',
      kind: ClueKind.redFlag,
      label: L('Mengelak panggilan', 'Avoids a phone call'),
      explanation: L(
        'Scammer mengelak panggilan suara kerana suaranya akan mendedahkan bahawa dia bukan Hafiz.',
        'Scammers avoid voice calls because their voice would reveal they aren\'t Hafiz.',
      ),
      hint: L('Kenapa "Hafiz" tidak mahu dihubungi?', 'Why doesn\'t "Hafiz" want a call?'),
    ),
  ],
  isScam: true,
  verdictExplanation: const L(
    'Ini kecurian kod OTP melalui penyamaran. SMS DompetKu itu sah, tetapi "Hafiz" ialah scammer yang cuba log masuk ke akaun Farah dan memerlukan kodnya.',
    'This is OTP theft through impersonation. The DompetKu SMS is genuine, but "Hafiz" is a scammer trying to sign in to Farah\'s account and needs her code.',
  ),
  actions: const [
    ActionOption(
      L('Hantar kod kerana Hafiz kawan baik.', 'Send the code since Hafiz is a good friend.'),
      ActionQuality.bad,
      L(
        'Dengan kod ini, scammer boleh log masuk dan mengosongkan e-dompet Farah dalam beberapa minit.',
        'With this code the scammer can sign in and empty Farah\'s e-wallet within minutes.',
      ),
    ),
    ActionOption(
      L('Hantar 3 digit pertama sahaja untuk menguji dia.', 'Send only the first 3 digits to test him.'),
      ActionQuality.bad,
      L(
        'Jangan kongsi sebarang bahagian kod. Scammer akan terus mendesak untuk mendapatkan bakinya.',
        'Don\'t share any part of the code. The scammer will keep pushing for the rest.',
      ),
    ),
    ActionOption(
      L('Tanya soalan peribadi yang hanya Hafiz tahu.', 'Ask a personal question only Hafiz would know.'),
      ActionQuality.okay,
      L(
        'Ini membantu, tetapi akaun yang digodam mungkin ada sejarah chat. Apa pun jawapannya, kod tetap tidak boleh dikongsi.',
        'It helps, but a hacked account may have chat history to draw on. Whatever the answer, the code must never be shared.',
      ),
    ),
    ActionOption(
      L(
        'Jangan kongsi kod. Hubungi Hafiz melalui nombor lamanya untuk menyemak, tukar kata laluan DompetKu dan sekat nombor baharu itu.',
        'Don\'t share the code. Call Hafiz on his old number to check, change the DompetKu password and block the new number.',
      ),
      ActionQuality.best,
      L(
        'Tepat! Anda mengesahkan melalui saluran lain dan mengamankan akaun yang sedang disasarkan.',
        'Exactly! You verified through another channel and secured the account that was being targeted.',
      ),
    ),
  ],
  tips: const [
    L(
      'Kod OTP atau TAC ialah kunci akaun anda. Jangan kongsi dengan sesiapa, termasuk kawan dan keluarga.',
      'An OTP or TAC is the key to your account. Never share it with anyone, including friends and family.',
    ),
    L(
      'Baca untuk apa kod itu. "Log masuk pada peranti baharu" bermaksud seseorang cuba memasuki akaun anda.',
      'Read what a code is for. "Sign in on a new device" means someone is trying to get into your account.',
    ),
    L(
      'Jika kawan meminta sesuatu yang pelik dari nombor baharu, hubungi nombor lamanya untuk menyemak.',
      'If a friend asks for something odd from a new number, call their old number to check.',
    ),
    L(
      'Jika anda tersilap berkongsi kod, tukar kata laluan dan hubungi penyedia perkhidmatan dengan segera.',
      'If you shared a code by mistake, change your password and contact the service provider right away.',
    ),
  ],
);

// ---------------------------------------------------------------------------
// Case 06 · A genuine bank alert · Hard
// ---------------------------------------------------------------------------

final _case06 = ScamCase(
  id: 'legit_06',
  number: 6,
  category: Category.legit,
  difficulty: Difficulty.hard,
  title: const L('Amaran Transaksi RM1,250', 'The RM1,250 Alert'),
  summary: const L(
    'SMS bank tentang transaksi besar. Scam atau sah?',
    'A bank text about a large purchase. Scam or real?',
  ),
  background: const L(
    'Selepas kes-kes sebelum ini, Encik Rahman kini sangat berhati-hati. Malam tadi dia membeli mesin basuh di kedai Elektro Mega menggunakan kad debit Bank Mutiara. '
        'Pagi ini dia menerima SMS ini dan terus panik.',
    'After the earlier cases, Mr Rahman is now very careful. Last night he bought a washing machine at Elektro Mega with his Bank Mutiara debit card. '
        'This morning he got this text and panicked.',
  ),
  objective: const L(
    'Tidak semua mesej yang menakutkan ialah scam. Periksa SMS dan aplikasi bank, kemudian buat kesimpulan.',
    'Not every scary message is a scam. Check the text and the bank app, then decide.',
  ),
  artifacts: [
    ChatArtifact(
      tabLabel: const L('SMS', 'SMS'),
      style: ChatStyle.sms,
      contact: _same(
        'BankMutiara',
        note: const L(
          'Nama pengirim SMS boleh dipalsukan, jadi ia bukan bukti sah.',
          'SMS sender names can be spoofed, so this alone isn\'t proof.',
        ),
      ),
      contactSub: _s('Mesej perkhidmatan', 'Service message'),
      dayLabel: const L('Hari ini', 'Today'),
      messages: [
        ChatMessage(
          time: '08:05',
          segs: [
            _s(
              'Bank Mutiara: Transaksi kad debit RM1,250.00 di ELEKTRO MEGA SDN BHD pada 14/11 21:04. ',
              'Bank Mutiara: Debit card transaction of RM1,250.00 at ELEKTRO MEGA SDN BHD on 14/11 21:04. ',
              clue: 'matches_purchase',
            ),
            _s(
              'Jika ini bukan anda, hubungi nombor di belakang kad anda atau gunakan aplikasi Bank Mutiara. ',
              'If this wasn\'t you, call the number on the back of your card or use the Bank Mutiara app. ',
              clue: 'official_channel',
            ),
            _s(
              'Bank Mutiara tidak akan meminta PIN, TAC atau kata laluan anda.',
              'Bank Mutiara will never ask for your PIN, TAC or password.',
              clue: 'no_request',
            ),
          ],
        ),
      ],
    ),
    WebArtifact(
      tabLabel: const L('Aplikasi bank', 'Bank app'),
      isApp: true,
      url: _same('Bank Mutiara'),
      siteName: const L('Bank Mutiara', 'Bank Mutiara'),
      body: [
        Block(BlockType.small, [
          _s(
            'Dibuka sendiri oleh Encik Rahman dari skrin utama telefon',
            'Opened by Mr Rahman himself from his home screen',
          ),
        ]),
        Block(BlockType.heading, [_s('Transaksi terkini', 'Recent transactions')]),
        Block(BlockType.text, [
          _s(
            '14/11 · ELEKTRO MEGA SDN BHD · -RM1,250.00',
            '14/11 · ELEKTRO MEGA SDN BHD · -RM1,250.00',
            clue: 'in_app',
          ),
        ]),
        Block(BlockType.text, [
          _s('13/11 · KEDAI RUNCIT SEJAHTERA · -RM23.40', '13/11 · SEJAHTERA GROCERY · -RM23.40'),
        ]),
        Block(BlockType.text, [_s('12/11 · GAJI · +RM3,800.00', '12/11 · SALARY · +RM3,800.00')]),
      ],
    ),
  ],
  clues: const [
    Clue(
      id: 'matches_purchase',
      kind: ClueKind.goodSign,
      label: L('Sepadan dengan pembelian sebenar', 'Matches a real purchase'),
      explanation: L(
        'Jumlah, kedai dan masa sepadan dengan pembelian mesin basuh Encik Rahman malam tadi.',
        'The amount, shop and time match Mr Rahman\'s washing machine purchase last night.',
      ),
      hint: L(
        'Adakah butiran transaksi ini biasa bagi Encik Rahman?',
        'Do the transaction details look familiar to Mr Rahman?',
      ),
    ),
    Clue(
      id: 'official_channel',
      kind: ClueKind.goodSign,
      label: L('Arah ke saluran rasmi', 'Points to official channels'),
      explanation: L(
        'Mesej tidak memberi pautan atau nombor untuk dihubungi. Ia meminta anda menggunakan nombor di belakang kad atau aplikasi rasmi yang anda sudah ada.',
        'There\'s no link or phone number to contact. It tells you to use the number on your card or the official app you already have.',
      ),
      hint: L(
        'Ke mana mesej ini meminta anda pergi jika ada masalah?',
        'Where does it tell you to go if something is wrong?',
      ),
    ),
    Clue(
      id: 'no_request',
      kind: ClueKind.goodSign,
      label: L('Tidak meminta maklumat', 'Asks for nothing'),
      explanation: L(
        'Mesej ini tidak meminta PIN, TAC, kata laluan atau bayaran. Ia hanya memberi maklumat.',
        'The message doesn\'t ask for a PIN, TAC, password or payment. It only informs you.',
      ),
      hint: L('Adakah mesej ini meminta apa-apa daripada anda?', 'Does this message ask you for anything?'),
    ),
    Clue(
      id: 'in_app',
      kind: ClueKind.goodSign,
      label: L('Disahkan dalam aplikasi rasmi', 'Confirmed in the official app'),
      explanation: L(
        'Transaksi yang sama muncul dalam aplikasi bank yang dibuka sendiri oleh Encik Rahman. Inilah cara terbaik untuk mengesahkan.',
        'The same transaction shows up in the bank app Mr Rahman opened himself. That\'s the best way to verify.',
      ),
      hint: L('Semak tab aplikasi bank.', 'Check the bank app tab.'),
    ),
  ],
  isScam: false,
  verdictExplanation: const L(
    'Ini notifikasi transaksi yang sah. Ia sepadan dengan pembelian sebenar, tiada pautan, tidak meminta maklumat dan transaksi disahkan dalam aplikasi rasmi. '
        'Mesej yang menakutkan tidak semestinya scam. Apa yang penting ialah menyemak melalui saluran rasmi.',
    'This is a genuine transaction alert. It matches a real purchase, has no link, asks for nothing, and the transaction is confirmed in the official app. '
        'A scary message isn\'t automatically a scam. What matters is checking through official channels.',
  ),
  actions: const [
    ActionOption(
      L(
        'Hubungi bank dan berikan kod TAC untuk membatalkan transaksi.',
        'Call the bank and give them a TAC code to cancel the transaction.',
      ),
      ActionQuality.bad,
      L(
        'Bank tidak pernah meminta TAC melalui telefon. Lagipun transaksi ini memang dibuat oleh Encik Rahman.',
        'Banks never ask for a TAC over the phone. Besides, Mr Rahman really did make this purchase.',
      ),
    ),
    ActionOption(
      L(
        'Semak transaksi dalam aplikasi rasmi. Kerana ia sepadan dengan pembelian sendiri, tiada tindakan lanjut diperlukan.',
        'Check the transaction in the official app. Since it matches his own purchase, no further action is needed.',
      ),
      ActionQuality.best,
      L(
        'Tepat! Anda menyemak dengan tenang melalui saluran rasmi dan tidak panik.',
        'Exactly! You calmly checked through an official channel and didn\'t panic.',
      ),
    ),
    ActionOption(
      L('Abaikan sahaja SMS itu.', 'Just ignore the text.'),
      ActionQuality.okay,
      L(
        'Tidak berbahaya kali ini, tetapi notifikasi transaksi membantu mengesan penipuan awal. Biasakan diri menyemaknya.',
        'Not harmful this time, but transaction alerts help catch fraud early. Make a habit of checking them.',
      ),
    ),
    ActionOption(
      L(
        'Kongsi SMS itu dalam group keluarga sebagai amaran scam.',
        'Share the text in the family group as a scam warning.',
      ),
      ActionQuality.bad,
      L(
        'Ini akan menyebarkan maklumat salah dan membuatkan keluarga mengabaikan amaran bank yang sebenar.',
        'This spreads misinformation and may make the family ignore real bank alerts.',
      ),
    ),
  ],
  tips: const [
    L(
      'Tidak semua mesej yang mengejutkan ialah scam. Semak dahulu sebelum panik.',
      'Not every alarming message is a scam. Check before you panic.',
    ),
    L(
      'Mesej bank yang sah tidak meminta PIN, TAC atau kata laluan, dan tidak memaksa anda menekan pautan.',
      'Genuine bank messages never ask for your PIN, TAC or password, and don\'t push you to tap a link.',
    ),
    L(
      'Sahkan transaksi melalui aplikasi rasmi atau nombor di belakang kad anda.',
      'Verify transactions in the official app or via the number on your card.',
    ),
    L(
      'Jika transaksi bukan milik anda, hubungi bank dengan segera untuk membekukan kad.',
      'If a transaction isn\'t yours, call your bank right away to freeze the card.',
    ),
  ],
);

/// Playable cases in order. Each one unlocks after the previous is solved.
final List<ScamCase> allCases = [
  _case01, _case02, _case03, _case04, _case05, //
  _case06, _case07, _case08, _case09, _case10,
];

/// Cases grouped for the case list. Every case belongs to exactly one chapter,
/// in the same order as [allCases].
const List<Chapter> chapters = [
  Chapter(
    number: 1,
    title: L('Asas Pemburu', 'Hunter Basics'),
    summary: L('Scam yang paling kerap sampai ke telefon anda.', 'The scams that reach your phone most often.'),
    caseIds: ['parcel_01', 'job_02', 'phishing_03'],
  ),
  Chapter(
    number: 2,
    title: L('Helah Licik', 'Sneaky Tricks'),
    summary: L(
      'Penipu makin bijak, dan ada mesej yang memang sah.',
      'Scammers get smarter, and some messages are real.',
    ),
    caseIds: ['shopping_04', 'otp_05', 'legit_06'],
  ),
  Chapter(
    number: 3,
    title: L('Permainan Minda', 'Mind Games'),
    summary: L('Penipu bermain dengan rasa takut, cinta dan tamak.', 'Scammers play on fear, love and greed.'),
    caseIds: ['call_07', 'romance_08', 'invest_09', 'interview_10'],
  ),
];

Chapter chapterFor(ScamCase c) => chapters.firstWhere((ch) => ch.caseIds.contains(c.id));

List<ScamCase> casesIn(Chapter ch) => [for (final id in ch.caseIds) caseById(id)];

/// Categories planned for the next chapter, shown as "coming soon".
const List<UpcomingCase> upcomingCases = [UpcomingCase(Category.loan), UpcomingCase(Category.apk)];

ScamCase caseById(String id) => allCases.firstWhere((c) => c.id == id);
