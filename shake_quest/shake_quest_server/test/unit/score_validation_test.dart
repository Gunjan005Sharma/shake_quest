import 'package:shake_quest_server/src/generated/protocol.dart';
import 'package:shake_quest_server/src/scores/score_validation.dart';
import 'package:test/test.dart';

void main() {
  group('validateScoreSubmission', () {
    test('computes maximum possible score for 10s with 220ms cooldown', () {
      expect(shakeRoundDurationMs, 10000);
      expect(shakeCooldownMs, 220);
      expect(maxPossibleShakeScore, 46);
    });

    test('trims valid nicknames and accepts boundary lengths and scores', () {
      expect(validateScoreSubmission(nickname: '  Jo  ', score: 0), 'Jo');
      expect(
        validateScoreSubmission(
          nickname: 'ShakeChampion1234567',
          score: maxPossibleShakeScore,
        ),
        'ShakeChampion1234567',
      );
    });

    test('rejects empty, too-short, and too-long nicknames', () {
      for (final bad in ['', '   ', 'A', ' A ', 'ABCDEFGHIJKLMNOPQRSTU']) {
        expect(
          () => validateScoreSubmission(nickname: bad, score: 10),
          throwsA(isA<ScoreValidationException>()),
        );
      }
    });

    test('rejects negative scores and scores above maximum possible', () {
      for (final badScore in [-1, -100, maxPossibleShakeScore + 1, 999]) {
        expect(
          () => validateScoreSubmission(nickname: 'Bolt', score: badScore),
          throwsA(isA<ScoreValidationException>()),
        );
      }
    });
  });
}
