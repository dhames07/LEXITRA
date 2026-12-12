import 'package:flutter/material.dart';

import '../../core/engine/adaptive_engine.dart';
import '../../core/engine/offline_lexicon.dart';
import '../../core/models/progress.dart';
import '../../core/theme/app_theme.dart';

class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key, required this.progress});
  final ProgressData progress;

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  final TextEditingController _wordController = TextEditingController();
  String? _definition;
  String _searchedWord = '';

  @override
  void dispose() {
    _wordController.dispose();
    super.dispose();
  }

  void _explainWord() {
    final String word = _wordController.text.trim().toUpperCase();
    if (word.isEmpty) return;
    setState(() {
      _searchedWord = word;
      _definition = OfflineLexicon.explain(word) ?? 'That word is not in the built-in mini dictionary yet. The puzzle engine can still validate words from its level pack.';
    });
  }

  @override
  Widget build(BuildContext context) {
    const AdaptiveEngine adaptive = AdaptiveEngine();
    final ProgressData progress = widget.progress;
    final PlayerSignal signal = PlayerSignal(
      correct: progress.totalCorrect,
      incorrect: progress.totalIncorrect,
      hints: progress.totalHintsUsed,
      seconds: 90,
    );
    final int recommendedDifficulty = adaptive.recommendDifficulty(signal);
    final String advice = adaptive.coachMessage(signal);
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('LEXI Coach', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(padding: const EdgeInsets.all(20), children: <Widget>[
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(gradient: const LinearGradient(colors: <Color>[Color(0xFF3B377F), Color(0xFF6554B8)]), borderRadius: BorderRadius.circular(24)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Row(children: <Widget>[
            Container(width: 42, height: 42, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.auto_awesome_rounded, color: LexitraPalette.gold, size: 24)),
            const SizedBox(width: 11),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text('Your offline word coach', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
              Text('Helpful patterns. No internet required.', style: TextStyle(color: Color(0xFFDAD5FF), fontSize: 11)),
            ])),
          ]),
          const SizedBox(height: 20),
          Text(advice, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.45, fontWeight: FontWeight.w600)),
        ])),
        const SizedBox(height: 22),
        Text('Your learning snapshot', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Row(children: <Widget>[
          Expanded(child: _CoachMetric(value: '${progress.totalWordsFound}', label: 'WORDS FOUND', icon: Icons.spellcheck_rounded)),
          const SizedBox(width: 10),
          Expanded(child: _CoachMetric(value: '${progress.totalHintsUsed}', label: 'HINTS USED', icon: Icons.lightbulb_outline_rounded)),
          const SizedBox(width: 10),
          Expanded(child: _CoachMetric(value: '${progress.playerLevel}', label: 'PLAYER LVL', icon: Icons.stars_rounded)),
        ]),
        const SizedBox(height: 22),
        Text('Word meaning', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 9),
        Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(17)), child: Column(children: <Widget>[
          TextField(
            controller: _wordController,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _explainWord(),
            decoration: InputDecoration(hintText: 'Type a word, e.g. PLANET', isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
          ),
          const SizedBox(height: 8),
          SizedBox(width: double.infinity, child: FilledButton.tonalIcon(onPressed: _explainWord, icon: const Icon(Icons.menu_book_rounded, size: 17), label: const Text('Explain word'))),
          if (_definition != null) ...<Widget>[
            const Divider(height: 20),
            Align(alignment: Alignment.centerLeft, child: Text(_searchedWord, style: const TextStyle(color: LexitraPalette.mint, fontWeight: FontWeight.w900, letterSpacing: 1))),
            const SizedBox(height: 5),
            Align(alignment: Alignment.centerLeft, child: Text(_definition!, style: TextStyle(color: dark ? const Color(0xFFDDE2F7) : const Color(0xFF4D526A), fontSize: 12, height: 1.45))),
          ],
        ])),
        const SizedBox(height: 22),
        Text('Recommended next step', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(19), border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.15))), child: Row(children: <Widget>[
          const Icon(Icons.trending_up_rounded, color: LexitraPalette.mint, size: 28),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text('Difficulty ${recommendedDifficulty.clamp(1, 5)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            Text('A suitable next challenge based on your recorded puzzle accuracy.', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11, height: 1.4)),
          ])),
        ])),
        const SizedBox(height: 22),
        Text('Three techniques to try', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        const _CoachTip(number: '01', title: 'Scan the endings', body: 'Look for common pairs such as ER, ED, ES, or LY before trying longer words.'),
        const _CoachTip(number: '02', title: 'Build from the middle', body: 'Choose a less obvious letter first. It can expose combinations you may miss when reading left to right.'),
        const _CoachTip(number: '03', title: 'Use hints as lessons', body: 'A hint costs coins when your free inventory is empty. Before using one, say the letters out loud and try two starting letters.'),
        const SizedBox(height: 18),
        Text('About this coach', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        Text('LEXI Coach currently uses transparent, rules-based offline logic and a small built-in vocabulary. It does not call a remote AI model or pretend that simple randomization is artificial intelligence. Online AI can be added later behind a secure backend.', style: TextStyle(color: dark ? const Color(0xFFB9C0D8) : const Color(0xFF62677D), fontSize: 12, height: 1.5)),
      ]),
    );
  }
}

class _CoachMetric extends StatelessWidget {
  const _CoachMetric({required this.value, required this.label, required this.icon});
  final String value;
  final String label;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16)), child: Column(children: <Widget>[
    Icon(icon, color: LexitraPalette.violetBright, size: 19), const SizedBox(height: 7),
    Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
    Text(label, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
  ]));
}

class _CoachTip extends StatelessWidget {
  const _CoachTip({required this.number, required this.title, required this.body});
  final String number;
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
    Text(number, style: const TextStyle(color: LexitraPalette.violetBright, fontWeight: FontWeight.w900, fontSize: 12)), const SizedBox(width: 13),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)), const SizedBox(height: 4),
      Text(body, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11, height: 1.45)),
    ])),
  ])));
}
