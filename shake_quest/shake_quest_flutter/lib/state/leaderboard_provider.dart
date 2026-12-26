import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shake_quest_client/shake_quest_client.dart';

import '../client.dart';

typedef LeaderboardFetcher = Future<List<Score>> Function();

/// Fetches the top 10 ShakeQuest scores from the Serverpod backend.
final leaderboardFetcherProvider = Provider<LeaderboardFetcher>(
  (ref) =>
      () => client.score.getTopScores(),
);

/// Loads the top 10 scores, refreshing whenever invalidated or pulled.
final leaderboardProvider = FutureProvider.autoDispose<List<Score>>(
  (ref) => ref.read(leaderboardFetcherProvider)(),
  retry: (_, _) => null,
);
