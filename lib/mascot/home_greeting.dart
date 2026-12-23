import 'package:flutter/material.dart';

import '../l10n/lang.dart';
import '../state/app_scope.dart';
import '../ui/motion.dart';
import '../ui/speech_bubble.dart';
import '../ui/tokens.dart';
import 'celebration.dart';
import 'mascot_reactions.dart';
import 'tilik_animated.dart';

/// One line of TILIK's hello and how long it is shown before the next.
typedef GreetingLine = ({L text, Duration hold});

/// What TILIK says when Home opens for the first time in a session. The last
/// line stays, so it needs no time.
List<GreetingLine> homeGreetingScript({required bool newPlayer}) => [
  if (newPlayer) ...[
    // Changes as the wave ends.
    (text: homeHelloLine, hold: tilikGreetingSprite.duration),
    (text: homeWelcomeLine, hold: const Duration(milliseconds: 2000)),
  ] else
    (text: mascotReactions[GameEvent.welcome]!.first.line, hold: const Duration(milliseconds: 3200)),
  (text: homeRestLine, hold: Duration.zero),
];

/// TILIK beside the player's greeting on Home, with a speech bubble.
///
/// The first time Home opens in a session he waves once, says hello, and then
/// rests in idle with his last line still showing. After that he is simply at
/// rest: a rebuild, another tab or scrolling away never starts the hello again.
/// If the player leaves Home, or a celebration starts, the hello ends at once.
///
/// With reduced motion he is one still picture; the lines still change, without
/// a transition. Every line can be read here, so nothing depends on the voice.
class HomeGreeting extends StatefulWidget {
  const HomeGreeting({super.key});

  /// Smaller on short screens, so the featured case stays in view.
  static double heightFor(Size screen) => (screen.height * 0.14).clamp(92.0, 128.0);

  @override
  State<HomeGreeting> createState() => _HomeGreetingState();
}

class _HomeGreetingState extends State<HomeGreeting> with SingleTickerProviderStateMixin {
  /// The clock for the lines. TILIK's pictures have their own (see [TilikAnimated]).
  AnimationController? _talk;
  CelebrationController? _celebrations;
  List<GreetingLine> _script = const [(text: homeRestLine, hold: Duration.zero)];
  int _line = 0;
  bool _waving = false;
  bool _cheering = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_celebrations == null) {
      final app = context.appRead;
      _celebrations = app.celebrations..addListener(_onCelebration);
      if (app.takeHomeGreeting()) _start(newPlayer: app.casesCompleted == 0);
      _cheering = app.celebrations.active?.onHome ?? false;
      if (app.celebrations.active != null) _end();
    }
    // Another tab, or another page on top of Home.
    if (!TickerMode.of(context)) _end();
  }

  void _start({required bool newPlayer}) {
    _script = homeGreetingScript(newPlayer: newPlayer);
    _waving = true;
    _talk =
        AnimationController(
            vsync: this,
            duration: _script.fold<Duration>(Duration.zero, (sum, l) => sum + l.hold),
            // It times how long each line can be read, so the system's "remove
            // animations" setting must not cut it short.
            animationBehavior: AnimationBehavior.preserve,
          )
          ..addListener(_onTalk)
          ..forward();
    // Ready for the moment the wave ends.
    if (!reducedMotion(context)) {
      precacheTilik(context, TilikAnimationState.idle, HomeGreeting.heightFor(MediaQuery.sizeOf(context)));
    }
  }

  /// Straight to rest, without a sound.
  void _end() {
    _talk?.stop();
    _waving = false;
    _line = _script.length - 1;
  }

  void _onTalk() {
    final t = _talk!.duration! * _talk!.value;
    var line = 0;
    var until = Duration.zero;
    while (line < _script.length - 1 && t >= (until += _script[line].hold)) {
      line++;
    }
    if (line == _line) return;
    final last = line == _script.length - 1;
    setState(() {
      _line = line;
      if (last) _waving = false;
    });
    // The recorded line is the short form of this one ("Jom siasat!").
    if (last) Fx.voice(context, TilikVoice.letsInvestigate);
  }

  void _onWaved() {
    if (mounted) setState(() => _waving = false);
  }

  void _onCelebration() {
    final active = _celebrations!.active;
    setState(() {
      _cheering = active?.onHome ?? false;
      if (active != null) _end();
    });
  }

  @override
  void dispose() {
    _celebrations?.removeListener(_onCelebration);
    _talk?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.app.lang;
    final s = context.s;
    final reduce = reducedMotion(context);
    final height = HomeGreeting.heightFor(MediaQuery.sizeOf(context));
    // With reduced motion there is nothing to change to, so the greeting picture stays.
    final state = _waving || reduce ? TilikAnimationState.greeting : TilikAnimationState.idle;

    Widget bubble(L line) => SpeechBubble(speaker: s.tilikName, text: line.of(lang));

    return Padding(
      // The pictures have some empty space on the left, so this lines TILIK up with the title.
      padding: const EdgeInsets.fromLTRB(Sp.gutter - Sp.m, 0, Sp.gutter, 0),
      child: Row(
        children: [
          // As wide as the wave, so nothing moves when he comes to rest.
          SizedBox(
            width: tilikFigureWidth(height, TilikAnimationState.greeting),
            height: height,
            child: Center(
              // Stands still while the bigger TILIK below is cheering.
              child: TickerMode(
                enabled: !_cheering,
                child: TilikAnimated(state: state, height: height, onFinished: _onWaved),
              ),
            ),
          ),
          Expanded(
            child: Semantics(
              container: true,
              // All of it at once: a screen reader should not have to keep up.
              label: '${s.tilikName}: ${[for (final l in _script) l.text.of(lang)].join(' ')}',
              child: ExcludeSemantics(
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    // Not shown: keeps room for the tallest line, so the page below never jumps.
                    IndexedStack(
                      index: null,
                      children: [
                        for (final newPlayer in [true, false])
                          for (final l in homeGreetingScript(newPlayer: newPlayer)) bubble(l.text),
                      ],
                    ),
                    AnimatedSwitcher(
                      duration: reduce ? Duration.zero : Motion.fast,
                      switchInCurve: Motion.decelerate,
                      layoutBuilder:
                          (current, previous) => Stack(
                            alignment: Alignment.centerLeft,
                            children: [...previous, if (current != null) current],
                          ),
                      child: KeyedSubtree(key: ValueKey(_line), child: bubble(_script[_line].text)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
