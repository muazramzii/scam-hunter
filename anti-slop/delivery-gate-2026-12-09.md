# Delivery Gate: Scam Hunter V2 Part 01, TILIK celebration (2026-12-09)

antislop mode: during (global preference).

Design Read: reading this as a reward moment inside an educational game for Malaysian phone
users, in the existing comic-poster language, dial ENERGY 3 / RHYTHM 2 / MOTION 2.

Direction source: the owner's Part 01 brief, the supplied artwork and `lib/ui/tokens.dart`.

Evidence: Android emulator (Pixel 8 image) only, never a physical device. `dart format` clean,
`flutter analyze` clean, 290 tests pass.

Scope: only what Part 01 added or changed. Earlier screens are covered by the 2026-11-23 gate.

## Found and fixed during verification

- A first version floated TILIK over the screen. It hid the score breakdown and Home's daily
  card, and repeated TILIK's sentence. Replaced by a place inside each layout.
- With the system's "remove animations" setting, the still picture would have flashed past
  (Flutter shortens animation controllers). Fixed and tested.
- A zero-duration size animation threw on Home under reduced motion. Fixed and tested.
- Small screen with large text: the result cheer played below the fold. It now waits until seen.
- Home's "reward claimed" row overflowed in tests. The text can now wrap.
- Home's bubble appeared before TILIK on first play. Frames are now preloaded.

## Hard Gate (rules touched by this change)

- R-02 PASS: no em dash in the new source, docs or captions.
- R-03 PASS: 1080x2400, and 720x1280 at density 320 with the app's large text, on both screens.
- R-17, R-18, R-36, R-38 PASS: no numbers, testimonials, claims or placeholder content added.
- R-23 PASS with note: the artwork is the owner's. It has no licence file, and no similarity
  check was done.
- R-25 PASS: captions use the existing ink-on-white speech bubble; no new colours.
- R-26, R-32 PASS: no new controls. The celebration takes no touches and covers no control.
- R-27 PASS: image failure falls back to the drawn TILIK (tested with a failing asset bundle).
- R-33 PASS with disclosure: edits were applied with one-off replace scripts kept outside the
  repository, then formatted, analysed and tested.
- R-35 PASS: on the emulator, solved a case to the result screen, claimed the daily reward,
  scrolled, and went back to Home. No Dart exception or overflow in the logs.
- R-39 PASS: every celebration has a text caption beside it; Home's is a live region. Reduced
  motion (app setting and system setting) shows one still picture.

## Purpose and quality

- R-19 PASS: motion is one-shot (4 frames, or 6 for big moments), no loop, no bounce; the only
  transforms are a 10 px rise and fade on Home. Reason: mark a reward once, then get out of the way.
- C-1, C-3 PASS: each trigger maps to an item in the brief; reasons are in code comments.
- C-4 PASS: long Malay captions, large text, reduced motion, missing asset.
- R-20 PASS: uses the project's mascot and speech bubble.

Result: PASS, with the notes above. Not verified: a physical device, sound by ear (no sound was
added; checked in code), TalkBack by ear, and the frame-to-frame timing on video (screenshots
and widget tests only).
