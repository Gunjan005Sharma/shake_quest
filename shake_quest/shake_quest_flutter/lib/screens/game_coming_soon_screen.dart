// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../state/nickname_provider.dart';
import '../theme/shake_quest_theme.dart';
import '../widgets/seismic_backdrop.dart';

/// Placeholder screen displayed after the player picks a valid nickname.
class GameComingSoonScreen extends ConsumerStatefulWidget {
  const GameComingSoonScreen({super.key, required this.nickname});

  final String nickname;

  @override
  ConsumerState<GameComingSoonScreen> createState() =>
      _GameComingSoonScreenState();
}

class _GameComingSoonScreenState extends ConsumerState<GameComingSoonScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SeismicBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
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
                              Icons.check_circle_rounded,
                              size: 16,
                              color: ShakeQuestColors.voltageLime,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'PLAYER: ${widget.nickname}',
                              style: GoogleFonts.jetBrainsMono(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: ShakeQuestColors.paper,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 30,
                      ),
                      decoration: neoCardDecoration(
                        shadowColor: ShakeQuestColors.teal,
                      ),
                      child: Column(
                        children: [
                          _buildPulsingIcon(),
                          const SizedBox(height: 24),
                          Text(
                            'Game coming soon',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.displayMedium?.copyWith(
                              color: ShakeQuestColors.ink,
                              fontSize: 26,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'You are all set, ${widget.nickname}. The 10-second shake sprint and live leaderboard are next up.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: ShakeQuestColors.mutedInk,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 22),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _PreviewChip(
                                icon: Icons.timer_rounded,
                                label: '10S SPRINT',
                              ),
                              const SizedBox(width: 10),
                              _PreviewChip(
                                icon: Icons.leaderboard_rounded,
                                label: 'LIVE BOARD',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    OutlinedButton.icon(
                      key: const Key('change_nickname_button'),
                      onPressed: () {
                        ref.read(nicknameProvider.notifier).clear();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ShakeQuestColors.paper,
                        side: const BorderSide(
                          color: ShakeQuestColors.paper,
                          width: 2,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.edit_rounded, size: 18),
                      label: Text(
                        'CHANGE NICKNAME',
                        style: GoogleFonts.unbounded(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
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

  Widget _buildPulsingIcon() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final scale = 0.94 + (_pulseController.value * 0.12);
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(
              scale: scale * 1.18,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ShakeQuestColors.voltageLime.withValues(
                    alpha: 0.35 - (_pulseController.value * 0.18),
                  ),
                ),
              ),
            ),
            child!,
          ],
        );
      },
      child: Container(
        width: 86,
        height: 86,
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
          size: 40,
          color: ShakeQuestColors.ink,
        ),
      ),
    );
  }
}

class _PreviewChip extends StatelessWidget {
  const _PreviewChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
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
