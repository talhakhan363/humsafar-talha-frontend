import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import 'api_config.dart';
import 'api_exception.dart';
import 'app_check_interceptor.dart';
import 'auth_interceptor.dart';
import 'certificate_pinning.dart';

/// Thin wrapper around Dio so every screen talks to one shared client
/// instead of constructing its own — base URL and the auth interceptor
/// live here, once. Every call normalizes failures into [ApiException],
/// so calling code only ever deals with one exception type, never a raw
/// DioException.
///
/// Also owns the 15-minute access-token refresh flow (SDS 11.3 / the auth
/// contract's suggested client flow): on a 401 `TOKEN_EXPIRED`, it calls
/// `/auth/refresh` once, saves the new pair, and retries the original
/// request exactly once. If that fails too, the original `ApiException`
/// propagates.
///
/// A 401 with any OTHER code (`TOKEN_REVOKED`, `TOKEN_INVALID`) is NOT
/// retried — per Abdullah's logout/change-password contract (2 Dec),
/// those mean the session is genuinely finished (signed out elsewhere,
/// or the password changed), and retrying with the refresh token would
/// just fail the same way. [_onSessionRevoked] handles this centrally:
/// clears local tokens and routes to login, so screens don't each need
/// to special-case it themselves.
class ApiClient {
  ApiClient({
    required Future<String?> Function() readAccessToken,
    required Future<String?> Function() readRefreshToken,
    required Future<void> Function({required String accessToken, required String refreshToken}) saveTokens,
    Future<void> Function()? onSessionRevoked,
    Dio? dio,
    String baseUrl = apiBaseUrl,
  })  : _readRefreshToken = readRefreshToken,
        _saveTokens = saveTokens,
        _onSessionRevoked = onSessionRevoked,
        // SEC-29 — only the real, default Dio (no `dio` injected, i.e. not
        // a test's fake/mock client) gets the pinned adapter. Tests that
        // pass their own `dio` are untouched, since they never make a real
        // TLS connection for this to apply to in the first place.
        //
        // Bug fix (F-33 follow-up #2, 21 Dec — Talha's register-screen
        // report, spinner stuck 1+ min with literally nothing on screen):
        // `BaseOptions` never set `connectTimeout`/`receiveTimeout` before
        // this. Dio's own default for both is null — wait forever. If the
        // TCP/TLS connection never completes and never explicitly fails
        // (a hung handshake, a dead/sleeping backend that never answers),
        // Dio just sits there indefinitely: no DioException, no exception
        // of any kind, so `_wrap`'s catch blocks below — including the
        // `[DEBUG]` catch-all from 1.9.11 — never fire, because nothing
        // has actually failed yet. That's why even the debug build showed
        // nothing: there was no error to show. A bounded connect/receive
        // timeout guarantees a real `DioException` within a fixed window
        // instead, which `_wrap`'s existing `on DioException catch` below
        // already handles. This does not by itself explain WHY the
        // connection is slow/hung (backend vs. SEC-29 pinning vs. network)
        // — it only guarantees the failure becomes visible instead of an
        // infinite silent wait.
        _dio = dio ??
            (Dio(BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
            ))..httpClientAdapter = buildPinnedHttpClientAdapter()) {
    _dio.interceptors.add(AuthInterceptor(readAccessToken: readAccessToken));
    // SEC-30 (App Check / Play Integrity, Talha, 18 Dec) — see
    // app_check_interceptor.dart's own doc comment for why this is a
    // separate interceptor rather than folded into AuthInterceptor.
    _dio.interceptors.add(AppCheckInterceptor());
  }

  final Dio _dio;
  final Future<String?> Function() _readRefreshToken;
  final Future<void> Function({required String accessToken, required String refreshToken}) _saveTokens;
  // Bug fix (SEC-06/07, Abdullah's 2 Dec logout + change-password work):
  // a 401 whose code is anything OTHER than TOKEN_EXPIRED (TOKEN_REVOKED —
  // signed out on another phone, or the password was changed elsewhere —
  // or TOKEN_INVALID) means the session is genuinely over per Abdullah's
  // own instruction: "do not try the refresh token, it will fail the same
  // way." There was no global reaction to this before (the named gap this
  // tracker has long called "no router redirect-guard hardening") — every
  // screen just got a thrown ApiException and showed whatever generic
  // error it already shows for any failure, with no actual sign-out.
  // This optional callback, wired in providers.dart, clears local tokens
  // and routes to login centrally instead of needing every single screen
  // to special-case this one failure mode.
  final Future<void> Function()? _onSessionRevoked;

  // Task 4.8 — `responseType` is new, used by the voice-message
  // playback flow (`GET /messages/{id}/audio`, messaging_contract.md):
  // that endpoint returns raw audio bytes, not JSON, and needs the auth
  // header, so it goes through this same client with
  // `responseType: ResponseType.bytes` rather than being handed to the
  // audio plugin as a bare URL (which would carry no auth header at
  // all — the contract is explicit that "a plain audio player URL will
  // not work"). Optional and defaults to null (Dio's own JSON default),
  // so every existing call site is unaffected.
  Future<Response<T>> get<T>(String path, {Map<String, dynamic>? queryParameters, ResponseType? responseType}) =>
      _wrap(() => _dio.get<T>(
            path,
            queryParameters: queryParameters,
            options: responseType == null ? null : Options(responseType: responseType),
          ));

  // Task 4.8 — `post` already accepted any `Object? data`, which Dio
  // happily sends as multipart/form-data when it's a `FormData`
  // instance (sets the content type itself based on the data's runtime
  // type) — so `POST /messages/voice`'s multipart upload needs no new
  // method here, just `post('/messages/voice', data: FormData.fromMap(...))`
  // at the call site (voice_recorder_sheet.dart).
  Future<Response<T>> post<T>(String path, {Object? data}) => _wrap(() => _dio.post<T>(path, data: data));

  Future<Response<T>> put<T>(String path, {Object? data}) => _wrap(() => _dio.put<T>(path, data: data));

  // Task 5.6 — first callers are PATCH .../records/{record_id} and
  // PATCH .../appointments/{appointment_id} (records_contract.md,
  // appointment_contract.md): both contracts are explicit about the
  // PATCH verb (distinct from medication_contract.md's PUT for the
  // same "edit some fields" shape), so this isn't just `put` under a
  // different name — the real backend only accepts a PATCH here.
  Future<Response<T>> patch<T>(String path, {Object? data}) => _wrap(() => _dio.patch<T>(path, data: data));

  // Task 3.14 — first caller is PUT/DELETE .../devices/push-token
  // (notification_contract.md): registering/forgetting an FCM token on
  // login/logout. Nothing used DELETE before this (the Task 3.15 schedule
  // screens deliberately use PUT {active:false} instead of the DELETE
  // variant their contracts also offer, for the same soft-off effect) —
  // added now rather than earlier because this is genuinely the first
  // real caller.
  Future<Response<T>> delete<T>(String path, {Map<String, dynamic>? queryParameters}) =>
      _wrap(() => _dio.delete<T>(path, queryParameters: queryParameters));

  Future<Response<T>> _wrap<T>(Future<Response<T>> Function() request, {bool isRetry = false}) async {
    try {
      // Bug fix (F-33 follow-up #3, 21 Dec — Talha's report: the
      // connectTimeout/receiveTimeout added to BaseOptions had ZERO
      // effect, same 1+ minute silent hang on both login and register).
      // Root suspicion: `HttpClient.connectionTimeout` (what Dio's
      // BaseOptions.connectTimeout is implemented on top of, even with
      // our own custom pinned adapter from certificate_pinning.dart)
      // only bounds the initial TCP connect step in dart:io — NOT the
      // TLS handshake / certificate-trust negotiation that follows it.
      // If SEC-29's pinned SecurityContext is the thing actually hanging
      // (rather than failing fast), that hang happens entirely INSIDE
      // the TLS upgrade step, after the TCP connect already succeeded —
      // meaning the BaseOptions timeout never had a chance to fire.
      // A raw `Future.timeout()` wrapped around the whole request, right
      // here, does not depend on Dio or dart:io honoring anything: it
      // simply stops waiting and throws after 20s no matter what the
      // adapter is doing underneath (TCP, TLS handshake, anything else).
      return await request().timeout(const Duration(seconds: 20));
    } on TimeoutException catch (e) {
      // This specific catch means the request function itself never
      // completed within 20s AND never threw its own DioException either
      // — i.e. a genuine hang below Dio, not a fast failure. In debug
      // builds, say so explicitly rather than falling into the generic
      // [DEBUG] catch-all below, since "it hung" and "it threw something
      // weird" are different findings and worth telling apart on screen.
      if (kDebugMode) {
        throw ApiException.unexpected(
            '[DEBUG] Hung >20s with no DioException and no other exception '
            '(likely stuck in the TLS handshake / certificate check): $e');
      }
      throw ApiException.unexpected('Can\'t reach the server. Check your connection and try again.');
    } on DioException catch (e) {
      final data = e.response?.data;
      // Real envelope is { "error": { "code", "message", "details" } } —
      // not the fields at the top level. This was the bug: unwrap it here.
      //
      // Bug fix (P-03 investigation, QA 5.10 Results v1.0, R-08/R-09):
      // every byte download in this app (records/vitals PDF export,
      // GET .../records/{id}/file, the voice-message audio endpoint)
      // calls `get` with `responseType: ResponseType.bytes`. Dio's byte
      // transformer applies to an ERROR response too, not just a
      // successful one — so when the server actually answers with its
      // normal JSON error envelope, it arrives here as raw `List<int>`,
      // not a `Map`, and used to fall straight past the unwrap below
      // into the generic "Network error" fallback. That is exactly the
      // "Preparing..., then an error" symptom with no real cause shown.
      // Decoding bytes as UTF-8 JSON first (when they parse as the
      // envelope shape) lets whatever is actually wrong with
      // GET .../records/export surface its real code/message instead
      // of this blanket fallback — which is what actually answers this
      // finding's open question ("confirm with the exact error") rather
      // than guessing at a fix for a cause that was never visible.
      Map<String, dynamic>? envelope;
      if (data is Map<String, dynamic>) {
        envelope = data['error'] as Map<String, dynamic>?;
      } else if (data is List<int>) {
        try {
          final decoded = jsonDecode(utf8.decode(data));
          if (decoded is Map<String, dynamic>) envelope = decoded['error'] as Map<String, dynamic>?;
        } catch (_) {
          // Not JSON text (a genuine binary body, or a truncated one) —
          // falls through to the generic message below, unchanged.
        }
      }
      final code = envelope?['code'] as String?;
      final statusCode = e.response?.statusCode;

      if (code == 'TOKEN_EXPIRED' && !isRetry) {
        if (await _tryRefresh()) {
          return _wrap(request, isRetry: true);
        }
      }

      // See _onSessionRevoked's doc comment above. Excludes the auth
      // bootstrap endpoints themselves (no token exists yet to be
      // revoked when calling these, and /auth/refresh's own 401 is
      // already handled by _tryRefresh's caller returning false above —
      // routing to login from inside a refresh attempt would be
      // redundant with whatever already-failed call triggered it).
      final path = e.requestOptions.path;
      final isAuthBootstrap =
          path.startsWith('/auth/login') || path.startsWith('/auth/register') || path.startsWith('/auth/refresh');
      if (statusCode == 401 && code != 'TOKEN_EXPIRED' && !isAuthBootstrap) {
        await _onSessionRevoked?.call();
      }

      if (envelope != null) {
        throw ApiException.fromJson(envelope, statusCode: statusCode);
      }
      // Bug fix (SEC-27, Sarim's 16 Dec ask, "a fixed network error text"):
      // this used to pass `e.message` straight through — Dio's own raw
      // exception text ("The request connection took longer than
      // 0:00:00.000000...", "SocketException: Failed host lookup...", a
      // raw TlsException string from SEC-29's own pinning check, etc.).
      // F-21 (Sarim's 9 Nov report) only ever fixed the one screen that
      // special-cased `code == 'unexpected_error'` itself — login_screen
      // .dart — leaving every OTHER screen that just shows a caught
      // ApiException's `.message` directly (camera_mode_screen.dart,
      // my_band_screen.dart, directory_screen.dart, and most of the rest)
      // still showing that same raw text whenever the failure was a
      // connectivity problem rather than a real server answer. Fixing it
      // once here, at the one place every such failure already passes
      // through, means every call site is covered without having to find
      // and special-case each one individually. Not localized (this layer
      // has no `BuildContext`/`AppLocalizations`, same reason every other
      // non-UI class in `core/` stays English-only) — still a plain,
      // readable sentence instead of a stack-trace-shaped one, which is
      // the actual problem this was asked to fix.
      //
      // Bug fix (F-33 follow-up #4, 21 Dec — after the PEM fix stopped
      // the synchronous pinning crash, login now throws a genuine
      // DioException with no server error envelope, i.e. a connectivity-
      // class failure, and this branch was swallowing ITS real type/
      // message too, same blind spot the other kDebugMode additions
      // already covered for every other path). Debug builds now show
      // the real `e.type`/`e.message` here as well, so we can finally see
      // whether this is still TLS-handshake-shaped (e.g. badCertificate,
      // connectionError) or something else entirely — release behavior
      // (the plain SEC-27 sentence) is unchanged.
      if (kDebugMode) {
        throw ApiException.unexpected('[DEBUG] DioException (no envelope): type=${e.type}, message=${e.message}, '
            'error=${e.error}');
      }
      throw ApiException.unexpected('Can\'t reach the server. Check your connection and try again.',
          statusCode: statusCode);
    } catch (e) {
      // Bug fix (F-33 follow-up, 21 Dec — Sarim's debug-apk-1.9.10 retest):
      // the `on DioException` catch above only ever sees a DioException.
      // Sarim's retest shows the login spinner running for the App
      // Check interceptor's new ~3s timeout, then resetting with NO
      // message at all — not even SEC-27's generic "can't reach the
      // server" text just above, which every DioException already falls
      // through to. That means whatever is actually failing here is
      // throwing something that ISN'T a DioException (leading suspect:
      // SEC-29's certificate-pinned SecurityContext rejecting the TLS
      // handshake outright, which can surface as a raw
      // TlsException/HandshakeException Dio's own adapter doesn't always
      // wrap) — it was escaping this method entirely and vanishing as an
      // unhandled Future error, logged to console but shown on screen
      // nowhere, in both debug and release.
      //
      // This directly answers Abdullah's 21 Dec ask ("make a build that
      // shows the real error text, tell me in one line which step
      // fails") without guessing further or needing two separate
      // deliberately-crippled test builds: surface the real exception's
      // type and message on screen, in debug builds only. `kDebugMode`
      // gates this off completely in release — a real user never sees
      // raw exception text there, only the SEC-27 message below.
      if (kDebugMode) {
        throw ApiException.unexpected('[DEBUG] ${e.runtimeType}: $e');
      }
      throw ApiException.unexpected('Can\'t reach the server. Check your connection and try again.');
    }
  }

  // Bug fix (token refresh lock, for Abdullah's SEC-06/07 logout fix):
  // several in-flight requests can each hit TOKEN_EXPIRED at the same
  // moment (any screen that fires more than one call on load), and
  // without this guard every one of them independently called
  // /auth/refresh with the SAME refresh token, still valid at that
  // instant. If the backend invalidates/rotates a refresh token the
  // moment it's used once — which is exactly what SEC-06/07 needs —
  // every refresh call after the genuine first one would fail on an
  // already-consumed token, spuriously logging the person out even
  // though the session was actually fine. Sharing one in-flight Future
  // (rather than a boolean flag, which can't hand later callers the
  // first call's actual result) means every concurrent 401 awaits and
  // reuses that one real refresh instead of racing its own.
  Future<bool>? _refreshInFlight;

  Future<bool> _tryRefresh() {
    return _refreshInFlight ??= _performRefresh().whenComplete(() => _refreshInFlight = null);
  }

  Future<bool> _performRefresh() async {
    final refreshToken = await _readRefreshToken();
    if (refreshToken == null) return false;
    try {
      final response = await _dio.post<Map<String, dynamic>>('/auth/refresh', data: {'refresh_token': refreshToken});
      final body = response.data;
      if (body == null) return false;
      await _saveTokens(accessToken: body['access_token'] as String, refreshToken: body['refresh_token'] as String);
      return true;
    } on DioException {
      return false;
    }
  }
}
