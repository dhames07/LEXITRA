import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/puzzle.dart';

/// Curated seed pack. The catalog is deliberately data-driven so new packs can
/// be added as JSON without changing the game engine.
class PuzzleCatalog {
  PuzzleCatalog._();

  static List<Puzzle> _base = const <Puzzle>[
    Puzzle(id: 'seed_001', title: 'First Steps', letters: 'PLANET', difficulty: 1, words: <String>['PLANET', 'PLANE', 'PLANT', 'PANEL', 'PLATE', 'NEAT', 'LATE', 'PANE']),
    Puzzle(id: 'seed_002', title: 'A Little Spark', letters: 'STREAM', difficulty: 1, words: <String>['STREAM', 'MASTER', 'SMART', 'TEARS', 'RATES', 'MEAT', 'TEAM', 'STAR']),
    Puzzle(id: 'seed_003', title: 'Wild Colours', letters: 'ORANGE', difficulty: 1, words: <String>['ORANGE', 'ORGAN', 'RANGE', 'ANGER', 'GEAR', 'NEAR', 'EARN', 'RAGE']),
    Puzzle(id: 'seed_004', title: 'Bright Ideas', letters: 'BRIGHT', difficulty: 2, words: <String>['BRIGHT', 'RIGHT', 'BIRTH', 'GIRTH', 'GRIT', 'RIG', 'BIG', 'BIT', 'HIT', 'RIB']),
    Puzzle(id: 'seed_005', title: 'Castle Keys', letters: 'CASTLE', difficulty: 2, words: <String>['CASTLE', 'SCALE', 'SLATE', 'STEAL', 'LEAST', 'TALES', 'LACE']),
    Puzzle(id: 'seed_006', title: 'Golden Hour', letters: 'GARDEN', difficulty: 2, words: <String>['GARDEN', 'DANGER', 'RANGE', 'GRADE', 'ANGER', 'READ', 'DEAR']),
    Puzzle(id: 'seed_007', title: 'Ocean Notes', letters: 'SILENT', difficulty: 2, words: <String>['SILENT', 'LISTEN', 'ENLIST', 'TINSEL', 'LINES', 'TILES', 'NEST']),
    Puzzle(id: 'seed_008', title: 'Tiny Triumphs', letters: 'POCKET', difficulty: 2, words: <String>['POCKET', 'POKE', 'POET', 'COPE', 'COKE', 'TOP', 'PET']),
    Puzzle(id: 'seed_009', title: 'Wild Garden', letters: 'FLOWER', difficulty: 2, words: <String>['FLOWER', 'LOWER', 'FLEW', 'WORE', 'ROLE', 'FLOW', 'WOLF', 'FOWL', 'ORE']),
    Puzzle(id: 'seed_010', title: 'Afterglow', letters: 'RESCUE', difficulty: 2, words: <String>['RESCUE', 'SECURE', 'CURES', 'USER', 'SURE', 'CURE', 'RUSE']),
    Puzzle(id: 'seed_011', title: 'The Workshop', letters: 'BRICKS', difficulty: 3, words: <String>['BRICKS', 'BRICK', 'SICK', 'RISK', 'RIBS', 'CRIB', 'SIR']),
    Puzzle(id: 'seed_012', title: 'Paper Trails', letters: 'MARKET', difficulty: 3, words: <String>['MARKET', 'MAKER', 'TAMER', 'TAKER', 'TEAM', 'MATE', 'RATE']),
    Puzzle(id: 'seed_013', title: 'Quiet Forest', letters: 'THRONE', difficulty: 3, words: <String>['THRONE', 'OTHER', 'THORN', 'NORTH', 'NOTE', 'TONE', 'HERO']),
    Puzzle(id: 'seed_014', title: 'Silver Lining', letters: 'DREAMS', difficulty: 3, words: <String>['DREAMS', 'DREAM', 'READS', 'ARMED', 'DARES', 'SMEAR', 'SEAM']),
    Puzzle(id: 'seed_015', title: 'Midnight Map', letters: 'PLANES', difficulty: 3, words: <String>['PLANES', 'PLANE', 'PANEL', 'PLANS', 'LEAPS', 'SEAL', 'LEAN']),
    Puzzle(id: 'seed_016', title: 'Curious Minds', letters: 'CREDIT', difficulty: 3, words: <String>['CREDIT', 'CRIED', 'TRIED', 'TIRED', 'CITED', 'CIDER', 'RICE', 'RIDE', 'TIRE', 'EDIT', 'DIET']),
    Puzzle(id: 'seed_017', title: 'Hidden Signal', letters: 'DOLPHIN', difficulty: 4, words: <String>['DOLPHIN', 'POND', 'HIND', 'PIN', 'NOD', 'POD', 'HID', 'DIP', 'DIN']),
    Puzzle(id: 'seed_018', title: 'Mountain Air', letters: 'POINTER', difficulty: 4, words: <String>['POINTER', 'ORIENT', 'POINT', 'TONER', 'RIOT', 'PINE', 'PINT', 'TIRE', 'TRIP', 'IRON']),
    Puzzle(id: 'seed_019', title: 'Bright Horizon', letters: 'CHARGED', difficulty: 4, words: <String>['CHARGED', 'CHARGE', 'GRACE', 'REACH', 'HARD', 'CARD', 'AGED', 'RACE', 'ARCH', 'ACHE']),
    Puzzle(id: 'seed_020', title: 'Final Frontier', letters: 'TRIANGLE', difficulty: 4, words: <String>['TRIANGLE', 'ALTERING', 'RELATING', 'INTEGRAL', 'LINEAR', 'ALERT', 'TRAIL']),
  ];

