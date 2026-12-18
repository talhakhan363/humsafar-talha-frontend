import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Bug fix (SEC-15, Sarim's 22 Nov security review, Low): screenshots and
/// the Recent-apps thumbnail (which doubles as background screen
/// recording on some OEM skins) were unrestricted everywhere, including
/// the screens that show real PHI — the medical vault, vitals history/
/// entry, and the records screens (appointments, doctor links, record
/// access, add record). **Extended 17 Dec (SEC-27, Sarim's 16 Dec ask,
/// "FLAG_SECURE on more screens"): `camera_mode_screen.dart`** — this
/// phone's live pairing/viewer/clip status is exactly as screenshot-
/// sensitive as the screens above, and (same reasoning as Home/Chat) it
/// can be torn down by `context.go()` without a pop, so it uses
/// [VisibilityAwareSecureScreenMixin] below, not the plain one. **Extended
/// again 18 Dec (found while re-checking this list, not asked for by
/// name): `camera_screen.dart`** — the Guardian-side viewer screen, which
/// the same day's 6.10 steps 20-23 turned into one that renders the
/// dependent's actual live camera feed. Reached only by a push/pop
/// (`context.push('/guardian/camera', ...)` from
/// `dependent_detail_screen.dart`, left by a normal pop), so this one
/// uses the plain [SecureScreenMixin], not the visibility-aware one.
/// **Not yet
/// decided, named rather than silently skipped:** other screens that
/// show PHI-adjacent content in some form — Analytics (vitals/adherence
/// charts), a Dependent's live band readings, Chat, Alerts/Notices,
/// medication names on the dose-confirm/missed-dose screens — were not
/// added in this pass. Whether any of those belong on this list is a
/// scope call for the same person who drew the original line (Sarim),
/// not something to guess at screen by screen. Android's native
/// `FLAG_SECURE` blocks both of
/// those for the whole activity window while it's set; there's no
/// per-widget equivalent, so this talks to `MainActivity.kt` over a
/// `MethodChannel` to flip it for the activity as a whole, and
/// `SecureScreenMixin` below turns it on/off from each secure screen's own
/// lifecycle.
///
/// Reference-counted rather than a plain on/off toggle: go_router (like
/// `Navigator` generally) keeps a pushed screen's `State` alive
/// underneath whatever gets pushed on top of it — only popping calls
/// `dispose()`, pushing never does. So e.g. Vitals -> Add Vital Reading
/// calls `enable()` a 2nd time while Vitals' own `enable()` (from its own
/// `initState`) is still in effect; if `disable()` unconditionally turned
/// the native flag off as soon as Add Vital Reading's `dispose()` ran (on
/// popping back to Vitals), the flag would go off while Vitals — still a
/// secure screen — is back on screen underneath. Counting means the
/// native flag only actually clears once the LAST secure screen in the
/// stack has gone away.
class SecureScreen {
  SecureScreen._();

  static const MethodChannel _channel = MethodChannel('humsafar.app/secure_screen');
  static int _activeCount = 0;

  // Kill switch flipped back ON (17 Dec, Talha's explicit go-ahead, same
  // day as Sarim's SEC-15/SEC-27 asks): was OFF app-wide since 2 Dec so
  // scrcpy/screen-mirroring would keep working during dev/QA (see the
  // git history on this line for that period's reasoning). Talha's own
  // words authorizing this flip: he is not testing the app himself any
  // sooner or later from here on, so scrcpy/mirroring breaking is not his
  // problem to dodge anymore — if FLAG_SECURE being back on causes any
  // friction for Sarim's real-device testing, that's for Sarim to flag,
  // not something to silently work around again. The underlying Home/
  // dispose bug this switch was originally built to dodge was fixed
  // 5 Dec in app_router.dart (VisibilityAwareSecureScreenMixin on Home/
  // Chat), so this was already technically safe to flip before now —
  // flipping it back off again still needs Talha's explicit yes the same
  // way turning it on did, not an inference from a build type or a
  // tracker note.
  static const bool _disabledForTesting = false;

  static Future<void> enable() async {
    if (_disabledForTesting) return;
    _activeCount++;
    if (_activeCount == 1) {
      await _invoke('enable');
    }
  }

  static Future<void> disable() async {
    if (_disabledForTesting) return;
    if (_activeCount == 0) return;
    _activeCount--;
    if (_activeCount == 0) {
      await _invoke('disable');
    }
  }

  static Future<void> _invoke(String method) async {
    try {
      await _channel.invokeMethod(method);
    } on PlatformException {
      // Best-effort: a missing/failed native call shouldn't crash the
      // screen it's meant to protect, and nothing else reads this
      // channel's result.
    } on MissingPluginException {
      // Same reasoning — e.g. a widget test that never attaches the real
      // platform channel.
    }
  }
}

/// Mix this into any screen's `State` that shows PHI (see [SecureScreen]'s
/// own doc comment for which screens and why) to keep `FLAG_SECURE` on
/// for as long as that screen is in the navigation stack. Works on
/// `ConsumerState` too, since that extends `State<T>`.
///
/// Only correct for a screen that is always reached by a push and left by
/// a pop (Vitals, the Vault, records, Add Vital Reading, etc.) — `dispose`
/// firing is exactly what unwinds the count. For a root/shell screen that
/// `context.go()` can tear down WITHOUT a pop (Home, reached straight
/// after login/logout resetting the whole stack), use
/// [VisibilityAwareSecureScreenMixin] below instead — see this class's own
/// kill-switch doc comment for the real incident that distinction exists
/// to prevent.
mixin SecureScreenMixin<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    SecureScreen.enable();
  }

  @override
  void dispose() {
    SecureScreen.disable();
    super.dispose();
  }
}

