import '../models/puzzle.dart';

enum GuessResult { found, alreadyFound, tooShort, invalid, bonus }

class PuzzleEngine {
  PuzzleEngine(this.puzzle) : _targets = puzzle.playableWords.map(_normalise).toSet();

  final Puzzle puzzle;
  final Set<String> _targets;
  final Set<String> _found = <String>{};
  final Set<String> _bonus = <String>{};

  Set<String> get foundWords => Set<String>.unmodifiable(_found);
  Set<String> get remainingWords => Set<String>.unmodifiable(_targets.difference(_found));
  int get totalWords => _targets.length;
  bool get isComplete => _found.length == _targets.length;

  GuessResult submit(String rawGuess) {
    final String guess = _normalise(rawGuess);
    if (guess.length < 3) return GuessResult.tooShort;
    if (!_canMakeWord(guess)) return GuessResult.invalid;
    if (_found.contains(guess)) return GuessResult.alreadyFound;
    if (_targets.contains(guess)) {
      _found.add(guess);
      return GuessResult.found;
    }
    // Recognised but unlisted words are handled as bonus only when they are
    // explicitly added to the small offline vocabulary below.
    if (_bonus.contains(guess)) return GuessResult.alreadyFound;
    if (_bonusVocabulary.contains(guess)) {
      _bonus.add(guess);
      return GuessResult.bonus;
    }
    return GuessResult.invalid;
  }

  bool _canMakeWord(String word) {
    final Map<String, int> available = <String, int>{};
    for (final String letter in puzzle.letters.split('')) {
      available.update(letter, (int count) => count + 1, ifAbsent: () => 1);
    }
    for (final String letter in word.split('')) {
      final int count = available[letter] ?? 0;
      if (count == 0) return false;
      available[letter] = count - 1;
    }
    return true;
  }

  String? nextHint() {
    final List<String> candidates = remainingWords.toList()
      ..sort((String a, String b) => a.length.compareTo(b.length));
    return candidates.isEmpty ? null : candidates.first;
  }


  static String _normalise(String value) => value.replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase();

  static const Set<String> _bonusVocabulary = <String>{
    'ATE', 'EAT', 'TEA', 'ANT', 'TAN', 'NET', 'TEN', 'PAN', 'NAP', 'PAT', 'TAP',
    'RAT', 'ART', 'TAR', 'ERA', 'EAR', 'ARE', 'ARC', 'CAR', 'CAT', 'ACT', 'ACE',
    'ONE', 'EON', 'ION', 'NOR', 'TON', 'NOT', 'TOP', 'POT', 'OPT', 'PET', 'TOE',
    'ORE', 'ROE', 'ERR', 'SEE', 'SEA', 'USE', 'SUE', 'OUR', 'ROW', 'LOW', 'OWL',
  };
}
