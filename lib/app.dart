import 'package:flutter/material.dart';

import 'core/models/progress.dart';
import 'core/services/progress_store.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';
import 'features/home/onboarding_screen.dart';
import 'features/home/splash_screen.dart';

class LexitraApp extends StatefulWidget {
  const LexitraApp({super.key, required this.store, required this.initialProgress});

  final ProgressStore store;
  final ProgressData initialProgress;

  @override
  State<LexitraApp> createState() => _LexitraAppState();
}

class _LexitraAppState extends State<LexitraApp> {
  late ProgressData _progress = widget.initialProgress;
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 900), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  Future<void> _saveProgress(ProgressData next) async {
    setState(() => _progress = next);
    await widget.store.save(next);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LEXITRA',
      debugShowCheckedModeBanner: false,
      theme: _progress.darkMode ? LexitraTheme.dark() : LexitraTheme.light(),
      home: _showSplash
          ? const SplashScreen()
          : (!_progress.hasSeenOnboarding
              ? OnboardingScreen(onComplete: () => _saveProgress(_progress.copyWith(hasSeenOnboarding: true)))
              : HomeScreen(progress: _progress, onProgressChanged: _saveProgress)),
    );
  }
}
