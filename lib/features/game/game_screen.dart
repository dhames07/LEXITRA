import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/engine/puzzle_engine.dart';
import '../../core/models/progress.dart';
import '../../core/models/puzzle.dart';
import '../../core/theme/app_theme.dart';
import '../coach/coach_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.puzzle, required this.mode, required this.progress, required this.onProgressUpdated});

  final Puzzle puzzle;
  final GameMode mode;
  final ProgressData progress;
  final Future<void> Function(ProgressData) onProgressUpdated;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final PuzzleEngine _engine = PuzzleEngine(widget.puzzle);
  late final List<String> _letters = widget.puzzle.letters.split('');
  final List<int> _selection = <int>[];
  final Set<String> _revealed = <String>{};
  late ProgressData _progress = widget.progress;
  Timer? _timer;
  int _secondsLeft = 120;
  int _incorrect = 0;
  String _message = 'Connect letters to discover hidden words';
  bool _completedDialogShown = false;
  bool _timeUp = false;
  bool _dragging = false;

  bool get _isTimed => widget.mode == GameMode.timed;
  bool get _isDaily => widget.mode == GameMode.daily;
  String get _guess => _selection.map((int index) => _letters[index]).join();

  @override
  void initState() {
    super.initState();
    if (_isTimed) {
      _timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
        if (!mounted || _timeUp || _engine.isComplete) return;
        setState(() {
          _secondsLeft -= 1;
          if (_secondsLeft <= 0) {
            _secondsLeft = 0;
            _timeUp = true;
            _message = 'Time is up. Start another round when you are ready.';
            timer.cancel();
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _addLetter(int index) {
    if (_timeUp || _engine.isComplete || _selection.contains(index)) return;
    setState(() {
      _selection.add(index);
      _message = _guess;
    });
  }

  void _setSwipeSelection(List<int> indices) {
    if (_timeUp || _engine.isComplete) return;
    setState(() {
      _selection
        ..clear()
        ..addAll(indices);
      _message = _guess;
    });
  }

  Future<void> _submitGuess() async {
    if (_timeUp || _engine.isComplete) return;
    final String guess = _guess;
    if (guess.length < 3) {
      setState(() {
        _message = 'Try a word with at least 3 letters';
        _selection.clear();
      });
      return;
    }
    final GuessResult result = _engine.submit(guess);
    setState(() {
      switch (result) {
        case GuessResult.found:
          _message = 'Nice find! Your board is growing.';
          break;
        case GuessResult.alreadyFound:
          _message = 'You already found $guess';
          break;
        case GuessResult.tooShort:
          _message = 'That word needs a few more letters';
          break;
        case GuessResult.invalid:
          _incorrect += 1;
          _message = 'Not on this board. Try another combination.';
          break;
        case GuessResult.bonus:
          _message = 'Bonus word! Your vocabulary is growing.';
          break;
      }
      _selection.clear();
    });
    if (result == GuessResult.bonus && !_progress.completedPuzzleIds.contains(widget.puzzle.id)) {
      final ProgressData next = _progress.copyWith(coins: _progress.coins + 2, xp: _progress.xp + 5);
      _progress = next;
      await widget.onProgressUpdated(next);
    }
    if (result == GuessResult.found && _engine.isComplete) await _finishPuzzle();
  }

  Future<void> _finishPuzzle() async {
    if (_completedDialogShown) return;
    _completedDialogShown = true;
    _timer?.cancel();
    final String dailyKey = _dateKey(DateTime.now());
    final bool firstClear = !_progress.completedPuzzleIds.contains(widget.puzzle.id);
    final bool firstDaily = _isDaily && _progress.lastDailyKey != dailyKey;
    final int earnedCoins = (firstClear ? 25 + (_engine.totalWords * 3) : 0) + (firstDaily ? 35 : 0);
    final int earnedXp = firstClear ? 70 + (_engine.totalWords * 8) : 0;
    final List<String> completed = firstClear
        ? <String>{..._progress.completedPuzzleIds, widget.puzzle.id}.toList()
        : _progress.completedPuzzleIds;
    final ProgressData next = _progress.copyWith(
      currentLevel: (_isDaily || !firstClear) ? _progress.currentLevel : _progress.currentLevel + 1,
      coins: _progress.coins + earnedCoins,
      xp: _progress.xp + earnedXp,
      streak: firstDaily ? _nextStreak(_progress) : _progress.streak,
      lastDailyKey: firstDaily ? dailyKey : _progress.lastDailyKey,
      completedPuzzleIds: completed,
      totalWordsFound: _progress.totalWordsFound + (firstClear ? _engine.totalWords : 0),
      totalCorrect: _progress.totalCorrect + (firstClear ? _engine.totalWords : 0),
      totalIncorrect: _progress.totalIncorrect + _incorrect,
    );
    _progress = next;
    if (mounted) setState(() {});
    await widget.onProgressUpdated(next);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => AlertDialog(
        icon: const Icon(Icons.celebration_rounded, color: LexitraPalette.gold, size: 42),
        title: const Text('Puzzle complete!'),
        content: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Text(firstClear ? 'Every word found. Beautiful work.' : 'You have already earned the first-clear reward for this puzzle.'),
          const SizedBox(height: 15),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: <Widget>[
            _RewardStat(value: '+$earnedCoins', label: 'COINS', color: LexitraPalette.gold),
            _RewardStat(value: '+$earnedXp', label: 'XP', color: LexitraPalette.mint),
          ]),
        ]),
        actions: <Widget>[
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Lovely!')),
        ],
      ),
    );
  }

  int _nextStreak(ProgressData progress) {
    if (progress.lastDailyKey.isEmpty) return 1;
    final DateTime previous = DateTime.tryParse(progress.lastDailyKey) ?? DateTime.now();
    final DateTime today = DateTime.now();
    final int gap = DateTime(today.year, today.month, today.day).difference(DateTime(previous.year, previous.month, previous.day)).inDays;
    return gap == 1 ? progress.streak + 1 : 1;
  }

  String _dateKey(DateTime date) => '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> _useHint() async {
    if (_timeUp || _engine.isComplete) return;
    const int cost = 45;
    final String? word = _engine.nextHint();
    if (word == null) return;
    final bool useInventory = _progress.hintInventory > 0;
    if (!useInventory && _progress.coins < cost) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not enough coins. Visit the tool shop or complete a level.')));
      return;
    }
    final ProgressData next = _progress.copyWith(
      coins: useInventory ? _progress.coins : _progress.coins - cost,
      hintInventory: useInventory ? _progress.hintInventory - 1 : _progress.hintInventory,
      totalHintsUsed: _progress.totalHintsUsed + 1,
    );
    _progress = next;
    _revealed.add(word);
    // Revealed words count as found so hint usage cannot soft-lock a board.
    _engine.submit(word);
    setState(() => _message = 'Hint revealed: $word');
    await widget.onProgressUpdated(next);
    if (_engine.isComplete) await _finishPuzzle();
  }

  void _shuffleLetters() {
    setState(() {
      _letters.shuffle(math.Random());
      _selection.clear();
      _message = 'Letters shuffled';
    });
  }

  void _clearSelection() => setState(() => _selection.clear());

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color muted = Theme.of(context).hintColor;
    final List<String> words = widget.puzzle.playableWords;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Navigator.of(context).maybePop(), icon: const Icon(Icons.arrow_back_rounded)),
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(widget.puzzle.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          Text('LEVEL ${_progress.currentLevel}  ·  ${widget.mode.name.toUpperCase()}', style: TextStyle(fontSize: 9, color: muted, letterSpacing: 1.2, fontWeight: FontWeight.w700)),
        ]),
        actions: <Widget>[
          Padding(padding: const EdgeInsets.only(right: 14), child: Center(child: _SmallPill(icon: Icons.monetization_on_rounded, text: '${_progress.coins}', color: LexitraPalette.gold))),
        ],
      ),
      body: SafeArea(child: Column(children: <Widget>[
        Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 8), child: Row(children: <Widget>[
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(_isDaily ? 'TODAY’S WORD QUEST' : 'FIND EVERY HIDDEN WORD', style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text('${_engine.foundWords.length} / ${_engine.totalWords} words discovered', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ])),
          if (_isTimed) _SmallPill(icon: Icons.timer_outlined, text: '${_secondsLeft}s', color: _secondsLeft < 25 ? LexitraPalette.coral : LexitraPalette.gold),
          if (!_isTimed) _SmallPill(icon: Icons.auto_awesome, text: '${(_engine.totalWords - _engine.foundWords.length)} left', color: LexitraPalette.violetBright),
        ])),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: _engine.foundWords.length / _engine.totalWords, minHeight: 6, backgroundColor: Theme.of(context).dividerColor.withValues(alpha: 0.15), color: LexitraPalette.mint))),
        Padding(padding: const EdgeInsets.fromLTRB(20, 13, 20, 8), child: AnimatedSwitcher(duration: const Duration(milliseconds: 180), child: Container(
          key: ValueKey<String>(_message),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: dark ? const Color(0xFF252D4B) : const Color(0xFFEAE7FA), borderRadius: BorderRadius.circular(13)),
          child: Text(_message, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: dark ? const Color(0xFFE7E4FF) : const Color(0xFF554B8C), fontWeight: FontWeight.w600)),
        ))),
        Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: _WordBoard(
          words: words,
          found: <String>{..._engine.foundWords, ..._revealed},
          dark: dark,
        ))),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
          _ToolButton(icon: Icons.shuffle_rounded, label: 'Shuffle', onTap: _shuffleLetters),
          const SizedBox(width: 15),
          _ToolButton(icon: Icons.lightbulb_outline_rounded, label: _progress.hintInventory > 0 ? 'Hint · free' : 'Hint · 45', onTap: _useHint, accent: LexitraPalette.gold),
          const SizedBox(width: 15),
          _ToolButton(icon: Icons.auto_awesome_rounded, label: 'Coach', onTap: () => Navigator.of(context).push<void>(MaterialPageRoute<void>(builder: (BuildContext context) => CoachScreen(progress: _progress))), accent: LexitraPalette.mint),
        ]),
        const SizedBox(height: 6),
        SizedBox(
          height: 238,
          child: WheelWidget(
            letters: _letters,
            selectedIndexes: _selection,
            onTapLetter: _addLetter,
            onSwipeSelection: _setSwipeSelection,
            onSwipeEnd: _submitGuess,
          ),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(28, 0, 28, 12), child: Row(children: <Widget>[
          Expanded(child: OutlinedButton.icon(onPressed: _clearSelection, icon: const Icon(Icons.backspace_outlined, size: 16), label: const Text('Clear'))),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: FilledButton.icon(onPressed: _submitGuess, icon: const Icon(Icons.check_rounded, size: 18), label: const Text('Submit word'))),
        ])),
      ])),
    );
  }
}

