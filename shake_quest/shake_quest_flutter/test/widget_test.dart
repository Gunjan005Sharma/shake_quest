// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shake_quest/main.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildApp() {
    return const ProviderScope(child: ShakeQuestApp());
  }

  Future<void> pumpPastTransition(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
  }

  testWidgets('shows error for empty and whitespace-only nickname', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await pumpPastTransition(tester);

    expect(find.text('PLAYER NICKNAME'), findsOneWidget);

    await tester.tap(find.byKey(const Key('continue_button')));
    await pumpPastTransition(tester);
    expect(find.text('Please enter a nickname to start.'), findsOneWidget);
    expect(find.text('Game coming soon'), findsNothing);

    await tester.enterText(find.byKey(const Key('nickname_field')), '   ');
    await tester.tap(find.byKey(const Key('continue_button')));
    await pumpPastTransition(tester);
    expect(find.text('Please enter a nickname to start.'), findsOneWidget);
    expect(find.text('Game coming soon'), findsNothing);
  });

  testWidgets('shows error when nickname is shorter than 2 characters', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await pumpPastTransition(tester);

    await tester.enterText(find.byKey(const Key('nickname_field')), 'A');
    await tester.tap(find.byKey(const Key('continue_button')));
    await pumpPastTransition(tester);

    expect(
      find.text('Nickname must be at least 2 characters.'),
      findsOneWidget,
    );
    expect(find.text('Game coming soon'), findsNothing);
  });

  testWidgets('shows error when nickname is longer than 20 characters', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await pumpPastTransition(tester);

    await tester.enterText(
      find.byKey(const Key('nickname_field')),
      'ABCDEFGHIJKLMNOPQRSTU',
    );
    await pumpPastTransition(tester);

    expect(
      find.text('Nickname must be 20 characters or fewer.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('continue_button')));
    await pumpPastTransition(tester);
    expect(find.text('Game coming soon'), findsNothing);
  });

  testWidgets('accepts 2-character nickname and shows Game coming soon', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp());
    await pumpPastTransition(tester);

    await tester.enterText(find.byKey(const Key('nickname_field')), ' Jo ');
    await tester.tap(find.byKey(const Key('continue_button')));
    await pumpPastTransition(tester);

    expect(find.text('Game coming soon'), findsOneWidget);
    expect(find.text('PLAYER: Jo'), findsOneWidget);
  });

  testWidgets(
    'accepts 20-character nickname and allows returning to change it',
    (tester) async {
      const twentyChars = 'ShakeChampion1234567';
      expect(twentyChars.length, 20);

      await tester.pumpWidget(buildApp());
      await pumpPastTransition(tester);

      await tester.enterText(
        find.byKey(const Key('nickname_field')),
        twentyChars,
      );
      await tester.testTextInput.receiveAction(TextInputAction.go);
      await pumpPastTransition(tester);

      expect(find.text('Game coming soon'), findsOneWidget);
      expect(find.text('PLAYER: $twentyChars'), findsOneWidget);

      await tester.tap(find.byKey(const Key('change_nickname_button')));
      await pumpPastTransition(tester);

      expect(find.text('PLAYER NICKNAME'), findsOneWidget);
      final field = tester.widget<TextField>(
        find.byKey(const Key('nickname_field')),
      );
      expect(field.controller?.text, twentyChars);
    },
  );
}
