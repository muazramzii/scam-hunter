# Scam Hunter — Animation Assets

This folder contains individually organized animation assets for Scam Hunter V2.

## Current contents

- `01_TILIK_Celebrate/` — TILIK celebration/reward animation (4 frames, transparent GIF).
- `02_TILIK_Idle/` — TILIK idle breathing loop (8 frames of 180 ms, transparent GIF and PNG frames). See the note below.

## Planned next assets

1. TILIK idle / blink
2. TILIK greeting
3. TILIK thinking
4. TILIK finding clue
5. TILIK warning
6. TILIK hint
7. Message arrival
8. Evidence clue highlight and pin
9. Finding tray expand/collapse
10. Verdict stamp and reward effects

Only completed assets should be added to this list. Keep each animation in its own folder with a README describing dimensions, timing, intended trigger and Flutter integration notes.

## Note on 02_TILIK_Idle (added when the pack was integrated)

The pack's `frame_04.png`, `frame_05.png` and `frame_08.png` are byte-identical to
`frame_02.png`, `frame_01.png` and `frame_06.png`, and `frame_01.png` is identical to
`tilik_idle_static.png`, so only the unique files are kept here. The playback order is
01 02 03 04 05 06 07 08, that is: static, 02, 03, 02, static, 06, 07, 06.

The app ships these five pictures from `assets/tilik/idle/`, all cropped with the same box
(x 89 to 550, y 27 to 603 of the 640 x 640 canvas) to drop empty margin. Pixels are unchanged.