class _WordBoard extends StatelessWidget {
  const _WordBoard({required this.words, required this.found, required this.dark});
  final List<String> words;
  final Set<String> found;
  final bool dark;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (BuildContext context, BoxConstraints constraints) {
    final int columns = constraints.maxWidth > 390 ? 2 : 1;
    return GridView.builder(
      itemCount: words.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, mainAxisSpacing: 8, crossAxisSpacing: 9, mainAxisExtent: 43),
      itemBuilder: (BuildContext context, int index) {
        final String word = words[index];
        final bool solved = found.contains(word);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
          decoration: BoxDecoration(
            color: solved ? LexitraPalette.mint.withValues(alpha: dark ? 0.13 : 0.19) : Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: solved ? LexitraPalette.mint.withValues(alpha: 0.6) : Theme.of(context).dividerColor.withValues(alpha: 0.12)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: List<Widget>.generate(word.length, (int i) => Container(
            width: word.length > 6 ? 17 : 20,
            height: 29,
            margin: const EdgeInsets.symmetric(horizontal: 1.3),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: solved ? LexitraPalette.mint.withValues(alpha: 0.2) : (dark ? const Color(0xFF29314D) : const Color(0xFFECECF5)), borderRadius: BorderRadius.circular(5)),
            child: Text(solved ? word[i] : '', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: LexitraPalette.mint)),
          ))),
        );
      },
    );
  });
}

