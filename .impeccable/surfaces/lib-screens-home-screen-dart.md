---
version: 1
slug: "lib-screens-home-screen-dart"
primary_target: "lib/screens/home_screen.dart"
related_targets: ["lib/screens/investigation_screen.dart","lib/screens/result_screen.dart","lib/screens/case_list_screen.dart","lib/screens/profile_screen.dart"]
---

# Scam Hunter app shell and case flow

Scope: every app screen (splash, language, nickname, home, cases, briefing, investigation, result, profile with settings, about). Mode: Operate. Platform: Android, comic-poster visual language pinned by the user (direction C, 2026-11-18); Android navigation and Back behaviour preserved.

Audience and job: Malaysian smartphone users (teens to adults) solving short scam-spotting cases offline, Bahasa Melayu by default.

Scene: daytime phone use on commutes, campus and office breaks, often in bright light, which is why the ground is light.

## Direction contract

THESIS: Scam Hunter is a comic-poster case file the player marks up and stamps, not a game dashboard. It refuses the category default of stat tiles, badge walls, neon, gradients and a soft card around every section.

OWN-WORLD: white ground #FFFFFF with newsprint #F4F1E8 for sunken areas, ink #141414 for text and 2px outlines, flat yellow #FFD43B for the featured panel and primary action, sky #BFE4FF for secondary panels, red #E0392B and green #1E9B57 used only for the SCAM!/SAH! stamps, with darker #B42318 and #13703D for text and evidence pins. Hard 3px offset shadow only on what you press and the one featured panel. Archivo (wide, heavy) for headings, numerals and stamps; Inter for reading. Dials ENERGY 3 / RHYTHM 2 / MOTION 2.

STORY: the player sees the one case that matters next, opens it, reads realistic evidence, marks what is off, gives a verdict and an action, sees the stamp land, and leaves with a numbered list of what they found and one safety habit.

FIRST VIEWPORT (home): time-of-day greeting with nickname as the large title; level, title and an inked XP bar beneath; the next case as a yellow inked cover (category glyph, "01 / 06" numeral, SCAM? stamp, title, one-line summary, difficulty, ink Start button with arrow); daily challenge in a sky panel with segmented progress; three compact stats split by ink dividers; bottom navigation bar with a yellow inked indicator.

FORM: seed: none (pinned). The user picked direction C from three sketches, described as "Poster komik: garisan hitam tebal, warna flat, cop SCAM!/SAH", and wrote "3, tapi please apply anti aislop". Earlier asks still hold: "clear, jelas dan gempak and seronok untuk dimainkan"; realistic but fictional chat, email and web evidence.

SIGNATURE: the rubber stamp plus numbered evidence pins. A found phrase takes a tint and an inked numbered pin; the finding tray slides up; on the result the SCAM! or SAH! stamp slams down beside the score and the same pin numbers return. Speech bubbles are inked with tails. Motion grammar: shared-axis push, 180 to 420 ms decelerate, one-shot only; reduce motion makes every transition and the stamp instant.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance

## Unresolved

- Dark theme not in scope (ink on paper is the chosen world).
- DESIGN.md and .impeccable/design.json still describe the earlier navy and paper theme; update pending the owner's choice of refresh, overwrite or merge.
- System font scale 1.3 not re-captured on device for the comic theme.
