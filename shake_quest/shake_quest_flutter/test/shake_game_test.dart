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
    Future<void> enterGame(
      WidgetTester tester,
      Stream<AccelerometerEvent> stream,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            accelerometerStreamProvider.overrideWithValue(stream),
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
      'runs countdown, counts live shakes, finishes with final score, '
      'cancels listener, and replays cleanly',
      (tester) async {
        final controller = StreamController<AccelerometerEvent>.broadcast();
        addTearDown(controller.close);

        await enterGame(tester, controller.stream);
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

        // Finish 3-second countdown.
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('2'), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('1'), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));

        expect(find.text('SHAKE!'), findsOneWidget);
        expect(find.byKey(const Key('live_shake_count')), findsOneWidget);

        // Send 2 shakes separated by cooldown + 1 duplicate inside cooldown.
        controller.add(
          AccelerometerEvent(
            28,
            9.81,
            0,
            baseTime.add(const Duration(milliseconds: 100)),
          ),
        );
        controller.add(
          AccelerometerEvent(
            -28,
            9.81,
            0,
            baseTime.add(const Duration(milliseconds: 180)),
          ),
        );
        controller.add(
          AccelerometerEvent(
            30,
            9.81,
            0,
            baseTime.add(const Duration(milliseconds: 450)),
          ),
        );
        await tester.pump();
        expect(
          tester.widget<Text>(find.byKey(const Key('live_shake_count'))).data,
          '2',
        );

        // Complete the 10-second round.
        await tester.pump(const Duration(seconds: 10));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('FINAL SCORE'), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('final_score'))).data,
          '2',
        );
        expect(controller.hasListener, isFalse);

        // Play again restarts countdown and attaches a fresh listener.
        await tester.tap(find.byKey(const Key('play_again_button')));
        await tester.pump();
        expect(find.text('3'), findsOneWidget);
        expect(controller.hasListener, isTrue);

        // Changing nickname stops the listener cleanly.
        await tester.tap(find.byKey(const Key('change_nickname_button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(controller.hasListener, isFalse);
      },
    );

    testWidgets(
      'shows clear message instead of score 0 when no motion data arrives',
      (tester) async {
        final controller = StreamController<AccelerometerEvent>.broadcast();
        addTearDown(controller.close);

        await enterGame(tester, controller.stream);
        await tester.tap(find.byKey(const Key('start_game_button')));
        await tester.pump();

        // Advance past countdown and into the playing phase.
        await tester.pump(const Duration(seconds: 3));
        // Emit only the all-zero fallback event (like unsupported web browsers).
        controller.add(AccelerometerEvent(0, 0, 0, DateTime(2026, 1, 1)));
        await tester.pump(const Duration(seconds: 2));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('NO MOTION DATA'), findsOneWidget);
        expect(find.byKey(const Key('final_score')), findsNothing);
        expect(find.byKey(const Key('play_again_button')), findsOneWidget);
        expect(controller.hasListener, isFalse);
      },
    );

    testWidgets('shows clear message when sensor stream errors', (
      tester,
    ) async {
      final controller = StreamController<AccelerometerEvent>.broadcast();
      addTearDown(controller.close);

      await enterGame(tester, controller.stream);
      await tester.tap(find.byKey(const Key('start_game_button')));
      await tester.pump();

      controller.addError(Exception('Blocked'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('NO MOTION DATA'), findsOneWidget);
      expect(find.text(motionSensorErrorMessage), findsOneWidget);
      expect(controller.hasListener, isFalse);
    });

    testWidgets(
      'finishes with score 0 when valid resting motion data arrives',
      (tester) async {
        final controller = StreamController<AccelerometerEvent>.broadcast();
        addTearDown(controller.close);

        await enterGame(tester, controller.stream);
        await tester.tap(find.byKey(const Key('start_game_button')));
        await tester.pump();

        controller.add(AccelerometerEvent(0, 9.81, 0, DateTime(2026, 1, 1)));
        await tester.pump(const Duration(seconds: 13));
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('FINAL SCORE'), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('final_score'))).data,
          '0',
        );
        expect(controller.hasListener, isFalse);
      },
    );
  });
}
