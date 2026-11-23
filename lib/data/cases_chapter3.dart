part of 'cases.dart';

// Chapter 3 · Mind Games: scams that work on fear, love and greed, plus one
// genuine message so the chapter can't be beaten by answering "scam" every time.

// ---------------------------------------------------------------------------
// Case 07 · "Police officer" phone call (Macau scam) · Medium
// ---------------------------------------------------------------------------

final _case07 = ScamCase(
  id: 'call_07',
  number: 7,
  category: Category.impersonation,
  difficulty: Difficulty.medium,
  tacticClues: const {
    Tactic.authority: ['transfer_call', 'fake_warrant'],
    Tactic.fear: ['shock_claim', 'threat'],
    Tactic.urgency: ['threat'],
    Tactic.secrecy: ['secrecy'],
  },
  title: const L('Panggilan "Pegawai Polis"', 'The "Police Officer" Call'),
  summary: const L('Pemanggil mendakwa anda disiasat polis.', 'A caller says you are under police investigation.'),
  background: const L(
    'Puan Salmah, pesara guru, menerima panggilan pagi tadi. Selepas 7 minit, dia diminta memindahkan semua simpanannya. '
        'Anaknya sempat merakam perbualan itu dan meminta anda menelitinya.',
    'Puan Salmah, a retired teacher, got a call this morning. After 7 minutes she was asked to move all her savings. '
        'Her son managed to record the call and asked you to go through it.',
  ),
  objective: const L(
    'Baca transkrip panggilan dan mesej susulan. Adakah ini siasatan polis yang sebenar?',
    'Read the call transcript and the follow-up message. Is this a real police investigation?',
  ),
  artifacts: [
    ChatArtifact(
      tabLabel: const L('Panggilan', 'Call'),
      style: ChatStyle.call,
      contact: _same(
        '+60 3-2xxx 4471',
        note: const L(
          'Nombor tempatan tidak membuktikan apa-apa. Nombor pemanggil boleh dipalsukan.',
          'A local number proves nothing. Caller numbers can be spoofed.',
        ),
      ),
      contactSub: _s('Panggilan suara · 07:12', 'Voice call · 07:12'),
      dayLabel: const L('Transkrip panggilan', 'Call transcript'),
      messages: [
        ChatMessage(
          segs: [
            _s(
              'Selamat pagi puan. ',
              'Good morning, madam. ',
              note: const L(
                'Bersopan ialah perkara biasa. Ia bukan tanda amaran.',
                'Being polite is normal. It isn\'t a warning sign.',
              ),
            ),
            _s('KilatPos di sini. ', 'This is KilatPos. ', note: _noteBrand),
            _s(
              'Parcel atas nama puan yang mengandungi 5 kad bank dan dadah telah ditahan kastam.',
              'A parcel in your name containing 5 bank cards and drugs has been seized by customs.',
              clue: 'shock_claim',
            ),
          ],
        ),
        ChatMessage(incoming: false, segs: [_s('Saya tak hantar apa-apa parcel pun!', 'I never sent any parcel!')]),
        ChatMessage(
          segs: [
            _s(
              'Kalau begitu, saya sambungkan puan kepada Inspektor Rizal dari Bukit Aman sekarang.',
              'In that case, I\'ll connect you to Inspector Rizal from police headquarters now.',
              clue: 'transfer_call',
            ),
          ],
        ),
        ChatMessage(
          segs: [
            _s(
              'Puan disyaki terlibat dalam pengubahan wang haram. Waran tangkap akan dikeluarkan hari ini. ',
              'You are suspected of money laundering. An arrest warrant will be issued today. ',
              clue: 'threat',
            ),
            _s(
              'Ini siasatan sulit. Jangan beritahu sesiapa, termasuk anak-anak puan.',
              'This is a confidential investigation. Don\'t tell anyone, including your children.',
              clue: 'secrecy',
            ),
          ],
        ),
        ChatMessage(
          incoming: false,
          segs: [_s('Ya Allah... apa saya perlu buat?', 'Oh my God... what do I have to do?')],
        ),
        ChatMessage(
          segs: [
            _s(
              'Untuk membersihkan nama, pindahkan semua simpanan ke akaun selamat Bank Negara untuk disemak: 8801-xxxx-2290. ',
              'To clear your name, move all your savings to a central bank safe account to be checked: 8801-xxxx-2290. ',
              clue: 'safe_account',
            ),
            _s(
              'Kemudian beritahu saya kod TAC yang puan terima.',
              'Then read me the TAC code you receive.',
              clue: 'tac_request',
            ),
          ],
        ),
      ],
    ),
    ChatArtifact(
      tabLabel: const L('Mesej susulan', 'Follow-up'),
      style: ChatStyle.messenger,
      contact: _s(
        'Insp. Rizal (PDRM)',
        'Insp. Rizal (Police)',
        note: const L(
          'Sesiapa sahaja boleh menulis pangkat dan nama pasukan pada profil.',
          'Anyone can put a rank and a force name on a profile.',
        ),
      ),
      contactSub: _same('+60 1x-xxx 5530'),
      dayLabel: const L('Hari ini', 'Today'),
      messages: [
        ChatMessage(
          time: '09:31',
          segs: [
            _s('[Dokumen] WARAN_TANGKAP_SALMAH.pdf', '[Document] ARREST_WARRANT_SALMAH.pdf', clue: 'fake_warrant'),
          ],
        ),
        ChatMessage(
          time: '09:31',
          segs: [
            _s(
              'Puan ada 30 minit untuk buat pindahan. Selepas itu kes diserahkan kepada mahkamah.',
              'You have 30 minutes to make the transfer. After that the case goes to court.',
              clue: 'threat',
            ),
          ],
        ),
      ],
    ),
  ],
  clues: const [
    Clue(
      id: 'shock_claim',
      kind: ClueKind.redFlag,
      label: L('Tuduhan mengejut', 'A shocking accusation'),
      explanation: L(
        'Cerita parcel berisi dadah dan kad bank dicipta untuk membuat mangsa takut dan keliru sejak saat pertama.',
        'The story of a parcel full of drugs and bank cards is made up to scare and confuse the victim from the first second.',
      ),
      hint: L('Apa yang dikatakan tentang parcel itu?', 'What does the caller say about the parcel?'),
    ),
    Clue(
      id: 'transfer_call',
      kind: ClueKind.redFlag,
      label: L('Panggilan "disambung" kepada polis', 'Call "transferred" to the police'),
      explanation: L(
        'Syarikat kurier tidak menyambung panggilan anda terus kepada polis. Ini lakonan berpasukan supaya cerita kedengaran rasmi.',
        'A courier can\'t put you through to the police. It\'s a team act to make the story sound official.',
      ),
      hint: L('Ke mana panggilan itu dibawa selepas itu?', 'Where does the call go next?'),
    ),
    Clue(
      id: 'threat',
      kind: ClueKind.redFlag,
      label: L('Ugutan tangkap dan had masa', 'Arrest threat and deadline'),
      explanation: L(
        'Ugutan waran tangkap dan had 30 minit bertujuan membuat anda panik supaya tidak sempat menyemak.',
        'An arrest warrant threat and a 30-minute deadline are there to make you panic before you can check.',
      ),
      hint: L('Cari ayat yang menakutkan Puan Salmah.', 'Find the lines meant to frighten Puan Salmah.'),
    ),
    Clue(
      id: 'secrecy',
      kind: ClueKind.redFlag,
      label: L('Disuruh berahsia', 'Told to keep it secret'),
      explanation: L(
        'Scammer melarang mangsa memberitahu keluarga kerana keluarga biasanya akan menyedari penipuan itu.',
        'Scammers forbid telling family because family members usually spot the scam.',
      ),
      hint: L('Siapa yang Puan Salmah dilarang beritahu?', 'Who is Puan Salmah told not to tell?'),
    ),
    Clue(
      id: 'safe_account',
      kind: ClueKind.redFlag,
      label: L('"Akaun selamat"', 'A "safe account"'),
      explanation: L(
        'Polis dan bank pusat tidak pernah meminta anda memindahkan wang ke "akaun selamat". Akaun itu milik scammer.',
        'The police and the central bank never ask you to move money to a "safe account". That account belongs to the scammer.',
      ),
      hint: L('Ke mana wang diminta dipindahkan?', 'Where is the money supposed to go?'),
    ),
    Clue(
      id: 'tac_request',
      kind: ClueKind.redFlag,
      label: L('Minta kod TAC', 'Asks for the TAC code'),
      explanation: L(
        'Kod TAC membenarkan transaksi daripada akaun anda. Tiada pegawai yang sah akan memintanya.',
        'A TAC code approves transactions from your account. No genuine officer will ever ask for it.',
      ),
      hint: L('Apa yang perlu dibacakan kepada pemanggil?', 'What is she asked to read out to the caller?'),
    ),
    Clue(
      id: 'fake_warrant',
      kind: ClueKind.redFlag,
      label: L('"Waran" melalui aplikasi mesej', 'A "warrant" sent by chat'),
      explanation: L(
        'Polis tidak menghantar waran tangkap melalui aplikasi mesej. Dokumen seperti ini mudah dipalsukan untuk menakutkan mangsa.',
        'Police don\'t send arrest warrants by chat app. Documents like this are easy to fake to scare victims.',
      ),
      hint: L('Semak tab mesej susulan.', 'Check the follow-up tab.'),
    ),
  ],
  isScam: true,
  verdictExplanation: const L(
    'Ini scam penyamaran (Macau scam). Pemanggil berlakon sebagai kurier dan polis, menakutkan mangsa dengan ugutan tangkap dan meminta wang dipindahkan ke "akaun selamat".',
    'This is an impersonation scam. The callers act as a courier and the police, frighten the victim with an arrest threat and ask for money to go to a "safe account".',
  ),
  actions: const [
    ActionOption(
      L(
        'Pindahkan separuh simpanan dahulu untuk menunjukkan kerjasama.',
        'Move half the savings first to show cooperation.',
      ),
      ActionQuality.bad,
      L(
        'Mana-mana jumlah yang dipindahkan akan hilang, dan scammer akan terus meminta baki.',
        'Any amount moved is lost, and the scammer will keep asking for the rest.',
      ),
    ),
    ActionOption(
      L(
        'Minta nombor badan pegawai itu sebelum membuat apa-apa.',
        'Ask for the officer\'s badge number before doing anything.',
      ),
      ActionQuality.okay,
      L(
        'Langkah yang berhati-hati, tetapi scammer mudah mereka nombor badan. Lebih selamat letak telefon dan semak sendiri.',
        'A careful step, but scammers easily invent badge numbers. It\'s safer to hang up and check yourself.',
      ),
    ),
    ActionOption(
      L(
        'Letak telefon. Hubungi sendiri balai polis berhampiran melalui nombor rasmi, beritahu keluarga, dan jangan pindahkan apa-apa wang.',
        'Hang up. Call the nearest police station yourself using its official number, tell the family, and don\'t move any money.',
      ),
      ActionQuality.best,
      L(
        'Tepat! Anda memutuskan kawalan scammer dan menyemak melalui saluran yang anda cari sendiri.',
        'Exactly! You broke the scammer\'s hold and checked through a channel you found yourself.',
      ),
    ),
    ActionOption(
      L('Berikan kod TAC sahaja kerana itu bukan wang.', 'Give only the TAC code, since that isn\'t money.'),
      ActionQuality.bad,
      L(
        'Kod TAC ialah kunci untuk mengeluarkan wang anda. Dengan kod itu, scammer boleh mengosongkan akaun.',
        'A TAC code is the key to your money. With it, the scammer can empty the account.',
      ),
    ),
  ],
  tips: const [
    L(
      'Polis dan bank tidak pernah meminta anda memindahkan wang ke "akaun selamat".',
      'The police and banks never ask you to move money to a "safe account".',
    ),
    L(
      'Siasatan sebenar tidak melarang anda memberitahu keluarga.',
      'A real investigation never forbids you from telling your family.',
    ),
    L(
      'Jika panggilan membuat anda takut, letak telefon dan hubungi balai polis sendiri.',
      'If a call frightens you, hang up and call the police station yourself.',
    ),
    L(
      'Jika wang sudah dipindahkan, hubungi bank dan NSRC di 997 dengan segera.',
      'If money has already been moved, call your bank and the NSRC at 997 immediately.',
    ),
  ],
);

