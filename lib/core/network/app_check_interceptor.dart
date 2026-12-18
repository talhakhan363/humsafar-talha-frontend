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
    final token = await FirebaseAppCheck.instance.getToken();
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
