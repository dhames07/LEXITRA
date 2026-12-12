import 'package:flutter/material.dart';

import '../../core/models/progress.dart';
import '../../core/theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.progress});
  final ProgressData progress;

  @override
  Widget build(BuildContext context) {
    final int totalGames = progress.completedPuzzleIds.length;
    final List<_Achievement> achievements = <_Achievement>[
      _Achievement('First Discovery', 'Find your first word.', Icons.flag_rounded, progress.totalWordsFound >= 1),
      _Achievement('Word Collector', 'Discover 25 words.', Icons.collections_bookmark_rounded, progress.totalWordsFound >= 25),
      _Achievement('Puzzle Starter', 'Complete 3 puzzles.', Icons.extension_rounded, totalGames >= 3),
      _Achievement('Daily Rhythm', 'Build a 3-day streak.', Icons.local_fire_department_rounded, progress.streak >= 3),
      _Achievement('Brain Builder', 'Reach player level 5.', Icons.psychology_rounded, progress.playerLevel >= 5),
      _Achievement('Word Explorer', 'Discover 100 words.', Icons.explore_rounded, progress.totalWordsFound >= 100),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Player profile', style: TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(padding: const EdgeInsets.all(20), children: <Widget>[
        Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: <Color>[Color(0xFF453A91), Color(0xFF8068E4)]), borderRadius: BorderRadius.circular(23)), child: Row(children: <Widget>[
          Container(width: 62, height: 62, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), shape: BoxShape.circle, border: Border.all(color: Colors.white.withValues(alpha: 0.2))), child: const Icon(Icons.person_rounded, color: Colors.white, size: 34)),
          const SizedBox(width: 15),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            const Text('Word Adventurer', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
            Text('LEVEL ${progress.playerLevel}  ·  ${progress.xp} TOTAL XP', style: const TextStyle(color: Color(0xFFE0DAFF), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
          ])),
        ])),
        const SizedBox(height: 18),
        Row(children: <Widget>[
          Expanded(child: _StatCard(value: '$totalGames', label: 'PUZZLES CLEARED', icon: Icons.check_circle_rounded)),
          const SizedBox(width: 9),
          Expanded(child: _StatCard(value: '${progress.totalWordsFound}', label: 'WORDS FOUND', icon: Icons.spellcheck_rounded)),
          const SizedBox(width: 9),
          Expanded(child: _StatCard(value: '${progress.streak}', label: 'DAY STREAK', icon: Icons.local_fire_department_rounded)),
        ]),
        const SizedBox(height: 24),
        Text('Achievements', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        ...achievements.map((_Achievement item) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16)), child: Row(children: <Widget>[
          Container(width: 42, height: 42, decoration: BoxDecoration(color: (item.unlocked ? LexitraPalette.gold : Theme.of(context).hintColor).withValues(alpha: 0.14), borderRadius: BorderRadius.circular(13)), child: Icon(item.icon, color: item.unlocked ? LexitraPalette.gold : Theme.of(context).hintColor)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            Text(item.description, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11)),
          ])),
          Icon(item.unlocked ? Icons.verified_rounded : Icons.lock_outline_rounded, color: item.unlocked ? LexitraPalette.mint : Theme.of(context).hintColor, size: 20),
        ])))),
      ]),
    );
  }
}

class _Achievement {
  const _Achievement(this.title, this.description, this.icon, this.unlocked);
  final String title;
  final String description;
  final IconData icon;
  final bool unlocked;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label, required this.icon});
  final String value;
  final String label;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 5), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(15)), child: Column(children: <Widget>[
    Icon(icon, color: LexitraPalette.violetBright, size: 18), const SizedBox(height: 6),
    Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 19)),
    Text(label, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor, fontWeight: FontWeight.w800, fontSize: 7)),
  ]));
}
