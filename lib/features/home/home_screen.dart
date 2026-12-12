import 'package:flutter/material.dart';

import '../../core/data/puzzle_catalog.dart';
import '../../core/models/progress.dart';
import '../../core/models/puzzle.dart';
import '../../core/theme/app_theme.dart';
import '../coach/coach_screen.dart';
import '../game/game_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import '../shop/shop_screen.dart';
import '../word_search/word_search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.progress, required this.onProgressChanged});

  final ProgressData progress;
  final Future<void> Function(ProgressData) onProgressChanged;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ProgressData _progress = widget.progress;

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) _progress = widget.progress;
  }

  Future<void> _update(ProgressData next) async {
    if (!mounted) return;
    setState(() => _progress = next);
    await widget.onProgressChanged(next);
  }

  Future<void> _openGame(GameMode mode) async {
    final DateTime now = DateTime.now();
    final Puzzle puzzle = switch (mode) {
      GameMode.daily => PuzzleCatalog.daily(now),
      GameMode.expert => PuzzleCatalog.byLevel(_progress.currentLevel, expert: true),
      _ => PuzzleCatalog.byLevel(_progress.currentLevel),
    };
    await Navigator.of(context).push<void>(MaterialPageRoute<void>(
      builder: (BuildContext context) => GameScreen(
        puzzle: puzzle,
        mode: mode,
        progress: _progress,
        onProgressUpdated: _update,
      ),
    ));
  }

  Future<void> _openWordSearch() async {
    await Navigator.of(context).push<void>(MaterialPageRoute<void>(
      builder: (BuildContext context) => WordSearchScreen(
        puzzle: PuzzleCatalog.byLevel(_progress.currentLevel),
        progress: _progress,
        onProgressUpdated: _update,
      ),
    ));
  }

  Future<void> _push(Widget screen) async {
    await Navigator.of(context).push<void>(MaterialPageRoute<void>(builder: (BuildContext context) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color muted = dark ? const Color(0xFFADB5D0) : const Color(0xFF74788D);
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              sliver: SliverList.list(children: <Widget>[
                Row(
                  children: <Widget>[
                    const _BrandMark(),
                    const SizedBox(width: 11),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                      Text('LEXITRA', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 2.2)),
                      Text('THE WORD ADVENTURE', style: TextStyle(color: muted, fontSize: 9, letterSpacing: 1.6, fontWeight: FontWeight.w700)),
                    ]),
                    const Spacer(),
                    _TopPill(icon: Icons.monetization_on_rounded, label: '${_progress.coins}', color: LexitraPalette.gold),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      tooltip: 'Settings',
                      onPressed: () => _push(SettingsScreen(progress: _progress, onProgressUpdated: _update)),
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                _GreetingCard(progress: _progress),
                const SizedBox(height: 22),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[
                  Text('Your next move', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  Text('LEVEL ${_progress.currentLevel}', style: TextStyle(color: LexitraPalette.violetBright, fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 1)),
                ]),
                const SizedBox(height: 12),
                _ContinueCard(onTap: () => _openGame(GameMode.classic), level: _progress.currentLevel),
                const SizedBox(height: 24),
                Text('Choose your adventure', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 11,
                  crossAxisSpacing: 11,
                  childAspectRatio: 1.42,
                  children: <Widget>[
                    _ModeCard(icon: Icons.grid_view_rounded, title: 'Daily Challenge', subtitle: 'A fresh puzzle every day', tint: LexitraPalette.mint, onTap: () => _openGame(GameMode.daily)),
                    _ModeCard(icon: Icons.bolt_rounded, title: 'Timed Rush', subtitle: 'Beat the clock', tint: LexitraPalette.gold, onTap: () => _openGame(GameMode.timed)),
                    _ModeCard(icon: Icons.spa_rounded, title: 'Relax Mode', subtitle: 'No timer, just words', tint: LexitraPalette.violetBright, onTap: () => _openGame(GameMode.relax)),
                    _ModeCard(icon: Icons.search_rounded, title: 'Word Search', subtitle: 'Find words in the grid', tint: LexitraPalette.coral, onTap: _openWordSearch),
                    _ModeCard(icon: Icons.workspace_premium_rounded, title: 'Expert Mode', subtitle: 'For sharp minds', tint: const Color(0xFFF0A1D0), onTap: () => _openGame(GameMode.expert)),
                    _ModeCard(icon: Icons.auto_awesome_rounded, title: 'AI Coach', subtitle: 'Hints that teach', tint: LexitraPalette.mint, onTap: () => _push(CoachScreen(progress: _progress))),
                  ],
                ),
                const SizedBox(height: 24),
                Row(children: <Widget>[
                  Expanded(child: _MiniAction(icon: Icons.emoji_events_rounded, title: 'Achievements', subtitle: 'Your milestones', onTap: () => _push(ProfileScreen(progress: _progress)))),
                  const SizedBox(width: 10),
                  Expanded(child: _MiniAction(icon: Icons.storefront_rounded, title: 'Hint Shop', subtitle: 'Spend coins on clues', onTap: () => _push(ShopScreen(progress: _progress, onProgressUpdated: _update)))),
                ]),
                const SizedBox(height: 22),
                Center(child: Text('PLAY SMART. THINK DIFFERENT.', style: TextStyle(color: muted, fontSize: 10, letterSpacing: 1.8, fontWeight: FontWeight.w700))),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) => Container(
    width: 46,
    height: 46,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(15),
      gradient: const LinearGradient(colors: <Color>[Color(0xFFA89AFF), Color(0xFF7156E8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      boxShadow: <BoxShadow>[BoxShadow(color: LexitraPalette.violet.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6))],
    ),
    child: const Center(child: Text('L', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900, height: 1))),
  );
}

class _TopPill extends StatelessWidget {
  const _TopPill({required this.icon, required this.label, required this.color});
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
    decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(30), border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.15))),
    child: Row(children: <Widget>[Icon(icon, size: 16, color: color), const SizedBox(width: 5), Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12))]),
  );
}

