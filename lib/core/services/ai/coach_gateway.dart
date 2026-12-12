import '../../engine/adaptive_engine.dart';
import '../../models/puzzle.dart';

class CoachReply {
  const CoachReply({required this.message, this.suggestedWord});
  final String message;
  final String? suggestedWord;
}

abstract interface class CoachGateway {
  Future<CoachReply> getAdvice({required PlayerSignal signal, required Puzzle puzzle});
}

/// Fully offline coach. No network access, credentials, or paid service.
class OfflineCoachGateway implements CoachGateway {
  const OfflineCoachGateway();

  @override
  Future<CoachReply> getAdvice({required PlayerSignal signal, required Puzzle puzzle}) async {
    const AdaptiveEngine engine = AdaptiveEngine();
    final String? starter = puzzle.playableWords.where((String word) => word.length <= 5).firstOrNull;
    return CoachReply(message: engine.coachMessage(signal), suggestedWord: starter);
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
