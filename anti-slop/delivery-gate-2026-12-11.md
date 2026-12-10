# Delivery Gate: Scam Hunter V2 Part 02, TILIK idle (2026-12-11)

antislop mode: during (global preference).

Design Read: a resting state for the mascot in an educational game for Malaysian phone users,
in the existing comic-poster language, dial ENERGY 2 / RHYTHM 2 / MOTION 1 (quiet, ambient).

Direction source: the owner's Part 02 brief, the supplied artwork and its README, and
`lib/ui/tokens.dart`.

Evidence: Android emulator (Pixel 8 image) only, never a physical device. `dart format` clean,
`flutter analyze` clean, 313 tests pass (290 before Part 02, 23 new in `test/tilik_idle_test.dart`).

Scope: only what Part 02 added or changed. Part 01 is covered by the 2026-12-09 gate.

## Found and fixed during the work

- The app's tab shell keeps hidden tabs alive with their clocks running, so three idle loops
  (Home, Cases, Learn) would have ticked at once. Hidden tabs now pause. A test fails without
  the fix.
- Home's small TILIK, hidden while a level-up plays, kept its loop running underneath. It now
  pauses too. A test fails without the fix.
- A looping TILIK never lets a screen "settle", so 11 existing tests timed out. The 5 test
  files that wait for screens to settle now switch the loop off through a test-only flag
  (TILIK then shows his still picture); the new tests run the loop for real.
- One existing test expected the reaction pose to persist; TILIK now returns to idle, so it
  was updated to expect the idle TILIK.

## Hard Gate (rules touched by this change)

- R-02 PASS: no em dash in the new source, tests or docs.
- R-03 PASS: 1080x2400, and 720x1280 at density 320 with font scale 1.3 and the app's large
  text, on Home, Cases, Learn and the investigation. No overflow in the logs.
- R-17, R-18, R-36, R-38 PASS: no numbers, testimonials, claims or placeholder content added.
- R-23 PASS with note: the artwork is the owner's. It has no licence file, and no similarity
  check was done.
- R-25 PASS: no new colours; TILIK sits on the existing sky card, white and newsprint.
- R-26, R-32 PASS: no new controls; TILIK takes no touches and covers no control.
- R-27 PASS: image failure falls back to the drawn TILIK at the same size (tested with a
  failing asset bundle).
- R-33 PASS with disclosure: edits were applied with one-off replace scripts kept outside the
  repository, then formatted, analysed and tested.
- R-35 PASS: on the emulator, opened all four tabs, started a case, found a clue, watched
  TILIK react and return to idle, and claimed a level-up reward on Home. No Dart exception or
  overflow in the logs.
- R-39 PASS: TILIK is one image to screen readers ("TILIK berdiri dengan tenang"). Reduced
  motion (app setting, checked on the emulator, and system setting, tested) shows the still
  picture and loads no other frame.

## Purpose and quality

- R-19 PASS: the loop is the supplied one (8 frames, 180 ms, about 1.4% scale change, feet
  anchored). No bounce, no random movement, no added scaling; one fixed size per place.
- C-1, C-3 PASS: each placement maps to an item in the brief (A to D); Profile (E, optional)
  was left out on purpose: its header is the player's own avatar.
- C-4 PASS: long Malay text, large text, small screen, reduced motion, missing asset, hidden tab.
- R-20 PASS: uses the project's mascot and speech bubble.

Result: PASS, with the notes above. Not verified: a physical device, TalkBack by ear, and the
loop's timing measured on video (the emulator showed all 5 pictures cycling in screenshots;
the 180 ms timing is checked by widget tests).
