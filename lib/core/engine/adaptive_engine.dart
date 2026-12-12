import '../models/puzzle.dart';

class PlayerSignal {
  const PlayerSignal({required this.correct, required this.incorrect, required this.hints, required this.seconds});

  final int correct;
  final int incorrect;
  final int hints;
  final int seconds;

  double get accuracy {
    final int attempts = correct + incorrect;
    return attempts == 0 ? 0.65 : correct / attempts;
  }
}

/// Transparent rules-based adaptation, not a neural network or a paid AI API.
class AdaptiveEngine {
  const AdaptiveEngine();

  int recommendDifficulty(PlayerSignal signal) {
    if (signal.accuracy >= 0.9 && signal.hints <= 1 && signal.seconds < 100) return 4;
    if (signal.accuracy >= 0.78 && signal.hints <= 2) return 3;
    if (signal.accuracy < 0.48 || signal.hints >= 4) return 1;
    return 2;
  }

  String coachMessage(PlayerSignal signal) {
    if (signal.accuracy < 0.5) return 'Try spotting short words first. Small wins reveal the letter patterns that unlock longer answers.';
    if (signal.hints >= 3) return 'You are learning the letter set. Pause and look for common endings such as -ER, -ED or -ING.';
    if (signal.accuracy > 0.88) return 'You are building excellent momentum. A slightly tougher word set should feel like a good next step.';
    return 'Nice progress. Change your first-letter focus and scan the wheel for a new combination.';
  }

  Puzzle recommendation(List<Puzzle> catalog, PlayerSignal signal) {
    final int target = recommendDifficulty(signal);
    return catalog.firstWhere(
      (Puzzle puzzle) => puzzle.difficulty == target,
      orElse: () => catalog.first,
    );
  }
}
