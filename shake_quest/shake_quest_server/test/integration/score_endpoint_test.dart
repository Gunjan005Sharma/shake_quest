import 'package:shake_quest_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Score endpoint', (sessionBuilder, endpoints) {
    final session = sessionBuilder.build();

    test('when no scores exist then getTopScores returns empty list', () async {
      final scores = await endpoints.score.getTopScores(sessionBuilder);
      expect(scores, isEmpty);
    });

    test(
      'when submitting a valid score then trims nickname and sets UTC createdAt',
      () async {
        final before = DateTime.now().toUtc();
        final saved = await endpoints.score.submitScore(
          sessionBuilder,
          nickname: '  Ace  ',
          score: 25,
        );
        final after = DateTime.now().toUtc();

        expect(saved.id, isNotNull);
        expect(saved.nickname, 'Ace');
        expect(saved.score, 25);
        expect(saved.createdAt.isUtc, isTrue);
        expect(
          saved.createdAt.isBefore(before.subtract(const Duration(seconds: 1))),
          isFalse,
        );
        expect(
          saved.createdAt.isAfter(after.add(const Duration(seconds: 1))),
          isFalse,
        );
      },
    );

    test(
      'when submitting an invalid score then throws ScoreValidationException',
      () async {
        await expectLater(
          endpoints.score.submitScore(
            sessionBuilder,
            nickname: 'A',
            score: 10,
          ),
          throwsA(isA<ScoreValidationException>()),
        );
        await expectLater(
          endpoints.score.submitScore(
            sessionBuilder,
            nickname: 'ValidPlayer',
            score: 47,
          ),
          throwsA(isA<ScoreValidationException>()),
        );
      },
    );

    test(
      'when more than 10 scores exist with ties then getTopScores returns '
      'top 10 ordered by score desc and earlier createdAt first',
      () async {
        final base = DateTime.utc(2026, 1, 1, 12, 0, 0);
        await Score.db.insert(session, [
          Score(nickname: 'Low1', score: 1, createdAt: base),
          Score(nickname: 'Low2', score: 2, createdAt: base),
          Score(
            nickname: 'TieLate',
            score: 30,
            createdAt: base.add(const Duration(minutes: 10)),
          ),
          Score(
            nickname: 'TieEarly',
            score: 30,
            createdAt: base.add(const Duration(minutes: 1)),
          ),
          Score(
            nickname: 'TieMid',
            score: 30,
            createdAt: base.add(const Duration(minutes: 5)),
          ),
          Score(nickname: 'Top1', score: 40, createdAt: base),
          Score(nickname: 'P25', score: 25, createdAt: base),
          Score(nickname: 'P24', score: 24, createdAt: base),
          Score(nickname: 'P23', score: 23, createdAt: base),
          Score(nickname: 'P22', score: 22, createdAt: base),
          Score(nickname: 'P21', score: 21, createdAt: base),
          Score(nickname: 'P20', score: 20, createdAt: base),
        ]);

        final top = await endpoints.score.getTopScores(sessionBuilder);
        expect(top, hasLength(10));
        expect(top.map((s) => s.nickname).toList(), [
          'Top1',
          'TieEarly',
          'TieMid',
          'TieLate',
          'P25',
          'P24',
          'P23',
          'P22',
          'P21',
          'P20',
        ]);
      },
    );
  });
}