// ---------------------------------------------------------------------------
// Case 08 · Romance scam (chat and email) · Medium
// ---------------------------------------------------------------------------

final _case08 = ScamCase(
  id: 'romance_08',
  number: 8,
  category: Category.romance,
  difficulty: Difficulty.medium,
  tacticClues: const {
    Tactic.trust: ['fast_love', 'no_video'],
    Tactic.greed: ['big_gift'],
    Tactic.secrecy: ['isolate'],
  },
  title: const L('Cinta di Pelantar Minyak', 'Love on the Oil Rig'),
  summary: const L(
    'Kekasih dalam talian menghantar hadiah yang "tertahan".',
    'An online sweetheart sends a gift that gets "held up".',
  ),
  background: const L(
    'Kak Zura berkenalan dengan "Daniel" di media sosial dua bulan lalu. Mereka berbual setiap hari, tetapi belum pernah bersemuka. '
        'Hari ini Daniel memberitahu tentang hadiah istimewa, dan Kak Zura menerima satu email.',
    'Kak Zura met "Daniel" on social media two months ago. They chat every day but have never met. '
        'Today Daniel told her about a special gift, and she received an email.',
  ),
  objective: const L(
    'Periksa perbualan dan email ini. Adakah Kak Zura patut membayar?',
    'Examine the chat and the email. Should Kak Zura pay?',
  ),
  artifacts: [
    ChatArtifact(
      tabLabel: const L('Chat', 'Chat'),
      style: ChatStyle.messenger,
      contact: _same(
        'Daniel Walker 💙',
        note: const L(
          'Nama dan gambar profil boleh dicuri daripada orang lain.',
          'Names and profile photos can be stolen from someone else.',
        ),
      ),
      contactSub: _s('Aktif 2 jam lalu', 'Active 2 hours ago'),
      dayLabel: const L('Hari ini', 'Today'),
      messages: [
        ChatMessage(
          time: '07:40',
          segs: [
            _s(
              'Selamat pagi, my queen 😘 Saya rindu awak setiap hari walaupun kita belum pernah jumpa.',
              'Good morning, my queen 😘 I miss you every day even though we\'ve never met.',
              clue: 'fast_love',
            ),
          ],
        ),
        ChatMessage(
          time: '07:41',
          segs: [
            _s(
              'Awak dah sarapan? Jaga kesihatan ya.',
              'Have you had breakfast? Take care of yourself.',
              note: const L(
                'Ambil berat seperti ini biasa dalam perbualan. Ia sendiri bukan tanda amaran.',
                'Caring words like these are normal. On their own they aren\'t a warning sign.',
              ),
            ),
          ],
        ),
        ChatMessage(
          time: '07:45',
          incoming: false,
          segs: [_s('Bila kita boleh video call?', 'When can we video call?')],
        ),
        ChatMessage(
          time: '07:46',
          segs: [
            _s(
              'Saya jurutera di pelantar minyak di tengah laut. Internet sini lemah, tak boleh video call.',
              'I\'m an engineer on an offshore oil rig. The internet here is weak, so no video calls.',
              clue: 'no_video',
            ),
          ],
        ),
        ChatMessage(
          time: '07:48',
          segs: [
            _s(
              'Saya dah hantar hadiah untuk awak: rantai emas dan wang tunai USD 50,000 untuk masa depan kita. ',
              'I sent you a gift: a gold necklace and USD 50,000 in cash for our future. ',
              clue: 'big_gift',
            ),
            _s(
              'Tapi kastam tahan kotak itu. Awak bayar cukai RM3,800 dulu, nanti saya ganti dua kali ganda.',
              'But customs is holding the box. Pay the RM3,800 tax first and I\'ll pay you back double.',
              clue: 'customs_fee',
            ),
          ],
        ),
        ChatMessage(
          time: '07:49',
          segs: [
            _s(
              'Jangan beritahu keluarga awak. Mereka takkan faham cinta kita ❤️',
              'Don\'t tell your family. They won\'t understand our love ❤️',
              clue: 'isolate',
            ),
          ],
        ),
      ],
    ),
    EmailArtifact(
      tabLabel: const L('Email', 'Email'),
      time: '08:02',
      fromName: _s(
        'Jabatan Pelepasan Kastam',
        'Customs Clearance Department',
        note: const L(
          'Nama paparan email boleh ditukar kepada apa sahaja.',
          'An email display name can be set to anything.',
        ),
      ),
      fromAddress: _same('clearance.dept@globalxpress-cargo.net', clue: 'fake_customs'),
      to: _same('zura.ahmad@mail.my'),
      subject: [_s('NOTIS: Bungkusan anda ditahan', 'NOTICE: Your package is on hold', clue: 'fake_customs')],
      body: [
        Block(BlockType.text, [
          _s(
            'Penerima: Zura binti Ahmad',
            'Recipient: Zura binti Ahmad',
            note: const L(
              'Scammer sudah tahu nama penuh Kak Zura daripada perbualan, jadi ini tidak membuktikan apa-apa.',
              'The scammer already knows Kak Zura\'s full name from their chats, so this proves nothing.',
            ),
          ),
        ]),
        Block(BlockType.text, [
          _s(
            'Kandungan: barang kemas dan wang tunai USD 50,000.',
            'Contents: jewellery and USD 50,000 in cash.',
            clue: 'big_gift',
          ),
        ]),
        Block(BlockType.text, [
          _s(
            'Bayar cukai RM3,800 ke akaun ejen kami, Syarikat Ekspres Global (7710-xxxx-118), dalam 24 jam atau bungkusan dimusnahkan.',
            'Pay the RM3,800 tax to our agent\'s account, Syarikat Ekspres Global (7710-xxxx-118), within 24 hours or the package will be destroyed.',
            clue: 'customs_fee',
          ),
        ]),
      ],
    ),
  ],
  clues: const [
    Clue(
      id: 'fast_love',
      kind: ClueKind.redFlag,
      label: L('Cinta terlalu cepat', 'Love that moves too fast'),
      explanation: L(
        'Pujian dan kata-kata cinta yang berlebihan sebelum pernah bersemuka ialah cara scammer membina kepercayaan dengan cepat.',
        'Heavy praise and declarations of love before ever meeting is how scammers build trust fast.',
      ),
      hint: L('Bagaimana "Daniel" bercakap tentang perasaannya?', 'How does "Daniel" talk about his feelings?'),
    ),
    Clue(
      id: 'no_video',
      kind: ClueKind.redFlag,
      label: L('Selalu ada alasan tidak boleh video call', 'Always an excuse not to video call'),
      explanation: L(
        'Pelantar minyak, tentera di luar negara atau doktor misi ialah cerita biasa scammer untuk mengelak bersemuka atau video call.',
        'Oil rigs, overseas soldiers or mission doctors are common stories scammers use to avoid meeting or video calls.',
      ),
      hint: L('Apa jawapan Daniel bila diajak video call?', 'What does Daniel say when asked to video call?'),
    ),
    Clue(
      id: 'big_gift',
      kind: ClueKind.redFlag,
      label: L('Hadiah wang tunai yang besar', 'A huge cash gift'),
      explanation: L(
        'Tiada siapa menghantar wang tunai USD 50,000 dalam kotak. Hadiah besar ialah umpan supaya bayaran kecil terasa berbaloi.',
        'Nobody posts USD 50,000 in cash in a box. A big gift is bait so a smaller payment feels worth it.',
      ),
      hint: L('Apa yang dikatakan ada dalam kotak itu?', 'What is supposed to be inside the box?'),
    ),
    Clue(
      id: 'customs_fee',
      kind: ClueKind.redFlag,
      label: L('Bayar "cukai" untuk hadiah', 'Pay "tax" to receive a gift'),
      explanation: L(
        'Kastam sebenar tidak meminta pindahan ke akaun ejen peribadi. Selepas bayaran pertama, akan ada "caj" lain pula.',
        'Real customs never asks for a transfer to a private agent\'s account. After the first payment, another "fee" always follows.',
      ),
      hint: L('Siapa yang perlu membayar, dan ke mana?', 'Who has to pay, and to where?'),
    ),
    Clue(
      id: 'isolate',
      kind: ClueKind.redFlag,
      label: L('Disuruh merahsiakan daripada keluarga', 'Told to hide it from family'),
      explanation: L(
        'Memisahkan mangsa daripada keluarga ialah taktik utama scam cinta, kerana keluarga akan nampak apa yang mangsa tidak nampak.',
        'Cutting the victim off from family is a core romance scam tactic, because family sees what the victim can\'t.',
      ),
      hint: L('Apa pesanan terakhir Daniel?', 'What is Daniel\'s last request?'),
    ),
    Clue(
      id: 'fake_customs',
      kind: ClueKind.redFlag,
      label: L('"Kastam" guna domain syarikat kargo', '"Customs" uses a cargo company domain'),
      explanation: L(
        'Email ini datang daripada domain syarikat kargo yang tidak dikenali, bukan jabatan kastam kerajaan.',
        'This email comes from an unknown cargo company domain, not a government customs department.',
      ),
      hint: L('Semak alamat pengirim email.', 'Check the sender\'s email address.'),
    ),
  ],
  isScam: true,
  verdictExplanation: const L(
    'Ini scam cinta. "Daniel" membina kasih sayang dengan cepat, mengelak video call, menjanjikan hadiah besar dan meminta "cukai" sambil menyuruh Kak Zura berahsia.',
    'This is a romance scam. "Daniel" builds affection fast, avoids video calls, promises a huge gift and asks for "tax" while telling Kak Zura to keep it secret.',
  ),
  actions: const [
    ActionOption(
      L(
        'Bayar RM3,800 kerana Daniel janji ganti dua kali ganda.',
        'Pay the RM3,800 since Daniel promised to pay back double.',
      ),
      ActionQuality.bad,
      L(
        'Wang itu tidak akan kembali, dan permintaan seterusnya akan lebih besar.',
        'That money won\'t come back, and the next request will be bigger.',
      ),
    ),
    ActionOption(
      L('Desak Daniel video call dahulu sebelum membayar.', 'Insist that Daniel video calls before paying.'),
      ActionQuality.okay,
      L(
        'Ujian yang bagus, tetapi scammer akan terus memberi alasan atau menggunakan video palsu. Jangan bayar langsung.',
        'A good test, but scammers keep making excuses or use fake videos. Don\'t pay at all.',
      ),
    ),
    ActionOption(
      L(
        'Jangan bayar. Hentikan hubungan, simpan bukti perbualan, laporkan akaun itu, dan bincang dengan keluarga atau kawan yang dipercayai.',
        'Don\'t pay. Stop contact, keep the chat as evidence, report the account, and talk to family or a trusted friend.',
      ),
      ActionQuality.best,
      L(
        'Tepat! Bercakap dengan orang yang dipercayai memutuskan rahsia yang menjadi senjata scammer.',
        'Exactly! Talking to someone you trust breaks the secrecy the scammer depends on.',
      ),
    ),
    ActionOption(
      L('Pinjam wang daripada kawan untuk bayar separuh dahulu.', 'Borrow money from a friend to pay half first.'),
      ActionQuality.bad,
      L(
        'Kak Zura akan kehilangan wang dan berhutang. Bayaran separuh tetap memberi scammer apa yang dia mahu.',
        'Kak Zura would lose money and end up in debt. A half payment still gives the scammer what they want.',
      ),
    ),
  ],
  tips: const [
    L(
      'Berhati-hati dengan kenalan dalam talian yang cepat meluahkan cinta tetapi tidak pernah mahu bersemuka.',
      'Be wary of online contacts who declare love fast but never want to meet.',
    ),
    L(
      'Jangan hantar wang kepada orang yang belum pernah anda temui secara bersemuka.',
      'Never send money to someone you have never met in person.',
    ),
    L(
      'Hadiah yang memerlukan anda membayar "cukai" atau "caj" ialah tanda scam.',
      'A gift that needs you to pay "tax" or "fees" is a scam sign.',
    ),
    L(
      'Ceritakan kepada keluarga atau kawan. Scammer bergantung pada rahsia.',
      'Tell family or friends. Scammers depend on secrecy.',
    ),
  ],
);

