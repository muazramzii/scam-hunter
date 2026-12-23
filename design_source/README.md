# Scam Hunter — Animation Assets

This folder contains individually organized animation assets for Scam Hunter V2.

## Current contents

- `01_TILIK_Celebrate/` — TILIK celebration/reward animation (4 frames, transparent GIF).
- `02_TILIK_Idle/`: TILIK idle breathing loop (8 frames of 180 ms, transparent GIF and PNG frames). See the note below.
- `03_TILIK_Greeting/`: TILIK waving hello (4 frames of 180 ms, transparent GIF and PNG frames). See the note below.
- `04_TILIK_Thinking/`: TILIK thinking with his magnifier (6 frames of 220 ms, transparent GIF and PNG frames). See the note below.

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

## Note on 03_TILIK_Greeting (added when the pack was integrated)

The pack's `frame_01.png` is byte-identical to `tilik_greeting_static.png`, so only the static
file is kept here.

TILIK stands up to 28 px further left or right from one supplied frame to the next, which would
make him slide while waving. The app's copies in `assets/tilik/greeting/` are 436 x 436 crops of
the 887 x 443 canvas with one box per frame, chosen so that his feet stay in the same place:

| Frame | Crop starts at (x, y) |
|---|---|
| static (01) | 257, 7 |
| 02 | 229, 7 |
| 03 | 248, 5 |
| 04 | 231, 5 |

Pixels are unchanged. The box also puts his feet where the idle pictures have them, so he does
not step sideways when the wave ends.

## Note on 04_TILIK_Thinking (added when the pack was integrated)

The pack's `frame_03.png` is byte-identical to `tilik_thinking_static.png`, so only the static
file is kept here.

TILIK stands up to 15 px further left or right from one supplied frame to the next. The app's
copies in `assets/tilik/thinking/` are 446 x 500 crops of the 512 x 512 canvas with one box per
frame, chosen so that his feet stay in the same place, and where the idle pictures have them:

| Frame | Crop starts at (x, y) |
|---|---|
| 01 | 42, 4 |
| 02 | 35, 4 |
| static (03) | 31, 5 |
| 04 | 27, 3 |
| 05 | 32, 2 |
| 06 | 41, 3 |

Pixels are unchanged.
