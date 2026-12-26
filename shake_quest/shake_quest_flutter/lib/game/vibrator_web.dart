import 'dart:js_interop';

@JS('navigator')
external _Navigator? get _navigator;

extension type _Navigator(JSObject _) implements JSObject {
  external JSAny? get vibrate;

  @JS('vibrate')
  external bool callVibrate(int pattern);
}

/// Uses the browser Vibration API when supported; does nothing otherwise.
void vibrateMs(int durationMs) {
  try {
    final nav = _navigator;
    if (nav == null || nav.vibrate == null) {
      return;
    }
    nav.callVibrate(durationMs);
  } catch (_) {
    // Ignore unsupported browsers or blocked vibration calls.
  }
}
