import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/auth/current_user_provider.dart';
import '../../../core/platform/lock_screen_display.dart';
import '../../../core/theme/humsafar_colors.dart';

/// Task 4.7 — mockup 25d "Incoming call" (Dependent side). Reached from
/// a tap on the critical `incoming_call` push (see `main.dart`'s
/// `_handleNotificationTap`, which special-cases this type via
/// `push_service.dart`'s `incomingCallPushData` — that function returns
/// more than a route string, so it doesn't fit `routeForNotificationType`'s
/// plain `String?` signature and is kept separate).
///
/// On load, confirms the call is still `"ringing"` via a fresh
/// `GET /calls/{id}` before showing Accept/Decline — the push payload
/// itself is trusted only for *which* call to look at, not for whether
/// it's still live (the caller may have already hung up, or it may have
/// already timed out by the time this screen opens), same "trust the
/// push for identity, re-verify with a real GET" shape as
/// `WellnessCheckScreen`'s self-resolving pending check. See
/// `OutgoingCallScreen`'s doc comment for the full named field-name
/// caveat on `call_contract.md`'s assumed shape, and for why this
/// doesn't use ZegoCloud's own Call Invitation UI.
///
/// **Bug fix (Sarim's 1.9.5 retest, F-29/F-24): caller name now comes
/// from this same `GET /calls/{id}` call's `other_name` field**, not
/// from the push — see `push_service.dart`'s `incomingCallPushData` doc
/// comment for why the push never had a usable name to begin with.
/// Shows '…' (loading) rather than a blank/'?' avatar until that first
/// response lands.
///
/// **Bug fix (UI-20, Sarim's 1.9.5 design-vs-app pass):** was plain
/// `Colors.black`, same complaint as `OutgoingCallScreen` (mockup 17e) —
/// re-themed to `HumsafarColors.primaryDark` for consistency with the
/// rest of the app's palette. No Mute/Speaker controls added here on
/// purpose: Sarim's note cited the "Calling..." screen's controls
/// specifically, and this screen's job is just Accept/Decline before any
/// call state exists.
class IncomingCallScreen extends ConsumerStatefulWidget {
  const IncomingCallScreen({super.key, required this.callId, required this.isVideo});

  final String callId;
  final bool isVideo;

  @override
  ConsumerState<IncomingCallScreen> createState() => _IncomingCallScreenState();
}

enum _IncomingCallState { loading, ringing, accepting, alreadyOver, error }

// Bug fix (F-29, see lib/core/platform/lock_screen_display.dart's doc
// comment): draws over a locked phone for exactly as long as this screen
// is on top — the actual, previously-missing piece behind the incoming
// call screen never appearing on a locked phone.
class _IncomingCallScreenState extends ConsumerState<IncomingCallScreen> with LockScreenDisplayMixin<IncomingCallScreen> {
  _IncomingCallState _state = _IncomingCallState.loading;
  String? _errorMessage;
  String _callerName = '';

  @override
  void initState() {
    super.initState();
    _checkStillRinging();
  }

  Future<void> _checkStillRinging() async {
    try {
      final response = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/calls/${widget.callId}');
      final status = response.data?['status'] as String?;
      if (!mounted) return;
      // Bug fix (N-26, Sarim's 2 Dec retest): the call's own tray
      // notification (push_service.dart's firebaseMessagingBackgroundHandler,
      // keyed by `call_id.hashCode`) is `autoCancel: true`, which only
      // clears it if the person taps that exact tray entry — it never
      // clears if the call resolved any other way (answered/declined on
      // another device, or the backend's own missed-call timeout), leaving
      // a stale "is calling" notification sitting in the tray. If this
      // fresh GET already shows the call isn't `ringing` any more, it's
      // stale — cancel it the moment this screen finds out.
      if (status != 'ringing') {
        // Best-effort: this plugin's platform channel is never initialized
        // in the widget-test harness (no mocking of it exists in this
        // file's tests), so a bare call here throws LateInitializationError
        // under test. Same best-effort idiom as _decline's API call below.
        try {
          await FlutterLocalNotificationsPlugin().cancel(widget.callId.hashCode);
        } catch (_) {
          // ignore
        }
      }
      setState(() {
        // Bug fix (F-29/F-24): `other_name` (call_contract.md line 20) is
        // the real, contract-given source for the caller's display name —
        // see this class's own doc comment.
        _callerName = response.data?['other_name'] as String? ?? '';
        _state = status == 'ringing' ? _IncomingCallState.ringing : _IncomingCallState.alreadyOver;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _IncomingCallState.error;
        _errorMessage = e.message;
      });
    }
  }

