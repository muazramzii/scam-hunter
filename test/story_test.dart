import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/data/cases.dart';
import 'package:scam_hunter/l10n/lang.dart';
import 'package:scam_hunter/mascot/tilik_expression.dart';
import 'package:scam_hunter/story/case_stories.dart';

void main() {
  test('every case has a story, and there are no stories for unknown cases', () {
    expect(caseStories.keys.toSet(), allCases.map((c) => c.id).toSet());
  });

  for (final c in allCases) {
    group('story ${c.id}', () {
      final scenes = storyFor(c.id);

      test('has two to four panels with unique ids', () {
        expect(scenes.length, inInclusiveRange(2, 4));
        expect(scenes.map((s) => s.id).toSet().length, scenes.length);
      });

      test('every panel has text in both languages', () {
        for (final s in scenes) {
          expect(s.narration.ms.trim(), isNotEmpty, reason: s.id);
          expect(s.narration.en.trim(), isNotEmpty, reason: s.id);
          if (s.dialogue != null) {
            expect(s.dialogue!.ms.trim(), isNotEmpty, reason: s.id);
            expect(s.dialogue!.en.trim(), isNotEmpty, reason: s.id);
          }
        }
      });

      test('every panel can be skipped', () {
        expect(scenes.every((s) => s.skippable), isTrue);
      });

      test('takes about ten to twenty-five seconds to read', () {
        final total = scenes.fold<Duration>(Duration.zero, (a, s) => a + s.suggestedDuration);
        expect(total.inSeconds, inInclusiveRange(10, 25));
      });

      test('never gives the answer away', () {
        // A story that says "scam" or "genuine" would spoil the investigation,
        // and a warning pose in a genuine case would too.
        final verdictWords = RegExp(r'\b(scam|penipuan|palsu|fake|sah|genuine|legit|real)\b', caseSensitive: false);
        const spoilers = {
          TilikExpression.warning,
          TilikExpression.suspicious,
          TilikExpression.celebrating,
          TilikExpression.legitimate,
        };
        for (final s in scenes) {
          for (final lang in Lang.values) {
            expect(verdictWords.hasMatch(s.narration.of(lang)), isFalse, reason: '${s.id}: ${s.narration.of(lang)}');
            if (s.dialogue != null) {
              expect(verdictWords.hasMatch(s.dialogue!.of(lang)), isFalse, reason: '${s.id}: ${s.dialogue!.of(lang)}');
            }
          }
          expect(spoilers.contains(s.mascot), isFalse, reason: '${s.id} uses ${s.mascot}');
        }
      });

      test('TILIK appears at least once, with a line', () {
        expect(scenes.any((s) => s.dialogue != null), isTrue);
      });

      test('a screen reader gets the whole panel as text', () {
        final withTilik = scenes.firstWhere((s) => s.dialogue != null);
        final text = withTilik.semanticText(Lang.en, 'TILIK');
        expect(text, contains(withTilik.narration.en));
        expect(text, contains('TILIK: ${withTilik.dialogue!.en}'));
      });
    });
  }
}
