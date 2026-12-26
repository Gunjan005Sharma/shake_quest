import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const int minNicknameLength = 2;
const int maxNicknameLength = 20;

/// Returns a clear user-facing error message if [rawNickname] is invalid,
/// or `null` when it passes validation.
String? validateNickname(String rawNickname) {
  final trimmed = rawNickname.trim();
  if (trimmed.isEmpty) {
    return 'Please enter a nickname to start.';
  }

  final charCount = trimmed.characters.length;
  if (charCount < minNicknameLength) {
    return 'Nickname must be at least $minNicknameLength characters.';
  }

  if (charCount > maxNicknameLength) {
    return 'Nickname must be $maxNicknameLength characters or fewer.';
  }

  return null;
}

/// Stores the active validated player nickname for the current session.
class NicknameNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  /// Validates and saves [rawNickname]. Returns an error message when invalid,
  /// or `null` on success.
  String? submit(String rawNickname) {
    final error = validateNickname(rawNickname);
    if (error != null) {
      return error;
    }
    state = rawNickname.trim();
    return null;
  }

  /// Clears the active nickname so the player can pick a different one.
  void clear() {
    state = null;
  }
}

final nicknameProvider = NotifierProvider<NicknameNotifier, String?>(
  NicknameNotifier.new,
);
