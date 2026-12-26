import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shake_quest_client/shake_quest_client.dart';

import '../client.dart';
import '../game/shake_detector.dart';
import '../game/vibrator.dart';
import 'nickname_provider.dart';

const int shakeCountdownSeconds = 3;
const int shakeVibrationMs = 40;
const int timeUpVibrationMs = 300;
const Duration shakeRoundDuration = Duration(seconds: 10);
const Duration shakeNoMotionTimeout = Duration(seconds: 2);
const Duration shakeTickInterval = Duration(milliseconds: 100);

const String noMotionDataMessage =
    'No motion data arrived from your device. To play ShakeQuest, open this '
    'page over HTTPS in Chrome on an Android phone and allow motion sensors, '
    'then try again.';

const String motionSensorErrorMessage =
    'Motion sensors could not be started in this browser. Open ShakeQuest '
    'over HTTPS in Chrome on an Android phone and try again.';

const String genericSaveErrorMessage =
    'Could not save your score. Check your connection and try again.';

enum ShakeGamePhase {
  ready,
  countdown,
  playing,
  finished,
  noMotionData,
}

enum ScoreSubmissionStatus {
  idle,
  saving,
  saved,
  error,
}

typedef ScoreSubmitter =
    Future<Score> Function({
      required String nickname,
      required int score,
    });

typedef VibrateCallback = void Function(int durationMs);

class ShakeGameState {
  const ShakeGameState({
    this.phase = ShakeGamePhase.ready,
    this.countdownRemaining = shakeCountdownSeconds,
    this.timeRemaining = shakeRoundDuration,
    this.shakeCount = 0,
    this.hasMotionData = false,
    this.liveIntensity = 0,
    this.motionErrorMessage,
    this.submissionStatus = ScoreSubmissionStatus.idle,
    this.submissionError,
    this.roundId = 0,
  });

  final ShakeGamePhase phase;
  final int countdownRemaining;
  final Duration timeRemaining;
  final int shakeCount;
  final bool hasMotionData;

  /// Normalized acceleration intensity (0..1) for live visual feedback.
  final double liveIntensity;

  final String? motionErrorMessage;
  final ScoreSubmissionStatus submissionStatus;
  final String? submissionError;
  final int roundId;

  ShakeGameState copyWith({
    ShakeGamePhase? phase,
    int? countdownRemaining,
    Duration? timeRemaining,
    int? shakeCount,
    bool? hasMotionData,
    double? liveIntensity,
    String? motionErrorMessage,
    bool clearErrorMessage = false,
    ScoreSubmissionStatus? submissionStatus,
    String? submissionError,
    bool clearSubmissionError = false,
    int? roundId,
  }) {
    return ShakeGameState(
      phase: phase ?? this.phase,
      countdownRemaining: countdownRemaining ?? this.countdownRemaining,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      shakeCount: shakeCount ?? this.shakeCount,
      hasMotionData: hasMotionData ?? this.hasMotionData,
      liveIntensity: liveIntensity ?? this.liveIntensity,
      motionErrorMessage: clearErrorMessage
          ? null
          : (motionErrorMessage ?? this.motionErrorMessage),
      submissionStatus: submissionStatus ?? this.submissionStatus,
      submissionError: clearSubmissionError
          ? null
          : (submissionError ?? this.submissionError),
      roundId: roundId ?? this.roundId,
    );
  }
}

/// Provides the raw accelerometer stream used by the shake game.
///
/// Uses `accelerometerEventStream` rather than `userAccelerometerEventStream`
/// because `sensors_plus` 7.1.1 routes web linear-acceleration readings to the
/// gyroscope stream controller.
final accelerometerStreamProvider = Provider<Stream<AccelerometerEvent>>(
  (ref) => accelerometerEventStream(
    samplingPeriod: SensorInterval.gameInterval,
  ),
);

/// Triggers device vibration (browser Vibration API on web, no-op otherwise).
final vibratorProvider = Provider<VibrateCallback>((ref) => vibrateMs);

/// Submits a finished round score to the Serverpod backend.
final scoreSubmitterProvider = Provider<ScoreSubmitter>(
  (ref) => ({required String nickname, required int score}) {
    return client.score.submitScore(
      nickname: nickname,
      score: score,
    );
  },
);

