# TILIK — Celebrate Animation

First delivered animation asset for Scam Hunter V2.

- File: `tilik_celebrate.gif`
- Format: animated GIF with transparent background
- Frames: 4
- Frame duration: 500 ms
- Loop: continuous
- Intended use: short celebration/reward reaction after a successful investigation or achievement.

## Flutter preview integration

Place this folder under the project's assets directory and register the GIF in `pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/tilik/celebrate/tilik_celebrate.gif
```

Then render it with:

```dart
Image.asset(
  'assets/tilik/celebrate/tilik_celebrate.gif',
  fit: BoxFit.contain,
  gaplessPlayback: true,
)
```

For production, prefer a Rive state machine or a Flutter-controlled one-shot animation if the celebration must play only once. A GIF loops continuously by design; stop/restart behaviour should be controlled by the app or the asset should be converted into individual frames.

## Design note

Keep the mascot at a size where its facial expression is readable. Do not stretch the image. Preserve transparent background and maintain the same TILIK proportions across all future poses.
