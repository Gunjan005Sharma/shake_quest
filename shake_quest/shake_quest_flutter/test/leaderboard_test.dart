import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shake_quest/main.dart';
import 'package:shake_quest/screens/leaderboard_screen.dart';
import 'package:shake_quest/state/leaderboard_provider.dart';
import 'package:shake_quest/state/shake_game_provider.dart';
import 'package:shake_quest_client/shake_quest_client.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Score makeScore(int id, String nickname, int score, int minuteOffset) {
    return Score(
      id: id,
      nickname: nickname,
      score: score,
      createdAt: DateTime.utc(2026, 1, 1, 12, minuteOffset),
    );
  }

  Widget buildLeaderboard(LeaderboardFetcher fetcher) {
    return ProviderScope(
      overrides: [
        leaderboardFetcherProvider.overrideWithValue(fetcher),
      ],
      child: const MaterialApp(home: LeaderboardScreen()),
    );
  }

  testWidgets('shows loading state then rank, nickname, and score rows', (
    tester,
  ) async {
    final completer = Completer<List<Score>>();
    await tester.pumpWidget(buildLeaderboard(() => completer.future));

    expect(find.byKey(const Key('leaderboard_loading')), findsOneWidget);
    expect(find.text('Loading leaderboard…'), findsOneWidget);

    completer.complete([
      makeScore(1, 'Alpha', 35, 1),
      makeScore(2, 'Bravo', 28, 2),
      makeScore(3, 'Charlie', 28, 5),
    ]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const Key('leaderboard_loading')), findsNothing);
    expect(find.text('#1'), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('35'), findsOneWidget);
    expect(find.text('#2'), findsOneWidget);
    expect(find.text('Bravo'), findsOneWidget);
    expect(find.text('#3'), findsOneWidget);
    expect(find.text('Charlie'), findsOneWidget);
  });

  testWidgets('shows empty state when no scores exist', (tester) async {
    await tester.pumpWidget(buildLeaderboard(() async => []));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const Key('leaderboard_empty')), findsOneWidget);
    expect(find.text('NO SCORES YET'), findsOneWidget);
  });

  testWidgets('shows error state and retry loads scores', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      buildLeaderboard(() async {
        attempts += 1;
        if (attempts == 1) {
          throw Exception('Server unavailable');
        }
        return [makeScore(1, 'RetryHero', 19, 1)];
      }),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byKey(const Key('leaderboard_error')), findsOneWidget);
    expect(find.byKey(const Key('leaderboard_retry_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('leaderboard_retry_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(attempts, 2);
    expect(find.text('RetryHero'), findsOneWidget);
    expect(find.text('19'), findsOneWidget);
  });

  testWidgets('supports pull to refresh to reload scores', (tester) async {
    var fetchCount = 0;
    await tester.pumpWidget(
      buildLeaderboard(() async {
        fetchCount += 1;
        return [
          makeScore(fetchCount, fetchCount == 1 ? 'First' : 'Updated', 20, 1),
        ];
      }),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('First'), findsOneWidget);
    expect(fetchCount, 1);

    final refreshIndicator = tester.widget<RefreshIndicator>(
      find.byKey(const Key('leaderboard_refresh_indicator')),
    );
    await refreshIndicator.onRefresh();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(fetchCount, 2);
    expect(find.text('Updated'), findsOneWidget);
  });

  testWidgets(
    'opens leaderboard from game screen and from finished card',
    (tester) async {
      final controller = StreamController<AccelerometerEvent>.broadcast();
      addTearDown(controller.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            accelerometerStreamProvider.overrideWithValue(controller.stream),
            scoreSubmitterProvider.overrideWithValue(
              ({required nickname, required score}) async =>
                  makeScore(1, nickname, score, 1),
            ),
            leaderboardFetcherProvider.overrideWithValue(
              () async => [makeScore(1, 'Bolt', 12, 1)],
            ),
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

      // Open from game screen header.
      await tester.tap(find.byKey(const Key('game_leaderboard_button')));
      await tester.pumpAndSettle();
      expect(find.text('LEADERBOARD'), findsOneWidget);
      expect(find.text('Bolt'), findsOneWidget);

      await tester.tap(find.byKey(const Key('leaderboard_back_button')));
      await tester.pumpAndSettle();
      expect(find.text('READY TO SHAKE?'), findsOneWidget);

      // Finish a round and open from finished card.
      await tester.tap(find.byKey(const Key('start_game_button')));
      await tester.pump();
      controller.add(AccelerometerEvent(0, 9.81, 0, DateTime(2026, 1, 1)));
      await tester.pump(const Duration(seconds: 13));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('FINAL SCORE'), findsOneWidget);

      await tester.tap(find.byKey(const Key('finished_leaderboard_button')));
      await tester.pumpAndSettle();
      expect(find.text('LEADERBOARD'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);

      // Returning preserves the finished card.
      await tester.tap(find.byKey(const Key('leaderboard_back_button')));
      await tester.pumpAndSettle();
      expect(find.text('FINAL SCORE'), findsOneWidget);
    },
  );
}