  static const List<Puzzle> _expert = <Puzzle>[
    Puzzle(id: 'expert_001', title: 'Wordsmith', letters: 'LISTEN', difficulty: 5, theme: 'Expert', words: <String>['LISTEN', 'SILENT', 'ENLIST', 'TINSEL', 'INLETS'], expertWords: <String>['LISTEN', 'SILENT', 'ENLIST', 'TINSEL', 'INLETS']),
    Puzzle(id: 'expert_002', title: 'Anagram Artist', letters: 'RESCUE', difficulty: 5, theme: 'Expert', words: <String>['RESCUE', 'SECURE', 'RECUSE', 'CURES'], expertWords: <String>['RESCUE', 'SECURE', 'RECUSE', 'CURES']),
    Puzzle(id: 'expert_003', title: 'Long Game', letters: 'TRIANGLE', difficulty: 5, theme: 'Expert', words: <String>['TRIANGLE', 'ALTERING', 'RELATING', 'INTEGRAL', 'REGAL', 'TRAIL', 'GIANT'], expertWords: <String>['TRIANGLE', 'ALTERING', 'RELATING', 'INTEGRAL', 'TRAIL']),
  ];

  static int get seedCount => _base.length;

  /// Loads the shipped content pack. The embedded curated list remains a
  /// safe fallback if an asset is missing or malformed.
  static Future<void> load() async {
    try {
      final String raw = await rootBundle.loadString('assets/data/puzzle_pack.json');
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic> || decoded['puzzles'] is! List<dynamic>) return;
      final List<Puzzle> loaded = <Puzzle>[];
      final Set<String> seenIds = <String>{};
      for (final Object? item in decoded['puzzles'] as List<dynamic>) {
        if (item is! Map<String, dynamic>) continue;
        final String id = (item['id'] as String? ?? '').trim();
        final String letters = (item['letters'] as String? ?? '').trim().toUpperCase();
        final List<String> rawWords = (item['words'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<String>()
            .map((String word) => word.trim().toUpperCase())
            .toList();
        final List<String> words = rawWords.toSet().toList();
        final bool validLetters = RegExp(r'^[A-Z]{3,8}$').hasMatch(letters);
        final bool validWords = words.isNotEmpty &&
            words.every((String word) => RegExp(r'^[A-Z]{3,8}$').hasMatch(word) && _canForm(word, letters));
        if (id.isEmpty || seenIds.contains(id) || !validLetters || !validWords) continue;
        seenIds.add(id);
        loaded.add(Puzzle(
          id: id,
          title: item['title'] as String? ?? 'New Discovery',
          letters: letters,
          words: List<String>.unmodifiable(words),
          difficulty: ((item['difficulty'] as num?)?.toInt() ?? 1).clamp(1, 5).toInt(),
          theme: item['theme'] as String? ?? 'Custom',
        ));
      }
      if (loaded.isNotEmpty) _base = List<Puzzle>.unmodifiable(loaded);
    } on Object {
      // Keep the embedded fallback pack available offline.
    }
  }

  static bool _canForm(String word, String letters) {
    final Map<String, int> counts = <String, int>{};
    for (final String letter in letters.split('')) {
      counts.update(letter, (int count) => count + 1, ifAbsent: () => 1);
    }
    for (final String letter in word.split('')) {
      final int count = counts[letter] ?? 0;
      if (count == 0) return false;
      counts[letter] = count - 1;
    }
    return word.length >= 3;
  }

  static Puzzle byLevel(int level, {bool expert = false}) {
    final List<Puzzle> source = expert ? _expert : _base;
    final int index = (level - 1).abs() % source.length;
    final Puzzle seed = source[index];
    final int cycle = ((level - 1) ~/ source.length) + 1;
    return Puzzle(
      id: '${seed.id}_run_$cycle',
      title: cycle == 1 ? seed.title : '${seed.title} · $cycle',
      letters: seed.letters,
      words: List<String>.unmodifiable(seed.words.toSet().toList()..sort((a, b) => b.length.compareTo(a.length))),
      difficulty: seed.difficulty,
      theme: seed.theme,
      expertWords: seed.expertWords,
    );
  }

  static Puzzle daily(DateTime date) {
    final int dayNumber = DateTime.utc(date.year, date.month, date.day).difference(DateTime.utc(2025, 1, 1)).inDays;
    final Puzzle seed = _base[dayNumber.abs() % _base.length];
    return Puzzle(
      id: 'daily_${date.year}_${date.month}_${date.day}',
      title: 'Daily Discovery',
      letters: seed.letters,
      words: seed.words,
      difficulty: seed.difficulty,
      theme: 'Daily',
    );
  }
}
