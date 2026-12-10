import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/app.dart';
import 'package:scam_hunter/screens/profile_screen.dart';
import 'package:scam_hunter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:scam_hunter/mascot/tilik_animated.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  final state = await AppState.load();
  await tester.pumpWidget(ScamHunterApp(state: state));
  await tester.pump(const Duration(seconds: 2)); // splash
  await tester.pumpAndSettle();
}

void main() {
  // These tests wait for screens to settle; TILIK's idle loop would never let them.
  setUp(() => TilikAnimated.debugLoop = false);
  tearDown(() => TilikAnimated.debugLoop = true);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('onboarding in English, then play case 1 through to the next case', (tester) async {
    await _pumpApp(tester);

    // Language selection
    expect(find.text('Choose your language'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Nickname
    await tester.enterText(find.byType(TextField), 'Ali');
    await tester.tap(find.text('Start playing'));
    await tester.pumpAndSettle();
    expect(find.textContaining(', Ali'), findsOneWidget);

    // The next case is featured on Home
    expect(find.text('The Stuck Parcel'), findsOneWidget);
    await tester.tap(find.text('Start investigation'));
    await tester.pumpAndSettle();
    expect(find.text('Case 01'), findsOneWidget);
    await tester.tap(find.text('Start investigation'));
    await tester.pumpAndSettle();

    // A first visit shows the comic story: three panels, then the case.
    expect(find.text('Chapter 1 · Hunter Basics'), findsOneWidget);
    expect(find.textContaining('Aina is waiting for shoes'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('check the sender and the link'), findsOneWidget);
    await tester.tap(find.text('Start investigation'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 6 found'), findsOneWidget);
    // TILIK is there from the start, below the evidence.
    expect(find.text('TILIK says'), findsOneWidget);

    // Tap the fake link: it becomes evidence 1 and its real destination is shown
    await tester.tapOnText(find.textRange.ofSubstring('kilatpos-my.parcel-verify.xyz/update'));
    await tester.pumpAndSettle();
    expect(find.text('1 of 6 found'), findsOneWidget);
    expect(find.text('Fake link'), findsOneWidget);
    expect(find.text('Real destination'), findsOneWidget);

    // A normal part costs points and explains why
    await tester.tapOnText(find.textRange.ofSubstring('KilatPos: '));
    await tester.pumpAndSettle();
    expect(find.text('1 of 6 found'), findsOneWidget);
    expect(find.text('Nothing suspicious here'), findsOneWidget);
    expect(find.text('−3 points'), findsOneWidget);

    // Decide
    await tester.tap(find.text('Make decision'));
    await tester.pumpAndSettle();
    expect(find.text('Your decision'), findsOneWidget);
    await tester.tap(find.text('Scam'));
    await tester.pump();
    final best = find.textContaining('Don\'t tap the link. Check the parcel');
    await tester.ensureVisible(best);
    await tester.pumpAndSettle();
    await tester.tap(best);
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Check answer'));
    await tester.pumpAndSettle();

    // 8 evidence + 25 verdict + 25 action - 3 = 55
    expect(find.text('Correct. This is a scam.'), findsOneWidget);
    expect(find.text('55'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('What you missed'), 300);
    expect(find.text('What you missed'), findsOneWidget);

    // "Next case" goes straight to the next case's briefing
    await tester.tap(find.text('Next case'));
    await tester.pumpAndSettle();
    expect(find.text('Case 02'), findsOneWidget);
  });

  testWidgets('the story can be skipped, and is not shown again once seen', (tester) async {
    SharedPreferences.setMockInitialValues({'lang': 'en', 'onboarded': true});
    await _pumpApp(tester);

    await tester.tap(find.text('Start investigation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start investigation'));
    await tester.pumpAndSettle();
    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 6 found'), findsOneWidget);

    // Leave and come back: the story has been seen, so the case opens directly.
    await tester.tap(find.byTooltip('Leave'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start investigation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start investigation'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 6 found'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);
  });

  testWidgets('turning comic stories off in Settings skips the story', (tester) async {
    SharedPreferences.setMockInitialValues({'lang': 'en', 'onboarded': true, 'storyIntros': false});
    await _pumpApp(tester);
    await tester.tap(find.text('Start investigation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start investigation'));
    await tester.pumpAndSettle();
    expect(find.text('0 of 6 found'), findsOneWidget);
  });

  testWidgets('switching language from Profile keeps progress', (tester) async {
    SharedPreferences.setMockInitialValues({'lang': 'ms', 'onboarded': true, 'xp': 150});
    await _pumpApp(tester);
    expect(find.textContaining(', Penyiasat'), findsOneWidget);
    expect(find.text('Tahap 2 · Penyiasat Muda'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    final profileList = find.descendant(of: find.byType(ProfileScreen), matching: find.byType(Scrollable)).first;
    await tester.scrollUntilVisible(find.text('Bahasa'), 300, scrollable: profileList);
    await tester.tap(find.text('Bahasa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.textContaining(', Investigator'), findsOneWidget);
    expect(find.text('Level 2 · Junior Investigator'), findsOneWidget);
    expect(find.text('100 XP to the next level'), findsOneWidget);
  });

  testWidgets('larger text setting scales the interface', (tester) async {
    SharedPreferences.setMockInitialValues({'lang': 'en', 'onboarded': true, 'largeText': true});
    await _pumpApp(tester);
    final context = tester.element(find.text('Home'));
    expect(MediaQuery.textScalerOf(context).scale(10), closeTo(11.8, 0.01));
  });
}
