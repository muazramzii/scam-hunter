import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../audio/sound.dart';
import '../l10n/gen/app_localizations.dart';
import '../l10n/lang.dart';
import '../mascot/mascot_reactions.dart';
import 'app_state.dart';

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState watch(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

extension AppContext on BuildContext {
  /// App state; rebuilds this widget when it changes.
  AppState get app => AppScope.watch(this);

  /// App state without subscribing (for callbacks).
  AppState get appRead => AppScope.read(this);

  Lang get lang => app.lang;

  /// Interface strings for the current language (generated from lib/l10n/*.arb).
  AppLocalizations get s => AppLocalizations.of(this);
}

/// Sound and vibration feedback for each kind of moment. Sound is switched on
/// and off inside [Sound] (kept in step with the player's settings in app.dart);
/// vibration is checked here.
class Fx {
  static void _do(BuildContext context, Sfx sfx, Future<void> Function()? haptic) {
    final a = AppScope.read(context);
    Sound.instance.play(sfx);
    if (a.vibration && haptic != null) haptic();
  }

  /// Selecting something: tabs, options, toggles.
  static void tap(BuildContext context) => _do(context, Sfx.tap, HapticFeedback.selectionClick);

  /// A red flag found.
  static void found(BuildContext context) => _do(context, Sfx.found, HapticFeedback.lightImpact);

  /// A sign that a message is genuine found: warmer than a red flag.
  static void goodSign(BuildContext context) => _do(context, Sfx.goodSign, HapticFeedback.lightImpact);

  /// A normal part tapped: gentle, never a buzzer.
  static void miss(BuildContext context) => _do(context, Sfx.miss, HapticFeedback.mediumImpact);

  /// A hint revealed.
  static void hint(BuildContext context) => _do(context, Sfx.hint, HapticFeedback.selectionClick);

  /// New evidence appears on screen.
  static void message(BuildContext context) => _do(context, Sfx.messageArrive, null);

  /// TILIK raises his magnifier. No vibration: nothing was found or tapped.
  static void think(BuildContext context) => _do(context, Sfx.think, null);

  /// Submitting a decision with the wrong verdict: a calm "not quite".
  static void gentle(BuildContext context) => _do(context, Sfx.gentle, HapticFeedback.mediumImpact);

  /// A case solved with the right verdict.
  static void celebrate(BuildContext context) => _do(context, Sfx.success, HapticFeedback.heavyImpact);

  /// The verdict stamp landing.
  static void stamp(BuildContext context, {required bool scam}) =>
      _do(context, scam ? Sfx.stampScam : Sfx.stampLegit, HapticFeedback.heavyImpact);

  /// Coins or XP earned.
  static void reward(BuildContext context) => _do(context, Sfx.coin, HapticFeedback.lightImpact);

  static void levelUp(BuildContext context) => _do(context, Sfx.levelUp, HapticFeedback.mediumImpact);

  static void achievement(BuildContext context) => _do(context, Sfx.achievement, HapticFeedback.mediumImpact);

  static void chapterUnlock(BuildContext context) => _do(context, Sfx.chapterUnlock, HapticFeedback.mediumImpact);

  /// Very quiet; goes with the confetti.
  static void confetti(BuildContext context) => _do(context, Sfx.confetti, null);

  /// TILIK says a short line. Its own switch, separate from sound effects.
  static void voice(BuildContext context, TilikVoice line) {
    Sound.instance.speak(line, AppScope.read(context).lang);
  }

  /// Confirming an action that isn't a verdict (e.g. starting a case).
  static void confirm(BuildContext context) => _do(context, Sfx.confirm, HapticFeedback.mediumImpact);
}

/// Page route that honours the reduce-motion setting. Normal routes use the
/// theme's shared-axis transition.
Route<T> appRoute<T>(BuildContext context, Widget page) {
  if (AppScope.read(context).reduceMotion) {
    return PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    );
  }
  return MaterialPageRoute<T>(builder: (_) => page);
}