class ShakeGameNotifier extends Notifier<ShakeGameState> {
  final ShakeDetector _detector = ShakeDetector();

  StreamSubscription<AccelerometerEvent>? _sensorSubscription;
  Timer? _countdownTimer;
  Timer? _gameTimer;
  Timer? _noMotionTimer;
  int _roundId = 0;
  bool _disposed = false;

  @override
  ShakeGameState build() {
    _disposed = false;
    _roundId = 0;
    ref.onDispose(() {
      _disposed = true;
      _cancelAll();
    });
    return const ShakeGameState();
  }

  /// Starts a new game: begins listening to motion data during the 3-second
  /// countdown, then runs the 10-second shake sprint.
  void startGame() {
    _cancelAll();
    _detector.reset();
    _roundId += 1;

    state = ShakeGameState(
      phase: ShakeGamePhase.countdown,
      countdownRemaining: shakeCountdownSeconds,
      timeRemaining: shakeRoundDuration,
      shakeCount: 0,
      hasMotionData: false,
      liveIntensity: 0,
      submissionStatus: ScoreSubmissionStatus.idle,
      roundId: _roundId,
    );

    _listenToSensor();

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_disposed || state.phase != ShakeGamePhase.countdown) {
        timer.cancel();
        return;
      }

      final next = state.countdownRemaining - 1;
      if (next < 0) {
        timer.cancel();
        _countdownTimer = null;
        _beginPlaying();
      } else {
        state = state.copyWith(countdownRemaining: next);
      }
    });
  }

  /// Retries submitting the current finished round's score after an error.
  void retryScoreSubmission() {
    if (state.phase != ShakeGamePhase.finished ||
        state.submissionStatus != ScoreSubmissionStatus.error) {
      return;
    }
    unawaited(_submitCurrentScore());
  }

  /// Stops active sensor listeners and timers and returns to the ready state.
  void stopAndReset() {
    _cancelAll();
    _detector.reset();
    _roundId += 1;
    state = ShakeGameState(roundId: _roundId);
  }

  void _listenToSensor() {
    try {
      final stream = ref.read(accelerometerStreamProvider);
      _sensorSubscription = stream.listen(
        _handleAccelerometerEvent,
        onError: (_) => _handleNoMotion(motionSensorErrorMessage),
        cancelOnError: true,
      );
    } catch (_) {
      _handleNoMotion(motionSensorErrorMessage);
    }
  }

  void _handleAccelerometerEvent(AccelerometerEvent event) {
    if (_disposed) {
      return;
    }

    if (state.phase != ShakeGamePhase.countdown &&
        state.phase != ShakeGamePhase.playing) {
      return;
    }

    final result = _detector.processSample(
      x: event.x,
      y: event.y,
      z: event.z,
      timestamp: event.timestamp,
    );

    if (!result.isRealMotion) {
      return;
    }

    _noMotionTimer?.cancel();
    _noMotionTimer = null;

    if (state.phase == ShakeGamePhase.countdown) {
      if (!state.hasMotionData) {
        state = state.copyWith(hasMotionData: true);
      }
      return;
    }

    final normalizedIntensity = (result.linearAcceleration / 20.0).clamp(
      0.0,
      1.0,
    );

    state = state.copyWith(
      hasMotionData: true,
      shakeCount: result.didShake ? state.shakeCount + 1 : state.shakeCount,
      liveIntensity: result.didShake ? 1.0 : normalizedIntensity,
    );

    if (result.didShake) {
      ref.read(vibratorProvider)(shakeVibrationMs);
    }
  }

  void _beginPlaying() {
    state = state.copyWith(
      phase: ShakeGamePhase.playing,
      countdownRemaining: 0,
      timeRemaining: shakeRoundDuration,
      shakeCount: 0,
      liveIntensity: 0,
      clearErrorMessage: true,
      submissionStatus: ScoreSubmissionStatus.idle,
      clearSubmissionError: true,
    );

    if (!state.hasMotionData) {
      _noMotionTimer = Timer(shakeNoMotionTimeout, () {
        if (!_disposed &&
            state.phase == ShakeGamePhase.playing &&
            !state.hasMotionData) {
          _handleNoMotion(noMotionDataMessage);
        }
      });
    }

    var remainingMs = shakeRoundDuration.inMilliseconds;
    _gameTimer = Timer.periodic(shakeTickInterval, (timer) {
      if (_disposed || state.phase != ShakeGamePhase.playing) {
        timer.cancel();
        return;
      }

      remainingMs -= shakeTickInterval.inMilliseconds;
      if (remainingMs <= 0) {
        timer.cancel();
        _gameTimer = null;
        _finishRound();
        return;
      }

      final decayedIntensity = (state.liveIntensity * 0.82).clamp(0.0, 1.0);
      state = state.copyWith(
        timeRemaining: Duration(milliseconds: remainingMs),
        liveIntensity: decayedIntensity,
      );
    });
  }

  void _finishRound() {
    _cancelAll();
    if (!state.hasMotionData) {
      state = state.copyWith(
        phase: ShakeGamePhase.noMotionData,
        timeRemaining: Duration.zero,
        liveIntensity: 0,
        motionErrorMessage: noMotionDataMessage,
        submissionStatus: ScoreSubmissionStatus.idle,
        clearSubmissionError: true,
      );
      return;
    }

    state = state.copyWith(
      phase: ShakeGamePhase.finished,
      timeRemaining: Duration.zero,
      liveIntensity: 0,
      submissionStatus: ScoreSubmissionStatus.idle,
      clearSubmissionError: true,
    );
    ref.read(vibratorProvider)(timeUpVibrationMs);
    unawaited(_submitCurrentScore());
  }

  Future<void> _submitCurrentScore() async {
    if (_disposed || state.phase != ShakeGamePhase.finished) {
      return;
    }
    if (state.submissionStatus == ScoreSubmissionStatus.saving ||
        state.submissionStatus == ScoreSubmissionStatus.saved) {
      return;
    }

    final nickname = ref.read(nicknameProvider);
    if (nickname == null || nickname.trim().isEmpty) {
      state = state.copyWith(
        submissionStatus: ScoreSubmissionStatus.error,
        submissionError: 'Missing player nickname.',
      );
      return;
    }

    final currentRoundId = state.roundId;
    final currentScore = state.shakeCount;

    state = state.copyWith(
      submissionStatus: ScoreSubmissionStatus.saving,
      clearSubmissionError: true,
    );

    try {
      await ref.read(scoreSubmitterProvider)(
        nickname: nickname,
        score: currentScore,
      );
      if (_disposed ||
          state.roundId != currentRoundId ||
          state.phase != ShakeGamePhase.finished) {
        return;
      }
      state = state.copyWith(
        submissionStatus: ScoreSubmissionStatus.saved,
        clearSubmissionError: true,
      );
    } on ScoreValidationException catch (e) {
      if (_disposed ||
          state.roundId != currentRoundId ||
          state.phase != ShakeGamePhase.finished) {
        return;
      }
      state = state.copyWith(
        submissionStatus: ScoreSubmissionStatus.error,
        submissionError: e.message,
      );
    } catch (_) {
      if (_disposed ||
          state.roundId != currentRoundId ||
          state.phase != ShakeGamePhase.finished) {
        return;
      }
      state = state.copyWith(
        submissionStatus: ScoreSubmissionStatus.error,
        submissionError: genericSaveErrorMessage,
      );
    }
  }

  void _handleNoMotion(String message) {
    _cancelAll();
    if (_disposed) {
      return;
    }
    state = state.copyWith(
      phase: ShakeGamePhase.noMotionData,
      liveIntensity: 0,
      motionErrorMessage: message,
      submissionStatus: ScoreSubmissionStatus.idle,
      clearSubmissionError: true,
    );
  }

  void _cancelAll() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _gameTimer?.cancel();
    _gameTimer = null;
    _noMotionTimer?.cancel();
    _noMotionTimer = null;
    final sub = _sensorSubscription;
    _sensorSubscription = null;
    if (sub != null) {
      unawaited(sub.cancel());
    }
  }
}

final shakeGameProvider =
    NotifierProvider.autoDispose<ShakeGameNotifier, ShakeGameState>(
      ShakeGameNotifier.new,
    );
