import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'score_validation.dart';

/// Endpoint for submitting ShakeQuest round scores.
class ScoreEndpoint extends Endpoint {
  /// Validates and persists a player's round score.
  ///
  /// The timestamp [Score.createdAt] is always assigned on the server (UTC).
  Future<Score> submitScore(
    Session session, {
    required String nickname,
    required int score,
  }) async {
    final trimmedNickname = validateScoreSubmission(
      nickname: nickname,
      score: score,
    );

    final entry = Score(
      nickname: trimmedNickname,
      score: score,
      createdAt: DateTime.now().toUtc(),
    );

    return Score.db.insertRow(session, entry);
  }
}