// ---------------------------------------------------------------------------
// Case 09 · Investment scam (group chat and trading app) · Hard
// ---------------------------------------------------------------------------

final _case09 = ScamCase(
  id: 'invest_09',
  number: 9,
  category: Category.investment,
  difficulty: Difficulty.hard,
  tacticClues: const {
    Tactic.greed: ['guaranteed', 'fake_profit'],
    Tactic.socialProof: ['testimonials'],
    Tactic.technical: ['fake_platform'],
  },
  title: const L('Untung 30% Seminggu', '30% a Week'),
  summary: const L(
    'Aplikasi pelaburan menunjukkan untung, tetapi wang tidak boleh dikeluarkan.',
    'An investing app shows profit, but the money can\'t be withdrawn.',
  ),
  background: const L(
    'Encik Kumar ditambah ke dalam satu kumpulan chat pelaburan. Dua minggu lalu dia melabur RM5,000 dan aplikasinya kini menunjukkan untung besar. '
        'Bila dia cuba mengeluarkan wang, dia diminta membayar dahulu.',
    'Mr Kumar was added to an investing group chat. Two weeks ago he invested RM5,000 and the app now shows a big profit. '
        'When he tried to withdraw, he was told to pay first.',
  ),
  objective: const L(
    'Siasat kumpulan chat dan aplikasi dagangan ini. Adakah pelaburan ini sah?',
    'Investigate the group chat and the trading app. Is this investment legitimate?',
  ),
  artifacts: [
    ChatArtifact(
      tabLabel: const L('Kumpulan chat', 'Group chat'),
      style: ChatStyle.messenger,
      contact: _s(
        'Kelab Pelabur Bijak VIP',
        'Smart Investors Club VIP',
        note: const L('Nama kumpulan boleh dicipta oleh sesiapa sahaja.', 'Anyone can name a group anything.'),
      ),
      contactSub: _s(
        'Anda ditambah oleh "Mentor Jason" · 1,982 ahli',
        'You were added by "Mentor Jason" · 1,982 members',
        clue: 'added_unasked',
      ),
      dayLabel: const L('Hari ini', 'Today'),
      messages: [
        ChatMessage(
          time: '08:00',
          segs: [
            _s(
              'Mentor Jason: Selamat pagi semua! Pasaran dibuka jam 9.',
              'Mentor Jason: Good morning everyone! The market opens at 9.',
              note: const L(
                'Ucapan pagi dan berita pasaran tidak membuktikan apa-apa.',
                'Morning greetings and market news prove nothing.',
              ),
            ),
          ],
        ),
        ChatMessage(
          time: '08:02',
          segs: [
            _s(
              'Pelan Emas AI kami menjamin pulangan 30% setiap minggu, tanpa risiko!',
              'Our AI Gold Plan guarantees 30% returns every week, with zero risk!',
              clue: 'guaranteed',
            ),
          ],
        ),
        ChatMessage(
          time: '08:05',
          segs: [
            _s(
              'Ahli Siti: Alhamdulillah, saya dah keluarkan RM12,000 hari ni! Terima kasih Mentor 🙏',
              'Member Siti: Thank God, I withdrew RM12,000 today! Thank you Mentor 🙏',
              clue: 'testimonials',
            ),
          ],
        ),
        ChatMessage(
          time: '08:07',
          segs: [
            _s(
              'Untuk tambah modal, pindahkan ke akaun individu "Tan K. L." atau beli USDT.',
              'To top up, transfer to the personal account "Tan K. L." or buy USDT.',
              clue: 'personal_account',
            ),
          ],
        ),
        ChatMessage(
          time: '08:20',
          incoming: false,
          segs: [_s('Syarikat ni ada lesen ke?', 'Is this company licensed?')],
        ),
        ChatMessage(
          time: '08:21',
          segs: [
            _s(
              'Mentor Jason: Kami syarikat antarabangsa, tak perlu lesen Malaysia 😊',
              'Mentor Jason: We\'re an international company, no Malaysian licence needed 😊',
              clue: 'no_license',
            ),
          ],
        ),
      ],
    ),
    WebArtifact(
      tabLabel: const L('Aplikasi dagangan', 'Trading app'),
      url: _same('aibijak-trade.vip/dashboard', clue: 'fake_platform', link: 'aibijak-trade.vip'),
      siteName: const L('AI BIJAK TRADE', 'AI BIJAK TRADE'),
      body: [
        Block(BlockType.heading, [_s('Baki akaun: RM6,480.00', 'Account balance: RM6,480.00', clue: 'fake_profit')]),
        Block(BlockType.text, [
          _s('Untung minggu ini: +RM1,480 (+29.6%)', 'Profit this week: +RM1,480 (+29.6%)', clue: 'fake_profit'),
        ]),
        Block(BlockType.banner, [
          _s(
            'Pengeluaran dibekukan. Bayar cukai pengeluaran 20% (RM1,296) untuk membuka akaun.',
            'Withdrawals frozen. Pay a 20% withdrawal tax (RM1,296) to unlock your account.',
            clue: 'withdraw_fee',
          ),
        ]),
        Block(BlockType.small, [
          _s(
            'Khidmat pelanggan 24 jam',
            '24-hour customer service',
            note: const L(
              'Khidmat pelanggan ada pada laman sah dan palsu, jadi ia tidak membuktikan apa-apa.',
              'Both real and fake sites offer customer service, so it proves nothing.',
            ),
          ),
        ]),
        Block(BlockType.button, [_s('BAYAR & KELUARKAN', 'PAY & WITHDRAW')]),
      ],
    ),
  ],
  clues: const [
    Clue(
      id: 'added_unasked',
      kind: ClueKind.redFlag,
      label: L('Ditambah ke kumpulan tanpa diminta', 'Added to a group without asking'),
      explanation: L(
        'Encik Kumar tidak pernah meminta untuk menyertai kumpulan ini. Scam pelaburan sering bermula dengan menambah orang secara rawak.',
        'Mr Kumar never asked to join. Investment scams often start by adding random people to a group.',
      ),
      hint: L('Bagaimana Encik Kumar masuk ke kumpulan ini?', 'How did Mr Kumar end up in this group?'),
    ),
    Clue(
      id: 'guaranteed',
      kind: ClueKind.redFlag,
      label: L('Untung dijamin tanpa risiko', 'Guaranteed profit, no risk'),
      explanation: L(
        'Tiada pelaburan sah yang menjamin 30% seminggu. Pelaburan sebenar sentiasa ada risiko, dan pulangan setinggi itu mustahil.',
        'No legitimate investment guarantees 30% a week. Real investing always carries risk, and returns that high are impossible.',
      ),
      hint: L('Apa yang dijanjikan oleh "Pelan Emas AI"?', 'What does the "AI Gold Plan" promise?'),
    ),
    Clue(
      id: 'testimonials',
      kind: ClueKind.redFlag,
      label: L('Testimoni ahli yang diatur', 'Staged member testimonials'),
      explanation: L(
        'Kumpulan scam dipenuhi akaun palsu yang berpura-pura berjaya mengeluarkan wang supaya ahli baru percaya.',
        'Scam groups are full of fake accounts pretending to withdraw money so new members believe it works.',
      ),
      hint: L('Siapa yang bercerita tentang untungnya?', 'Who is bragging about their profit?'),
    ),
    Clue(
      id: 'personal_account',
      kind: ClueKind.redFlag,
      label: L('Bayar ke akaun individu atau kripto', 'Pay into a personal account or crypto'),
      explanation: L(
        'Syarikat pelaburan berlesen menerima dana melalui akaun syarikat yang berdaftar, bukan akaun peribadi atau kripto.',
        'Licensed investment firms take money into registered company accounts, not personal accounts or crypto.',
      ),
      hint: L('Ke mana modal perlu dipindahkan?', 'Where does the money have to go?'),
    ),
    Clue(
      id: 'no_license',
      kind: ClueKind.redFlag,
      label: L('Mengaku tiada lesen', 'Admits to having no licence'),
      explanation: L(
        'Sesiapa yang menawarkan pelaburan kepada orang di Malaysia perlu dilesenkan. Alasan "syarikat antarabangsa" ialah tanda amaran besar.',
        'Anyone offering investments to people in Malaysia must be licensed. The "international company" excuse is a big warning sign.',
      ),
      hint: L('Apa jawapan mentor tentang lesen?', 'What does the mentor say about a licence?'),
    ),
    Clue(
      id: 'fake_platform',
      kind: ClueKind.redFlag,
      label: L('Laman dagangan tidak dikenali', 'Unknown trading site'),
      explanation: L(
        'Domain ".vip" ini bukan platform dagangan berlesen. Laman palsu boleh memaparkan apa-apa nombor yang mereka mahu.',
        'This ".vip" domain isn\'t a licensed trading platform. A fake site can display any numbers it likes.',
      ),
      hint: L('Lihat alamat laman aplikasi dagangan.', 'Look at the trading app\'s address.'),
    ),
    Clue(
      id: 'fake_profit',
      kind: ClueKind.redFlag,
      label: L('Untung hanya pada skrin', 'Profit only on screen'),
      explanation: L(
        'Baki dan untung itu hanyalah nombor pada laman scammer. Ia bukan wang sebenar sehingga anda dapat mengeluarkannya.',
        'The balance and profit are just numbers on the scammer\'s site. It isn\'t real money until you can withdraw it.',
      ),
      hint: L('Adakah baki pada skrin itu wang sebenar?', 'Is the balance on screen real money?'),
    ),
    Clue(
      id: 'withdraw_fee',
      kind: ClueKind.redFlag,
      label: L('Bayar untuk keluarkan wang sendiri', 'Pay to withdraw your own money'),
      explanation: L(
        'Platform sah tidak meminta bayaran tambahan untuk mengeluarkan wang anda. "Cukai pengeluaran" ialah cara memerah lebih banyak wang.',
        'Real platforms don\'t make you pay extra to take out your own money. A "withdrawal tax" is a way to squeeze out even more.',
      ),
      hint: L(
        'Apa yang berlaku bila Encik Kumar cuba mengeluarkan wang?',
        'What happens when Mr Kumar tries to withdraw?',
      ),
    ),
  ],
  isScam: true,
  verdictExplanation: const L(
    'Ini scam pelaburan. Untung yang dijamin, testimoni palsu, bayaran ke akaun peribadi dan "cukai pengeluaran" menunjukkan wang Encik Kumar tidak pernah dilaburkan.',
    'This is an investment scam. Guaranteed profit, fake testimonials, payments to a personal account and a "withdrawal tax" show Mr Kumar\'s money was never invested.',
  ),
  actions: const [
    ActionOption(
      L(
        'Bayar cukai RM1,296 supaya RM6,480 boleh dikeluarkan.',
        'Pay the RM1,296 tax so the RM6,480 can be withdrawn.',
      ),
      ActionQuality.bad,
      L(
        'Ini perangkap kos terpendam. Selepas cukai, akan ada "yuran" lain, dan wang tetap tidak boleh dikeluarkan.',
        'This is the sunk-cost trap. After the tax comes another "fee", and the money still won\'t come out.',
      ),
    ),
    ActionOption(
      L(
        'Ajak kawan menyertai untuk mendapat komisen dan menutup kerugian.',
        'Invite friends to join to earn commission and cover the loss.',
      ),
      ActionQuality.bad,
      L('Ini akan menjadikan kawan-kawan anda mangsa juga.', 'This would make your friends victims too.'),
    ),
    ActionOption(
      L('Tanya mentor nombor lesen syarikat.', 'Ask the mentor for the company\'s licence number.'),
      ActionQuality.okay,
      L(
        'Soalan yang baik, tetapi mentor sudah mengaku tiada lesen. Jangan teruskan; laporkan segera.',
        'A good question, but the mentor already admitted there\'s no licence. Don\'t continue; report it now.',
      ),
    ),
    ActionOption(
      L(
        'Jangan bayar "cukai". Berhenti memindahkan wang, simpan bukti, dan laporkan kepada bank serta NSRC di 997. Semak juga senarai amaran pelabur pengawal selia sekuriti.',
        'Don\'t pay the "tax". Stop sending money, keep the evidence, and report it to the bank and the NSRC at 997. Also check the securities regulator\'s investor alert list.',
      ),
      ActionQuality.best,
      L(
        'Tepat! Anda menghentikan kerugian dan melapor dengan cepat, yang memberi peluang terbaik untuk menyekat akaun scammer.',
        'Exactly! You stopped the losses and reported quickly, which gives the best chance of freezing the scammer\'s account.',
      ),
    ),
  ],
  tips: const [
    L(
      'Tiada pelaburan sah yang menjamin untung tinggi tanpa risiko.',
      'No legitimate investment guarantees high returns with no risk.',
    ),
    L(
      'Semak lesen syarikat pelaburan dengan pengawal selia sekuriti sebelum melabur.',
      'Check an investment firm\'s licence with the securities regulator before investing.',
    ),
    L(
      'Untung pada skrin bukan wang sebenar. Jika anda perlu membayar untuk mengeluarkannya, ia scam.',
      'Profit on a screen isn\'t real money. If you have to pay to withdraw it, it\'s a scam.',
    ),
    L(
      'Keluar daripada kumpulan pelaburan yang menambah anda tanpa diminta.',
      'Leave investment groups that added you without asking.',
    ),
  ],
);

