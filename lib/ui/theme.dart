import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

ThemeData buildTheme() {
  const scheme = ColorScheme.light(
    primary: C.ink,
    onPrimary: C.accent,
    primaryContainer: C.accent,
    onPrimaryContainer: C.ink,
    secondary: C.accent,
    onSecondary: C.ink,
    surface: C.ground,
    onSurface: C.ink,
    onSurfaceVariant: C.inkSecondary,
    surfaceContainerLowest: C.surface,
    surfaceContainerLow: C.surface,
    surfaceContainer: C.surface,
    surfaceContainerHigh: C.surface,
    surfaceContainerHighest: C.sunken,
    outline: C.ink,
    outlineVariant: C.separator,
    error: C.danger,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: 'Inter',
    scaffoldBackgroundColor: C.ground,
    splashFactory: InkRipple.splashFactory,
    splashColor: C.accent.withValues(alpha: 0.35),
    highlightColor: C.accentSoft.withValues(alpha: 0.6),
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: C.ink, displayColor: C.ink, fontFamily: 'Inter'),
    appBarTheme: AppBarTheme(
      backgroundColor: C.ground,
      surfaceTintColor: Colors.transparent,
      foregroundColor: C.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: T.title2.copyWith(fontSize: 18),
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: C.ground,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: C.ground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 68,
      indicatorColor: C.accent,
      indicatorShape: const StadiumBorder(side: Stroke.border),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.all(const IconThemeData(size: 24, color: C.ink)),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => T.caption.copyWith(
          color: s.contains(WidgetState.selected) ? C.ink : C.inkSecondary,
          fontWeight: s.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
    ),
    // Switches read as ink drawings: an outlined track that fills yellow when on.
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? C.ink : C.surface),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? C.accent : C.sunken),
      trackOutlineColor: WidgetStateProperty.all(C.ink),
      trackOutlineWidth: WidgetStateProperty.all(Stroke.line),
      thumbIcon: WidgetStateProperty.all(null),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: C.ground,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: C.ink,
      shape: RoundedRectangleBorder(
        side: Stroke.border,
        borderRadius: BorderRadius.vertical(top: Radius.circular(R.l)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: C.ink,
      contentTextStyle: T.subhead.copyWith(color: C.accent),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.m)),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: C.ink,
      selectionColor: C.accent.withValues(alpha: 0.6),
      selectionHandleColor: C.ink,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: C.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: Sp.l, vertical: 16),
      hintStyle: T.body.copyWith(color: C.inkSecondary),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(R.m), borderSide: Stroke.border),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(R.m), borderSide: Stroke.border),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(R.m),
        borderSide: const BorderSide(color: C.ink, width: 3),
      ),
      counterStyle: T.caption,
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: C.ink,
        textStyle: T.button.copyWith(fontSize: 16),
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.button)),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: C.ink)),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: C.ink, linearTrackColor: C.sunken),
    dividerTheme: const DividerThemeData(color: C.separator, thickness: 1, space: 1),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: SharedAxisPageTransitionsBuilder(),
        TargetPlatform.iOS: SharedAxisPageTransitionsBuilder(),
        TargetPlatform.windows: SharedAxisPageTransitionsBuilder(),
        TargetPlatform.linux: SharedAxisPageTransitionsBuilder(),
        TargetPlatform.macOS: SharedAxisPageTransitionsBuilder(),
      },
    ),
  );
}

/// Horizontal shared-axis transition: the new page fades in while moving a
/// short distance from the right; the old page drifts left and dims.
class SharedAxisPageTransitionsBuilder extends PageTransitionsBuilder {
  const SharedAxisPageTransitionsBuilder();

  @override
  Duration get transitionDuration => Motion.medium;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final enter = CurvedAnimation(parent: animation, curve: Motion.decelerate, reverseCurve: Curves.easeInCubic);
    final exit = CurvedAnimation(parent: secondaryAnimation, curve: Motion.standard);
    return SlideTransition(
      position: Tween(begin: Offset.zero, end: const Offset(-0.04, 0)).animate(exit),
      child: FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0.92).animate(exit),
        child: SlideTransition(
          position: Tween(begin: const Offset(0.08, 0), end: Offset.zero).animate(enter),
          child: FadeTransition(opacity: enter, child: ColoredBox(color: C.ground, child: child)),
        ),
      ),
    );
  }
}
