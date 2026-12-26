import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shake_quest/game/shake_detector.dart';
import 'package:shake_quest/main.dart';
import 'package:shake_quest/state/shake_game_provider.dart';
import 'package:shake_quest_client/shake_quest_client.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('ShakeDetector', () {
    final t0 = DateTime(2026, 1, 1, 12, 0, 0);

    test('ignores all-zero dummy samples', () {
      final detector = ShakeDetector();
      final result = detector.processSample(x: 0, y: 0, z: 0, timestamp: t0);
      expect(result.isRealMotion, isFalse);
      expect(result.didShake, isFalse);
    });

    test('initializes gravity without triggering a false shake', () {
      final detector = ShakeDetector();
      final result = detector.processSample(
        x: 0,
        y: 9.81,
        z: 0,
        timestamp: t0,
      );
      expect(result.isRealMotion, isTrue);
      expect(result.didShake, isFalse);
    });

    test('ignores mild movement below threshold', () {
      final detector = ShakeDetector();
      detector.processSample(x: 0, y: 9.81, z: 0, timestamp: t0);
      final result = detector.processSample(
        x: 2.5,
        y: 10.5,
        z: 1.0,
        timestamp: t0.add(const Duration(milliseconds: 50)),
      );
      expect(result.didShake, isFalse);
    });

    test('counts each shake once using threshold and cooldown', () {
      final detector = ShakeDetector(
        threshold: 12.0,
        cooldown: const Duration(milliseconds: 220),
      );

      detector.processSample(x: 0, y: 9.81, z: 0, timestamp: t0);

      // Strong shake peak -> counted.
      final first = detector.processSample(
        x: 28,
        y: 9.81,
        z: 0,
        timestamp: t0.add(const Duration(milliseconds: 100)),
      );
      expect(first.didShake, isTrue);

      // Still shaking 100ms later (within cooldown) -> ignored.
      final duringCooldown = detector.processSample(
        x: -30,
        y: 9.81,
        z: 0,
        timestamp: t0.add(const Duration(milliseconds: 200)),
      );
      expect(duringCooldown.didShake, isFalse);

      // Another strong shake after cooldown -> counted.
      final second = detector.processSample(
        x: 32,
        y: 9.81,
        z: 0,
        timestamp: t0.add(const Duration(milliseconds: 350)),
      );
      expect(second.didShake, isTrue);
    });

    test('reset clears gravity and cooldown state', () {
      final detector = ShakeDetector();
      detector.processSample(x: 0, y: 9.81, z: 0, timestamp: t0);
      final first = detector.processSample(
        x: 28,
        y: 9.81,
        z: 0,
        timestamp: t0.add(const Duration(milliseconds: 50)),
      );
      expect(first.didShake, isTrue);

      detector.reset();
      final afterReset = detector.processSample(
        x: 0,
        y: 9.81,
        z: 0,
        timestamp: t0.add(const Duration(milliseconds: 60)),
      );
      expect(afterReset.isRealMotion, isTrue);
      expect(afterReset.didShake, isFalse);
    });
  });

  group('GameScreen', () {
    Score fakeScore(String nickname, int score) => Score(
      id: 1,
      nickname: nickname,
      score: score,
      createdAt: DateTime.utc(2026, 1, 1, 12, 0),
    );

    Future<void> enterGame(
      WidgetTester tester,
      Stream<AccelerometerEvent> stream, {
      ScoreSubmitter? submitter,
      VibrateCallback? onVibrate,
    }) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            accelerometerStreamProvider.overrideWithValue(stream),
            scoreSubmitterProvider.overrideWithValue(
              submitter ??
                  ({required nickname, required score}) async =>
                      fakeScore(nickname, score),
            ),
            vibratorProvider.overrideWithValue(onVibrate ?? (_) {}),
          ],
          child: const ShakeQuestApp(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.enterText(find.byKey(const Key('nickname_field')), 'Bolt');
      await tester.tap(find.byKey(const Key('continue_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }

    testWidgets(
      'shows 3-2-1-GO countdown without counting shakes, vibrates on '
      'counted shakes and time up, submits once, and replays cleanly',
      (tester) async {
        final controller = StreamController<AccelerometerEvent>.broadcast();
        addTearDown(controller.close);
        final pendingSave = Completer<Score>();
        final submissions = <(String, int)>[];
        final vibrations = <int>[];

        await enterGame(
          tester,
          controller.stream,
          submitter: ({required nickname, required score}) {
            submissions.add((nickname, score));
            return pendingSave.future;
          },
          onVibrate: vibrations.add,
        );
        expect(find.text('READY TO SHAKE?'), findsOneWidget);

        await tester.tap(find.byKey(const Key('start_game_button')));
        await tester.pump();

        expect(find.text('3'), findsOneWidget);
        expect(controller.hasListener, isTrue);

        // Prime gravity during countdown.
        final baseTime = DateTime(2026, 1, 1, 12, 0, 0);
        controller.add(AccelerometerEvent(0, 9.81, 0, baseTime));
        await tester.pump();
        expect(find.text('Motion sensor active'), findsOneWidget);

        // Shakes during 3, 2, 1, GO must not count or vibrate.
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('2'), findsOneWidget);
        controller.add(
          AccelerometerEvent(
            30,
            9.81,
            0,
            baseTime.add(const Duration(milliseconds: 1000)),
          ),
        );
        await tester.pump();

        await tester.pump(const Duration(seconds: 1));
        expect(find.text('1'), findsOneWidget);

        await tester.pump(const Duration(seconds: 1));
        expect(find.text('GO'), findsOneWidget);
        expect(find.byKey(const Key('game_timer')), findsNothing);
        controller.add(
          AccelerometerEvent(
            30,
            9.81,
            0,
            baseTime.add(const Duration(milliseconds: 3000)),
          ),
        );
        await tester.pump();
        expect(vibrations, isEmpty);

        // Playing begins after GO.
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('SHAKE!'), findsOneWidget);
        expect(find.byKey(const Key('live_shake_count')), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('live_shake_count'))).data,
          '0',
        );
        expect(
          tester.widget<Text>(find.byKey(const Key('game_timer'))).data,
          '10.0s',
        );

        // Send 2 shakes separated by cooldown + 1 duplicate inside cooldown.
        final playStart = baseTime.add(const Duration(milliseconds: 4000));
        controller.add(
          AccelerometerEvent(
            28,
            9.81,
            0,
            playStart.add(const Duration(milliseconds: 100)),
          ),
        );
        controller.add(
          AccelerometerEvent(
            -28,
            9.81,
            0,
            playStart.add(const Duration(milliseconds: 180)),
          ),
        );
        controller.add(
          AccelerometerEvent(
            30,
            9.81,
            0,
            playStart.add(const Duration(milliseconds: 450)),
          ),
        );
        await tester.pump();
        expect(
          tester.widget<Text>(find.byKey(const Key('live_shake_count'))).data,
          '2',
        );
        expect(vibrations, [shakeVibrationMs, shakeVibrationMs]);

        // Complete the 10-second round -> time-up vibration + saving state.
        await tester.pump(const Duration(seconds: 10));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('FINAL SCORE'), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('final_score'))).data,
          '2',
        );
        expect(vibrations, [
          shakeVibrationMs,
          shakeVibrationMs,
          timeUpVibrationMs,
        ]);
        expect(find.text('Saving score…'), findsOneWidget);
        expect(submissions, [('Bolt', 2)]);
        expect(controller.hasListener, isFalse);

        // Resolve save -> saved state, still only 1 submission.
        pendingSave.complete(fakeScore('Bolt', 2));
        await tester.pump();
        expect(find.text('Score saved!'), findsOneWidget);
        expect(submissions, hasLength(1));

        // Play again restarts countdown and attaches a fresh listener.
        await tester.tap(find.byKey(const Key('play_again_button')));
        await tester.pump();
        expect(find.text('3'), findsOneWidget);
        expect(controller.hasListener, isTrue);

        // Changing nickname stops the listener and cancels countdown cleanly.
        await tester.tap(find.byKey(const Key('change_nickname_button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(controller.hasListener, isFalse);
      },
    );

    testWidgets(
      'leaving to leaderboard during countdown cancels countdown and sensor',
      (tester) async {
        final controller = StreamController<AccelerometerEvent>.broadcast();
        addTearDown(controller.close);
        final vibrations = <int>[];

        await enterGame(
          tester,
          controller.stream,
          onVibrate: vibrations.add,
        );

        await tester.tap(find.byKey(const Key('start_game_button')));
        await tester.pump();
        expect(find.text('3'), findsOneWidget);
        expect(controller.hasListener, isTrue);

        // Navigate away during countdown.
        await tester.tap(find.byKey(const Key('game_leaderboard_button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(controller.hasListener, isFalse);

        // Advance well past countdown + round; nothing should fire.
        await tester.pump(const Duration(seconds: 15));
        expect(vibrations, isEmpty);
      },
    );

    testWidgets(
      'shows error state and retries saving when submission fails',
      (tester) async {
        final controller = StreamController<AccelerometerEvent>.broadcast();
        addTearDown(controller.close);
        var attempts = 0;

        await enterGame(
          tester,
          controller.stream,
          submitter: ({required nickname, required score}) async {
            attempts += 1;
            if (attempts == 1) {
              throw Exception('Network down');
            }
            return fakeScore(nickname, score);
          },
        );

        await tester.tap(find.byKey(const Key('start_game_button')));
        await tester.pump();
        controller.add(AccelerometerEvent(0, 9.81, 0, DateTime(2026, 1, 1)));
        await tester.pump(const Duration(seconds: 14));
        await tester.pump(const Duration(milliseconds: 300));

        expect(attempts, 1);
        expect(find.text(genericSaveErrorMessage), findsOneWidget);
        expect(find.byKey(const Key('retry_save_button')), findsOneWidget);

        await tester.tap(find.byKey(const Key('retry_save_button')));
        await tester.pump();
        expect(attempts, 2);
        expect(find.text('Score saved!'), findsOneWidget);
      },
    );

    testWidgets(
      'shows server validation exception message and allows retry',
      (tester) async {
        final controller = StreamController<AccelerometerEvent>.broadcast();
        addTearDown(controller.close);

        await enterGame(
          tester,
          controller.stream,
          submitter: ({required nickname, required score}) async {
            throw ScoreValidationException(
              message: 'Score must be between 0 and 46.',
            );
          },
        );

        await tester.tap(find.byKey(const Key('start_game_button')));
        await tester.pump();
        controller.add(AccelerometerEvent(0, 9.81, 0, DateTime(2026, 1, 1)));
        await tester.pump(const Duration(seconds: 14));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Score must be between 0 and 46.'), findsOneWidget);
        expect(find.byKey(const Key('retry_save_button')), findsOneWidget);
      },
    );

    testWidgets(
      'shows clear message and skips submit when no motion data arrives',
      (tester) async {
        final controller = StreamController<AccelerometerEvent>.broadcast();
        addTearDown(controller.close);
        var submitCalls = 0;

        await enterGame(
          tester,
          controller.stream,
          submitter: ({required nickname, required score}) async {
            submitCalls += 1;
            return fakeScore(nickname, score);
          },
        );
        await tester.tap(find.byKey(const Key('start_game_button')));
        await tester.pump();

        // Advance past 3-2-1-GO countdown and into the playing phase.
        await tester.pump(const Duration(seconds: 4));
        // Emit only the all-zero fallback event (like unsupported web browsers).
        controller.add(AccelerometerEvent(0, 0, 0, DateTime(2026, 1, 1)));
        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('NO MOTION DATA'), findsOneWidget);
        expect(find.byKey(const Key('final_score')), findsNothing);
        expect(find.byKey(const Key('play_again_button')), findsOneWidget);
        expect(controller.hasListener, isFalse);
        expect(submitCalls, 0);
      },
    );

    testWidgets('shows clear message when sensor stream errors', (
      tester,
    ) async {
      final controller = StreamController<AccelerometerEvent>.broadcast();
      addTearDown(controller.close);
      var submitCalls = 0;

      await enterGame(
        tester,
        controller.stream,
        submitter: ({required nickname, required score}) async {
          submitCalls += 1;
          return fakeScore(nickname, score);
        },
      );
      await tester.tap(find.byKey(const Key('start_game_button')));
      await tester.pump();

      controller.addError(Exception('Blocked'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('NO MOTION DATA'), findsOneWidget);
      expect(find.text(motionSensorErrorMessage), findsOneWidget);
      expect(controller.hasListener, isFalse);
      expect(submitCalls, 0);
    });

    testWidgets(
      'finishes with score 0 when valid resting motion data arrives',
      (tester) async {
        final controller = StreamController<AccelerometerEvent>.broadcast();
        addTearDown(controller.close);
        final submissions = <(String, int)>[];

        await enterGame(
          tester,
          controller.stream,
          submitter: ({required nickname, required score}) async {
            submissions.add((nickname, score));
            return fakeScore(nickname, score);
          },
        );
        await tester.tap(find.byKey(const Key('start_game_button')));
        await tester.pump();

        controller.add(AccelerometerEvent(0, 9.81, 0, DateTime(2026, 1, 1)));
        await tester.pump(const Duration(seconds: 14));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('FINAL SCORE'), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('final_score'))).data,
          '0',
        );
        expect(submissions, [('Bolt', 0)]);
        expect(find.text('Score saved!'), findsOneWidget);
        expect(controller.hasListener, isFalse);
      },
    );
  });
}
