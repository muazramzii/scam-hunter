import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import 'motion.dart';
import 'tokens.dart';

/// Scam or genuine? Neither is selected until the player chooses.
///
/// The chosen side is shown three ways: a thick outline, a check mark, and a
/// tinted fill, so the state never depends on colour. Each side is a real
/// button for screen readers, announced as selected or not selected, and both
/// can be reached and activated from a keyboard.
class VerdictChoice extends StatelessWidget {
  const VerdictChoice({super.key, required this.value, required this.onChanged, this.enabled = true});

  /// true = scam, false = genuine, null = not chosen yet.
  final bool? value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Row(
      children: [
        Expanded(
          child: _Side(
            title: s.verdictScam,
            subtitle: s.verdictScamSub,
            icon: Icons.gpp_bad_outlined,
            iconColor: C.danger,
            selectedFill: C.dangerMark,
            selected: value == true,
            enabled: enabled,
            onTap: () => onChanged(true),
          ),
        ),
        const SizedBox(width: Sp.m),
        Expanded(
          child: _Side(
            title: s.verdictLegit,
            subtitle: s.verdictLegitSub,
            icon: Icons.verified_user_outlined,
            iconColor: C.success,
            selectedFill: C.successMark,
            selected: value == false,
            enabled: enabled,
            onTap: () => onChanged(false),
          ),
        ),
      ],
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.selectedFill,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color selectedFill;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reduce = reducedMotion(context);
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: reduce ? Duration.zero : Motion.fast,
        decoration: BoxDecoration(
          color: selected ? selectedFill : C.surface,
          borderRadius: BorderRadius.circular(R.button),
          border: Border.all(color: C.ink, width: selected ? Stroke.heavy : Stroke.line),
          boxShadow: selected ? const [BoxShadow(color: C.ink, offset: Stroke.shadow)] : const [],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(R.button),
            onTap: enabled ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.all(Sp.l),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: iconColor, size: 26),
                      const Spacer(),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected ? C.ink : C.surface,
                          border: Border.all(color: C.ink, width: Stroke.line),
                        ),
                        child: selected ? const Icon(Icons.check_rounded, size: 16, color: C.accent) : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: Sp.m),
                  Text(title, style: T.title2),
                  const SizedBox(height: 2),
                  Text(subtitle, style: T.footnote),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
