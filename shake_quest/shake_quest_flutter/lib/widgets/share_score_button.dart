// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class ShareScoreButton extends StatelessWidget {
  const ShareScoreButton({super.key, required this.score});

  final int score;

  Future<void> _share(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final text =
        'Maine Shake Quest mein $score score kiya! Hara ke dikhao: '
        'https://shake-quest-gunjan.serverpod.space';
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, mailToFallbackEnabled: false),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: text));
      messenger.showSnackBar(
        const SnackBar(content: Text('Message copy ho gaya!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () => _share(context),
      icon: const Icon(Icons.share_rounded),
      label: const Text('SHARE SCORE'),
    );
  }
}
