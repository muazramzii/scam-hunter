import 'package:flutter_test/flutter_test.dart';
import 'package:scam_hunter/data/cases.dart';
import 'package:scam_hunter/l10n/lang.dart';
import 'package:scam_hunter/models/case_model.dart';

void _expectBoth(L text, String where) {
  expect(text.ms.trim(), isNotEmpty, reason: 'Missing Malay text: $where');
  expect(text.en.trim(), isNotEmpty, reason: 'Missing English text: $where');
}

void main() {
  test('there are at least 5 playable cases with unique ids and numbers', () {
    expect(allCases.length, greaterThanOrEqualTo(5));
    expect(allCases.map((c) => c.id).toSet().length, allCases.length);
    expect([for (final c in allCases) c.number], [for (var i = 1; i <= allCases.length; i++) i]);
  });

  test('at least one case is a legitimate message', () {
    expect(allCases.any((c) => !c.isScam), isTrue);
  });

  test('chapters cover every case once, in play order', () {
    expect([for (final ch in chapters) ...ch.caseIds], [for (final c in allCases) c.id]);
    expect([for (final ch in chapters) ch.number], [for (var i = 1; i <= chapters.length; i++) i]);
    for (final ch in chapters) {
      _expectBoth(ch.title, 'chapter ${ch.number}');
      _expectBoth(ch.summary, 'chapter ${ch.number}');
    }
  });

  test('every chapter after the first has a genuine message', () {
    for (final ch in chapters.skip(1)) {
      expect(casesIn(ch).any((c) => !c.isScam), isTrue, reason: 'chapter ${ch.number}');
    }
  });

  for (final c in allCases) {
    group(c.id, () {
      test('every segment points at a real clue', () {
        final ids = c.clues.map((x) => x.id).toSet();
        expect(ids.length, c.clues.length, reason: 'duplicate clue id');
        for (final seg in c.allSegs) {
          if (seg.clue != null) expect(ids, contains(seg.clue));
        }
      });

      test('every clue can be found by tapping something', () {
        final referenced = c.allSegs.map((s) => s.clue).whereType<String>().toSet();
        for (final clue in c.clues) {
          expect(referenced, contains(clue.id), reason: 'clue ${clue.id} is not tappable');
        }
      });

      test('has exactly one best action', () {
        expect(c.actions.where((a) => a.quality == ActionQuality.best).length, 1);
        expect(c.actions.length, greaterThanOrEqualTo(3));
      });

      test('all text exists in both languages', () {
        for (final t in [c.title, c.summary, c.background, c.objective, c.verdictExplanation, ...c.tips]) {
          _expectBoth(t, c.id);
        }
        for (final clue in c.clues) {
          _expectBoth(clue.label, '${c.id}/${clue.id}');
          _expectBoth(clue.explanation, '${c.id}/${clue.id}');
          _expectBoth(clue.hint, '${c.id}/${clue.id}');
        }
        for (final a in c.actions) {
          _expectBoth(a.text, '${c.id} action');
          _expectBoth(a.feedback, '${c.id} action');
        }
        for (final seg in c.allSegs) {
          _expectBoth(seg.text, '${c.id} segment');
          if (seg.note != null) _expectBoth(seg.note!, '${c.id} note');
        }
      });

      test('every link names a real destination that appears in its address', () {
        for (final seg in c.allSegs.where((s) => s.isLink)) {
          for (final lang in Lang.values) {
            expect(seg.linkAddress(lang), contains(seg.linkDomain), reason: '${c.id}: ${seg.text.of(lang)}');
          }
        }
      });

      test('has decoys so tapping everything is penalised', () {
        expect(c.allSegs.where((s) => s.clue == null), isNotEmpty);
      });
    });
  }
}