class WheelWidget extends StatelessWidget {
  const WheelWidget({super.key, required this.letters, required this.selectedIndexes, required this.onTapLetter, required this.onSwipeSelection, required this.onSwipeEnd});
  final List<String> letters;
  final List<int> selectedIndexes;
  final ValueChanged<int> onTapLetter;
  final ValueChanged<List<int>> onSwipeSelection;
  final VoidCallback onSwipeEnd;

  int? _hitTest(Offset point, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = math.min(size.width, size.height) * 0.34;
    final double nodeRadius = math.min(size.width, size.height) * 0.115;
    for (int index = 0; index < letters.length; index += 1) {
      final double angle = (-math.pi / 2) + ((2 * math.pi * index) / letters.length);
      final Offset node = center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      if ((point - node).distance <= nodeRadius * 1.15) return index;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (BuildContext context, BoxConstraints constraints) {
    final Size size = Size(constraints.maxWidth, constraints.maxHeight);
    final List<int> dragSelection = <int>[];
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (TapDownDetails details) {
        final int? index = _hitTest(details.localPosition, size);
        if (index != null) onTapLetter(index);
      },
      onPanStart: (DragStartDetails details) {
        dragSelection.clear();
        final int? index = _hitTest(details.localPosition, size);
        if (index != null) dragSelection.add(index);
        onSwipeSelection(List<int>.from(dragSelection));
      },
      onPanUpdate: (DragUpdateDetails details) {
        final int? index = _hitTest(details.localPosition, size);
        if (index != null && !dragSelection.contains(index)) {
          dragSelection.add(index);
          onSwipeSelection(List<int>.from(dragSelection));
        }
      },
      onPanEnd: (DragEndDetails details) => onSwipeEnd(),
      child: CustomPaint(
        size: size,
        painter: _WheelPainter(letters: List<String>.unmodifiable(letters), selectedIndexes: List<int>.unmodifiable(selectedIndexes), dark: Theme.of(context).brightness == Brightness.dark),
      ),
    );
  });
}

