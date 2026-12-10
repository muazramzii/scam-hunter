# Scam Hunter V2: release notes

V2 keeps everything in V1 (10 cases, 3 chapters, scoring, levels, daily challenge,
achievements, avatars, bilingual BM/EN, fully offline) and saved progress carries over
unchanged. Version in `pubspec.yaml` is still `1.0.0+1`; bump it before publishing.

## New

**TILIK, a Malayan tapir detective**
- 12 vector poses; reacts to what you do (first clue, red flag, good sign, wrong tap,
  hint, all evidence found, verdict, action, level up, chapter complete).
- "TILIK says" row below the evidence (collapsible, off-switch in Settings, collapsed by
  default on short phones). Appears on the result screen, Home, Cases (finished chapters),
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
- A quiet breathing loop (the supplied idle pictures) wherever TILIK waits: Home's daily
  challenge card while the mission is under way, beside the Cases title, at the top of Learn,
  and in the investigation's "TILIK says" row.
- In an investigation TILIK rests in idle, shows his reaction pose for about 2.6 seconds when
  something happens, then settles back. What he said stays in the bubble.
- Celebrations come first: on Home the idle TILIK steps aside (and pauses) while a level-up
  plays; the result screen is unchanged.
- Reduced motion shows the still picture. TILIK only moves on the tab you are looking at.
- Profile has no TILIK: it is about the player, and its header is their own avatar.

**Audio**
- Eight new sound effects, an investigation music loop and a result sting.
- Separate switches for effects, TILIK's voice and music; master volume; preview buttons.
- Music stops the moment the app leaves the screen and resumes with it.

## Changed
- Levels now run 1 to 10 with new titles; existing XP may map to a higher
  level. Cases are grouped into chapters.
- Hidden tabs now pause their animations (they kept running out of sight before).
- Learn's introduction shows TILIK at rest instead of the drawn "happy" pose.
- The save format is versioned (`schema` = 2) and reads defensively: damaged values fall
  back to defaults instead of stopping the app.

## Fixed
- A perfect score of 100 overflowed the result screen's score row on narrow phones.
- Audio engine failed to start in debug builds (an iOS-only option was rejected by the
  audio package); effects and music now start reliably, and sound pools load in parallel.
- Mastery no longer shows 0% verdict accuracy for cases played before V2.

## Known limitations
- No spoken voice lines (whistles plus captions only); see `V2_ASSET_INVENTORY.md`.
- Quick Scan and Detective Challenge reuse cases you have already solved, so they are
  revision, not new content. The challenge needs two solved cases including a genuine one.
- On a very short phone with large text, the investigation tray leaves only a few lines of
  evidence visible (the evidence scrolls, and TILIK's row can be collapsed).
- Release build is signed with the debug key. Replace it before Play Store upload.
- Not verified on a physical device, only on an Android emulator (Pixel 8 image).
- Mascot similarity/trademark review and a "TILIK" name check have not been done.
- The celebration and idle artwork have no licence file, and their painted style differs from
  the drawn TILIK. In an investigation the two styles alternate (painted at rest, drawn for a
  reaction) until reaction animations are supplied.
