# Scam Hunter V2: release notes

V2 keeps everything in V1 (10 cases, 3 chapters, scoring, levels, daily challenge,
achievements, avatars, bilingual BM/EN, fully offline) and saved progress carries over
unchanged. Version in `pubspec.yaml` is still `1.0.0+1`; bump it before publishing.

## New

**TILIK, a Malayan tapir detective**
- 12 vector poses; reacts to what you do (first clue, red flag, good sign, wrong tap,
  hint, all evidence found, verdict, action, level up, chapter complete).
- "TILIK says" row below the evidence (collapsible, off-switch in Settings; on short phones
  he shrinks to a portrait once there is an explanation to read). Appears on the result screen, Home, Cases (finished chapters),
  Learn, and in the Detective Challenge.

**Comic story introductions**: three short panels before each case, skippable, shown once
per case, replayable from the briefing, switch-off in Settings. Stories never reveal
whether the case is a scam.

**Learn tab** (new fourth tab)
- *Evidence Journal*: every finished case with your verdict, action, found and missed
  clues, hints, wrong taps, explanation and safety lessons.
- *Knowledge Mastery*: your scores by type of scam, with the arithmetic explained.
- *Scam Anatomy*: eight manipulation tactics with examples from the cases.
- *Survival Kit*: eight offline guides and a "caught by a scam?" panel (NSRC 997), with
  the date the information was last checked.
- *Quick Scan*: three revision rounds from cases you have solved.
- *Detective Challenge*: five cases, score and streak saved on the phone, no XP or coins.

**Result screen**: a "Tactics in this case" section built from each case's own clues.

**TILIK celebrates** (Part 01)
- Result screen: TILIK cheers once, beside the speech bubble, after a correct case, a high
  score (90+, longer), a new achievement, a level up, a finished chapter or a completed
  daily challenge. A right verdict with an unsafe action is not cheered.
- Several rewards at once: the biggest plays (chapter, level, achievement, daily, score),
  followed by a second only if both are progress milestones.
- Home: a level reached by claiming the daily reward plays inside the daily challenge card.
- Each event plays once per app session. Reduced motion shows one still picture. No new
  sounds or vibration: the existing result and claim feedback is unchanged.

**TILIK at rest** (Part 02)
- A quiet breathing loop (the supplied idle pictures) wherever TILIK waits: under the greeting
  on Home, beside the Cases title, at the top of Learn, and in the investigation's
  "TILIK says" row.
- In an investigation TILIK rests in idle, shows his reaction pose for about 2.6 seconds when
  something happens, then settles back. What he said stays in the bubble.
- Celebrations come first: on Home the idle TILIK stands still while a level-up plays; the
  result screen is unchanged.
- Reduced motion shows the still picture. TILIK only moves on the tab you are looking at.
- Profile has no TILIK: it is about the player, and its header is their own avatar.

**TILIK says hello** (Part 03)
- Home: TILIK stands under the player's greeting with a speech bubble. The first time Home opens
  in a session he waves three times (1.9 seconds), then rests in his idle loop.
- A new player reads three short lines ("Hai, Penyiasat!", "Selamat datang ke Scam Hunter!",
  "Jom siasat kes hari ini!"). A returning player gets one question and the last line. The last
  line stays on screen.
- The hello plays once per session. Rebuilding, scrolling or changing tabs does not repeat it.
  Leaving Home, or a celebration, ends it at once.
- TILIK's voice switch controls the one whistle at the end (an existing sound). The lines are
  always shown, with or without the voice.
- Reduced motion shows the still greeting picture; the lines still change, without a transition.
- The daily challenge card no longer has a second resting TILIK. It still shows him when the
  reward is ready or claimed.

**TILIK thinks** (Part 04)
- Investigation: when a case opens, and each time a new piece of evidence is opened (SMS, chat,
  phone call, email, website or app), TILIK raises his magnifier and thinks it over once
  (1.3 seconds), then rests. Going back to evidence already seen, tapping parts of it, or
  returning from the decision page does not repeat it.
- He says one short line that depends only on the kind of evidence, never on whether it is
  genuine. After the first one he invites the player to start tapping, with his existing whistle.
- Priority: finding a clue, a wrong tap or a hint takes over at once. Thinking never cuts one of
  those short; it waits for it to finish.
- TILIK is now a whole figure, 72 to 104 px high depending on the screen (he was a 56 px
  portrait, 32 px on short phones).
- Briefing: TILIK himself puts the objective to the player and thinks it over once. With the
  companion switched off, the objective is shown in its panel as before.
- One new soft chime as the magnifier comes up. It follows the sound effects switch and the
  master volume.
- Reduced motion shows the still thinking picture; the line and its screen-reader text stay.

**Audio**
- Nine new sound effects, an investigation music loop and a result sting.
- Separate switches for effects, TILIK's voice and music; master volume; preview buttons.
- Music stops the moment the app leaves the screen and resumes with it.

## Changed
- Levels now run 1 to 10 with new titles; existing XP may map to a higher
  level. Cases are grouped into chapters.
- Hidden tabs now pause their animations (they kept running out of sight before).
- Learn's introduction shows TILIK at rest instead of the drawn "happy" pose.
- The save format is versioned (`schema` = 2) and reads defensively: damaged values fall
  back to defaults instead of stopping the app.

- In an investigation the evidence always keeps at least 40% of the space it shares with TILIK,
  the explanation and the buttons. A longer explanation scrolls.

## Fixed
- A perfect score of 100 overflowed the result screen's score row on narrow phones.
- Audio engine failed to start in debug builds (an iOS-only option was rejected by the
  audio package); effects and music now start reliably, and sound pools load in parallel.
- Mastery no longer shows 0% verdict accuracy for cases played before V2.

## Known limitations
- No spoken voice lines (whistles plus captions only); see `V2_ASSET_INVENTORY.md`.
- Quick Scan and Detective Challenge reuse cases you have already solved, so they are
  revision, not new content. The challenge needs two solved cases including a genuine one.
- On a very short phone with large text, only a few lines of evidence are visible while an
  explanation is open (both scroll, and TILIK's row can be collapsed).
- Release build is signed with the debug key. Replace it before Play Store upload.
- Not verified on a physical device, only on an Android emulator (Pixel 8 image).
- Mascot similarity/trademark review and a "TILIK" name check have not been done.
- The celebration, idle, greeting and thinking artwork have no licence file, and their painted
  style differs from the drawn TILIK. The greeting and thinking pictures also differ a little from
  the idle ones (larger head, no boots), which shows for a moment when they end. In an
  investigation the two styles alternate (painted at rest and thinking, drawn for the other
  reactions) until those animations are supplied.
