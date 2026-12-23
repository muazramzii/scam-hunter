import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../mascot/home_greeting.dart';
import '../mascot/tilik_animated.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/tokens.dart';
import 'language_screen.dart';
import 'main_shell.dart';
import 'name_screen.dart';

/// Picks up exactly where Android's launch screen leaves off: the same navy
/// circle at the same size and place. It then settles into the app's rounded
/// tile while the wordmark rises in beneath it.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  // The first ~0.4 s hold the circle still: Flutter draws its first frames
  // underneath Android's launch screen while that screen fades out.
  late final AnimationController _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  bool _started = false;

  // Android 12+ draws the launcher icon in a 160dp circle at the screen centre.
  static const _systemIcon = 160.0;
  static const _mark = 76.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final reduce = MediaQuery.of(context).disableAnimations;
    reduce ? _anim.value = 1 : _anim.forward();
    // TILIK waves as soon as Home opens. Without this, a slow phone could still
    // be decoding his pictures when the wave is already over.
    precacheTilik(context, TilikAnimationState.greeting, HomeGreeting.heightFor(MediaQuery.sizeOf(context)));
    Future.delayed(Duration(milliseconds: reduce ? 500 : 1800), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    final app = context.appRead;
    final Widget next =
        !app.hasChosenLanguage
            ? const LanguageScreen()
            : !app.onboarded
            ? const NameScreen()
            : const MainShell();
    Navigator.of(context).pushReplacement(appRoute(context, next));
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settle = CurvedAnimation(parent: _anim, curve: const Interval(0.32, 0.8, curve: Motion.decelerate));
    final word = CurvedAnimation(parent: _anim, curve: const Interval(0.55, 1, curve: Motion.decelerate));
    return Scaffold(
      body: AnimatedBuilder(
        animation: _anim,
        builder: (context, _) {
          final t = settle.value;
          final size = lerpDouble(_systemIcon, _mark, t)!;
          // Full-screen and centred, exactly like Android's launch screen.
          return SizedBox.expand(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: Offset(0, lerpDouble(0, -44, t)!),
                  child: BrandMark(size: size, corner: lerpDouble(0.5, 0.26, t)!),
                ),
                Transform.translate(
                  offset: Offset(0, 40 + 12 * (1 - word.value)),
                  child: Opacity(
                    opacity: word.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(context.s.appName, style: T.title1),
                        const SizedBox(height: Sp.l),
                        const SizedBox(
                          width: 56,
                          child: LinearProgressIndicator(
                            minHeight: 2,
                            borderRadius: BorderRadius.all(Radius.circular(1)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
