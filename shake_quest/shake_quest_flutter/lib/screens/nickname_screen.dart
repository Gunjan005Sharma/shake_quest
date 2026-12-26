import 'dart:math' as math;

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../state/nickname_provider.dart';
import '../theme/shake_quest_theme.dart';
import '../widgets/seismic_backdrop.dart';

/// Feature 1 entry screen: lets a player pick a 2–20 character nickname
/// without signing in.
class NicknameScreen extends ConsumerStatefulWidget {
  const NicknameScreen({super.key, this.initialNickname = ''});

  final String initialNickname;

  @override
  ConsumerState<NicknameScreen> createState() => _NicknameScreenState();
}

class _NicknameScreenState extends ConsumerState<NicknameScreen>
    with TickerProviderStateMixin {
  late final TextEditingController _controller;
  late final AnimationController _entranceController;
  late final AnimationController _shakeController;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideUp;

  String? _errorMessage;
  bool _hasSubmitted = false;
  bool _isButtonPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNickname);
    _controller.addListener(_handleTextChanged);

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
    _fadeIn = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    );
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(_fadeIn);
    _entranceController.forward();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
  }

  @override
  void didUpdateWidget(covariant NicknameScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialNickname != widget.initialNickname &&
        _controller.text.isEmpty &&
        widget.initialNickname.isNotEmpty) {
      _controller.text = widget.initialNickname;
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleTextChanged)
      ..dispose();
    _entranceController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    final trimmedLen = _controller.text.trim().characters.length;
    setState(() {
      if (_hasSubmitted || trimmedLen > maxNicknameLength) {
        _errorMessage = validateNickname(_controller.text);
      } else {
        _errorMessage = null;
      }
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final error = ref.read(nicknameProvider.notifier).submit(_controller.text);
    setState(() {
      _hasSubmitted = true;
      _errorMessage = error;
    });
    if (error != null) {
      _shakeController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final trimmedLength = _controller.text.trim().characters.length;
    final isLengthValid =
        trimmedLength >= minNicknameLength &&
        trimmedLength <= maxNicknameLength;
    final isTooLong = trimmedLength > maxNicknameLength;

    final counterColor = isTooLong
        ? ShakeQuestColors.coral
        : isLengthValid
        ? ShakeQuestColors.voltageLime
        : ShakeQuestColors.gridLine;
    final counterTextColor = isTooLong
        ? ShakeQuestColors.paper
        : isLengthValid
        ? ShakeQuestColors.ink
        : ShakeQuestColors.paper;

    return Scaffold(
      body: SeismicBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: FadeTransition(
                  opacity: _fadeIn,
                  child: SlideTransition(
                    position: _slideUp,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildTopBadge(),
                        const SizedBox(height: 18),
                        _buildHeroTitle(theme),
                        const SizedBox(height: 14),
                        Text(
                          'Pick a nickname, shake for 10 seconds, and chase the live leaderboard.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 15,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 30),
                        AnimatedBuilder(
                          animation: _shakeController,
                          builder: (context, child) {
                            final dx =
                                math.sin(_shakeController.value * math.pi * 6) *
                                (1 - _shakeController.value) *
                                10;
                            return Transform.translate(
                              offset: Offset(dx, 0),
                              child: child,
                            );
                          },
                          child: _buildFormCard(
                            theme: theme,
                            trimmedLength: trimmedLength,
                            counterColor: counterColor,
                            counterTextColor: counterTextColor,
                            isTooLong: isTooLong,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBadge() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Transform.rotate(
        angle: -0.04,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: ShakeQuestColors.teal,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: ShakeQuestColors.ink, width: 2),
            boxShadow: const [
              BoxShadow(
                color: ShakeQuestColors.ink,
                offset: Offset(3, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.vibration_rounded,
                size: 16,
                color: ShakeQuestColors.ink,
              ),
              const SizedBox(width: 6),
              Text(
                'NO SIGN-IN · 10S CHALLENGE',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                  color: ShakeQuestColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroTitle(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SHAKE',
          style: theme.textTheme.displayLarge,
        ),
        const SizedBox(height: 2),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -4,
              right: -8,
              bottom: 2,
              top: 16,
              child: Transform.rotate(
                angle: -0.02,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ShakeQuestColors.voltageLime,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
            Text(
              'QUEST',
              style: theme.textTheme.displayLarge?.copyWith(
                color: ShakeQuestColors.ink,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFormCard({
    required ThemeData theme,
    required int trimmedLength,
    required Color counterColor,
    required Color counterTextColor,
    required bool isTooLong,
  }) {
    final hasError = _errorMessage != null;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: neoCardDecoration(
        shadowColor: hasError
            ? ShakeQuestColors.coral
            : ShakeQuestColors.voltageLime,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'PLAYER NICKNAME',
                  style: GoogleFonts.unbounded(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: ShakeQuestColors.ink,
                  ),
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: counterColor,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: ShakeQuestColors.ink, width: 1.5),
                ),
                child: Text(
                  '$trimmedLength/$maxNicknameLength',
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: counterTextColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('nickname_field'),
            controller: _controller,
            textInputAction: TextInputAction.go,
            textCapitalization: TextCapitalization.words,
            autocorrect: false,
            enableSuggestions: false,
            cursorColor: ShakeQuestColors.ink,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: ShakeQuestColors.ink,
            ),
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: 'e.g. TurboShake',
              hintStyle: GoogleFonts.plusJakartaSans(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: ShakeQuestColors.mutedInk.withValues(alpha: 0.7),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              prefixIcon: Icon(
                Icons.person_outline_rounded,
                color: hasError ? ShakeQuestColors.coral : ShakeQuestColors.ink,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: hasError || isTooLong
                      ? ShakeQuestColors.coral
                      : ShakeQuestColors.ink,
                  width: 2.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(
                  color: hasError || isTooLong
                      ? ShakeQuestColors.coral
                      : ShakeQuestColors.ink,
                  width: 3,
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: hasError
                ? Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Container(
                      key: const Key('nickname_error'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: ShakeQuestColors.coralSoft,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: ShakeQuestColors.coral,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.error_rounded,
                            size: 18,
                            color: ShakeQuestColors.coral,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: ShakeQuestColors.ink,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      'Use $minNicknameLength to $maxNicknameLength characters.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: ShakeQuestColors.mutedInk,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTapDown: (_) => setState(() => _isButtonPressed = true),
            onTapUp: (_) => setState(() => _isButtonPressed = false),
            onTapCancel: () => setState(() => _isButtonPressed = false),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 90),
              transform: Matrix4.translationValues(
                _isButtonPressed ? 3 : 0,
                _isButtonPressed ? 3 : 0,
                0,
              ),
              decoration: BoxDecoration(
                color: ShakeQuestColors.voltageLime,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ShakeQuestColors.ink, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: ShakeQuestColors.ink,
                    offset: _isButtonPressed
                        ? const Offset(1, 1)
                        : const Offset(4, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('continue_button'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: _submit,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'ENTER ARENA',
                          style: theme.textTheme.labelLarge,
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 20,
                          color: ShakeQuestColors.ink,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
