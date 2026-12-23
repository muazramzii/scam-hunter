# Part 03 — TILIK Greeting

## Included
- `tilik_greeting.gif`: four-frame greeting/wave animation.
- `tilik_greeting_static.png`: first-frame fallback for reduced-motion mode.
- `frame_01.png` ... `frame_04.png`: individual transparent frames.
- `preview_contact_sheet.jpg`: contact sheet preview on a cream background.

## Intended behaviour
Use as a short greeting when the Home screen is first opened in a session, or after the player completes onboarding. Do not loop continuously. Play once, then transition to the existing idle state. Avoid replaying on ordinary widget rebuilds or tab changes.

## Flutter integration
Bundle this directory locally. For a one-shot greeting, prefer frame-controlled playback with the supplied frame order and durations so the animation can stop deterministically. The GIF may be used for preview/testing, but a standard Flutter Image GIF may loop according to its embedded loop metadata.

When reduced motion is enabled, show `tilik_greeting_static.png` and do not animate. Provide a semantic label such as “TILIK waving hello”.

## Notes
The artwork is generated as a four-frame sequence. Inspect the transparent edges and character consistency on the target Android device before release. The source image was delivered with a `.png` filename but contains GIF animation data; `tilik_greeting.gif` is the correctly named animation export.
