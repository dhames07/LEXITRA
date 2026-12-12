import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: LexitraPalette.midnight,
    body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
      TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.75, end: 1),
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutBack,
        builder: (BuildContext context, double value, Widget? child) => Transform.scale(scale: value, child: child),
        child: Container(width: 92, height: 92, decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), gradient: const LinearGradient(colors: <Color>[Color(0xFFA89AFF), Color(0xFF7156E8)], begin: Alignment.topLeft, end: Alignment.bottomRight), boxShadow: <BoxShadow>[BoxShadow(color: LexitraPalette.violet.withValues(alpha: 0.35), blurRadius: 28, offset: const Offset(0, 10))]), child: const Center(child: Text('L', style: TextStyle(fontSize: 59, height: 1, fontWeight: FontWeight.w900, color: Colors.white)))),
      ),
      const SizedBox(height: 21),
      const Text('LEXITRA', style: TextStyle(color: Colors.white, fontSize: 27, letterSpacing: 4, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      const Text('THE WORD ADVENTURE', style: TextStyle(color: Color(0xFFB8ACFF), fontSize: 10, letterSpacing: 2.1, fontWeight: FontWeight.w800)),
      const SizedBox(height: 38),
      const SizedBox(width: 110, child: LinearProgressIndicator(minHeight: 3, color: LexitraPalette.mint, backgroundColor: Color(0xFF303958))),
    ])),
  );
}
