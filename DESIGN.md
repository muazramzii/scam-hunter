---
name: Scam Hunter
description: An offline scam-spotting game, built as a case file the player marks up.
colors:
  paper-ground: "#F6F4EF"
  card-white: "#FFFFFF"
  sunken-paper: "#ECE9E2"
  hairline: "#E3DFD6"
  ink: "#15171C"
  graphite: "#5E626B"
  pencil: "#8D9098"
  case-navy: "#1E3557"
  navy-tint: "#1E355714"
  navy-selected: "#EDF0F5"
  evidence-red: "#B4433A"
  red-mark: "#B4433A2E"
  evidence-green: "#2C6E4E"
  green-mark: "#2C6E4E2E"
  caution-amber: "#94600F"
  amber-mark: "#94600F2E"
  sms-incoming: "#E9E6DF"
  chat-thread: "#F1EDE5"
typography:
  display:
    fontFamily: "Inter Display, Inter, sans-serif"
    fontSize: "72px"
    fontWeight: 700
    lineHeight: 1
    letterSpacing: "-2.4px"
    fontFeature: "tnum"
  headline:
    fontFamily: "Inter Display, Inter, sans-serif"
    fontSize: "32px"
    fontWeight: 700
    lineHeight: 1.12
    letterSpacing: "-0.8px"
  title-1:
    fontFamily: "Inter Display, Inter, sans-serif"
    fontSize: "27px"
    fontWeight: 600
    lineHeight: 1.16
    letterSpacing: "-0.6px"
  title-2:
    fontFamily: "Inter, sans-serif"
    fontSize: "20px"
    fontWeight: 600
    lineHeight: 1.25
    letterSpacing: "-0.35px"
  title-3:
    fontFamily: "Inter, sans-serif"
    fontSize: "17px"
    fontWeight: 600
    lineHeight: 1.3
    letterSpacing: "-0.25px"
  stat:
    fontFamily: "Inter Display, Inter, sans-serif"
    fontSize: "24px"
    fontWeight: 600
    lineHeight: 1.1
    letterSpacing: "-0.5px"
    fontFeature: "tnum"
  body:
    fontFamily: "Inter, sans-serif"
    fontSize: "17px"
    fontWeight: 400
    lineHeight: 1.47
    letterSpacing: "-0.25px"
  callout:
    fontFamily: "Inter, sans-serif"
    fontSize: "15.5px"
    fontWeight: 400
    lineHeight: 1.42
    letterSpacing: "-0.15px"
  subhead:
    fontFamily: "Inter, sans-serif"
    fontSize: "15px"
    fontWeight: 500
    lineHeight: 1.35
    letterSpacing: "-0.1px"
  footnote:
    fontFamily: "Inter, sans-serif"
    fontSize: "13px"
    fontWeight: 400
    lineHeight: 1.38
    letterSpacing: "-0.05px"
  label:
    fontFamily: "Inter, sans-serif"
    fontSize: "12px"
    fontWeight: 500
    lineHeight: 1.3
    letterSpacing: "0px"
  button:
    fontFamily: "Inter, sans-serif"
    fontSize: "16.5px"
    fontWeight: 600
    lineHeight: 1.2
    letterSpacing: "-0.2px"
rounded:
  s: "8px"
  m: "12px"
  button: "14px"
  l: "18px"
  bubble: "20px"
spacing:
  xs: "4px"
  s: "8px"
  m: "12px"
  l: "16px"
  gutter: "20px"
  xl: "24px"
  xxl: "32px"
  xxxl: "48px"