  Future<void> _accept() async {
    setState(() => _state = _IncomingCallState.accepting);
    try {
      final response = await ref.read(apiClientProvider).post<Map<String, dynamic>>('/calls/${widget.callId}/accept');
      // Fixed 2026-10-24: the real backend sends this under `join`, not
      // `zego` — see call_screen.dart's class doc comment.
      final join = response.data?['join'] as Map<String, dynamic>?;
      if (!mounted) return;
      if (join == null) {
        setState(() => _state = _IncomingCallState.error);
        return;
      }
      final me = ref.read(currentUserProvider);
      // Bug fix (N-26, Sarim's 2 Dec retest): see _checkStillRinging's doc
      // comment — accepting resolves the call on THIS device, so its tray
      // notification is now stale too; nothing else would otherwise clear it.
      // Best-effort try/catch for the same reason as _checkStillRinging's.
      try {
        await FlutterLocalNotificationsPlugin().cancel(widget.callId.hashCode);
      } catch (_) {
        // ignore
      }
      // This await reopens an async gap after the earlier `mounted` check
      // above — re-check before touching context again.
      if (!mounted) return;
      context.pushReplacement(
        '/calls/active',
        extra: {
          'callId': widget.callId,
          'roomId': join['room_id'] as String,
          // app_id arrives as a string, not an int — must be parsed.
          'appId': int.parse(join['app_id'] as String),
          'token': join['token'] as String,
          'isVideo': widget.isVideo,
          'userId': join['user_id'] as String,
          'userName': me?.fullName ?? '',
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _state = _IncomingCallState.error;
        _errorMessage = e.message;
      });
    }
  }

  Future<void> _decline() async {
    try {
      await ref.read(apiClientProvider).post('/calls/${widget.callId}/decline');
    } on ApiException {
      // best-effort — declining is a courtesy; the backend's own missed-
      // timeout job is the fallback if this doesn't land, same reasoning
      // as OutgoingCallScreen's _cancelCall.
    }
    // Bug fix (N-26, Sarim's 2 Dec retest): the person is declining right
    // here regardless of whether the API call above landed, so the tray
    // notification is stale either way — cancel it unconditionally rather
    // than only on the API's success. Best-effort try/catch for the same
    // reason as _checkStillRinging's.
    try {
      await FlutterLocalNotificationsPlugin().cancel(widget.callId.hashCode);
    } catch (_) {
      // ignore
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: HumsafarColors.primaryDark,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _state == _IncomingCallState.loading
                ? const CircularProgressIndicator(color: Colors.white)
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 48,
                        child: Text(_callerName.isNotEmpty ? _callerName[0].toUpperCase() : '?'),
                      ),
                      const SizedBox(height: 16),
                      Text(_callerName, style: const TextStyle(color: Colors.white, fontSize: 22)),
                      const SizedBox(height: 8),
                      Text(_subtitle(l10n), style: const TextStyle(color: Colors.white70, fontSize: 16)),
                      const SizedBox(height: 32),
                      if (_state == _IncomingCallState.ringing)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconButton(
                              onPressed: _decline,
                              icon: const Icon(Icons.call_end, color: Colors.white),
                              iconSize: 56,
                              style: IconButton.styleFrom(backgroundColor: HumsafarColors.danger, shape: const CircleBorder()),
                              tooltip: l10n.declineCallButton,
                            ),
                            IconButton(
                              onPressed: _accept,
                              icon: const Icon(Icons.call, color: Colors.white),
                              iconSize: 56,
                              style: IconButton.styleFrom(backgroundColor: HumsafarColors.success, shape: const CircleBorder()),
                              tooltip: l10n.acceptCallButton,
                            ),
                          ],
                        )
                      else if (_state == _IncomingCallState.accepting)
                        const CircularProgressIndicator(color: Colors.white)
                      else
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(l10n.callScreenOkButton),
                        ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  String _subtitle(AppLocalizations l10n) {
    switch (_state) {
      case _IncomingCallState.loading:
        return '';
      case _IncomingCallState.ringing:
        return widget.isVideo ? l10n.incomingVideoCallLabel : l10n.incomingVoiceCallLabel;
      case _IncomingCallState.accepting:
        return l10n.callConnectingLabel;
      case _IncomingCallState.alreadyOver:
        return l10n.callAlreadyEndedMessage;
      case _IncomingCallState.error:
        return _errorMessage ?? l10n.callFailedMessage;
    }
  }
}
