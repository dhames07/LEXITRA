import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/models/progress.dart';
import '../../core/models/puzzle.dart';
import '../../core/theme/app_theme.dart';

class WordSearchScreen extends StatefulWidget {
  const WordSearchScreen({super.key, required this.puzzle, required this.progress, required this.onProgressUpdated});

  final Puzzle puzzle;
  final ProgressData progress;
  final Future<void> Function(ProgressData) onProgressUpdated;

  @override
  State<WordSearchScreen> createState() => _WordSearchScreenState();
}

class _WordSearchScreenState extends State<WordSearchScreen> {
  late final _WordSearchLayout _layout = _WordSearchLayout.create(widget.puzzle.words.take(5).toList(), widget.puzzle.id.hashCode);
  final Set<String> _found = <String>{};
  int? _start;
  int? _end;
  bool _rewarded = false;

  String _dateKey(DateTime date) => '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  late final String _completionId = 'word_search_${widget.puzzle.id}_${_dateKey(DateTime.now())}';

  void _tapCell(int index) {
    if (_start == null) {
      setState(() { _start = index; _end = null; });
      return;
    }
    if (_end == null) {
      final int start = _start!;
      final int startRow = start ~/ _layout.size;
      final int startColumn = start % _layout.size;
      final int endRow = index ~/ _layout.size;
      final int endColumn = index % _layout.size;
      final int rowStep = (endRow - startRow).sign.toInt();
      final int columnStep = (endColumn - startColumn).sign.toInt();
      if (startRow != endRow && startColumn != endColumn) {
        setState(() { _start = index; _end = null; });
        return;
      }
      final int distance = math.max((endRow - startRow).abs(), (endColumn - startColumn).abs()).toInt();
      if (distance == 0) return;
      final String word = List<String>.generate(distance + 1, (int step) => _layout.grid[startRow + rowStep * step][startColumn + columnStep * step]).join();
      final String reverse = word.split('').reversed.join();
      final String? match = _layout.words.where((String target) => target == word || target == reverse).firstOrNull;
      setState(() {
        _end = index;
        if (match != null) {
          _found.add(match);
        }
      });
      if (match != null) _maybeReward();
      return;
    }
    setState(() { _start = index; _end = null; });
  }

  Future<void> _maybeReward() async {
    if (_found.length != _layout.words.length || _rewarded) return;
    _rewarded = true;
    if (widget.progress.completedPuzzleIds.contains(_completionId)) return;
    final ProgressData next = widget.progress.copyWith(
      coins: widget.progress.coins + 20,
      xp: widget.progress.xp + 45,
      completedPuzzleIds: <String>{...widget.progress.completedPuzzleIds, _completionId}.toList(),
      totalWordsFound: widget.progress.totalWordsFound + _found.length,
      totalCorrect: widget.progress.totalCorrect + _found.length,
    );
    await widget.onProgressUpdated(next);
    if (!mounted) return;
    await showDialog<void>(context: context, builder: (BuildContext context) => AlertDialog(
      icon: const Icon(Icons.celebration_rounded, color: LexitraPalette.gold, size: 42),
      title: const Text('Grid cleared!'),
      content: const Text('Every hidden word found. +20 coins and +45 XP.'),
      actions: <Widget>[FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Great!'))],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final int selectedStart = _start ?? -1;
    final int selectedEnd = _end ?? -1;
    return Scaffold(
      appBar: AppBar(title: const Text('Word Search', style: TextStyle(fontWeight: FontWeight.w800))),
      body: SafeArea(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: <Widget>[
        Text('Find each word in the letter grid. Tap its first and last letter.', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12)),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: _layout.words.map((String word) => _WordTag(word: word, found: _found.contains(word))).toList()),
        const SizedBox(height: 22),
        Expanded(child: Center(child: AspectRatio(aspectRatio: 1, child: GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: _layout.size, crossAxisSpacing: 3, mainAxisSpacing: 3),
          itemCount: _layout.size * _layout.size,
          itemBuilder: (BuildContext context, int index) {
            final bool selected = index == selectedStart || index == selectedEnd;
            final bool solved = _layout.solutionCells.any((Set<int> cells) => cells.contains(index) && _found.any((String word) => _layout.solutionCells[_layout.words.indexOf(word)] == cells));
            return InkWell(onTap: () => _tapCell(index), borderRadius: BorderRadius.circular(7), child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: selected ? LexitraPalette.violet : (solved ? LexitraPalette.mint.withValues(alpha: 0.18) : Theme.of(context).cardColor), borderRadius: BorderRadius.circular(7), border: Border.all(color: selected ? LexitraPalette.violet : Theme.of(context).dividerColor.withValues(alpha: 0.12))),
              child: Text(_layout.grid[index ~/ _layout.size][index % _layout.size], style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: selected ? Colors.white : Theme.of(context).colorScheme.onSurface)),
            ));
          },
        )))),
        const SizedBox(height: 12),
        Text('${_found.length} of ${_layout.words.length} found', style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: () => setState(() { _start = null; _end = null; }), icon: const Icon(Icons.refresh_rounded), label: const Text('Reset selection')),
      ]))),
    );
  }
}

