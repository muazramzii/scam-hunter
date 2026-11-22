import 'package:flutter/material.dart';

import '../l10n/lang.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/tokens.dart';
import 'name_screen.dart';

/// First-run language choice.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(top: Sp.xxxl),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: Sp.gutter),
              child: Align(alignment: Alignment.centerLeft, child: BrandMark(size: 52)),
            ),
            const SizedBox(height: Sp.xl),
            // Shown in both languages: the player hasn't chosen one yet.
            const LargeTitle('Pilih bahasa', subtitle: 'Choose your language'),
            const SizedBox(height: Sp.s),
            const LanguageOptions(),
            Padding(
              padding: const EdgeInsets.fromLTRB(Sp.gutter + 4, Sp.m, Sp.gutter + 4, 0),
              child: Text(s.languageHint, style: T.footnote),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomActions(
        children: [
          PrimaryButton(
            label: s.continueLabel,
            onPressed: () {
              final app = context.appRead;
              if (!app.hasChosenLanguage) app.setLang(app.lang);
              Navigator.of(context).pushReplacement(appRoute(context, const NameScreen()));
            },
          ),
        ],
      ),
    );
  }
}

/// The two languages as an inset grouped list. Each option is described in
/// its own language. Reused on the language page reached from Profile.
class LanguageOptions extends StatelessWidget {
  const LanguageOptions({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final current = app.hasChosenLanguage ? app.lang : Lang.ms;
    return GroupedSection(
      children: [
        for (final l in Lang.values)
          Semantics(
            selected: l == current,
            inMutuallyExclusiveGroup: true,
            child: GroupedRow(
              title: l.nativeName,
              subtitle: l.nativeDescription,
              trailing: AnimatedOpacity(
                opacity: l == current ? 1 : 0,
                duration: Motion.fast,
                child: Container(
                  decoration: BoxDecoration(
                    color: C.accent,
                    shape: BoxShape.circle,
                    border: Border.all(color: C.ink, width: Stroke.line),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: const Icon(Icons.check_rounded, color: C.ink, size: 20),
                ),
              ),
              onTap: () {
                Fx.tap(context);
                app.setLang(l);
              },
            ),
          ),
      ],
    );
  }
}
