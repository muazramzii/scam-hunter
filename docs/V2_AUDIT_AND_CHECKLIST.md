# Scam Hunter V2: audit baseline and blueprint checklist

Branch `v2-tilik` (from `main`, the V1 baseline). Status is what was actually done and
checked, not what was intended. "Emulator" means an Android emulator (Pixel 8 image), never
a physical device.

## V1 baseline (recorded before V2 work)

- `flutter analyze`: clean. Tests: 90 passing. State: one `ChangeNotifier AppState`
  through an `InheritedNotifier`, saved with `shared_preferences`.
- Flow: splash, language, nickname, shell (Home, Cases, Profile), briefing,
  investigation, decision, result.
- Scoring: evidence 50 + verdict 25 + action 25 (12 if "okay"), minus 3 per wrong tap
  (max 15) and 5 per hint. Stars 40/70/90. XP: first clear = score + 20, replays earn
  only the improvement. Coins 10 per star. Cases unlock in order.
- Save keys: lang, name, onboarded, xp, coins, avatar, ownedAvatars, progress (JSON per
  case: best, stars, completed, attempts), achievements, redFlags, sound, vibration,
  reduceMotion, largeText, music, mission*.

## Rules of the brief

| Rule | Status |
|---|---|
| Continue on `v2-tilik`; preserve V1 | Done. All 90 V1 tests still pass inside the 247. One V1 test was updated on purpose (the first visit now shows a story). |
| No cloud, analytics, ads, network | Done. Dependencies unchanged in kind; release manifest checked below. |
| Commits under the user's identity, no AI co-author | Done (git identity of the user; no co-author lines). |
| No claims without verification | See the verification table below. |

## Blueprint requirements

| Area | Requirement | Status |
|---|---|---|
| Mascot | Malayan tapir, 12 poses, static fallbacks | Done (vector in code; checked in rendered sheets and on the emulator). |
| Mascot | Never block evidence; dismissible | Done: below the evidence, collapsible, switchable off. Tight on very short phones with large text. |
| Mascot | Localised dialogue, event-driven, varied, non-shaming | Done (tests). |
| Mascot | Similarity and trademark review | **Not done.** |
| Stories | Data-driven, bilingual, skippable, 10 to 25 s, reduced motion | Done (tests; emulator). Panels are code-drawn icon scenes, not illustrations. |
| Investigation | Reactions, link simulation, evidence types | Done; call transcript type added in V1.1. |
| Audio | Central service, SFX library, separate switches, volume, previews | Done. |
| Audio | Spoken BM/EN voice lines with captions | **Not done as spoken.** Whistles with captions; spoken files supported if added. |
| Audio | Music off by default, stops in background | Done; verified on the emulator (AudioFlinger track added, removed, re-added). |
| Audio | Per-type volume sliders | Not done (master volume only; the blueprint allows this). |
| Animation | One-shot, reduce motion | Existing V1 system reused; reduce motion checked on the emulator. |
| Modes | Story Mode kept | Done. |
| Modes | Quick Scan | Done. Revision from solved cases. |
| Modes | Detective Challenge | Done. Optional time limit **not** implemented (deliberately: accuracy over speed). |
| Learning | Scam Anatomy | Done; tactics stored once per case, linked to real clues. |
| Learning | Knowledge Mastery | Done. Transparent arithmetic, stated on screen. |
| Learning | Evidence Journal | Done. Cases played before V2 show a note instead of invented details. |
| Learning | Survival Kit with review date; NSRC verified | Done. 997 verified online on 2026-11-22: 24 hours, a call counts as a police report. |
| Persistence | Versioned, safe defaults, corrupt recovery, migration tests | Done (tests). Writes are per key with the version written last; progress and journal share one value. Not fully atomic. |
| Persistence | Export/import | Not done (optional in the blueprint). |
| Accessibility | Semantics, large text, focus, non-colour state | Done; see the accessibility notes. |
| Privacy | Offline, no analytics, no permissions | Verified; see the offline notes. |
| Rive/Lottie | "Use for genuinely interactive animation" | Not used: nothing needed them. |
| Quality gates | format, analyze, test, builds | Done (see the final report). |
| Real-device test | Release APK on a real phone, airplane mode | **Not done.** Airplane mode was checked on the emulator only. |

## Verification record

| Check | Result |
|---|---|
| `dart format --set-exit-if-changed .` | Clean (0 changes) |
| `flutter analyze` | No issues |
| `flutter test` | 247 passed |
| Emulator, 1080x2400 | Home, Cases, Learn, Quick Scan, Challenge, Journal, Mastery, Anatomy, Kit, story, investigation, result, Profile reviewed |
| Emulator, 360x640dp and 1.3x system text | Home, Learn, briefing, story, investigation reviewed; one layout fix made |
| Emulator, reduce motion | Story panels switch with no transition |
| Emulator, airplane mode | App fully usable; no crash |
| Emulator, audio | Engine initialises; music track starts, stops in background, resumes |
| Emulator, audio by ear | **Not possible** (no listening); playback was confirmed from the system mixer |
