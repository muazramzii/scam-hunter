import 'package:flutter/material.dart';

import '../audio/sound.dart';
import '../data/cases.dart';
import '../logic/progression.dart';
import '../mascot/mascot_reactions.dart';
import '../state/app_scope.dart';
import '../ui/components.dart';
import '../ui/tokens.dart';
import 'about_screen.dart';
import 'language_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final app = context.appRead;
    final s = context.s;
    final ctrl = TextEditingController(text: app.name);
    final result = await showDialog<String>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: C.surface,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.l)),
            title: Text(s.editName, style: T.title2),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: ctrl,
                  autofocus: true,
                  maxLength: 16,
                  style: T.body,
                  decoration: InputDecoration(hintText: s.nameLabel, fillColor: C.ground),
                  onSubmitted: (v) => Navigator.pop(ctx, v),
                ),
                Text(s.nameHint, style: T.footnote),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
              TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: Text(s.save)),
            ],
          ),
    );
    ctrl.dispose();
    if (result != null) app.setName(result);
  }

  Future<void> _pickAvatar(BuildContext context, AvatarItem a) async {
    final app = context.appRead;
    final s = context.s;
    if (!app.ownsAvatar(a)) {
      if (app.coins < a.cost) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(s.avatarTooExpensive(a.cost, app.coins))));
        return;
      }
      final ok = await showAppDialog<bool>(
        context: context,
        title: s.avatarSection,
        body: s.avatarUnlockBody(a.cost, app.coins),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(s.unlock)),
        ],
      );
      if (ok != true) return;
    }
    if (context.mounted) Fx.reward(context);
    app.selectAvatar(a);
  }

  Future<void> _confirmReset(BuildContext context) async {
    final s = context.s;
    final ok = await showAppDialog<bool>(
      context: context,
      title: s.resetConfirmTitle,
      body: s.resetConfirmBody,
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: C.danger),
          onPressed: () => Navigator.pop(context, true),
          child: Text(s.reset),
        ),
      ],
    );
    if (ok == true && context.mounted) context.appRead.resetProgress();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final lang = app.lang;
    final name = app.name.isEmpty ? s.defaultName : app.name;
    final level = app.level;

    Widget switchRow(String title, bool value, ValueChanged<bool> onChanged, {String? subtitle}) => GroupedRow(
      title: title,
      subtitle: subtitle,
      trailing: Switch(value: value, onChanged: onChanged),
      onTap: () => onChanged(!value),
    );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(top: Sp.xl, bottom: Sp.xxxl),
        children: [
          LargeTitle(s.profileTitle),

          // Identity and level
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
            child: Column(
              children: [
                Row(
                  children: [
                    AvatarCircle(icon: app.avatar.icon, size: 60),
                    const SizedBox(width: Sp.l),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: T.title2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 2),
                          Text(s.levelLine(level, levelTitle(level).of(lang)), style: T.footnote),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: s.editName,
                      icon: const Icon(Icons.edit_outlined, color: C.ink),
                      onPressed: () => _editName(context),
                    ),
                  ],
                ),
                const SizedBox(height: Sp.l),
                ProgressLine(value: levelProgress(app.xp)),
                const SizedBox(height: Sp.s),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    s.xpProgress(app.xp, xpForLevel(level + 1)),
                    style: T.footnote.copyWith(fontFeatures: T.tabular),
                  ),
                ),
              ],
            ),
          ),

          GroupedSection(
            header: s.progressSection,
            children: [
              GroupedRow(title: s.rowCasesSolved, trailing: RowValue('${app.casesCompleted}/${allCases.length}')),
              GroupedRow(title: s.rowEvidence, trailing: RowValue('${app.totalRedFlags}')),
              GroupedRow(title: s.rowTotalXp, trailing: RowValue('${app.xp}')),
              GroupedRow(title: s.rowCoins, trailing: RowValue('${app.coins}')),
            ],
          ),

          SectionHeading(s.avatarSection),
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Sp.gutter),
              itemCount: avatars.length,
              separatorBuilder: (_, __) => const SizedBox(width: Sp.l),
              itemBuilder: (context, i) {
                final a = avatars[i];
                final owned = app.ownsAvatar(a);
                final selected = app.avatar.id == a.id;
                return Semantics(
                  button: true,
                  selected: selected,
                  label: selected ? s.selected : (owned ? null : s.avatarCost(a.cost)),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(R.m),
                    onTap: () => _pickAvatar(context, a),
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: Motion.fast,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected ? C.accent : Colors.transparent,
                            border: Border.all(color: selected ? C.ink : Colors.transparent, width: Stroke.line),
                          ),
                          child: AvatarCircle(icon: a.icon, size: 58, locked: !owned),
                        ),
                        const SizedBox(height: 6),
                        if (selected)
                          Text(s.selected, style: T.caption.copyWith(color: C.ink, fontWeight: FontWeight.w800))
                        else if (!owned)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CoinMark(size: 12),
                              const SizedBox(width: 3),
                              Text('${a.cost}', style: T.caption.copyWith(fontFeatures: T.tabular)),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          GroupedSection(
            header: s.achievementsSection,
            dividerIndent: Sp.l + 28 + Sp.m,
            children: [
              for (final a in Achievement.values)
                GroupedRow(
                  leading: Icon(a.icon, color: app.achievements.contains(a) ? C.ink : C.inkTertiary, size: 22),
                  title: a.title.of(lang),
                  titleColor: app.achievements.contains(a) ? C.ink : C.inkSecondary,
                  subtitle: a.description.of(lang),
                  trailing:
                      app.achievements.contains(a)
                          ? const Icon(Icons.check_circle_rounded, color: C.success, size: 22)
                          : const Icon(Icons.lock_outline_rounded, color: C.inkTertiary, size: 20),
                ),
            ],
          ),

          GroupedSection(
            header: s.caseRecordSection,
            children: [
              for (final c in allCases)
                GroupedRow(
                  title: c.title.of(lang),
                  trailing: RowValue(app.progressFor(c).completed ? '${app.progressFor(c).bestScore}' : '–'),
                ),
            ],
          ),

          GroupedSection(
            header: s.settingsSection,
            children: [
              GroupedRow(
                title: s.language,
                trailing: RowValue(lang.nativeName),
                showChevron: true,
                onTap: () => Navigator.of(context).push(appRoute(context, const LanguagePage())),
              ),
              switchRow(s.vibration, app.vibration, app.setVibration),
              switchRow(s.companion, app.companion, app.setCompanion, subtitle: s.companionSub),
              switchRow(s.storyIntros, app.storyIntros, app.setStoryIntros, subtitle: s.storyIntrosSub),
            ],
          ),

          // Effects, TILIK's voice and music are separate; none depends on
          // the reduced-motion setting.
          GroupedSection(
            header: s.audioSection,
            children: [
              switchRow(s.sound, app.sound, app.setSound),
              switchRow(s.voice, app.voice, app.setVoice, subtitle: s.voiceSub),
              switchRow(s.music, app.music, app.setMusic, subtitle: s.musicSub),
              _VolumeRow(),
              _PreviewRow(),
            ],
          ),

          GroupedSection(
            header: s.accessibilitySection,
            children: [
              switchRow(s.largerText, app.largeText, app.setLargeText, subtitle: s.largerTextSub),
              switchRow(s.reduceMotion, app.reduceMotion, app.setReduceMotion, subtitle: s.reduceMotionSub),
            ],
          ),

          GroupedSection(
            header: s.aboutSection,
            children: [
              GroupedRow(
                title: s.aboutApp,
                onTap: () => Navigator.of(context).push(appRoute(context, const AboutScreen())),
              ),
              GroupedRow(
                title: s.resetProgress,
                titleColor: C.danger,
                onTap: () => _confirmReset(context),
                showChevron: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Language picker reached from Profile.
class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.s.language)),
      body: ListView(
        padding: const EdgeInsets.only(top: Sp.s),
        children: [
          const LanguageOptions(),
          Padding(
            padding: const EdgeInsets.fromLTRB(Sp.gutter + 4, Sp.m, Sp.gutter + 4, 0),
            child: Text(context.s.languageHint, style: T.footnote),
          ),
        ],
      ),
    );
  }
}

