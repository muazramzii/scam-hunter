# Delivery Gate: Scam Hunter V2 Part 03, TILIK greeting (2026-12-23)

antislop mode: during (global preference).

Design Read: a short welcome from the mascot on the home screen of an educational game for
Malaysian phone users, in the existing comic-poster language, dial ENERGY 3 / RHYTHM 2 /
MOTION 2 (one short moment, then quiet).

Direction source: the owner's Part 03 brief, the supplied artwork and its README, and
`lib/ui/tokens.dart`.

Evidence: Android emulator (Pixel 8 image) only, never a physical device. `dart format` clean,
`flutter analyze` clean, 348 tests pass (313 before Part 03, 35 new in
`test/home_greeting_test.dart`).

Scope: only what Part 03 added or changed. Parts 01 and 02 are covered by the 2026-12-09 and
2026-12-11 gates.

## Found and fixed during the work

- The supplied frames place TILIK up to 28 px apart, so he slid sideways while waving. Each
  frame now has its own crop that keeps his feet in place.
- One straight pass of the four pictures raises the hand once, which does not read as a wave.
  The two raised-hand pictures repeat, giving three waves.
- On a slow start (first emulator recording, debug build) the wave was over before its pictures
  were ready. They are now loaded during the splash screen; the release build then showed every
  picture from the first frame. A test covers this.
- Home would have shown two resting TILIKs (greeting and daily card). The daily card now shows
  him only when the reward is ready or claimed.
- Lines of different length would have moved the page. The bubble reserves room for the
  longest one.
- Seven existing tests expected the old Home layout and were updated: the daily card is further
  down, and the resting TILIK is under the greeting.

## Hard Gate (rules touched by this change)

- R-02 PASS: no em dash in the new source, tests or docs.
- R-03 PASS: emulator at 1080x2400, and at 720x1280 density 320 both with normal text and with
  font scale 1.3 plus the app's large text. No overflow in the logs. Widget tests cover more
  sizes in both languages.
- R-17, R-18, R-36, R-38 PASS: no numbers, testimonials, claims or placeholder content added.
- R-23 PASS with note: the artwork is the owner's. It has no licence file, and no similarity
  check was done.
- R-25 PASS: no new colours; the existing speech bubble and page background are used.
- R-26, R-32 PASS: no new controls; TILIK takes no touches and covers no control.
- R-27 PASS: image failure falls back to the drawn TILIK at the same size (tested).
- R-33 PASS with disclosure: edits were applied with one-off replace scripts kept outside the
  repository, then formatted, analysed and tested.
- R-35 PASS: on the emulator, opened Home as a new and as a returning player, changed tabs,
  scrolled away and back, and claimed a level-up reward. The wave played once and never
  repeated. No Dart exception or overflow in the logs.
- R-39 PASS: TILIK is one image to screen readers ("TILIK melambai tanda hai"), and all his
  lines are read together. Reduced motion shows the still picture (emulator and tests). Every
  line stays readable with the voice off (tests).

## Purpose and quality

- R-19 PASS: one motion of 1.9 seconds, at the pack's own 180 ms per picture, with no bounce or
  added scaling, then idle.
- C-1, C-3 PASS: placement, order, dialogue and priority follow the brief.
- C-4 PASS: long Malay text, large text, small screen, reduced motion, missing asset, leaving
  Home during the wave, celebration during the wave.
- R-20 PASS: uses the project's mascot and speech bubble.

Result: PASS, with the notes above. Not verified: a physical device, TalkBack by ear, and the
whistle by ear (which sound plays, and when, is checked by tests). Accepted: the change from the
last greeting picture to idle is a direct cut, and the two drawings differ slightly.
