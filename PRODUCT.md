# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

Members of the Malaysian public who use smartphones: teens, university students and adults, weighted equally. They play in short sessions to get better at recognising scam messages, links, calls and fake shops they meet in daily life. Language: Bahasa Melayu by default, English as the alternative.

## Product Purpose

Scam Hunter is an offline investigation game that teaches digital-safety habits. The player examines a simulated message, email, web page or app screen, taps what looks suspicious or trustworthy, gives a verdict (scam or legitimate) and picks the safest action. Each case ends with an explanation and practical safety steps. Success: players leave able to spot scam risks in real life, not just remember quiz answers.

## Positioning

Learning happens by investigating realistic evidence, not by reading facts or answering a quiz. One case is deliberately legitimate, so players learn that an alarming message is not automatically a scam and that verification through official channels is the real skill.

## Operating Context

- Short, one-handed portrait sessions on Android phones of varied sizes.
- Fully offline; progress, language and settings are stored on the device.
- Distributed through Google Play (first audience is Play Store users).

## Capabilities and Constraints

- Flutter app, Android target (package `com.uthm.scam_hunter`).
- Flow: splash → language → optional nickname → home / cases / profile tabs → briefing → investigation (examine, then decide) → result.
- Six playable cases (parcel, job, phishing, fake shop, OTP theft, legitimate bank alert); investment, impersonation and romance are planned.
- XP and levels, coins (spent on hints and cosmetic avatars), five achievements, a rotating daily mission.
- Every screen, case, explanation and system message exists in Bahasa Melayu and English; switching language never resets progress.
- No accounts, backend, in-app purchases or data collection.

## Brand Commitments

- Name: Scam Hunter. Principle from the concept document: "A game first, education through gameplay."
- All case names, phone numbers, links and companies are fictional; phone numbers are partly masked.
- Constructive tone: wrong answers are explained, never mocked.
- The app states it is educational and not a substitute for reporting; it points victims to their bank and NSRC 997.

## Evidence on Hand

- Concept document: `D:\scam_hunter_game_concept.md`.
- Case content: `lib/data/cases.dart`.
- No testimonials, user numbers, ratings or partner endorsements exist; do not invent them.

## Product Principles

1. Investigation over instruction: players discover the lesson by examining evidence.
2. Distinguish risk signals from proof; teach verification, not paranoia.
3. Respect the player: plain language, no shaming, no manipulative game mechanics.
4. Bilingual by construction: no text exists in only one language.
5. Private and offline by default.

## Accessibility & Inclusion

Audience spans teens to older adults: text must stay readable at larger system font sizes, touch targets comfortable, contrast strong, and motion reducible from Settings.
