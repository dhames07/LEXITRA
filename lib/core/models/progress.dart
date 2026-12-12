class ProgressData {
  const ProgressData({
    this.currentLevel = 1,
    this.coins = 120,
    this.hintInventory = 2,
    this.xp = 0,
    this.streak = 0,
    this.lastDailyKey = '',
    this.completedPuzzleIds = const <String>[],
    this.totalWordsFound = 0,
    this.totalHintsUsed = 0,
    this.totalCorrect = 0,
    this.totalIncorrect = 0,
    this.darkMode = true,
    this.soundEnabled = true,
    this.hasSeenOnboarding = false,
  });

  final int currentLevel;
  final int coins;
  final int hintInventory;
  final int xp;
  final int streak;
  final String lastDailyKey;
  final List<String> completedPuzzleIds;
  final int totalWordsFound;
  final int totalHintsUsed;
  final int totalCorrect;
  final int totalIncorrect;
  final bool darkMode;
  final bool soundEnabled;
  final bool hasSeenOnboarding;

  int get playerLevel => (xp ~/ 250) + 1;
  int get xpInCurrentLevel => xp % 250;

  ProgressData copyWith({
    int? currentLevel,
    int? coins,
    int? hintInventory,
    int? xp,
    int? streak,
    String? lastDailyKey,
    List<String>? completedPuzzleIds,
    int? totalWordsFound,
    int? totalHintsUsed,
    int? totalCorrect,
    int? totalIncorrect,
    bool? darkMode,
    bool? soundEnabled,
    bool? hasSeenOnboarding,
  }) => ProgressData(
    currentLevel: currentLevel ?? this.currentLevel,
    coins: coins ?? this.coins,
    hintInventory: hintInventory ?? this.hintInventory,
    xp: xp ?? this.xp,
    streak: streak ?? this.streak,
    lastDailyKey: lastDailyKey ?? this.lastDailyKey,
    completedPuzzleIds: completedPuzzleIds ?? this.completedPuzzleIds,
    totalWordsFound: totalWordsFound ?? this.totalWordsFound,
    totalHintsUsed: totalHintsUsed ?? this.totalHintsUsed,
    totalCorrect: totalCorrect ?? this.totalCorrect,
    totalIncorrect: totalIncorrect ?? this.totalIncorrect,
    darkMode: darkMode ?? this.darkMode,
    soundEnabled: soundEnabled ?? this.soundEnabled,
    hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
  );

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 1,
    'currentLevel': currentLevel,
    'coins': coins,
    'hintInventory': hintInventory,
    'xp': xp,
    'streak': streak,
    'lastDailyKey': lastDailyKey,
    'completedPuzzleIds': completedPuzzleIds,
    'totalWordsFound': totalWordsFound,
    'totalHintsUsed': totalHintsUsed,
    'totalCorrect': totalCorrect,
    'totalIncorrect': totalIncorrect,
    'darkMode': darkMode,
    'soundEnabled': soundEnabled,
    'hasSeenOnboarding': hasSeenOnboarding,
  };

  factory ProgressData.fromJson(Map<String, dynamic> json) => ProgressData(
    currentLevel: _asInt(json['currentLevel'], 1),
    coins: _asInt(json['coins'], 120),
    hintInventory: _asInt(json['hintInventory'], 2),
    xp: _asInt(json['xp'], 0),
    streak: _asInt(json['streak'], 0),
    lastDailyKey: json['lastDailyKey'] as String? ?? '',
    completedPuzzleIds: (json['completedPuzzleIds'] as List<dynamic>? ?? const <dynamic>[]).whereType<String>().toList(),
    totalWordsFound: _asInt(json['totalWordsFound'], 0),
    totalHintsUsed: _asInt(json['totalHintsUsed'], 0),
    totalCorrect: _asInt(json['totalCorrect'], 0),
    totalIncorrect: _asInt(json['totalIncorrect'], 0),
    darkMode: json['darkMode'] as bool? ?? true,
    soundEnabled: json['soundEnabled'] as bool? ?? true,
    hasSeenOnboarding: json['hasSeenOnboarding'] as bool? ?? false,
  );

  static int _asInt(Object? value, int fallback) => value is int ? value : fallback;
}
