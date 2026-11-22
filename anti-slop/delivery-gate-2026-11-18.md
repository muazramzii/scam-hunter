# Delivery Gate: comic poster restyle (2026-11-18)

antislop mode: during (global preference).

Design Read: mobile scam-awareness investigation game for Malaysian smartphone users of all ages, in a comic-poster language (ink outlines, flat yellow and sky panels, red and green rubber stamps). Dials: ENERGY 3 / RHYTHM 2 / MOTION 2.

Direction source: the owner chose direction C ("Poster komik": bold black outlines, flat colour, SCAM!/SAH stamps) from three sketches, and asked for antislop to be applied.

Evidence: Pixel 8 emulator, release build, screenshots in `.impeccable/review/comic-*.png`; `flutter analyze` clean; 61 tests pass.

## Block 1: Hard Gate

- R-02 PASS: grep for the em dash character across `lib/` (all Dart and both ARB files) returns 0 matches.
- R-03 PASS: Home cover overflowed by 70px at 392dp in the widget test; fixed with a scale-down FittedBox on the numeral row. All screens checked on Pixel 8 with no overflow. Larger text (x1.18) covered by a widget test at 392dp. System font scale 1.3 was checked on the previous theme, not re-captured for this one.
- R-17 PASS: the only numbers are the player's own score, XP, coins, case counts and red flags found. No invented statistics.
- R-18 PASS: no testimonials exist.
- R-23 PASS with note: no new logo, avatar or person imagery was created. The existing brand mark and launcher icon were recoloured to the chosen palette (same shape: a yellow tile with an ink lens). Recorded here so the owner can veto it.
- R-24 PASS: the bottom navigation has three real tabs (Home, Cases, Profile). "Coming soon" categories are labelled as such and are not tappable.
- R-25 PASS: every text and background pair computed against WCAG. Lowest values: danger text on danger tint 4.94, warning text on white 6.38, pin numbers on dark red or green 6.15 or more. Bright stamp red (4.38) and green (3.57) are used only for 18px+ heavy stamp lettering, which needs 3:1.
- R-26 PASS: click-through below; no dead controls.
- R-27 PASS: empty states (empty case filter, no evidence marked yet, all cases solved), loading (splash while sounds and data load), and error fallback (audio failure is silent; corrupt saved progress resets to an empty record).
- R-28 PASS: no FAQ.
- R-32 PASS after a fix: the segmented control used a bare gesture detector and could not take focus. Replaced with InkWell. Every control is now a Material button, InkWell, Switch or TextField, so all are focusable and activate with Enter or Space. Dialogs close with Back or Escape.
- R-33 PASS: every style change was written directly in source. `tool/generate_sounds.py` only synthesizes audio assets; it does not touch source.
- R-34 PASS: a single light theme by design (see R-21); no toggle is shipped.
- R-35 PASS: release build run on the emulator. Click-through:
  - Language: Bahasa Melayu or English rows -> check moves; "Teruskan" -> nickname screen.
  - Nickname: field accepts text; "Mula bermain" -> Home; "Langkau" -> Home (tested earlier).
  - Home: "Mula siasatan" -> briefing; daily challenge "Tuntut" claims the reward (tested in the earlier theme, same code); tab bar switches Home, Cases and Profile.
  - Briefing: back arrow -> Home; "Mula siasatan" -> investigation.
  - Investigation: tapping the link -> evidence 1 with link anatomy; tapping "KilatPos:" -> wrong-tap note with "−3 markah"; hint bulb -> hint dialog -> hint; close X -> leave dialog; "Buat keputusan" -> decision.
  - Decision: Scam and Sah tiles select; action rows select; "Semak jawapan" enables only when both are chosen -> result.
  - Result: the stamp lands, counters roll; "Kes seterusnya" -> next briefing; "Cuba lagi" -> replays the case; close X -> Home.
  - Cases: All, To solve and Solved filters; locked row -> snackbar with the unlock hint.
  - Profile: edit name dialog, avatar unlock dialog, language page, switches toggle and persist, About -> licences, Reset -> confirm dialog.
  - No crashes or errors in the app's logcat during the run.