/// Master volume for effects, TILIK's voice and music.
class _VolumeRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    final percent = (app.volume * 100).round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.l, 10, Sp.l, 6),
      child: Row(
        children: [
          Expanded(child: Text(s.volume, style: T.body.copyWith(height: 1.3))),
          SizedBox(
            width: 170,
            child: Semantics(
              label: s.volume,
              value: s.volumePercent(percent),
              child: Slider(
                value: app.volume,
                divisions: 10,
                onChanged: app.setVolume,
                onChangeEnd: (_) => Sound.instance.play(Sfx.tap),
              ),
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              s.volumePercent(percent),
              textAlign: TextAlign.end,
              style: T.footnote.copyWith(color: C.ink, fontFeatures: T.tabular),
            ),
          ),
        ],
      ),
    );
  }
}

/// Buttons that play one sample of each kind of sound, so a player can judge
/// the volume. A sample only plays when its own switch is on.
class _PreviewRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final app = context.app;
    final s = context.s;
    Widget button(String label, bool enabled, VoidCallback onPressed) =>
        Expanded(child: SecondaryButton(label: label, onPressed: enabled ? onPressed : null));
    return Padding(
      padding: const EdgeInsets.fromLTRB(Sp.l, Sp.s, Sp.l, Sp.l),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.previewLabel, style: T.footnote),
          const SizedBox(height: Sp.s),
          Row(
            children: [
              button(s.previewEffect, app.sound, () => Sound.instance.play(Sfx.found)),
              const SizedBox(width: Sp.s),
              button(s.previewVoice, app.voice, () {
                Sound.instance.speak(TilikVoice.letsInvestigate, app.lang);
                // Every spoken line has a caption, the preview included.
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(content: Text('${s.tilikName}: ${TilikVoice.letsInvestigate.caption.of(app.lang)}')),
                  );
              }),
              const SizedBox(width: Sp.s),
              button(s.previewMusic, app.music, () => Sound.instance.sting()),
            ],
          ),
        ],
      ),
    );
  }
}
