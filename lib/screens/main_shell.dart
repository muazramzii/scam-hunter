import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../ui/motion.dart';
import '../ui/tokens.dart';
import 'case_list_screen.dart';
import '../learn/learn_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with SingleTickerProviderStateMixin {
  int _tab = 0;
  late final AnimationController _fade = AnimationController(vsync: this, duration: Motion.medium, value: 1);

  void _goTo(int tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    if (MediaQuery.of(context).disableAnimations) return;
    _fade.forward(from: 0);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final curve = CurvedAnimation(parent: _fade, curve: Motion.decelerate);
    return PopScope(
      // Back from another tab returns to Home before leaving the app.
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(0);
      },
      child: Scaffold(
        body: FadeTransition(
          opacity: curve,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.012), end: Offset.zero).animate(curve),
            // Hidden tabs keep their state but not their clocks, so nothing
            // (TILIK's idle loop, counters) keeps ticking out of sight.
            child: IndexedStack(
              index: _tab,
              children: [
                for (final (i, tab)
                    in [
                      HomeScreen(onOpenCases: () => _goTo(1)),
                      const CaseListScreen(),
                      const LearnScreen(),
                      const ProfileScreen(),
                    ].indexed)
                  TickerMode(enabled: i == _tab, child: tab),
              ],
            ),
          ),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(border: Border(top: Stroke.border)),
          child: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) {
              Fx.tap(context);
              _goTo(i);
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const _SelectedIcon(Icons.home_rounded),
                label: s.navHome,
              ),
              NavigationDestination(
                icon: const Icon(Icons.folder_outlined),
                selectedIcon: const _SelectedIcon(Icons.folder_rounded),
                label: s.navCases,
              ),
              NavigationDestination(
                icon: const Icon(Icons.school_outlined),
                selectedIcon: const _SelectedIcon(Icons.school_rounded),
                label: s.navLearn,
              ),
              NavigationDestination(
                icon: const Icon(Icons.person_outline_rounded),
                selectedIcon: const _SelectedIcon(Icons.person_rounded),
                label: s.navProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The filled icon of the active tab settles in with a small scale pop.
class _SelectedIcon extends StatelessWidget {
  const _SelectedIcon(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) => PopIn(from: 0.8, fade: false, child: Icon(icon));
}
