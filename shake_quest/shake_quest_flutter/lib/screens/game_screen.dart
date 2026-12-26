// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../state/nickname_provider.dart';
import '../state/shake_game_provider.dart';
import '../theme/shake_quest_theme.dart';
import '../widgets/seismic_backdrop.dart';
import '../widgets/share_score_button.dart';
import 'leaderboard_screen.dart';

/// Feature 2 screen: 3-second countdown, 10-second shake sprint with live
/// shake count, final score, no-motion-data fallback, and replay flow.
class GameScreen extends ConsumerWidget {
  const GameScreen({super.key, required this.nickname});

  final String nickname;

  void _openLeaderboard(
    BuildContext context,
    ShakeGamePhase phase,
    ShakeGameNotifier gameNotifier,
  ) {
    if (phase == ShakeGamePhase.countdown || phase == ShakeGamePhase.playing) {
      gameNotifier.stopAndReset();
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LeaderboardScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(shakeGameProvider);
    final gameNotifier = ref.read(shakeGameProvider.notifier);

    void openLeaderboard() =>
        _openLeaderboard(context, gameState.phase, gameNotifier);

    return Scaffold(
      body: SeismicBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HeaderRow(
                      nickname: nickname,
                      onOpenLeaderboard: openLeaderboard,
                      onChangeNickname: () {
                        gameNotifier.stopAndReset();
                        ref.read(nicknameProvider.notifier).clear();
                      },
                    ),
                    const SizedBox(height: 24),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 240),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: switch (gameState.phase) {
                        ShakeGamePhase.ready => _ReadyCard(
                          key: const ValueKey('phase_ready'),
                          onStart: gameNotifier.startGame,
                        ),
                        ShakeGamePhase.countdown => _CountdownCard(
                          key: const ValueKey('phase_countdown'),
                          secondsRemaining: gameState.countdownRemaining,
                          hasMotionData: gameState.hasMotionData,
                        ),
                        ShakeGamePhase.playing => _PlayingCard(
                          key: const ValueKey('phase_playing'),
                          timeRemaining: gameState.timeRemaining,
                          shakeCount: gameState.shakeCount,
                          liveIntensity: gameState.liveIntensity,
                          hasMotionData: gameState.hasMotionData,
                        ),
                        ShakeGamePhase.finished => _FinishedCard(
                          key: const ValueKey('phase_finished'),
                          nickname: nickname,
                          score: gameState.shakeCount,
                          submissionStatus: gameState.submissionStatus,
                          submissionError: gameState.submissionError,
                          onRetrySave: gameNotifier.retryScoreSubmission,
                          onOpenLeaderboard: openLeaderboard,
                          onPlayAgain: gameNotifier.startGame,
                        ),
                        ShakeGamePhase.noMotionData => _NoMotionCard(
                          key: const ValueKey('phase_no_motion'),
                          message:
                              gameState.motionErrorMessage ??
                              noMotionDataMessage,
                          onPlayAgain: gameNotifier.startGame,
                        ),
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({
    required this.nickname,
    required this.onOpenLeaderboard,
    required this.onChangeNickname,
  });

  final String nickname;
  final VoidCallback onOpenLeaderboard;
  final VoidCallback onChangeNickname;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: ShakeQuestColors.surfaceDark,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: ShakeQuestColors.voltageLime,
                width: 2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.person_rounded,
                  size: 16,
                  color: ShakeQuestColors.voltageLime,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    nickname,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: ShakeQuestColors.paper,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          key: const Key('game_leaderboard_button'),
          tooltip: 'Leaderboard',
          onPressed: onOpenLeaderboard,
          style: IconButton.styleFrom(
            foregroundColor: ShakeQuestColors.voltageLime,
            side: const BorderSide(
              color: ShakeQuestColors.gridLine,
              width: 1.5,
            ),
          ),
          icon: const Icon(Icons.leaderboard_rounded, size: 19),
        ),
        const SizedBox(width: 6),
        TextButton.icon(
          key: const Key('change_nickname_button'),
          onPressed: onChangeNickname,
          style: TextButton.styleFrom(
            foregroundColor: ShakeQuestColors.paper,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
              side: const BorderSide(
                color: ShakeQuestColors.gridLine,
                width: 1.5,
              ),
            ),
          ),
          icon: const Icon(Icons.edit_rounded, size: 15),
          label: Text(
            'CHANGE',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _ReadyCard extends StatelessWidget {
  const _ReadyCard({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: neoCardDecoration(
        shadowColor: ShakeQuestColors.voltageLime,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 82,
              height: 82,
              decoration: BoxDecoration(
                color: ShakeQuestColors.voltageLime,
                shape: BoxShape.circle,
                border: Border.all(color: ShakeQuestColors.ink, width: 3),
                boxShadow: const [
                  BoxShadow(
                    color: ShakeQuestColors.ink,
                    offset: Offset(4, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.vibration_rounded,
                size: 38,
                color: ShakeQuestColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'READY TO SHAKE?',
            textAlign: TextAlign.center,
            style: theme.textTheme.displayMedium?.copyWith(
              color: ShakeQuestColors.ink,
              fontSize: 25,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'You get a 3-second countdown, then 10 seconds to shake your phone as many times as you can.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: ShakeQuestColors.mutedInk,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          const Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              _StatChip(icon: Icons.hourglass_top_rounded, label: '3S READY'),
              _StatChip(icon: Icons.timer_rounded, label: '10S SPRINT'),
            ],
          ),
          const SizedBox(height: 24),
          _TactileButton(
            key: const Key('start_game_button'),
            label: 'START',
            icon: Icons.play_arrow_rounded,
            onPressed: onStart,
          ),
          const SizedBox(height: 12),
          Text(
            'Hold your phone firmly before starting.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: ShakeQuestColors.mutedInk,
            ),
          ),
        ],
      ),
    );
  }
}

class _CountdownCard extends StatelessWidget {
  const _CountdownCard({
    super.key,
    required this.secondsRemaining,
    required this.hasMotionData,
  });

  final int secondsRemaining;
  final bool hasMotionData;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: neoCardDecoration(
        shadowColor: ShakeQuestColors.teal,
      ),
      child: Column(
        children: [
          Text(
            'GET READY',
            style: GoogleFonts.unbounded(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: ShakeQuestColors.mutedInk,
            ),
          ),
          const SizedBox(height: 24),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutBack,
              ),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Container(
              key: ValueKey('countdown_$secondsRemaining'),
              width: 136,
              height: 136,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ShakeQuestColors.voltageLime,
                shape: BoxShape.circle,
                border: Border.all(color: ShakeQuestColors.ink, width: 4),
                boxShadow: const [
                  BoxShadow(
                    color: ShakeQuestColors.ink,
                    offset: Offset(6, 6),
                  ),
                ],
              ),
              child: Text(
                secondsRemaining > 0 ? '$secondsRemaining' : 'GO',
                style: theme.textTheme.displayLarge?.copyWith(
                  color: ShakeQuestColors.ink,
                  fontSize: secondsRemaining > 0 ? 64 : 46,
                  height: 1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 26),
          _SensorStatusPill(hasMotionData: hasMotionData),
        ],
      ),
    );
  }
}

class _PlayingCard extends StatelessWidget {
  const _PlayingCard({
    super.key,
    required this.timeRemaining,
    required this.shakeCount,
    required this.liveIntensity,
    required this.hasMotionData,
  });

  final Duration timeRemaining;
  final int shakeCount;
  final double liveIntensity;
  final bool hasMotionData;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final totalMs = shakeRoundDuration.inMilliseconds;
    final remainingMs = timeRemaining.inMilliseconds.clamp(0, totalMs);
    final progress = remainingMs / totalMs;
    final formattedTime = (remainingMs / 1000).toStringAsFixed(1);
    final isUrgent = remainingMs <= 3000;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
      decoration: neoCardDecoration(
        shadowColor: isUrgent
            ? ShakeQuestColors.coral
            : ShakeQuestColors.voltageLime,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: isUrgent
                      ? ShakeQuestColors.coral
                      : ShakeQuestColors.ink,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'SHAKE!',
                  style: GoogleFonts.unbounded(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    color: isUrgent
                        ? ShakeQuestColors.paper
                        : ShakeQuestColors.voltageLime,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                '${formattedTime}s',
                key: const Key('game_timer'),
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: isUrgent
                      ? ShakeQuestColors.coral
                      : ShakeQuestColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 12,
              decoration: BoxDecoration(
                color: ShakeQuestColors.ink.withValues(alpha: 0.12),
                border: Border.all(color: ShakeQuestColors.ink, width: 1.5),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    color: isUrgent
                        ? ShakeQuestColors.coral
                        : ShakeQuestColors.voltageLime,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          Center(
            child: AnimatedScale(
              duration: const Duration(milliseconds: 90),
              scale: 1 + (liveIntensity * 0.14),
              child: Container(
                width: 156,
                height: 156,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: liveIntensity > 0.65
                      ? ShakeQuestColors.voltageLime
                      : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: ShakeQuestColors.ink, width: 4),
                  boxShadow: const [
                    BoxShadow(
                      color: ShakeQuestColors.ink,
                      offset: Offset(6, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$shakeCount',
                      key: const Key('live_shake_count'),
                      style: theme.textTheme.displayLarge?.copyWith(
                        color: ShakeQuestColors.ink,
                        fontSize: 54,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      shakeCount == 1 ? 'SHAKE' : 'SHAKES',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: ShakeQuestColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (!hasMotionData)
            const Center(
              child: _SensorStatusPill(hasMotionData: false),
            )
          else
            Column(
              children: [
                Text(
                  'MOTION INTENSITY',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                    color: ShakeQuestColors.mutedInk,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 8,
                    width: 180,
                    color: ShakeQuestColors.ink.withValues(alpha: 0.12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: liveIntensity.clamp(0.04, 1.0),
                        child: Container(color: ShakeQuestColors.teal),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _FinishedCard extends StatelessWidget {
  const _FinishedCard({
    super.key,
    required this.nickname,
    required this.score,
    required this.submissionStatus,
    required this.submissionError,
    required this.onRetrySave,
    required this.onOpenLeaderboard,
    required this.onPlayAgain,
  });

  final String nickname;
  final int score;
  final ScoreSubmissionStatus submissionStatus;
  final String? submissionError;
  final VoidCallback onRetrySave;
  final VoidCallback onOpenLeaderboard;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: neoCardDecoration(
        shadowColor: ShakeQuestColors.voltageLime,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: ShakeQuestColors.ink,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                "TIME'S UP!",
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: ShakeQuestColors.voltageLime,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'FINAL SCORE',
            textAlign: TextAlign.center,
            style: GoogleFonts.unbounded(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
              color: ShakeQuestColors.mutedInk,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$score',
            key: const Key('final_score'),
            textAlign: TextAlign.center,
            style: theme.textTheme.displayLarge?.copyWith(
              color: ShakeQuestColors.ink,
              fontSize: 64,
              height: 1.02,
            ),
          ),
          Text(
            score == 1 ? 'SHAKE' : 'SHAKES',
            textAlign: TextAlign.center,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: ShakeQuestColors.ink,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Nice run, $nickname!',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ShakeQuestColors.mutedInk,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          _SubmissionStatusBanner(
            status: submissionStatus,
            errorMessage: submissionError,
            onRetry: onRetrySave,
          ),
          const SizedBox(height: 22),
          _TactileButton(
            key: const Key('play_again_button'),
            label: 'PLAY AGAIN',
            icon: Icons.replay_rounded,
            onPressed: onPlayAgain,
          ),
          const SizedBox(height: 12),
          ShareScoreButton(score: score),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('finished_leaderboard_button'),
            onPressed: onOpenLeaderboard,
            style: OutlinedButton.styleFrom(
              foregroundColor: ShakeQuestColors.ink,
              side: const BorderSide(color: ShakeQuestColors.ink, width: 2),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.leaderboard_rounded, size: 19),
            label: Text(
              'LEADERBOARD',
              style: GoogleFonts.unbounded(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubmissionStatusBanner extends StatelessWidget {
  const _SubmissionStatusBanner({
    required this.status,
    required this.errorMessage,
    required this.onRetry,
  });

  final ScoreSubmissionStatus status;
  final String? errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      ScoreSubmissionStatus.idle => const SizedBox.shrink(),
      ScoreSubmissionStatus.saving => Container(
        key: const Key('score_saving_status'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: ShakeQuestColors.ink.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ShakeQuestColors.ink.withValues(alpha: 0.25),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: ShakeQuestColors.ink,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Saving score…',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: ShakeQuestColors.ink,
              ),
            ),
          ],
        ),
      ),
      ScoreSubmissionStatus.saved => Container(
        key: const Key('score_saved_status'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: ShakeQuestColors.teal.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ShakeQuestColors.ink,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_done_rounded,
              size: 18,
              color: ShakeQuestColors.ink,
            ),
            const SizedBox(width: 8),
            Text(
              'Score saved!',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: ShakeQuestColors.ink,
              ),
            ),
          ],
        ),
      ),
      ScoreSubmissionStatus.error => Container(
        key: const Key('score_error_status'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: ShakeQuestColors.coralSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ShakeQuestColors.coral,
            width: 2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.cloud_off_rounded,
                  size: 18,
                  color: ShakeQuestColors.coral,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    errorMessage ?? genericSaveErrorMessage,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: ShakeQuestColors.ink,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: const Key('retry_save_button'),
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: ShakeQuestColors.ink,
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: const BorderSide(
                      color: ShakeQuestColors.coral,
                      width: 1.8,
                    ),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(
                  'RETRY',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    };
  }
}

class _NoMotionCard extends StatelessWidget {
  const _NoMotionCard({
    super.key,
    required this.message,
    required this.onPlayAgain,
  });

  final String message;
  final VoidCallback onPlayAgain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: neoCardDecoration(
        shadowColor: ShakeQuestColors.coral,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: ShakeQuestColors.coralSoft,
                shape: BoxShape.circle,
                border: Border.all(color: ShakeQuestColors.coral, width: 3),
              ),
              child: const Icon(
                Icons.sensors_off_rounded,
                size: 36,
                color: ShakeQuestColors.coral,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'NO MOTION DATA',
            textAlign: TextAlign.center,
            style: theme.textTheme.displayMedium?.copyWith(
              color: ShakeQuestColors.ink,
              fontSize: 23,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            key: const Key('no_motion_message'),
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: ShakeQuestColors.mutedInk,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 24),
          _TactileButton(
            key: const Key('play_again_button'),
            label: 'PLAY AGAIN',
            icon: Icons.replay_rounded,
            onPressed: onPlayAgain,
          ),
        ],
      ),
    );
  }
}

class _SensorStatusPill extends StatelessWidget {
  const _SensorStatusPill({required this.hasMotionData});

  final bool hasMotionData;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: hasMotionData
            ? ShakeQuestColors.teal.withValues(alpha: 0.25)
            : ShakeQuestColors.ink.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: hasMotionData
              ? ShakeQuestColors.ink
              : ShakeQuestColors.mutedInk.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasMotionData ? Icons.sensors_rounded : Icons.sensors_off_rounded,
            size: 15,
            color: ShakeQuestColors.ink,
          ),
          const SizedBox(width: 6),
          Text(
            hasMotionData
                ? 'Motion sensor active'
                : 'Waiting for motion sensor…',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: ShakeQuestColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: ShakeQuestColors.ink,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: ShakeQuestColors.voltageLime),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: ShakeQuestColors.paper,
            ),
          ),
        ],
      ),
    );
  }
}

class _TactileButton extends StatefulWidget {
  const _TactileButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  State<_TactileButton> createState() => _TactileButtonState();
}

class _TactileButtonState extends State<_TactileButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        transform: Matrix4.translationValues(
          _isPressed ? 3 : 0,
          _isPressed ? 3 : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: ShakeQuestColors.voltageLime,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ShakeQuestColors.ink, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: ShakeQuestColors.ink,
              offset: _isPressed ? const Offset(1, 1) : const Offset(4, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: widget.onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(widget.icon, size: 22, color: ShakeQuestColors.ink),
                  const SizedBox(width: 8),
                  Text(widget.label, style: theme.textTheme.labelLarge),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
