import '../l10n/lang.dart';
import '../mascot/tilik_expression.dart';
import 'story_scene.dart';

// A comic introduction for every case: three short panels. TILIK always ends
// with a neutral "let's check" line. A story must never reveal whether the case
// is a scam, so it never uses a warning pose or the word "scam" as a verdict.
// Names and details match each case's background, and all of them are fictional.

const _think = TilikExpression.thinking;

const Map<String, List<StoryScene>> caseStories = {
  'parcel_01': [
    StoryScene(
      id: 'parcel_01_a',
      art: PanelArt.shop,
      narration: L(
        'Aina sedang menunggu kasut yang dibelinya dalam talian.',
        'Aina is waiting for shoes she bought online.',
      ),
    ),
    StoryScene(
      id: 'parcel_01_b',
      art: PanelArt.sms,
      narration: L(
        'Pagi ini, satu SMS daripada nombor asing: parcelnya "tidak dapat dihantar".',
        'This morning, a text from an unknown number says her parcel "can\'t be delivered".',
      ),
    ),
    StoryScene(
      id: 'parcel_01_c',
      art: PanelArt.sms,
      narration: L(
        'Aina hampir menekan pautan itu, tetapi bertanya dahulu.',
        'Aina almost taps the link, but asks first.',
      ),
      dialogue: L(
        'Hmm... mari kita periksa pengirim dan pautan dengan teliti.',
        'Hmm... let\'s check the sender and the link carefully.',
      ),
      mascot: _think,
    ),
  ],
  'job_02': [
    StoryScene(
      id: 'job_02_a',
      art: PanelArt.chat,
      narration: L(
        'Danial, pelajar universiti, sedang mencari kerja sambilan.',
        'Danial, a university student, is looking for part-time work.',
      ),
    ),
    StoryScene(
      id: 'job_02_b',
      art: PanelArt.chat,
      narration: L(
        'Seorang "perekrut" menghubunginya: RM300 hingga RM800 sehari.',
        'A "recruiter" messages him: RM300 to RM800 a day.',
      ),
    ),
    StoryScene(
      id: 'job_02_c',
      art: PanelArt.chat,
      narration: L(
        'Danial teruja, tetapi mahu pendapat anda dahulu.',
        'Danial is excited, but wants your opinion first.',
      ),
      dialogue: L('Jom baca perbualan ini baris demi baris.', 'Let\'s read this chat line by line.'),
      mascot: _think,
    ),
  ],
  'phishing_03': [
    StoryScene(
      id: 'phishing_03_a',
      art: PanelArt.bank,
      narration: L(
        'Encik Rahman menerima gajinya melalui Bank Mutiara.',
        'Mr Rahman receives his salary through Bank Mutiara.',
      ),
    ),
    StoryScene(
      id: 'phishing_03_b',
      art: PanelArt.email,
      narration: L(
        'Lewat malam, satu email "bank" tiba dan menyebut akaunnya akan disekat.',
        'Late at night, an email from the "bank" arrives saying his account will be blocked.',
      ),
    ),
    StoryScene(
      id: 'phishing_03_c',
      art: PanelArt.email,
      narration: L(
        'Encik Rahman risau, lalu menunjukkan email itu kepada anda.',
        'Mr Rahman is worried and shows you the email.',
      ),
      dialogue: L(
        'Tenang dahulu. Mari kita periksa alamat pengirim dan pautannya.',
        'Stay calm first. Let\'s check the sender address and the link.',
      ),
      mascot: _think,
    ),
  ],
  'shopping_04': [
    StoryScene(
      id: 'shopping_04_a',
      art: PanelArt.shop,
      narration: L('Mei Ling mahu menukar telefonnya yang sudah lama.', 'Mei Ling wants to replace her old phone.'),
    ),
    StoryScene(
      id: 'shopping_04_b',
      art: PanelArt.shop,
      narration: L(
        'Satu iklan menunjukkan telefon baharu pada harga RM499, dengan jam undur.',
        'An ad shows a new phone for RM499, with a countdown clock.',
      ),
    ),
    StoryScene(
      id: 'shopping_04_c',
      art: PanelArt.shop,
      narration: L('Dia hampir membayar, tetapi berhenti sebentar.', 'She nearly pays, but pauses.'),
      dialogue: L(
        'Harga, laman dan cara bayaran. Jom periksa semuanya.',
        'The price, the site and the payment method. Let\'s check them all.',
      ),
      mascot: _think,
    ),
  ],
  'otp_05': [
    StoryScene(
      id: 'otp_05_a',
      art: PanelArt.sms,
      narration: L(
        'Farah menerima kod 6 digit melalui SMS daripada e-dompetnya.',
        'Farah receives a 6-digit code by SMS from her e-wallet.',
      ),
    ),
    StoryScene(
      id: 'otp_05_b',
      art: PanelArt.chat,
      narration: L(
        'Seminit kemudian, seorang "kawan" dari nombor baharu menghantar mesej.',
        'A minute later, a "friend" messages from a new number.',
      ),
    ),
    StoryScene(
      id: 'otp_05_c',
      art: PanelArt.chat,
      narration: L('Farah ingin membantu, tetapi ragu-ragu.', 'Farah wants to help, but hesitates.'),
      dialogue: L(
        'Semak dahulu sebelum kongsi apa-apa. Jom baca mesejnya.',
        'Check first before sharing anything. Let\'s read the messages.',
      ),
      mascot: _think,
    ),
  ],
  'legit_06': [
    StoryScene(
      id: 'legit_06_a',
      art: PanelArt.shop,
      narration: L(
        'Malam tadi, Encik Rahman membeli mesin basuh di kedai Elektro Mega.',
        'Last night, Mr Rahman bought a washing machine at Elektro Mega.',
      ),
    ),
    StoryScene(
      id: 'legit_06_b',
      art: PanelArt.sms,
      narration: L(
        'Pagi ini, SMS bank memberitahu satu transaksi RM1,250. Dia terkejut.',
        'This morning, a bank text reports a RM1,250 transaction. He is startled.',
      ),
    ),
    StoryScene(
      id: 'legit_06_c',
      art: PanelArt.bank,
      narration: L(
        'Encik Rahman kini sangat berhati-hati selepas kes-kes lepas.',
        'Mr Rahman is very careful now after the earlier cases.',
      ),
      dialogue: L('Tarik nafas. Mari semak bukti dahulu.', 'Take a breath. Let\'s check the evidence first.'),
      mascot: _think,
    ),
  ],
  'call_07': [
    StoryScene(
      id: 'call_07_a',
      art: PanelArt.call,
      narration: L(
        'Puan Salmah, pesara guru, menerima panggilan daripada nombor tidak dikenali.',
        'Puan Salmah, a retired teacher, gets a call from an unknown number.',
      ),
    ),
    StoryScene(
      id: 'call_07_b',
      art: PanelArt.call,
      narration: L(
        'Pemanggil menyebut parcel, polis dan keperluan memindahkan wang.',
        'The caller mentions a parcel, the police and moving money.',
      ),
    ),
    StoryScene(
      id: 'call_07_c',
      art: PanelArt.call,
      narration: L('Anaknya sempat merakam panggilan itu.', 'Her son managed to record the call.'),
      dialogue: L(
        'Jangan panik. Mari baca transkrip ini bersama-sama.',
        'No need to panic. Let\'s read this transcript together.',
      ),
      mascot: _think,
    ),
  ],
  'romance_08': [
    StoryScene(
      id: 'romance_08_a',
      art: PanelArt.chat,
      narration: L(
        'Kak Zura berbual dengan "Daniel" setiap hari selama dua bulan.',
        'Kak Zura has chatted with "Daniel" every day for two months.',
      ),
    ),
    StoryScene(
      id: 'romance_08_b',
      art: PanelArt.email,
      narration: L(
        'Hari ini Daniel berkata dia menghantar hadiah, dan satu email tiba.',
        'Today Daniel says he sent a gift, and an email arrives.',
      ),
    ),
    StoryScene(
      id: 'romance_08_c',
      art: PanelArt.chat,
      narration: L(
        'Kak Zura gembira, tetapi ada sesuatu yang membuatnya tertanya-tanya.',
        'Kak Zura is happy, but something makes her wonder.',
      ),
      dialogue: L(
        'Jom lihat perbualan dan email itu dengan lebih dekat.',
        'Let\'s look at the chat and the email more closely.',
      ),
      mascot: _think,
    ),
  ],
  'invest_09': [
    StoryScene(
      id: 'invest_09_a',
      art: PanelArt.group,
      narration: L(
        'Encik Kumar ditambah ke dalam satu kumpulan chat pelaburan.',
        'Mr Kumar was added to an investing group chat.',
      ),
    ),
    StoryScene(
      id: 'invest_09_b',
      art: PanelArt.portal,
      narration: L(
        'Aplikasinya menunjukkan untung besar, tetapi pengeluaran meminta bayaran dahulu.',
        'His app shows a big profit, but withdrawing asks for a payment first.',
      ),
    ),
    StoryScene(
      id: 'invest_09_c',
      art: PanelArt.group,
      narration: L(
        'Encik Kumar mahu tahu sama ada pelaburan ini boleh dipercayai.',
        'Mr Kumar wants to know if this investment can be trusted.',
      ),
      dialogue: L(
        'Mari periksa kumpulan itu dan aplikasi dagangannya.',
        'Let\'s examine the group and the trading app.',
      ),
      mascot: _think,
    ),
  ],
  'interview_10': [
    StoryScene(
      id: 'interview_10_a',
      art: PanelArt.portal,
      narration: L(
        'Danial memohon latihan industri melalui portal kerjaya universiti.',
        'Danial applied for an internship through the university careers portal.',
      ),
    ),
    StoryScene(
      id: 'interview_10_b',
      art: PanelArt.email,
      narration: L(
        'Hari ini satu email jemputan temu duga tiba, dan dia takut ia sesuatu yang lain.',
        'Today an interview invitation email arrives, and he is afraid it is something else.',
      ),
    ),
    StoryScene(
      id: 'interview_10_c',
      art: PanelArt.email,
      narration: L(
        'Danial kini lebih berhati-hati, dan itu bagus.',
        'Danial is more careful now, and that is a good thing.',
      ),
      dialogue: L(
        'Jom semak email dan portal itu sebelum membuat keputusan.',
        'Let\'s check the email and the portal before deciding.',
      ),
      mascot: _think,
    ),
  ],
};

/// The story for a case, or an empty list if it has none.
List<StoryScene> storyFor(String caseId) => caseStories[caseId] ?? const [];
