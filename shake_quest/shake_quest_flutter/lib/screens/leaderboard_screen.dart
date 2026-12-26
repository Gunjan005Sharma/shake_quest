// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shake_quest_client/shake_quest_client.dart';

import '../state/leaderboard_provider.dart';
import '../theme/shake_quest_theme.dart';
import '../widgets/seismic_backdrop.dart';

/// Displays the top 10 scores (rank, nickname, score) with loading, empty,
/// error + retry, and pull-to-refresh states.
class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  Future<void> _handleRefresh(WidgetRef ref) async {
    try {
      final _ = await ref.refresh(leaderboardProvider.future);
    } catch (_) {
      // Error state is rendered from leaderboardProvider.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync = ref.watch(leaderboardProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SeismicBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 24, 12),
                    child: Row(
                      children: [
                        IconButton(
                          key: const Key('leaderboard_back_button'),
                          onPressed: () => Navigator.of(context).maybePop(),
                          style: IconButton.styleFrom(
                            foregroundColor: ShakeQuestColors.paper,
                            side: const BorderSide(
                              color: ShakeQuestColors.gridLine,
                              width: 1.5,
                            ),
                          ),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'LEADERBOARD',
                            style: theme.textTheme.displayMedium?.copyWith(
                              fontSize: 22,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      key: const Key('leaderboard_refresh_indicator'),
                      color: ShakeQuestColors.ink,
                      backgroundColor: ShakeQuestColors.voltageLime,
                      onRefresh: () => _handleRefresh(ref),
                      child: leaderboardAsync.when(
                        loading: () => const _ScrollableStateCard(
                          child: _LoadingCard(),
                        ),
                        error: (_, _) => _ScrollableStateCard(
                          child: _ErrorCard(
                            onRetry: () => ref.invalidate(leaderboardProvider),
                          ),
                        ),
                        data: (scores) => scores.isEmpty
                            ? const _ScrollableStateCard(
                                child: _EmptyCard(),
                              )
                            : _ScoresList(scores: scores),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScrollableStateCard extends StatelessWidget {
  const _ScrollableStateCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
      children: [child],
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('leaderboard_loading'),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: neoCardDecoration(
        shadowColor: ShakeQuestColors.voltageLime,
      ),
      child: Column(
        children: [
          const SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: ShakeQuestColors.ink,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading leaderboard…',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: ShakeQuestColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      key: const Key('leaderboard_empty'),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: neoCardDecoration(
        shadowColor: ShakeQuestColors.teal,
      ),
      child: Column(
        children: [
          const Icon(
            Icons.leaderboard_rounded,
            size: 40,
            color: ShakeQuestColors.ink,
          ),
          const SizedBox(height: 14),
          Text(
            'NO SCORES YET',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Finish a 10-second round to claim the first spot.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: ShakeQuestColors.mutedInk,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      key: const Key('leaderboard_error'),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: neoCardDecoration(
        shadowColor: ShakeQuestColors.coral,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 38,
            color: ShakeQuestColors.coral,
          ),
          const SizedBox(height: 14),
          Text(
            'COULD NOT LOAD',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Unable to load the leaderboard. Check your connection and try again.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: ShakeQuestColors.mutedInk,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const Key('leaderboard_retry_button'),
            onPressed: onRetry,
            style: FilledButton.styleFrom(
              backgroundColor: ShakeQuestColors.voltageLime,
              foregroundColor: ShakeQuestColors.ink,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: ShakeQuestColors.ink, width: 2),
              ),
            ),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(
              'RETRY',
              style: GoogleFonts.unbounded(
                fontSize: 12.5,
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

class _ScoresList extends StatelessWidget {
  const _ScoresList({required this.scores});

  final List<Score> scores;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
      children: [
        Container(
          decoration: neoCardDecoration(
            shadowColor: ShakeQuestColors.voltageLime,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 52,
                      child: Text(
                        'RANK',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: ShakeQuestColors.mutedInk,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'NICKNAME',
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: ShakeQuestColors.mutedInk,
                        ),
                      ),
                    ),
                    Text(
                      'SCORE',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: ShakeQuestColors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(
                height: 2,
                thickness: 2,
                color: ShakeQuestColors.ink,
              ),
              for (int i = 0; i < scores.length; i++) ...[
                _ScoreRow(rank: i + 1, score: scores[i]),
                if (i < scores.length - 1)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: ShakeQuestColors.ink.withValues(alpha: 0.14),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({required this.rank, required this.score});

  final int rank;
  final Score score;

  @override
  Widget build(BuildContext context) {
    return Padding(
      key: Key('leaderboard_row_$rank'),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          SizedBox(
            width: 52,
            child: Text(
              '#$rank',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: ShakeQuestColors.ink,
              ),
            ),
          ),
          Expanded(
            child: Text(
              score.nickname,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: ShakeQuestColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${score.score}',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: ShakeQuestColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
