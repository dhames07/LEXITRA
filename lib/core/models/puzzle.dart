enum GameMode { classic, relax, timed, daily, expert }

class Puzzle {
  const Puzzle({
    required this.id,
    required this.title,
    required this.letters,
    required this.words,
    required this.difficulty,
    this.theme = 'Everyday',
    this.expertWords = const <String>[],
  });

  final String id;
  final String title;
  final String letters;
  final List<String> words;
  final int difficulty;
  final String theme;
  final List<String> expertWords;

  List<String> get playableWords => expertWords.isNotEmpty ? expertWords : words;
}
