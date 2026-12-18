import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import 'core/auth/current_user_provider.dart';
import 'core/localization/app_locale_provider.dart';
import 'core/platform/full_screen_intent_access.dart';
import 'core/platform/lock_screen_display.dart';
import 'core/push/push_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/accessibility_mode.dart';
import 'core/theme/accessibility_mode_provider.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  // Bug fix (Talha's 22 Nov real-device test, PR #106 splash work): the
  // native "00 Splash" screen (flutter_native_splash's generated Android
  // 12+ resources) was shrinking and sliding into a corner instead of
  // just handing off cleanly to the Flutter "00b Launch" screen
  // (splash_screen.dart). Root cause: `flutter_native_splash:create` only
  // generates the native resources — it does NOT, by itself, hold that
  // native splash on screen until Flutter is actually ready to draw.
  // Without `preserve()` here, Android 12+'s own SplashScreen API runs
  // ITS OWN default exit animation (a scale-down-and-move, which is
  // exactly the "shrink into a corner" glitch) on its own timer,
  // completely independent of whether this app's first frame is ready —
  // the two then visibly collide. `preserve()` holds the native splash
  // exactly as-is until something explicitly calls `.remove()` — see
  // splash_screen.dart's initState for where that happens, timed to the
  // same moment the Launch screen's own content is ready to take over.
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Task 3.14 — Firebase must be initialized before anything touches
  // FirebaseMessaging, and the background message handler must be
  // registered before runApp (it has to be in place even if the app is
  // killed moments later — that's the whole point of a background
  // handler). See push_service.dart's doc comments for why both of these
  // are otherwise minimal.
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // SEC-30 (App Check / Play Integrity, Talha, 18 Dec). Must run before
  // anything makes a real API call (ApiClient's AppCheckInterceptor reads
  // FirebaseAppCheck.instance.getToken() on every request) — same
  // "before runApp" reasoning as the Firebase init above. Debug builds
  // use the Debug provider (Play Integrity doesn't reliably pass on an
  // unsigned/sideloaded debug build); the debug token it prints to
  // Logcat on first run must be added to Firebase console under App
  // Check -> Manage debug tokens before debug builds will pass at all —
  // see the pubspec.yaml comment on this dependency for the version/API
  // constraint this call is written against.
  await FirebaseAppCheck.instance.activate(
    androidProvider: kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity,
    appleProvider: kDebugMode ? AppleProvider.debug : AppleProvider.deviceCheck,
  );

  runApp(
    const ProviderScope(
      child: HumsafarApp(),
    ),
  );
}

class HumsafarApp extends ConsumerStatefulWidget {
  const HumsafarApp({super.key});

  @override
  ConsumerState<HumsafarApp> createState() => _HumsafarAppState();
}

