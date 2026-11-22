import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../audio/sound.dart';
import '../l10n/gen/app_localizations.dart';
import '../l10n/lang.dart';
import 'app_state.dart';

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState watch(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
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

/// Sound and vibration feedback for each kind of moment, respecting the
/// player's "Sound effects" and "Vibration" settings.
class Fx {
  static void _do(BuildContext context, Sfx sfx, Future<void> Function()? haptic) {
    final a = AppScope.read(context);
    if (a.sound) Sound.instance.play(sfx);
    if (a.vibration && haptic != null) haptic();
  }

  /// Selecting something: tabs, options, toggles.
  static void tap(BuildContext context) => _do(context, Sfx.tap, HapticFeedback.selectionClick);

  /// A piece of evidence found.
  static void found(BuildContext context) => _do(context, Sfx.found, HapticFeedback.lightImpact);

  /// A normal part tapped: gentle, never a buzzer.
  static void miss(BuildContext context) => _do(context, Sfx.miss, HapticFeedback.mediumImpact);

  /// A hint revealed.
  static void hint(BuildContext context) => _do(context, Sfx.hint, HapticFeedback.selectionClick);

  /// Submitting a decision with the wrong verdict: a calm "not quite".
  static void gentle(BuildContext context) => _do(context, Sfx.gentle, HapticFeedback.mediumImpact);

  /// A case solved with the right verdict.
  static void celebrate(BuildContext context) => _do(context, Sfx.success, HapticFeedback.heavyImpact);

  /// Coins, XP, a level or an achievement earned.
  static void reward(BuildContext context) => _do(context, Sfx.coin, HapticFeedback.lightImpact);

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