- R-36 PASS: no security, compliance or performance claims.
- R-37 PASS: built from the owner-chosen direction C.
- R-38 PASS: case names, numbers and companies are fictional and the app says so (About).
- R-39 PASS: icon-only buttons carry tooltips (hint, close, edit); stamps and meters expose semantic labels; selected states are not colour-only (check marks, outline weight, shadow); reduced motion honoured by every motion helper and the stamp.
- R-40 N/A as written (no web page). Native equivalent: no network images; fonts and sounds are bundled.

## Block 2: Purpose-Gate (technique and written reason)

- R-01 PASS: no gradients. Flat colour only.
- R-04 PASS: Material icons chosen per meaning (truck for parcel, briefcase for job, hook for phishing, lock for locked, lightbulb for hint). No sparkle, robot or orb icons.
- R-06 PASS: Archivo (poster grotesque with a width axis) gives the comic-poster voice for headings, numbers and stamps. Inter stays for reading text because long Malay sentences must stay legible for older players. Uppercase is used only inside stamps, where real rubber stamps are uppercase.
- R-07 PASS: no background pattern.
- R-08 PASS: arrows only on "Mula siasatan" (Home cover) and "Kes seterusnya" (result), where the action moves the player forward into a case.
- R-09 PASS: no capsule badges. The stamp is the identity motif and always carries meaning (the question SCAM?, or the case's truth SCAM! or SAH!).
- R-10 PASS: no glass or blur.
- R-12 PASS: hard offset shadow only on what you press or the screen's one featured panel: primary buttons, the Home case cover, and a chosen verdict tile. Lists, rows and secondary panels sit flat.
- R-13 PASS: no glow.
- R-14 PASS: no feature-card grid. Panels vary by role: yellow for the featured case, sky for secondary info (daily challenge, objective), white outlined for lists.
- R-19 PASS: motion has written purposes (discovery pulse, messages arriving, counters, stamp landing, one attention pulse). Nothing loops. All of it honours reduced motion.
- R-22 PASS: no illustrations.

## Block 3: Liveliness

- Dials declared: ENERGY 3 / RHYTHM 2 / MOTION 2.
- Output matches the dials: bold ink and yellow (energy), Home alternates a yellow panel, a sky panel and plain rows (rhythm), purposeful one-shot motion (motion).
- Focal point per screen: Home = case cover; Cases = the yellow "play next" tile; Investigation = the evidence; Result = the stamp next to the score.
- Whitespace is structural: gutters of 20px, section gaps of 32px above headings and 12px below.
- One deliberate accent: the red stamp at the verdict moment.
- Identity motif: the rubber stamp (SCAM? on the cover, SCAM! or SAH! on the result) plus inked outlines and speech-bubble tails.
- Design Read declared before building (above).

## Block 4: Craftsmanship and Quality Locks

- C-1 PASS: decisions written in this file, in `lib/ui/tokens.dart` and in component comments.
- C-2 PASS: see R-35.
- C-3 PASS: every Home section maps to a game need (next case, daily challenge, progress, cases to retry).
- C-4 PASS: empty, locked, solved and all-solved states; larger text; reduced motion; keyboard focus.
- C-5 PASS: no claims.
- R-05 PASS: no template layout.
- R-11 PASS: radii 6, 10, 12, 14 and 18 by role; only the navigation indicator is a pill.
- R-15 PASS: CTAs name their action ("Mula siasatan", "Semak jawapan", "Kes seterusnya", "Tuntut 20 syiling dan 30 XP").
- R-16 PASS: no buzzwords.
- R-20 PASS: swapping the name would still leave the stamp, inked speech bubbles and case-file tiles.
- R-21 PASS: light by reason (daylight use; ink on paper is the chosen world), not by default.
- R-29 PASS: two core colours (yellow, sky) plus meaning-only red and green.
- R-30 PASS: not a clone of any product.
- R-31 PASS: reasons recorded above.

Result: all blocks PASS. One R-23 note for the owner: the brand mark and launcher icon were recoloured, not redesigned.