class _GreetingCard extends StatelessWidget {
  const _GreetingCard({required this.progress});
  final ProgressData progress;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(19),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(25),
      gradient: const LinearGradient(colors: <Color>[Color(0xFF4A3C9C), Color(0xFF7861D9), Color(0xFF927DEB)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      boxShadow: <BoxShadow>[BoxShadow(color: LexitraPalette.violet.withValues(alpha: 0.22), blurRadius: 24, offset: const Offset(0, 10))],
    ),
    child: Row(children: <Widget>[
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        const Text('A sharper mind\nstarts with one word.', style: TextStyle(color: Colors.white, fontSize: 21, height: 1.16, fontWeight: FontWeight.w900)),
        const SizedBox(height: 9),
        Text('You are on a ${progress.streak}-day streak. Keep it going!', style: const TextStyle(color: Color(0xFFE0DAFF), fontSize: 11, height: 1.45)),
        const SizedBox(height: 14),
        Row(children: <Widget>[
          const Icon(Icons.auto_awesome, color: LexitraPalette.gold, size: 15),
          const SizedBox(width: 5),
          Text('LEVEL ${progress.playerLevel}  ·  ${progress.xpInCurrentLevel}/250 XP', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.7)),
        ]),
        const SizedBox(height: 7),
        ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: progress.xpInCurrentLevel / 250, minHeight: 5, backgroundColor: Colors.white.withValues(alpha: 0.22), color: LexitraPalette.mint)),
      ])),
      const SizedBox(width: 8),
      const _WordOrb(),
    ]),
  );
}

class _WordOrb extends StatelessWidget {
  const _WordOrb();
  @override
  Widget build(BuildContext context) => SizedBox(width: 94, height: 100, child: Stack(alignment: Alignment.center, children: <Widget>[
    Container(width: 78, height: 78, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.12), border: Border.all(color: Colors.white.withValues(alpha: 0.22)))),
    const Positioned(top: 8, left: 13, child: _OrbLetter('L', 19)),
    const Positioned(top: 23, right: 8, child: _OrbLetter('E', 15)),
    const Positioned(bottom: 14, left: 11, child: _OrbLetter('X', 18)),
    const Positioned(bottom: 4, right: 12, child: _OrbLetter('A', 14)),
    const Icon(Icons.auto_awesome, color: LexitraPalette.gold, size: 28),
  ]));
}

class _OrbLetter extends StatelessWidget {
  const _OrbLetter(this.letter, this.size);
  final String letter;
  final double size;
  @override
  Widget build(BuildContext context) => Text(letter, style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: size, fontWeight: FontWeight.w900));
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.onTap, required this.level});
  final VoidCallback onTap;
  final int level;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).cardColor,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(padding: const EdgeInsets.all(15), child: Row(children: <Widget>[
        Container(width: 47, height: 47, decoration: BoxDecoration(color: LexitraPalette.mint.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.play_arrow_rounded, color: LexitraPalette.mint, size: 30)),
        const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          const Text('Continue your journey', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Level $level  ·  Pick up where you left off', style: TextStyle(color: Theme.of(context).hintColor, fontSize: 11)),
        ])),
        const Icon(Icons.arrow_forward_ios_rounded, size: 15),
      ])),
    ),
  );
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.icon, required this.title, required this.subtitle, required this.tint, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final Color tint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).cardColor,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(borderRadius: BorderRadius.circular(20), onTap: onTap, child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[
      Container(width: 37, height: 37, decoration: BoxDecoration(color: tint.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: tint, size: 21)),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        const SizedBox(height: 3),
        Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10)),
      ]),
    ]))),
  );
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).cardColor,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18), child: Padding(padding: const EdgeInsets.all(13), child: Row(children: <Widget>[
      Icon(icon, color: LexitraPalette.gold, size: 24), const SizedBox(width: 9),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
        Text(subtitle, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 10)),
      ])),
    ]))),
  );
}
