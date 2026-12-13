import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Bug fix (F-13/F-29, Sarim's repeated retests on 1.9.4 through 1.9.7 —
/// the alarm "rings ~2s, no full-screen alarm when locked" and the
/// incoming-call screen never actually appearing on a locked phone): a
/// `remote_alarm`/`incoming_call` push's `fullScreenIntent: true`
/// (`push_service.dart`) only gets Android to *attempt* launching this
/// app over the lock screen — `USE_FULL_SCREEN_INTENT` in
/// `AndroidManifest.xml` is necessary but not sufficient. The launched
/// Activity itself still has to explicitly ask to be shown over the
/// keyguard (`Activity.setShowWhenLocked`/`setTurnScreenOn`, API 27+, or
/// the older `WindowManager` flags below that). Nothing in this app ever
/// did, which is the real, previously-unverified root cause of F-13/F-29
/// surviving every fix round so far — a prior session's tracker entry
/// claimed this was already added to `MainActivity.kt`; reading the real
/// file found no such code anywhere.
///
/// **Why this isn't just "set the flag once in `onCreate`":** this app
/// has exactly one Activity (`MainActivity`) behind every screen. Setting
/// "show over lock screen" unconditionally there would mean *every*
/// screen — Vitals, Medical Vault, the exact PHI screens SEC-15 exists to
/// hide from a locked phone — would also draw over the keyguard. That's a
/// real security regression, not a style nitpick.
///
/// A literal separate Activity that the notification's full-screen intent
/// targets directly (the original "Option 1" shape) turned out not to be
/// buildable through `flutter_local_notifications`' public API — it
/// always routes a notification's tap/launch through the app's one
/// existing launcher Activity, with no per-notification Activity
/// override. So instead, this mirrors `secure_screen.dart`'s own proven
/// shape exactly: a reference-counted MethodChannel flag that the TWO
/// screens which should draw over the lock screen — `AlarmScreen` and
/// `IncomingCallScreen`, and only those two — turn on for exactly as long
/// as they're the screen on top, via [LockScreenDisplayMixin]. Same
/// "can't leak to another screen" guarantee Option 1 was chosen for,
/// built on a mechanism already shipped and working in this codebase
/// instead of an unverified assumption about the plugin's internals.
///
/// Reference-counted for the identical reason `SecureScreen` is: go_router
/// keeps a pushed screen's `State` alive underneath whatever's pushed on
/// top of it, so if either screen ever pushes something else on top of
/// itself, only popping back down to zero live users should actually
/// clear the native flag.
class LockScreenDisplay {
  LockScreenDisplay._();

  static const MethodChannel _channel = MethodChannel('humsafar.app/lock_screen_display');
  static int _activeCount = 0;

  static Future<void> enable() async {
    _activeCount++;
    if (_activeCount == 1) {
      await _invoke('enable');
    }
  }

  static Future<void> disable() async {
    if (_activeCount == 0) return;
    _activeCount--;
    if (_activeCount == 0) {
      await _invoke('disable');
    }
  }

  /// Bug fix (F-13/F-29, this sweep — see MainActivity.onCreate()'s own
  /// doc comment for the native half of this fix): `MainActivity` now
  /// sets the native flag optimistically, before Flutter even starts, so
  /// a genuine alarm/call cold start isn't launched behind a still-locked
  /// keyguard waiting for [enable] (AlarmScreen/IncomingCallScreen's own
  /// `initState`) to catch up. Called exactly once, very early in
  /// `main.dart`'s startup, for every launch that turns out NOT to be a
  /// genuine alarm/call cold start — undoes that optimistic default.
  ///
  /// A no-op whenever [_activeCount] is already above zero — if
  /// `enable()` has genuinely been called by the time this runs, this
  /// must never fight it. In practice that only happens if this
  /// particular ordering assumption about Flutter's own startup ever
  /// changes; today, `main.dart` always calls this before either screen
  /// could possibly have mounted yet.
  static Future<void> disableIfNotActive() async {
    if (_activeCount > 0) return;
    await _invoke('disable');
  }

  static Future<void> _invoke(String method) async {
    try {
      await _channel.invokeMethod(method);
    } on PlatformException {
      // Best-effort: a missing/failed native call shouldn't crash the
      // alarm/call screen it's meant to help show — worst case, the
      // screen still works normally, just without drawing over a locked
      // phone this one time.
    } on MissingPluginException {
      // Same reasoning — e.g. a widget test that never attaches the real
      // platform channel.
    }
  }
}

/// Mix this into `AlarmScreen`'s and `IncomingCallScreen`'s `State` —
/// see [LockScreenDisplay]'s own doc comment for why only these two —
/// to keep the native "show over lock screen" flag on for as long as
/// that screen is in the navigation stack.
mixin LockScreenDisplayMixin<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    LockScreenDisplay.enable();
  }

  @override
  void dispose() {
    LockScreenDisplay.disable();
    super.dispose();
  }
}
