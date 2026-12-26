import '../generated/protocol.dart';

const int minNicknameLength = 2;
const int maxNicknameLength = 20;
const int shakeRoundDurationMs = 10000;
const int shakeCooldownMs = 220;

/// Maximum shakes physically countable in 10 seconds with a 220 ms cooldown:
/// shakes at 0, 220, ..., 9900 ms = (10000 ~/ 220) + 1 = 46.
const int maxPossibleShakeScore = (shakeRoundDurationMs ~/ shakeCooldownMs) + 1;

/// Validates and normalizes a submitted score before persistence.
///
/// Returns the trimmed nickname when valid, or throws
/// [ScoreValidationException] with a clear message.
String validateScoreSubmission({
  required String nickname,
  required int score,
}) {
  final trimmedNickname = nickname.trim();
  final nicknameLength = trimmedNickname.runes.length;
  if (nicknameLength < minNicknameLength ||
      nicknameLength > maxNicknameLength) {
    throw ScoreValidationException(
      message:
          'Nickname must be between $minNicknameLength and '
          '$maxNicknameLength characters.',
    );
  }

  if (score < 0 || score > maxPossibleShakeScore) {
    throw ScoreValidationException(
      message: 'Score must be between 0 and $maxPossibleShakeScore.',
    );
  }

  return trimmedNickname;
}
