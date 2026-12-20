import 'package:dio/dio.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

/// Computes the App Check header to attach to an outgoing request
/// (SEC-30). Deliberately a plain function, same reasoning as
/// `buildAuthHeaders` in `auth_interceptor.dart` — trivially
/// unit-testable without constructing any Dio/Firebase internals.
///
/// Best-effort, same shape as `SecureScreen._invoke`'s catch blocks:
/// `getToken()` can fail (App Check not yet activated in a test, Play
/// Integrity unreachable, device has no Google Play Services) and that
/// must never block a real API call — a request simply goes out without
/// the header in that case. Abdullah's backend verification starts in
/// log-only mode specifically so a gap here doesn't lock anyone out
/// before both sides have confirmed real traffic carries a valid token.
Future<Map<String, String>> buildAppCheckHeaders() async {
  try {
    // Bug fix (F-33, Sarim's 20 Dec report: login does nothing on
    // debug-apk-1.9.9 and release-apk-1.1, on every phone, every network
    // condition, correct or wrong password — Render's own logs confirmed
    // zero login requests ever arrive). Root cause: this `catch` only
    // protects against `getToken()` THROWING — it does nothing if the
    // call just never completes, and on a phone with no registered debug
    // token (the debug provider) or no Play-attested install (Play
    // Integrity, a sideloaded release APK), it hangs instead of failing.
    // Dio's interceptor never calls `handler.next()` in that case, so
    // EVERY request — including /auth/login — freezes before it ever
    // reaches the network layer, with no exception, no timeout, no sign
    // of anything happening. A short timeout turns that hang into a
    // normal, already-handled failure (same `catch` below), matching
    // this function's own existing best-effort intent: a missing/failed
    // token must never block a real API call.
    final token = await FirebaseAppCheck.instance.getToken().timeout(const Duration(seconds: 3));
    return token == null ? {} : {'X-Firebase-AppCheck': token};
  } catch (_) {
    return {};
  }
}

/// Attaches the current Firebase App Check token to every outgoing
/// request (SEC-30), via the header name Firebase's own docs specify
/// for a custom (non-Firebase) backend verifying tokens itself
/// (`X-Firebase-AppCheck`) — this is what Abdullah's backend needs to
/// read and verify.
///
/// Added as its own interceptor alongside `AuthInterceptor`, not merged
/// into it — the two headers prove two different things. Authorization
/// proves which signed-in user is making the request; App Check proves
/// the request comes from a genuine, unmodified copy of this app. A
/// request can legitimately need one without the other (`/auth/login`
/// has no access token yet, but is still worth attesting), so keeping
/// them as separate interceptors means either can be added, removed, or
/// reordered without touching the other's logic.
class AppCheckInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    options.headers.addAll(await buildAppCheckHeaders());
    handler.next(options);
  }
}
