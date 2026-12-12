import 'package:flutter_test/flutter_test.dart';
import 'package:lexitra/core/models/progress.dart';

void main() {
  test('progress data survives a JSON round trip', () {
    const ProgressData initial = ProgressData(
      currentLevel: 12,
      coins: 340,
      hintInventory: 5,
      xp: 890,
      streak: 4,
      lastDailyKey: '2026-12-12',
      completedPuzzleIds: <String>['level_1', 'level_2'],
      totalWordsFound: 63,
      totalHintsUsed: 7,
      totalCorrect: 63,
      totalIncorrect: 4,
      darkMode: false,
      hasSeenOnboarding: true,
    );
    final ProgressData restored = ProgressData.fromJson(initial.toJson());
    expect(restored.currentLevel, initial.currentLevel);
    expect(restored.coins, initial.coins);
    expect(restored.hintInventory, initial.hintInventory);
    expect(restored.completedPuzzleIds, initial.completedPuzzleIds);
    expect(restored.darkMode, isFalse);
    expect(restored.hasSeenOnboarding, isTrue);
  });
}
