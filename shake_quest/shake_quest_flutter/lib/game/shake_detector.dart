import 'dart:math' as math;

/// Result of analyzing one raw accelerometer sample.
class ShakeSampleResult {
  const ShakeSampleResult({
    required this.isRealMotion,
    required this.didShake,
    required this.linearAcceleration,
  });

  /// `true` when the sample contains non-zero sensor data (ignoring the
  /// all-zero placeholder emitted by `sensors_plus` on unsupported browsers).
  final bool isRealMotion;

  /// `true` when this sample crosses the shake threshold outside cooldown.
  final bool didShake;

  /// Estimated linear acceleration magnitude (gravity removed), in m/s².
  final double linearAcceleration;
}

/// Detects discrete shakes from raw accelerometer events (including gravity).
///
/// Uses a low-pass filter to estimate gravity, subtracts it to get linear
/// acceleration, and counts each shake at most once per [cooldown] window.
class ShakeDetector {
  ShakeDetector({
    this.threshold = 12.0,
    this.cooldown = const Duration(milliseconds: 220),
    this.gravityAlpha = 0.8,
    this.minRealMagnitude = 0.1,
  });

  /// Linear acceleration threshold (m/s²) required to trigger a shake.
  final double threshold;

  /// Minimum time between two counted shakes.
  final Duration cooldown;

  /// Low-pass filter smoothing factor for estimating gravity (0..1).
  final double gravityAlpha;

  /// Magnitude floor below which a sample is ignored as missing/dummy data.
  final double minRealMagnitude;

  bool _gravityInitialized = false;
  double _gravityX = 0;
  double _gravityY = 0;
  double _gravityZ = 0;
  DateTime? _lastShakeTime;

  /// Resets gravity tracking and cooldown state for a fresh round.
  void reset() {
    _gravityInitialized = false;
    _gravityX = 0;
    _gravityY = 0;
    _gravityZ = 0;
    _lastShakeTime = null;
  }

  /// Processes a single raw accelerometer reading `(x, y, z)` at [timestamp].
  ShakeSampleResult processSample({
    required double x,
    required double y,
    required double z,
    required DateTime timestamp,
  }) {
    final rawMagnitude = math.sqrt(x * x + y * y + z * z);
    if (rawMagnitude <= minRealMagnitude) {
      return const ShakeSampleResult(
        isRealMotion: false,
        didShake: false,
        linearAcceleration: 0,
      );
    }

    if (!_gravityInitialized) {
      _gravityX = x;
      _gravityY = y;
      _gravityZ = z;
      _gravityInitialized = true;
      return const ShakeSampleResult(
        isRealMotion: true,
        didShake: false,
        linearAcceleration: 0,
      );
    }

    _gravityX = gravityAlpha * _gravityX + (1 - gravityAlpha) * x;
    _gravityY = gravityAlpha * _gravityY + (1 - gravityAlpha) * y;
    _gravityZ = gravityAlpha * _gravityZ + (1 - gravityAlpha) * z;

    final linearX = x - _gravityX;
    final linearY = y - _gravityY;
    final linearZ = z - _gravityZ;
    final linearMagnitude = math.sqrt(
      linearX * linearX + linearY * linearY + linearZ * linearZ,
    );

    final cooldownElapsed =
        _lastShakeTime == null ||
        timestamp.difference(_lastShakeTime!) >= cooldown;
    final didShake = linearMagnitude >= threshold && cooldownElapsed;

    if (didShake) {
      _lastShakeTime = timestamp;
    }

    return ShakeSampleResult(
      isRealMotion: true,
      didShake: didShake,
      linearAcceleration: linearMagnitude,
    );
  }
}
