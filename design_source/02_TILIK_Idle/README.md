# Part 02 — TILIK Idle

Includes an 8-frame transparent GIF (`tilik_idle.gif`, 180 ms/frame), static fallback (`tilik_idle_static.png`), individual PNG frames, and a contact-sheet preview.

Motion is a subtle breathing/settling loop created from one approved static mascot illustration using tiny scale and vertical-offset changes. It does not include independently rigged eye blinking or limb movement. For final production, a Rive rig can replace or augment this sprite animation.

## Flutter
Add `assets/mascot/02_TILIK_Idle/` to `pubspec.yaml`. Use `tilik_idle.gif` normally and `tilik_idle_static.png` when reduced motion is enabled. Provide a semantic label on the parent widget; do not convey essential information through animation alone.