class _WordTag extends StatelessWidget {
  const _WordTag({required this.word, required this.found});
  final String word;
  final bool found;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8), decoration: BoxDecoration(color: found ? LexitraPalette.mint.withValues(alpha: 0.16) : Theme.of(context).cardColor, borderRadius: BorderRadius.circular(30)), child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
    if (found) const Icon(Icons.check_circle_rounded, size: 13, color: LexitraPalette.mint),
    if (found) const SizedBox(width: 4),
    Text(word, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, decoration: found ? TextDecoration.lineThrough : null)),
  ]));
}

class _WordSearchLayout {
  const _WordSearchLayout({required this.size, required this.grid, required this.words, required this.solutionCells});
  final int size;
  final List<List<String>> grid;
  final List<String> words;
  final List<Set<int>> solutionCells;

  static _WordSearchLayout create(List<String> input, int seed) {
    final List<String> words = input.map((String word) => word.toUpperCase()).toList();
    final int size = math.max(10, (words.map((String word) => word.length).fold<int>(0, (int a, int b) => a > b ? a : b) + 2)).toInt();
    final List<List<String>> grid = List<List<String>>.generate(size, (_) => List<String>.filled(size, ''));
    final List<Set<int>> paths = <Set<int>>[];
    final math.Random random = math.Random(seed);
    for (int wordIndex = 0; wordIndex < words.length; wordIndex += 1) {
      final String word = words[wordIndex];
      bool placed = false;
      for (int attempt = 0; attempt < 250 && !placed; attempt += 1) {
        final bool horizontal = (wordIndex + attempt) % 2 == 0;
        final int row = random.nextInt(size);
        final int column = random.nextInt(size);
        final int endRow = row + (horizontal ? 0 : word.length - 1);
        final int endColumn = column + (horizontal ? word.length - 1 : 0);
        if (endRow >= size || endColumn >= size) continue;
        bool valid = true;
        for (int i = 0; i < word.length; i += 1) {
          final int r = row + (horizontal ? 0 : i);
          final int c = column + (horizontal ? i : 0);
          if (grid[r][c].isNotEmpty && grid[r][c] != word[i]) valid = false;
        }
        if (!valid) continue;
        final Set<int> cells = <int>{};
        for (int i = 0; i < word.length; i += 1) {
          final int r = row + (horizontal ? 0 : i);
          final int c = column + (horizontal ? i : 0);
          grid[r][c] = word[i];
          cells.add(r * size + c);
        }
        paths.add(cells);
        placed = true;
      }
      if (!placed) {
        // The grid is roomy enough for the starter pack; fail loudly in debug
        // rather than marking an unplaced word as a valid solution.
        throw StateError('Could not place word $word in word-search grid.');
      }
    }
    const String alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    for (int row = 0; row < size; row += 1) {
      for (int column = 0; column < size; column += 1) {
        if (grid[row][column].isEmpty) grid[row][column] = alphabet[random.nextInt(alphabet.length)];
      }
    }
    return _WordSearchLayout(size: size, grid: grid, words: words, solutionCells: paths);
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
