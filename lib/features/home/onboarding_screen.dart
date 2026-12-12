import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onComplete});
  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const List<_IntroPage> _pages = <_IntroPage>[
    _IntroPage(icon: Icons.hub_rounded, title: 'Connect the letters', body: 'Swipe or tap around the letter wheel to uncover every hidden word.', color: LexitraPalette.violetBright),
    _IntroPage(icon: Icons.calendar_month_rounded, title: 'Make every day count', body: 'Try daily quests, race the clock, or slow down in Relax Mode.', color: LexitraPalette.mint),
    _IntroPage(icon: Icons.auto_awesome_rounded, title: 'Learn as you play', body: 'Use offline hints, word meanings and smart tips to grow your vocabulary.', color: LexitraPalette.gold),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _pages.length - 1) {
      widget.onComplete();
      return;
    }
    _controller.nextPage(duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(24, 20, 24, 26), child: Column(children: <Widget>[
      Row(children: <Widget>[
        const Text('LEXITRA', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
        const Spacer(),
        TextButton(onPressed: widget.onComplete, child: const Text('Skip')),
      ]),
      Expanded(child: PageView.builder(
        controller: _controller,
        itemCount: _pages.length,
        onPageChanged: (int page) => setState(() => _page = page),
        itemBuilder: (BuildContext context, int index) {
          final _IntroPage page = _pages[index];
          return Column(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
            Container(width: 176, height: 176, decoration: BoxDecoration(shape: BoxShape.circle, color: page.color.withValues(alpha: 0.12), border: Border.all(color: page.color.withValues(alpha: 0.28), width: 2)), child: Icon(page.icon, size: 78, color: page.color)),
            const SizedBox(height: 42),
            Text(page.title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, height: 1.15)),
            const SizedBox(height: 13),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 13), child: Text(page.body, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 14, height: 1.55))),
          ]);
        },
      )),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: List<Widget>.generate(_pages.length, (int index) => AnimatedContainer(duration: const Duration(milliseconds: 180), width: _page == index ? 24 : 7, height: 7, margin: const EdgeInsets.symmetric(horizontal: 4), decoration: BoxDecoration(color: _page == index ? LexitraPalette.violetBright : Theme.of(context).dividerColor, borderRadius: BorderRadius.circular(8))))),
      const SizedBox(height: 23),
      SizedBox(width: double.infinity, child: FilledButton(onPressed: _next, child: Text(_page == _pages.length - 1 ? 'Start playing' : 'Continue'))),
    ]))),
  );
}

class _IntroPage {
  const _IntroPage({required this.icon, required this.title, required this.body, required this.color});
  final IconData icon;
  final String title;
  final String body;
  final Color color;
}
