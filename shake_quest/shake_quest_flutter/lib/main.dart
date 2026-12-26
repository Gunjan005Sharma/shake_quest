// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'client.dart';
import 'screens/game_coming_soon_screen.dart';
import 'screens/nickname_screen.dart';
import 'state/nickname_provider.dart';
import 'theme/shake_quest_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(
    const ProviderScope(
      child: ShakeQuestApp(),
    ),
  );
}

class ShakeQuestApp extends StatelessWidget {
  const ShakeQuestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShakeQuest',
      debugShowCheckedModeBanner: false,
      theme: ShakeQuestTheme.build(),
      home: const ShakeQuestHome(),
    );
  }
}

class ShakeQuestHome extends ConsumerStatefulWidget {
  const ShakeQuestHome({super.key});

  @override
  ConsumerState<ShakeQuestHome> createState() => _ShakeQuestHomeState();
}

class _ShakeQuestHomeState extends ConsumerState<ShakeQuestHome> {
  String _lastNickname = '';

  @override
  Widget build(BuildContext context) {
    final nickname = ref.watch(nicknameProvider);
    if (nickname != null) {
      _lastNickname = nickname;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 340),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: nickname == null
          ? NicknameScreen(
              key: const ValueKey('nickname_screen'),
              initialNickname: _lastNickname,
            )
          : GameComingSoonScreen(
              key: const ValueKey('coming_soon_screen'),
              nickname: nickname,
            ),
    );
  }
}
