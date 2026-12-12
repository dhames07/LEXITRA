import 'package:flutter_test/flutter_test.dart';
import 'package:lexitra/core/data/puzzle_catalog.dart';
import 'package:lexitra/core/engine/adaptive_engine.dart';
import 'package:lexitra/core/engine/puzzle_engine.dart';
import 'package:lexitra/core/models/puzzle.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await PuzzleCatalog.load();
  });

  group('PuzzleEngine', () {
    test('accepts every answer in every shipped base level exactly once', () {
      for (int level = 1; level <= PuzzleCatalog.seedCount; level += 1) {
        final Puzzle puzzle = PuzzleCatalog.byLevel(level);
        final PuzzleEngine engine = PuzzleEngine(puzzle);
        for (final String answer in puzzle.playableWords) {
          expect(engine.submit(answer), GuessResult.found, reason: '${puzzle.id}: $answer');
          expect(engine.submit(answer), GuessResult.alreadyFound, reason: '${puzzle.id}: duplicate $answer');
        }
        expect(engine.isComplete, isTrue, reason: puzzle.id);
      }
    });

    test('accepts every expert answer and completes expert boards', () {
      for (int level = 1; level <= 3; level += 1) {
        final Puzzle puzzle = PuzzleCatalog.byLevel(level, expert: true);
        final PuzzleEngine engine = PuzzleEngine(puzzle);
        for (final String answer in puzzle.playableWords) {
          expect(engine.submit(answer), GuessResult.found, reason: '${puzzle.id}: $answer');
        }
        expect(engine.isComplete, isTrue, reason: puzzle.id);
      }
    });

    test('enforces minimum length and rejects words requiring unavailable letters', () {
      final PuzzleEngine engine = PuzzleEngine(PuzzleCatalog.byLevel(1));
      expect(engine.submit('AT'), GuessResult.tooShort);
      expect(engine.submit('ZZZZ'), GuessResult.invalid);
    });

    test('recognises supported bonus words only once', () {
      final PuzzleEngine engine = PuzzleEngine(PuzzleCatalog.byLevel(1));
      expect(engine.submit('TEN'), GuessResult.bonus);
      expect(engine.submit('TEN'), GuessResult.alreadyFound);
    });

    test('provides a remaining-word hint until the board is complete', () {
      final PuzzleEngine engine = PuzzleEngine(PuzzleCatalog.byLevel(1));
      expect(engine.nextHint(), isNotNull);
      for (final String answer in engine.puzzle.playableWords) {
        engine.submit(answer);
      }
      expect(engine.nextHint(), isNull);
    });
  });

  group('AdaptiveEngine', () {
    const AdaptiveEngine adaptive = AdaptiveEngine();

    test('recommends a gentler difficulty after repeated mistakes', () {
      expect(adaptive.recommendDifficulty(const PlayerSignal(correct: 2, incorrect: 8, hints: 4, seconds: 200)), 1);
    });

    test('recommends a challenge when accuracy is consistently high', () {
      expect(adaptive.recommendDifficulty(const PlayerSignal(correct: 19, incorrect: 1, hints: 0, seconds: 65)), 4);
    });
  });
}