components:
  button-primary:
    backgroundColor: "{colors.case-navy}"
    textColor: "{colors.card-white}"
    typography: "{typography.button}"
    rounded: "{rounded.button}"
    height: "54px"
    width: "100%"
  button-primary-disabled:
    backgroundColor: "{colors.sunken-paper}"
    textColor: "{colors.pencil}"
    rounded: "{rounded.button}"
    height: "54px"
  button-secondary:
    backgroundColor: "{colors.navy-tint}"
    textColor: "{colors.case-navy}"
    typography: "{typography.button}"
    rounded: "{rounded.button}"
    padding: "0 16px"
    height: "54px"
  button-text:
    textColor: "{colors.case-navy}"
    typography: "{typography.button}"
    rounded: "{rounded.button}"
    height: "48px"
  grouped-section:
    backgroundColor: "{colors.card-white}"
    rounded: "{rounded.m}"
  grouped-row:
    backgroundColor: "{colors.card-white}"
    textColor: "{colors.ink}"
    typography: "{typography.body}"
    padding: "12px 16px"
    height: "52px"
  featured-case-cover:
    backgroundColor: "{colors.card-white}"
    rounded: "{rounded.l}"
    padding: "16px 24px 24px 24px"
  text-field:
    backgroundColor: "{colors.card-white}"
    textColor: "{colors.ink}"
    typography: "{typography.body}"
    rounded: "{rounded.m}"
    padding: "16px"
  segmented-control:
    backgroundColor: "{colors.sunken-paper}"
    rounded: "10px"
    padding: "3px"
    height: "40px"
  segmented-control-thumb:
    backgroundColor: "{colors.card-white}"
    textColor: "{colors.ink}"
    rounded: "{rounded.s}"
  evidence-pin-red:
    backgroundColor: "{colors.evidence-red}"
    textColor: "{colors.card-white}"
    rounded: "50%"
    size: "20px"
  evidence-pin-green:
    backgroundColor: "{colors.evidence-green}"
    textColor: "{colors.card-white}"
    rounded: "50%"
    size: "20px"
  chat-bubble-incoming:
    backgroundColor: "{colors.card-white}"
    textColor: "{colors.ink}"
    rounded: "{rounded.bubble}"
    padding: "10px 14px 8px 14px"
  chat-bubble-outgoing:
    backgroundColor: "{colors.case-navy}"
    textColor: "{colors.card-white}"
    rounded: "{rounded.bubble}"
    padding: "10px 14px 8px 14px"
  nav-bar:
    backgroundColor: "{colors.paper-ground}"
    textColor: "{colors.graphite}"
    typography: "{typography.label}"
    height: "64px"
  nav-bar-selected:
    backgroundColor: "{colors.navy-tint}"
    textColor: "{colors.case-navy}"
  dialog:
    backgroundColor: "{colors.card-white}"
    rounded: "{rounded.l}"
    padding: "24px"
---

# Design System: Scam Hunter

## Overview

**Creative North Star: "The Marked-Up Case File"**

Scam Hunter looks like a case file on a desk in daylight, not a game dashboard. The ground is warm paper, the type is near-black ink, and the one deep navy accent is the pen the player acts with. Evidence (a simulated SMS, chat, email, web page or bank app) is the only place the screen gets busy. Everything around it stays quiet so the player's own marks stand out: a soft highlight on the phrase they found and a small numbered pin beside it. Those numbers follow the clue from the evidence to the decision and onto the result screen.

The structure borrows Apple's Human Interface Guidelines and runs on Android with Android navigation and Back behaviour. It uses large titles, inset grouped lists with hairline separators, a sliding segmented control, full-width bottom actions and generous whitespace. Density is low. Each screen has one featured object at most, and the rest is editorial rows on the paper ground. Nothing glows. There are no gradients, and depth comes from tone, not shadow.