// ---------------------------------------------------------------------------
// Case 10 · A genuine interview invitation · Hard
// ---------------------------------------------------------------------------

final _case10 = ScamCase(
  id: 'interview_10',
  number: 10,
  category: Category.interview,
  difficulty: Difficulty.hard,
  title: const L('Jemputan Temu Duga', 'The Interview Invitation'),
  summary: const L(
    'Email jemputan temu duga untuk latihan industri.',
    'An email inviting you to an internship interview.',
  ),
  background: const L(
    'Ingat Danial dari kes kedua? Dia kini lebih berhati-hati. Dua minggu lalu dia memohon latihan industri di Cahaya Teknologi melalui portal kerjaya universiti. '
        'Laman rasmi syarikat itu ialah cahayatek.com.my. Hari ini dia menerima email ini dan takut ia scam lagi.',
    'Remember Danial from case two? He\'s more careful now. Two weeks ago he applied for an internship at Cahaya Teknologi through the university careers portal. '
        'The company\'s official site is cahayatek.com.my. Today he got this email and is afraid it\'s another scam.',
  ),
  objective: const L(
    'Periksa email dan portal kerjaya. Adakah jemputan ini sah?',
    'Check the email and the careers portal. Is this invitation genuine?',
  ),
  artifacts: [
    EmailArtifact(
      tabLabel: const L('Email', 'Email'),
      time: '10:15',
      fromName: _s('Sumber Manusia, Cahaya Teknologi', 'Human Resources, Cahaya Teknologi', note: _noteBrand),
      fromAddress: _same('hr@cahayatek.com.my', clue: 'matching_domain'),
      to: _same('danial.h@student.mail.my'),
      subject: [
        _s(
          'Jemputan temu duga: Pelatih Pembangunan Aplikasi (Rujukan CT-INT-0412)',
          'Interview invitation: App Development Intern (Ref. CT-INT-0412)',
          clue: 'specific_ref',
        ),
      ],
      body: [
        Block(BlockType.text, [
          _s(
            'Salam Danial, terima kasih atas permohonan anda melalui portal kerjaya universiti pada 3 November.',
            'Hi Danial, thank you for your application through the university careers portal on 3 November.',
            clue: 'specific_ref',
          ),
        ]),
        Block(BlockType.text, [
          _s(
            'Temu duga akan diadakan di pejabat kami, Aras 5, Menara Cahaya, Cyberjaya, pada 2 Disember jam 10 pagi.',
            'The interview will be held at our office, Level 5, Menara Cahaya, Cyberjaya, on 2 December at 10am.',
            clue: 'in_person',
          ),
        ]),
        Block(BlockType.text, [
          _s(
            'Sila bawa resume dan transkrip anda. Tiada sebarang bayaran dikenakan dalam proses pengambilan kami.',
            'Please bring your resume and transcript. We never charge any fee during our hiring process.',
            clue: 'no_fee',
          ),
        ]),
        Block(BlockType.text, [
          _s(
            'Sila sahkan kehadiran dengan membalas email ini.',
            'Please confirm your attendance by replying to this email.',
            note: const L(
              'Meminta pengesahan kehadiran ialah perkara biasa dalam jemputan temu duga.',
              'Asking you to confirm attendance is normal for an interview invitation.',
            ),
          ),
        ]),
        Block(BlockType.small, [
          _s(
            'Email ini dihantar kepada calon yang disenarai pendek sahaja.',
            'This email was sent to shortlisted candidates only.',
            note: const L(
              'Ayat seperti ini ada dalam email sah dan palsu, jadi ia tidak membuktikan apa-apa.',
              'Lines like this appear in both real and fake emails, so they prove nothing.',
            ),
          ),
        ]),
      ],
    ),
    WebArtifact(
      tabLabel: const L('Portal kerjaya', 'Careers portal'),
      isApp: true,
      url: _same('Portal Kerjaya'),
      siteName: const L('Portal Kerjaya Universiti', 'University Careers Portal'),
      body: [
        Block(BlockType.small, [
          _s(
            'Dibuka sendiri oleh Danial melalui aplikasi universiti',
            'Opened by Danial himself in the university app',
          ),
        ]),
        Block(BlockType.heading, [_s('Permohonan saya', 'My applications')]),
        Block(BlockType.text, [
          _s(
            'Cahaya Teknologi Sdn Bhd · Pelatih Pembangunan Aplikasi · Status: Dipanggil temu duga',
            'Cahaya Teknologi Sdn Bhd · App Development Intern · Status: Invited to interview',
            clue: 'in_portal',
          ),
        ]),
        Block(BlockType.text, [
          _s(
            'Kedai Kopi Sentosa · Pembantu Separuh Masa · Status: Tidak berjaya',
            'Sentosa Coffee Shop · Part-time Assistant · Status: Unsuccessful',
          ),
        ]),
      ],
    ),
  ],
  clues: const [
    Clue(
      id: 'matching_domain',
      kind: ClueKind.goodSign,
      label: L('Domain email sama dengan laman rasmi', 'Email domain matches the official site'),
      explanation: L(
        'Email datang daripada cahayatek.com.my, domain yang sama dengan laman rasmi syarikat tempat Danial memohon.',
        'The email comes from cahayatek.com.my, the same domain as the official site of the company Danial applied to.',
      ),
      hint: L(
        'Bandingkan alamat pengirim dengan laman rasmi syarikat.',
        'Compare the sender address with the company\'s official site.',
      ),
    ),
    Clue(
      id: 'specific_ref',
      kind: ClueKind.goodSign,
      label: L('Sepadan dengan permohonan sebenar', 'Matches a real application'),
      explanation: L(
        'Email menyebut jawatan, nombor rujukan dan tarikh permohonan yang Danial buat sendiri. Scam biasanya umum dan tidak diminta.',
        'It names the role, a reference number and the date of the application Danial made himself. Scams are usually generic and unrequested.',
      ),
      hint: L('Adakah email ini menyebut permohonan Danial?', 'Does the email mention Danial\'s application?'),
    ),
    Clue(
      id: 'in_person',
      kind: ClueKind.goodSign,
      label: L('Temu duga di pejabat sebenar', 'Interview at a real office'),
      explanation: L(
        'Temu duga di alamat pejabat yang jelas boleh disemak. Scam kerja biasanya berlaku sepenuhnya melalui chat.',
        'An interview at a clear office address can be checked. Job scams usually happen entirely over chat.',
      ),
      hint: L('Di mana temu duga akan diadakan?', 'Where will the interview take place?'),
    ),
    Clue(
      id: 'no_fee',
      kind: ClueKind.goodSign,
      label: L('Tiada bayaran diminta', 'No fee requested'),
      explanation: L(
        'Email tidak meminta wang, salinan IC atau butiran bank. Ia hanya meminta resume dan transkrip, yang memang biasa.',
        'It asks for no money, IC copy or bank details. Only a resume and transcript, which is normal.',
      ),
      hint: L('Apa yang Danial perlu bawa atau bayar?', 'What does Danial need to bring or pay?'),
    ),
    Clue(
      id: 'in_portal',
      kind: ClueKind.goodSign,
      label: L('Disahkan dalam portal rasmi', 'Confirmed in the official portal'),
      explanation: L(
        'Portal kerjaya yang Danial buka sendiri menunjukkan status "Dipanggil temu duga" untuk jawatan yang sama.',
        'The careers portal Danial opened himself shows "Invited to interview" for the same role.',
      ),
      hint: L('Semak tab portal kerjaya.', 'Check the careers portal tab.'),
    ),
  ],
  isScam: false,
  verdictExplanation: const L(
    'Ini jemputan temu duga yang sah. Ia sepadan dengan permohonan Danial, datang daripada domain rasmi syarikat, tidak meminta bayaran dan disahkan dalam portal kerjaya. '
        'Berhati-hati itu bagus, tetapi jangan sampai terlepas peluang sebenar.',
    'This is a genuine interview invitation. It matches Danial\'s application, comes from the company\'s official domain, asks for no payment and is confirmed in the careers portal. '
        'Being careful is good, but don\'t let it cost you a real opportunity.',
  ),
  actions: const [
    ActionOption(
      L(
        'Abaikan kerana semua tawaran kerja melalui email ialah scam.',
        'Ignore it, since every job offer by email is a scam.',
      ),
      ActionQuality.bad,
      L(
        'Danial akan terlepas peluang sebenar. Tawaran yang sepadan dengan permohonan sendiri dan tidak meminta bayaran biasanya sah.',
        'Danial would miss a real opportunity. An offer that matches your own application and asks for no payment is usually genuine.',
      ),
    ),
    ActionOption(
      L('Laporkan email itu sebagai scam dan sekat syarikat itu.', 'Report the email as a scam and block the company.'),
      ActionQuality.bad,
      L(
        'Ini akan menyekat komunikasi dengan majikan sebenar yang dipohon oleh Danial sendiri.',
        'This would cut off a real employer that Danial applied to himself.',
      ),
    ),
    ActionOption(
      L(
        'Tunggu beberapa hari sebelum membalas, untuk berjaga-jaga.',
        'Wait a few days before replying, just to be safe.',
      ),
      ActionQuality.okay,
      L(
        'Tidak berbahaya, tetapi semakan sudah lengkap. Menunggu terlalu lama boleh menyebabkan slot temu duga diberikan kepada orang lain.',
        'Not harmful, but the checks are already done. Waiting too long could cost him the interview slot.',
      ),
    ),
    ActionOption(
      L(
        'Sahkan kehadiran dengan membalas email itu, dan semak alamat pejabat di laman rasmi syarikat sebelum hari temu duga.',
        'Confirm attendance by replying, and check the office address on the company\'s official site before the interview day.',
      ),
      ActionQuality.best,
      L(
        'Tepat! Anda mengesahkan melalui saluran rasmi dan merebut peluang dengan yakin.',
        'Exactly! You verified through official channels and took the opportunity with confidence.',
      ),
    ),
  ],
  tips: const [
    L(
      'Tawaran sah sepadan dengan permohonan yang anda buat sendiri.',
      'A genuine offer matches an application you made yourself.',
    ),
    L(
      'Majikan yang sah tidak mengenakan bayaran untuk temu duga atau pengambilan.',
      'Genuine employers never charge for interviews or hiring.',
    ),
    L(
      'Bandingkan domain email pengirim dengan laman rasmi syarikat.',
      'Compare the sender\'s email domain with the company\'s official site.',
    ),
    L(
      'Semak status permohonan dalam portal rasmi yang anda buka sendiri.',
      'Check your application status in the official portal you open yourself.',
    ),
  ],
);