/// Shared observer for [VisibilityAwareSecureScreenMixin] below. A screen
/// only learns it was covered or uncovered by subscribing to the same
/// [RouteObserver] instance the app's `GoRouter` is told to report to
/// (`observers: [secureScreenRouteObserver]` on the `GoRouter` constructor,
/// `app_router.dart`) — one shared instance app-wide, the standard
/// `RouteObserver`/`RouteAware` pattern.
final RouteObserver<ModalRoute<void>> secureScreenRouteObserver = RouteObserver<ModalRoute<void>>();

/// Visibility-aware alternative to [SecureScreenMixin], for a screen that
/// does not reliably `dispose()` on normal navigation — a root/shell
/// screen like Home, which `context.go()` can tear down by resetting the
/// whole stack rather than popping it (see [SecureScreen]'s kill-switch
/// doc comment: this is exactly the Home/Chat incident that broke
/// `SecureScreenMixin`'s initState/dispose counting app-wide). Tracks this
/// screen's actual on-top-of-stack visibility via
/// `RouteObserver`/`RouteAware` instead: `enable()` fires when this
/// route becomes the top route (first shown, or returned to after
/// popping whatever was on top of it); `disable()` fires when something
/// else is pushed on top of it, when it is popped, or — the stack-reset
/// case `didPop`/`didPushNext` can't see — when it is disposed while
/// still believing itself visible. An internal `_isEnabled` guard makes
/// every one of those paths idempotent, so whichever combination actually
/// fires for a given navigation never double-counts.
///
/// Needs `secureScreenRouteObserver` registered on the app's `GoRouter`
/// to ever fire — without that registration this mixin silently does
/// nothing, same best-effort shape as [SecureScreen]'s own native-channel
/// calls.
mixin VisibilityAwareSecureScreenMixin<T extends StatefulWidget> on State<T> implements RouteAware {
  bool _subscribed = false;
  bool _isEnabled = false;

  void _enable() {
    if (_isEnabled) return;
    _isEnabled = true;
    SecureScreen.enable();
  }

  void _disable() {
    if (!_isEnabled) return;
    _isEnabled = false;
    SecureScreen.disable();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null && !_subscribed) {
      _subscribed = true;
      secureScreenRouteObserver.subscribe(this, route);
      // A route that is already the current one when this first
      // subscribes never gets its own didPush callback (RouteObserver
      // only calls didPush for a route pushed AFTER subscribing) — this
      // covers that case. The _isEnabled guard above means a didPush
      // that does still fire right after is just a harmless no-op.
      if (route.isCurrent) _enable();
    }
  }

  @override
  void dispose() {
    secureScreenRouteObserver.unsubscribe(this);
    // Covers a stack reset (context.go()) tearing this screen down
    // without ever calling didPop/didPushNext — those two already clear
    // _isEnabled themselves when they do fire, so this is a no-op then.
    _disable();
    super.dispose();
  }

  @override
  void didPush() => _enable();

  @override
  void didPopNext() => _enable();

  @override
  void didPushNext() => _disable();

  @override
  void didPop() => _disable();
}
