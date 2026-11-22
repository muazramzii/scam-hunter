import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'audio/sound.dart';
import 'l10n/gen/app_localizations.dart';
import 'screens/splash_screen.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';
import 'ui/theme.dart';

class ScamHunterApp extends StatefulWidget {
  const ScamHunterApp({super.key, required this.state});

  final AppState state;

  @override
  State<ScamHunterApp> createState() => _ScamHunterAppState();
}

/// Keeps audio in step with the player's settings and the app's lifecycle:
/// music only plays while the app is on screen.
class _ScamHunterAppState extends State<ScamHunterApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.state.addListener(_syncAudio);
    _syncAudio();
  }

  void _syncAudio() {
    final s = widget.state;
    Sound.instance.configure(sfx: s.sound, voice: s.voice, music: s.music, volume: s.volume);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    Sound.instance.setForeground(s == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.state.removeListener(_syncAudio);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(state: widget.state, child: const _App());
  }
}

class _App extends StatelessWidget {
  const _App();

  static final _theme = buildTheme();

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: _theme,
      locale: app.lang.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      // Player settings layered on top of the system's: larger text and reduced motion.
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final system = mq.textScaler.scale(1);
        return AnnotatedRegion<SystemUiOverlayStyle>(
          // Dark status and navigation bar icons on the light ground, on every screen.
          value: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
          child: MediaQuery(
            data: mq.copyWith(
              textScaler: TextScaler.linear(app.largeText ? system * 1.18 : system),
              disableAnimations: mq.disableAnimations || app.reduceMotion,
            ),
            child: child!,
          ),
        );
      },
      home: const SplashScreen(),
    );
  }
}