class _WheelPainter extends CustomPainter {
  _WheelPainter({required this.letters, required this.selectedIndexes, required this.dark});
  final List<String> letters;
  final List<int> selectedIndexes;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = math.min(size.width, size.height) * 0.34;
    final double nodeRadius = math.min(size.width, size.height) * 0.105;
    final Color ring = dark ? const Color(0xFF353D60) : const Color(0xFFD9D7E8);
    final Paint ringPaint = Paint()..color = ring..style = PaintingStyle.stroke..strokeWidth = 3;
    canvas.drawCircle(center, radius, ringPaint);
    final List<Offset> points = <Offset>[];
    for (int index = 0; index < letters.length; index += 1) {
      final double angle = (-math.pi / 2) + ((2 * math.pi * index) / letters.length);
      points.add(center + Offset(math.cos(angle) * radius, math.sin(angle) * radius));
    }
    if (selectedIndexes.length > 1) {
      final Path path = Path()..moveTo(points[selectedIndexes.first].dx, points[selectedIndexes.first].dy);
      for (final int index in selectedIndexes.skip(1)) {
        if (index >= 0 && index < points.length) path.lineTo(points[index].dx, points[index].dy);
      }
      canvas.drawPath(path, Paint()..color = LexitraPalette.mint.withValues(alpha: 0.65)..strokeWidth = 5..strokeCap = StrokeCap.round..style = PaintingStyle.stroke);
    }
    for (int index = 0; index < letters.length; index += 1) {
      final bool selected = selectedIndexes.contains(index);
      final Offset point = points[index];
      final Paint fill = Paint()..color = selected ? LexitraPalette.mint : (dark ? const Color(0xFF303958) : Colors.white);
      canvas.drawCircle(point, nodeRadius, Paint()..color = Colors.black.withValues(alpha: dark ? 0.16 : 0.06)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
      canvas.drawCircle(point, nodeRadius, fill);
      final Paint outline = Paint()
        ..color = (selected ? LexitraPalette.mint : (dark ? const Color(0xFF566080) : const Color(0xFFE3E1F1)))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;
      canvas.drawCircle(point, nodeRadius, outline);
      final TextPainter text = TextPainter(text: TextSpan(text: letters[index], style: TextStyle(color: selected ? const Color(0xFF102D31) : (dark ? Colors.white : LexitraPalette.ink), fontSize: nodeRadius * 0.9, fontWeight: FontWeight.w900)), textDirection: TextDirection.ltr)..layout();
      text.paint(canvas, point - Offset(text.width / 2, text.height / 2));
    }
    final TextPainter centre = TextPainter(text: TextSpan(text: 'LEXI', style: TextStyle(color: dark ? const Color(0xFF979FC2) : const Color(0xFF85839C), fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2)), textDirection: TextDirection.ltr)..layout();
    centre.paint(canvas, center - Offset(centre.width / 2, centre.height / 2));
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) => oldDelegate.letters != letters || oldDelegate.selectedIndexes != selectedIndexes || oldDelegate.dark != dark;
}

class _SmallPill extends StatelessWidget {
  const _SmallPill({required this.icon, required this.text, required this.color});
  final IconData icon;
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20)), child: Row(children: <Widget>[Icon(icon, size: 15, color: color), const SizedBox(width: 5), Text(text, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11))]));
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({required this.icon, required this.label, required this.onTap, this.accent = LexitraPalette.violetBright});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color accent;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(12), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5), child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
    Icon(icon, color: accent, size: 21), const SizedBox(height: 3), Text(label, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 9, fontWeight: FontWeight.w700)),
  ])));
}

class _RewardStat extends StatelessWidget {
  const _RewardStat({required this.value, required this.label, required this.color});
  final String value;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Column(children: <Widget>[Text(value, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w900)), Text(label, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.w800))]);
}