class _HumsafarAppState extends ConsumerState<HumsafarApp> {
  @override
  void initState() {
    super.initState();
    // Task 3.14 — one-time push wiring. Done here (not in SplashScreen)
    // because a notification tap can cold-start the app straight into
    // this widget before SplashScreen's own session check has run, and
    // the channels/permission-request need to exist regardless of which
    // screen ends up on top.
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializePush());
  }

  /// Wrapped in a try/catch for the same "push must never break core app
  /// flows" reasoning as `registerPushToken`/`unregisterPushToken` (see
  /// push_service.dart's doc comments) — if `Firebase.initializeApp()`
  /// hasn't run (or the platform has no Google Play Services), the rest
  /// of the app must still work. This is also what keeps
  /// `test/widget_test.dart`'s plain `pumpWidget(HumsafarApp())` smoke
  /// test passing: that test never bootstraps Firebase at all (nor does
  /// it override `apiClientProvider` the way the real screens' own
  /// tests do), so without this catch, every widget test that pumps
  /// `HumsafarApp` itself (not just push-specific tests) would crash on
  /// `FirebaseMessaging.instance` with "No Firebase App '[DEFAULT]' has
  /// been created".
  Future<void> _initializePush() async {
    try {
      final pushService = ref.read(pushServiceProvider);
      await pushService.initializeChannelsAndHandlers(
        onMessageTapped: _handleNotificationTap,
        // Bug fix (F-24, Sarim's 9 Nov report): a cold-start tap is held
        // here instead of navigated immediately — see
        // pendingColdStartNotificationProvider's doc comment in
        // push_service.dart for the splash-screen race this avoids.
        onColdStartTap: (data) => ref.read(pendingColdStartNotificationProvider.notifier).state = data,
      );
      // "Whenever Firebase gives the app a new token" (notification_contract.md)
      // — only re-register while someone is actually signed in; a token
      // refresh with nobody logged in has nothing to register it against.
      pushService.onTokenRefresh.listen((_) {
        if (ref.read(currentUserProvider) != null) {
          registerPushToken(ref.read);
        }
      });
    } catch (_) {
      // best-effort, see doc comment above
    }
    // Bug fix (F-13/F-29, this sweep — see MainActivity.onCreate()'s own
    // doc comment for the native half): that native code optimistically
    // sets "show over lock screen" before Flutter even starts, so a
    // genuine alarm/call cold start isn't launched behind a still-locked
    // keyguard waiting for AlarmScreen/IncomingCallScreen's own `initState`
    // to catch up. This is the other half — for every launch that ISN'T
    // actually one of those two screens (no notification involved at all,
    // or one that opens some other screen entirely), turn that optimistic
    // flag back off right away, well before this app would ever show
    // anything past its splash screen. `onColdStartTap` above (part of
    // the same `initializeChannelsAndHandlers` call just awaited) has
    // already set `pendingColdStartNotificationProvider` by this point if
    // a notification really did cold-start this launch — reading its
    // `type` here is enough, with no new plumbing.
    final pendingType = ref.read(pendingColdStartNotificationProvider)?['type'] as String?;
    if (pendingType != 'remote_alarm' && pendingType != 'incoming_call') {
      unawaited(LockScreenDisplay.disableIfNotActive());
    }
    // Bug fix (F-13, Sarim's 26 Nov retest): see
    // full_screen_intent_access.dart's class doc comment. Deliberately
    // outside the try/catch above — a Firebase init failure and this
    // Android-settings check are independent concerns, and a person
    // shouldn't lose this nudge just because push setup failed on their
    // device.
    unawaited(_checkFullScreenIntentAccess());
  }

  /// (F-13 fix) Shows a one-time-per-launch nudge if Android hasn't
  /// granted this app full-screen-intent access — see
  /// full_screen_intent_access.dart's class doc comment for why that can
  /// silently happen on Android 14+ even with the manifest permission
  /// declared. Shown every launch while still not granted, deliberately
  /// not persisted-dismissed anywhere — this gates whether a remote alarm
  /// or an incoming call actually wakes a locked screen, so staying
  /// visible until the person actually fixes it (or the OS re-grants it)
  /// is the honest behavior, not nagging for its own sake.
  Future<void> _checkFullScreenIntentAccess() async {
    final granted = await FullScreenIntentAccess.canUseFullScreenIntent();
    if (granted) return;
    final context = rootNavigatorKey.currentContext;
    // Bug fix (flutter analyze, use_build_context_synchronously): checking
    // this State's own `mounted` doesn't satisfy the lint, since it can't
    // tell that guards `context` specifically — `context.mounted` is the
    // check tied to the actual BuildContext used below.
    if (context == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.fullScreenAlarmPermissionTitle),
        content: Text(l10n.fullScreenAlarmPermissionBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.notNowButton)),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              FullScreenIntentAccess.openSettings();
            },
            child: Text(l10n.openSettingsButton),
          ),
        ],
      ),
    );
  }

  void _handleNotificationTap(Map<String, dynamic> data) {
    final context = rootNavigatorKey.currentContext;
    if (context == null) return;
    // Bug fix (F-24): the actual routing decision now lives in one shared
    // place (push_service.dart's navigateForNotificationTap) instead of
    // being duplicated here and in splash_screen.dart's cold-start replay.
    navigateForNotificationTap(context, data);
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final accessibilityMode = ref.watch(accessibilityModeProvider);
    final chosenLocale = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      title: 'Humsafar',
      debugShowCheckedModeBanner: false,
      // Bug fix (2026-08-11): DO NOT pass a mode-dependent theme here.
      // MaterialApp wraps `theme:` in its own internal AnimatedTheme, which
      // *animates* between the old and new ThemeData on every change via
      // ThemeData.lerp -> TextTheme.lerp -> TextStyle.lerp. That lerp
      // asserts both sides have the same TextStyle.inherit flag, and our
      // _standard/_highContrast themes are structurally asymmetric enough
      // (highContrast alone sets appBarTheme/elevatedButtonTheme, and only
      // 3 of ~15 TextTheme roles are ever explicitly set) that the
      // assertion fails mid-interpolation. That's the real cause of the
      // "Failed to interpolate TextStyles with different inherit values"
      // crash (and the GlobalKey/ink-features errors downstream of it) —
      // not routing, not SegmentedButton.
      //
      // Keeping this value CONSTANT means MaterialApp's internal
      // AnimatedTheme always animates from a ThemeData to itself (a no-op,
      // and since AppTheme's fields are `static final`, it's even the same
      // identical instance every rebuild) — so it never actually
      // interpolates and the assertion never runs.
      // Fix #8 (2026-10-25): languageCode is hardcoded 'en' here on
      // purpose, NOT Localizations.localeOf(context) or chosenLocale —
      // see the comment block above. This value must stay IDENTICAL
      // across rebuilds (same reasoning as AccessibilityMode.standard
      // being hardcoded here already); the real, locale-aware font swap
      // happens below in `builder`, through the plain (non-animated)
      // Theme widget this comment block already set up for exactly this
      // kind of safe, reactive swap.
      theme: AppTheme.themeFor(AccessibilityMode.standard, 'en'),
      routerConfig: router,
      locale: chosenLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // The REAL, live theme swap happens here instead: a plain (non-
      // animated) Theme widget wrapping the router's content. Toggling
      // accessibilityMode now just replaces the ThemeData outright on the
      // next frame — no lerp, no interpolation, no assertion to trip.
      builder: (context, child) {
        // Fix #8 (2026-10-25): this is the safe spot for the font to vary
        // by language — plain Theme, not AnimatedTheme, so switching
        // languages just replaces the ThemeData outright on the next
        // frame, same "no lerp, no interpolation" reasoning as the
        // accessibility-mode swap this builder already existed for.
        return Theme(
          data: AppTheme.themeFor(accessibilityMode, Localizations.localeOf(context).languageCode),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