Motion confirms things and never decorates. A page pushes in along a short shared axis, content rises once as it appears, and a found clue swells once and settles. A correctly solved case earns the one celebration: a ~1.3s fall of small paper flecks in navy, success green and neutral tan, starting below the verdict line and behind the text (red and amber are never used, by the Meaning-Only Signal Rule). Nothing loops. When reduced motion is on (from Android's setting or the in-app "Reduce motion" switch), every helper jumps to its final state.

**Key Characteristics:**
- Light ground only: warm paper (#F6F4EF), white grouped surfaces, ink text. There is no dark theme in this system.
- One accent: navy for action and selection. Red, green and amber appear only where they mean something.
- Numbered evidence pins are the signature, and they carry from investigation to decision to result.
- Large titles in Inter Display. Reading and controls in Inter.
- Tonal depth. A single shadow exists only on the segmented-control thumb.
- One-shot motion, 180–420 ms, emphasized-decelerate curve. Reduced motion keeps final states.

## Colors

A warm paper and ink palette with one deep navy accent. Every other hue is a signal.

### Primary
- **Case Navy** (case-navy): the only action and selection colour. It fills primary buttons, the selected nav destination and radio marks, the text-button foreground, the focused field outline, the cursor and selection, progress fills, the brand tile, and the player's own outgoing chat bubbles.
- **Navy Tint** (navy-tint, 8% navy): the background of secondary buttons and the selected-tab indicator.
- **Navy Selected** (navy-selected): an opaque navy-over-white used for a chosen decision option row.

### Tertiary (signals)
- **Evidence Red** (evidence-red) / **Red Mark** (red-mark, 18%): red-flag pins and highlights, the deciding domain in the link anatomy, penalty and deduction figures, bad-action outcomes, and destructive rows (reset progress).
- **Evidence Green** (evidence-green) / **Green Mark** (green-mark, 18%): trust-sign pins and highlights, best-action outcomes, solved and earned checks, and a claimed daily reward.
- **Caution Amber** (caution-amber) / **Amber Mark** (amber-mark, 18%): hints only. That covers the dashed-underline hint highlight in evidence, the hint bulb, and "okay" action outcomes.

### Neutral
- **Paper Ground** (paper-ground): the scaffold, app bar, nav bar, bottom actions, bottom sheets and system bars. Every screen sits on it.
- **Card White** (card-white): grouped sections, the featured case cover, text fields, dialogs and incoming chat bubbles.
- **Sunken Paper** (sunken-paper): wells behind icons (category glyph, avatar), progress tracks, the segmented-control trough and disabled buttons.
- **Hairline** (hairline): separators (0.8px), the sheet drag handle and inactive difficulty bars.
- **Ink** (ink): all primary text and active icons. It is also the snackbar background.
- **Graphite** (graphite): secondary text (callout, footnote, captions, row values) and unselected nav labels.
- **Pencil** (pencil): chevrons, locked or muted glyphs, unselected radio rings and dotted "checked" underlines. It is decoration only.
- **SMS Incoming / Chat Thread** (sms-incoming, chat-thread): the backgrounds of the simulated messaging apps. They belong to the evidence world.

### Named Rules
**The One Pen Rule.** Navy is the only colour that means "you can act here" or "you chose this". No second accent and no coloured avatars or badges. Avatars differ by glyph only, on sunken paper.

**The Meaning-Only Signal Rule.** Red, green and amber never decorate. Red and green mark evidence and judged outcomes (found, missed, best, bad, solved, destructive). Amber marks hints and caution. If removing the colour would lose no information, the colour should not be there.

**The Pencil Rule.** Pencil (#8D9098, about 3:1 on paper) is for icons and decoration only and never carries readable text. Secondary text uses graphite.

## Typography

**Display Font:** Inter Display (Bold, SemiBold), with Inter as fallback
**Body Font:** Inter 4.1 text cut (Regular, Medium, SemiBold, Bold)

**Character:** The pairing is SF-Pro-like. Inter Display is tight and confident at title sizes, and the Inter text cut stays calm and very legible for long evidence reading. Negative tracking grows with size. Every size is in logical pixels and scales with the system font size.

### Hierarchy
- **Display / Numeral** (700, 72px, 1.0, tabular): the result score. At 56px it becomes the case number on the Home cover, the cover's focal element.
- **Headline / Large Title** (700, 32px, 1.12): the page title on every full screen (greeting on Home, Cases, Profile, Briefing, Language, Name, About).
- **Title 1** (600, 27px, 1.16): the case title on the featured cover, and the decision heading in the investigation.
- **Title 2** (Inter 600, 20px, 1.25): section headings and dialog titles.
- **Title 3** (600, 17px, 1.3): row titles, finding labels and app bar titles.
- **Stat** (Inter Display 600, 24px, tabular): compact stats split by hairlines.
- **Body** (400, 17px, 1.47): evidence text, grouped row titles and field text.
- **Callout** (400, 15.5px, 1.42, graphite): summaries, explanations and dialog bodies.
- **Subhead** (500, 15px): control labels and snackbar text.
- **Footnote** (400, 13px, graphite): meta lines, row subtitles and section footers.
- **Label** (500, 12px, graphite): nav labels and the link-anatomy field label. Sentence case, no tracking.
- **Button** (600, 16.5px): every button label.

### Named Rules
**The No-Eyebrow Rule.** Headings stand alone. No small caps, uppercase or tracked label sits above a title or section heading. Section headings are sentence-case Title 2. Context goes in a footnote below, or in the title itself.

**The Tabular Numbers Rule.** Every number that changes or is compared (score, XP, coins, stats, pins, best score) uses tabular figures.

## Layout

The layout is a single portrait column on a 4-point grid. Content sits on a 20px gutter. Grouped lists inset to 16px from the screen edge so their white surfaces read as objects on the paper. Section rhythm is 32px above a section heading and 12px below it. Rows are at least 52px tall with 12/16px padding, and touch targets are at least 48px. Primary actions live in a bottom action area above the system navigation bar (12px top, 16px minimum bottom inset), with an optional hairline above it on scrolling screens. Top-level navigation is a 64px bottom bar with always-visible labels (Home, Cases, Profile).

Home has one featured card, the next-case cover. Everything else on Home and Cases is an editorial row directly on the paper ground: glyph, title, meta and chevron, separated by hairlines. Settings-like content (profile, settings, accessibility, achievements, decision options) uses inset grouped lists. Layouts are tested at large system font sizes and must reflow rather than clip.

### Named Rules
**The One Featured Object Rule.** A screen gets at most one card-like featured surface. Do not wrap every section in a card. Rows on paper are the default.

## Elevation & Depth

The system is flat and tonal. Depth comes from three paper tones: sunken (#ECE9E2) below the ground, paper ground (#F6F4EF), and white surfaces (#FFFFFF) above it. App bars, nav bar, buttons and sheets all have elevation 0 and no surface tint. The one shadow in the system is the segmented-control thumb, which lifts 1px off its trough so it reads as a physical slider.

### Shadow Vocabulary
- **Thumb lift** (`box-shadow: 0 1px 4px rgba(0,0,0,0.08)`): the segmented-control thumb only.

### Named Rules
**The Paper-Not-Plastic Rule.** Separate layers by tone and hairlines, never by drop shadows, glows or gradients.

## Shapes

Corners are gently continuous and grow with object size. That gives 8px for wells and the link-anatomy panel, 12px for grouped sections, text fields and snackbars, 14px for buttons, and 18px for the featured cover, dialogs and bottom-sheet tops. Chat bubbles use 20px with a 6px tail corner on the speaker's side. Icon wells scale their radius to 28% of their size. Pins, avatars and radio marks are full circles. Separators are 0.8px hairlines, inset to clear leading icons. Progress lines are 4px with fully rounded ends. Segmented progress is 4px segments with 4px gaps.

## Components

### Buttons
Quiet and confident, with one primary action per screen.
- **Shape:** gently rounded (14px).
- **Primary:** navy fill, white Button text, full width, 54px tall, no elevation. Pressed state is a white 8% overlay plus a 0.975 press scale over 180ms. Disabled is sunken paper with pencil text.
- **Secondary:** navy text on the 8% navy tint, 54px. It can be full width or compact (16px horizontal padding).
- **Text button:** navy Button text, 48px minimum. Used for "Try again", dialog actions and destructive text (red).

### Cards / Containers
- **Featured case cover (Home only):** white, 18px corners, 16/24/24px padding. It shows the 56px case numeral with "/ total" in graphite, a Title 1 case title, a callout summary, a category and difficulty meta row, and a primary Start button.
- **Grouped section:** white, 12px corners, inset 16px from the screen edge, rows divided by hairlines indented 16px. An optional Title 2 heading sits above and a footnote below.
- **Grouped row:** 52px minimum, an optional 28px leading slot, Body title with optional footnote subtitle, and a trailing value in graphite tabular. A pencil chevron appears when the row navigates.

### Inputs / Fields
- **Style:** white fill, no stroke at rest, 12px corners, 16px padding, Body text, graphite hint.
- **Focus:** 1.5px navy outline. The cursor and selection handles are navy, and selection is 18% navy.

### Segmented control
A 40px sunken trough with 3px padding (10px corners) and a white thumb (8px corners) that slides between options over 280ms with the decelerate curve. The selected label is ink 600 and unselected labels are graphite 500.

### Navigation
A Material 3 navigation bar restyled to paper, 64px tall, no elevation. The selected destination gets a navy icon, a navy 600 label and an 8% navy indicator pill. Unselected destinations are graphite. Labels are always shown. Pages change with a horizontal shared-axis push: the incoming page fades in from 8% right, and the outgoing page drifts 4% left and dims to 92%, over 280ms.

### Progress and marks
- **Progress line:** 4px navy on a sunken track. It fills from empty on first appearance over 650ms, decelerate.
- **Segmented progress:** one 4px segment per step, filling in sequence over 420ms. Used where the count itself matters (daily challenge).
- **Difficulty meter:** three ascending 3px bars (6/9/12px) in ink against hairline, with a footnote label.
- **Category glyph / avatar:** an ink glyph on a sunken well. Pencil when locked or muted.
- **Coin mark:** a drawn double ring in graphite at icon stroke weight, never an emoji or a coloured coin.

### Evidence Pin (signature)
A filled circle in evidence red (red flag) or evidence green (trust sign) with a white tabular number. It is 18px inline in text, 20px in lists and 24px in the finding tray. It pops in once from 0.4 scale with a slight overshoot when found. A **missed** clue on the result screen keeps its pin colour as a dashed 10-segment ring with a "?" so it cannot be mistaken for an empty radio. The number a clue gets when found is the number it keeps on the decision and result screens.

### Evidence text and finding tray (signature)
Evidence is tappable inline text. A found clue's phrase takes an 18% red or green highlight that swells once to a stronger tint and settles over 420ms, followed by its pin. A hinted phrase gets an amber-mark highlight with a dashed amber underline. A checked innocent phrase dims to graphite with a dotted pencil underline. Links in evidence are underlined in-world blue. Under the evidence, the finding tray shows the current event with no caption label: pin plus Title 3 label plus callout explanation, a sunken "–" disc with a damped 380ms shake for a wrong tap, or the amber bulb for a hint. Found links add a **link anatomy** panel: the URL in graphite on paper with the deciding domain in bold red, so players learn to read addresses from the right.

### Chat bubbles
Incoming bubbles are white (or SMS grey) and outgoing ones are navy with white text. Corners are 20px with a 6px tail corner, maximum width is 80% of the screen, and padding is 10/14/8px. Consecutive messages tighten to 4px apart. Colours inside evidence (link blue, fake-brand buttons) imitate the simulated apps and sit outside this system.

### Dialogs
White, 18px corners, 24px padding, Title 2 title, callout body, text-button actions.

### Sound
Sound follows the same character as the visuals: soft, glassy and short. Every file in `assets/sounds` is synthesized from sine partials by `tool/generate_sounds.py`, so the project owns all audio outright (no samples, no licences); regenerate rather than hand-edit.

| Moment | File | Character | Volume |
|---|---|---|---|
| Select (tabs, options, toggles) | `tap.wav` | 60ms dry tick | 0.45 |
| Evidence found | `found.wav` | two glass notes rising a fifth (A5 to E6) | 0.9 |
| Normal part tapped | `miss.wav` | soft low step down (E4 to C4); never a buzzer | 0.5 |
| Hint revealed | `hint.wav` | three quiet rising sparkles | 0.7 |
| Confirm (non-verdict) | `confirm.wav` | short rounded thunk | 0.7 |
| Right verdict | `success.wav` | C-major arpeggio that rings out, 1.8s | 0.9 |
| Wrong verdict | `gentle.wav` | two calm notes stepping down (G5 to E5); neutral, not sad | 0.65 |
| Reward, level up, achievement | `coin.wav` | quick bright ding-ding (B5 to E6) | 0.8 |

Each sound is triggered through a named intent in `Fx` (tap, found, miss, hint, confirm, celebrate, gentle, reward) that pairs it with the matching vibration; screens never play files directly. Effects play as Android game audio on the media stream with no audio focus, so the volume keys control them and they never pause the player's own music. The in-app "Sound effects" switch mutes them.

Background music is a 32-second seamless loop in A minor (Am, F, C, G: warm pad, soft bass, sparse plucked arpeggio with echo), played at 0.32 volume. It is **off by default**, fades in over 1.5s and out over 0.5s, mixes with other audio, and stops immediately whenever the app leaves the screen.

## Do's and Don'ts

### Do:
- **Do** keep every screen on paper ground (#F6F4EF) with white grouped surfaces. Light ground only.
- **Do** use navy for the one primary action and for selection, and nothing else.
- **Do** use red and green only for evidence marks and judged outcomes, and amber only for hints and caution.
- **Do** carry a clue's number unchanged from the evidence pin to the decision and the result.
- **Do** give Home exactly one featured card (the next case). Use editorial rows on paper elsewhere and inset grouped lists for settings-like content.
- **Do** keep motion one-shot: 180ms for presses and toggles, 280ms for pages and controls, 420ms for highlights and segmented fills, all on the decelerate curve (cubic-bezier(0.05, 0.7, 0.1, 1)).
- **Do** route every animation through reduced motion so it lands on its final state instantly, and put delays inside the controller timeline, not in timers.
- **Do** use tabular figures for every changing number.
- **Do** play sound only through `Fx` intents, and keep the "not quite" sounds quieter and lower than the discovery sounds.

### Don't:
- **Don't** put an eyebrow, kicker or uppercase caption label above a heading or above the finding tray.
- **Don't** use pencil (#8D9098) for readable text.
- **Don't** loop any animation, pulse indefinitely, or add idle motion.
- **Don't** add gradients, glows, neon, or drop shadows beyond the segmented-control thumb.
- **Don't** colour avatars, badges or stats. Avatars differ by glyph on sunken paper.
- **Don't** build stat-tile grids or badge walls. Stats are three compact figures split by hairlines.
- **Don't** introduce a dark theme without a new system decision. This system is defined on a light ground.
- **Don't** turn background music on by default, take audio focus from other apps, or add sounds that are not synthesized by `tool/generate_sounds.py` (or otherwise owned outright).
