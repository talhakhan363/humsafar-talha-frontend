import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';
// 18 Dec: see camera_mode_screen.dart's matching comment — switched to the
// byte-identical zego_express_engine_for_uikit package (same API, same
// native Android plugin class) so the app ships one native Zego engine
// copy instead of two, fixing the real dex-merge build failure.
import 'package:zego_express_engine_for_uikit/zego_express_engine.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/platform/secure_screen.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';

/// Task 6.9 — Guardian-side camera screen (mockups 19/19c). Originally
/// shipped as a UI-only slice (pairing/watch-session lifecycle against
/// `camera_contract.md`, no real video). **6.10 steps 20-23 (Talha's
/// master 27-step list, 18 Dec): video playback is now wired**, via the
/// raw Zego Express Engine SDK — the same integration
/// `camera_mode_screen.dart` now uses on the publisher side (see that
/// screen's own doc comment, including the one real flagged risk of
/// combining this with `zego_uikit_prebuilt_call`, Task 4.1/4.4's own
/// SDK, in the same app).
///
/// **Field-name fix, 2026-10-22 (real bug, found and reported by Sarim
/// against the real `camera_contract.md` on `dev`):** this screen was
/// first built from a written contract summary, not the contract file
/// itself. The real shapes:
/// - `GET /dependents/{id}/camera` → `{"paired": bool, "online": bool,
///   "viewers_now": int, "max_viewers": int}` — NOT `{"status": ...}`.
/// - `GET /dependents/{id}/camera/stream` (start/renew a watch session)
///   → carries no viewer count at all; errors mapped below.
/// - `DELETE /dependents/{id}/camera/stream` (stop watching) — unchanged.
///
/// Fixed below: pairing is now a bool (`_isPaired`), not a string
/// status. Since `/camera/stream` doesn't return a viewer count, the
/// live count shown while watching is read from `GET /dependents/{id}/
/// camera`'s `viewers_now` instead — fetched once right after starting
/// to watch, then refreshed alongside each 30s session renewal. This
/// means the displayed count can lag the real one by up to the renew
/// interval, same as the renewal itself already could; named here as a
/// real but minor tradeoff, not silently assumed to be exact. `online`
/// and `max_viewers` are read but not yet surfaced in the UI — this
/// screen never showed either before the fix, so that's not a new gap.
///
/// If any of these shapes still don't match, only the methods below
/// need adjusting — the screen's states/tests don't depend on the exact
/// field names, just on what they decode to.
class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key, required this.dependentId, required this.dependentLabel});

  final String dependentId;
  final String dependentLabel;

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

// SEC-15 follow-up (Talha, 18 Dec, found while re-checking FLAG_SECURE
// coverage): steps 20-23 of this same day turned this screen from a
// pairing-status-only view into one that renders the dependent's actual
// live camera feed — exactly the kind of screenshot-sensitive content
// secure_screen.dart's own doc comment is about, and this screen had no
// coverage at all until now. Reached only by context.push('/guardian/
// camera', ...) from dependent_detail_screen.dart and left by a pop
// (back button / context.pop()), never by a context.go() stack reset —
// same push/pop shape as the Vault/Vitals/records screens — so the plain
// SecureScreenMixin is correct here, not VisibilityAwareSecureScreenMixin
// (that one is only for a root/shell screen like Home/Chat/camera mode
// that context.go() can tear down without a pop).
class _CameraScreenState extends ConsumerState<CameraScreen> with SecureScreenMixin<CameraScreen> {
  // "renew every 30 s" per the written contract summary of Task 6.3.
  static const _renewInterval = Duration(seconds: 30);

  bool _isLoadingPairing = true;
  String? _pairingLoadError;
  bool _isPaired = false;

  bool _isStartingOrStopping = false;
  bool _isWatching = false;
  String? _watchError;
  int? _viewerCount;
  Timer? _renewTimer;

  // (6.10 steps 20-23 — Zego Express Engine video playback)
  bool _zegoEngineReady = false;
  String? _viewRoomId;
  String? _viewStreamId;
  int? _remoteViewId;
  Widget? _remoteVideoWidget;

  @override
  void initState() {
    super.initState();
    _loadPairingStatus();
  }

  @override
  void dispose() {
    _renewTimer?.cancel();
    // (6.10 steps 20-23) same "leave nothing running past this screen's
    // own lifetime" reasoning as camera_mode_screen.dart's dispose(),
    // same chained-not-parallel ordering reasoning too.
    if (_isWatching) {
      unawaited(_disconnectFromRoom().then((_) {
        if (_zegoEngineReady) ZegoExpressEngine.destroyEngine();
      }));
    } else if (_zegoEngineReady) {
      unawaited(ZegoExpressEngine.destroyEngine());
    }
    super.dispose();
  }

  Future<void> _loadPairingStatus() async {
    setState(() {
      _isLoadingPairing = true;
      _pairingLoadError = null;
    });
    try {
      final response =
          await ref.read(apiClientProvider).get<Map<String, dynamic>>('/dependents/${widget.dependentId}/camera');
      if (!mounted) return;
      setState(() {
        _isPaired = (response.data?['paired'] as bool?) ?? false;
        _isLoadingPairing = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingPairing = false;
        _pairingLoadError = e.message;
      });
    }
  }

  String _messageFor(ApiException e) {
    final l10n = AppLocalizations.of(context)!;
    switch (e.code) {
      case 'CAMERA_NOT_PAIRED':
        return l10n.cameraNotPairedMessage;
      case 'CAMERA_OFFLINE':
        return l10n.cameraOfflineError;
      case 'MODULE_ACCESS_DENIED':
        return l10n.moduleAccessDeniedCameraError;
      case 'MAX_VIEWERS_REACHED':
        return l10n.cameraMaxViewersError;
      default:
        return e.message;
    }
  }

  Future<void> _startWatching() async {
    setState(() {
      _isStartingOrStopping = true;
      _watchError = null;
    });
    try {
      final response =
          await ref.read(apiClientProvider).get<Map<String, dynamic>>('/dependents/${widget.dependentId}/camera/stream');
      if (!mounted) return;
      // (6.10 steps 20-23) `join` is the viewer token, same shape
      // `camera_mode_screen.dart`'s publisher side reads — confirmed
      // from the real `camera_contract.md`, not guessed.
      final join = response.data?['join'] as Map<String, dynamic>?;
      if (join != null) await _connectToRoom(join);
      if (!mounted) return;
      setState(() => _isWatching = true);
      await _refreshViewerCount();
      _renewTimer = Timer.periodic(_renewInterval, (_) => _renewWatching());
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _watchError = _messageFor(e));
    } finally {
      if (mounted) setState(() => _isStartingOrStopping = false);
    }
  }

  /// (6.10 steps 20-23) Logs into the camera phone's Zego room as a
  /// non-publishing viewer and subscribes to its stream — the viewer
  /// counterpart to `camera_mode_screen.dart`'s `_startPublishing`, same
  /// `join` shape (`{provider, app_id, room_id, stream_id, user_id,
  /// token, expires_at}`), same token-only auth (no `appSign`). See that
  /// screen's doc comment for the one real flagged integration risk
  /// shared by both sides of this feature.
  Future<void> _connectToRoom(Map<String, dynamic> join) async {
    final rawAppId = join['app_id'];
    final appId = rawAppId is int ? rawAppId : int.parse(rawAppId as String);
    final roomId = join['room_id'] as String;
    final streamId = join['stream_id'] as String;
    final userId = join['user_id'] as String;
    final token = join['token'] as String;

    if (!_zegoEngineReady) {
      await ZegoExpressEngine.createEngineWithProfile(ZegoEngineProfile(appId, ZegoScenario.Default));
      _zegoEngineReady = true;
    }
    final roomConfig = ZegoRoomConfig.defaultConfig()..token = token;
    await ZegoExpressEngine.instance.loginRoom(roomId, ZegoUser(userId, userId), config: roomConfig);
    final remoteWidget = await ZegoExpressEngine.instance.createCanvasView((viewId) {
      _remoteViewId = viewId;
      unawaited(ZegoExpressEngine.instance.startPlayingStream(
        streamId,
        canvas: ZegoCanvas(viewId, viewMode: ZegoViewMode.AspectFill),
      ));
    });
    _viewRoomId = roomId;
    _viewStreamId = streamId;
    if (mounted) setState(() => _remoteVideoWidget = remoteWidget);
  }

  /// Reverse of `_connectToRoom` — best-effort, same "leaving either
  /// way" reasoning as every other cleanup call in this screen. Does
  /// NOT destroy the engine itself; `dispose()` is the one place that
  /// happens.
  Future<void> _disconnectFromRoom() async {
    // (Bug fix, found by Talha's real `flutter test` run: TC-6.9-06 threw
    // "_lifecycleState != _ElementLifecycle.defunct" on dispose) `dispose()`
    // chains this method with `.then(...)`, and when every `if` below is
    // false (nothing to actually await — e.g. `_connectToRoom` was never
    // reached), this whole `async` body runs SYNCHRONOUSLY inside the
    // call to `dispose()` itself, before Flutter has cleared this State's
    // `_element` — so `mounted` below would read true even though the
    // element's lifecycle is already `defunct`, and `setState` throws.
    // This `await` guarantees at least one real microtask gap, so by the
    // time `mounted` is checked, `dispose()` has fully returned and
    // `_element` is already cleared on the dispose-triggered path, while
    // the live `_stopWatching` path (still mounted) is unaffected.
    await Future<void>.value();
    try {
      if (_viewStreamId != null) {
        await ZegoExpressEngine.instance.stopPlayingStream(_viewStreamId!);
      }
      if (_remoteViewId != null) {
        await ZegoExpressEngine.instance.destroyCanvasView(_remoteViewId!);
      }
      if (_viewRoomId != null) {
        await ZegoExpressEngine.instance.logoutRoom(_viewRoomId!);
      }
    } catch (_) {
      // best-effort — see _renewWatching's own reasoning.
    } finally {
      _viewRoomId = null;
      _viewStreamId = null;
      _remoteViewId = null;
      if (mounted) setState(() => _remoteVideoWidget = null);
    }
  }

  /// `/camera/stream` carries no viewer count (see the class doc
  /// comment's field-name fix) — the count shown while watching comes
  /// from this separate, best-effort read of the pairing-status
  /// endpoint's `viewers_now` instead.
  Future<void> _refreshViewerCount() async {
    try {
      final response =
          await ref.read(apiClientProvider).get<Map<String, dynamic>>('/dependents/${widget.dependentId}/camera');
      if (!mounted) return;
      setState(() => _viewerCount = response.data?['viewers_now'] as int?);
    } on ApiException {
      // best-effort — see doc comment above and _renewWatching below.
    }
  }

  /// Best-effort renewal — same "don't let a transient failure tear down
  /// a working session" reasoning as `CameraViewingBanner`'s poll. If the
  /// camera actually goes offline mid-watch, the next manual action
  /// (Stop, or reopening the screen) is what surfaces that, not a
  /// background timer silently kicking the Guardian out.
  Future<void> _renewWatching() async {
    try {
      final response =
          await ref.read(apiClientProvider).get<Map<String, dynamic>>('/dependents/${widget.dependentId}/camera/stream');
      // (6.10 steps 20-23) keep the Zego session itself alive across
      // each 30s app-level renewal too, not just the backend's own
      // session — a fresh `token` here is renewed into the room rather
      // than left to expire under an otherwise-still-watching Guardian.
      final joinData = response.data?['join'] as Map<String, dynamic>?;
      final freshToken = joinData?['token'] as String?;
      if (freshToken != null && _viewRoomId != null) {
        unawaited(ZegoExpressEngine.instance.renewToken(_viewRoomId!, freshToken));
      }
    } on ApiException {
      // best-effort, see doc comment above
    }
    await _refreshViewerCount();
  }

  Future<void> _stopWatching() async {
    _renewTimer?.cancel();
    _renewTimer = null;
    setState(() => _isStartingOrStopping = true);
    try {
      await ref.read(apiClientProvider).delete('/dependents/${widget.dependentId}/camera/stream');
    } on ApiException {
      // Leaving either way — see _renewWatching's reasoning.
    } finally {
      await _disconnectFromRoom();
      if (mounted) {
        setState(() {
          _isWatching = false;
          _viewerCount = null;
          _isStartingOrStopping = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.dependentLabel),
        actions: [
          const LanguageSwitchButton(),
          const AccessibilityToggleButton(),
          IconButton(
            icon: const Icon(Icons.video_library_outlined),
            tooltip: l10n.savedClipsButtonLabel,
            onPressed: () => context.push('/guardian/camera/clips', extra: widget.dependentId),
          ),
        ],
      ),
      // Bug fix (2026-10-30): bottom-nav-bar overlap, see vitals_screen.dart.
      body: SafeArea(bottom: true, top: false, child: _buildBody(l10n)),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoadingPairing) return const Center(child: CircularProgressIndicator());
    if (_pairingLoadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_pairingLoadError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _loadPairingStatus, child: Text(l10n.retryButton)),
            ],
          ),
        ),
      );
    }
    if (!_isPaired) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam_off_outlined, size: 48, color: HumsafarColors.muted),
              const SizedBox(height: 12),
              Text(l10n.cameraNotPairedMessage, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        if (_watchError != null)
          Container(
            width: double.infinity,
            color: HumsafarColors.warningTint,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(_watchError!, style: const TextStyle(color: HumsafarColors.warning)),
          ),
        Expanded(child: _isWatching ? _buildWatching(l10n) : _buildStartPrompt(l10n)),
      ],
    );
  }

  Widget _buildStartPrompt(AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.videocam_outlined, size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            _isStartingOrStopping
                ? const CircularProgressIndicator()
                : ElevatedButton.icon(
                    onPressed: _startWatching,
                    icon: const Icon(Icons.play_circle_outline),
                    label: Text(l10n.startWatchingButtonLabel),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildWatching(AppLocalizations l10n) {
    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.black87,
                // (6.10 steps 20-23) once the Zego room is actually
                // playing the camera's stream, show it here instead of
                // the placeholder — the placeholder still covers the
                // gap between "watching started" and the first frame
                // arriving (or the camera phone not currently
                // publishing at all).
                child: _remoteVideoWidget ??
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.videocam, color: Colors.white54, size: 48),
                            const SizedBox(height: 12),
                            Text(
                              l10n.cameraWatchingPlaceholderMessage,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ),
              ),
              if (_viewerCount != null)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                    child: Text(l10n.cameraViewerCountLabel(_viewerCount!), style: const TextStyle(color: Colors.white)),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: _isStartingOrStopping
              ? const CircularProgressIndicator()
              : OutlinedButton.icon(
                  onPressed: _stopWatching,
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: Text(l10n.stopWatchingButtonLabel),
                ),
        ),
      ],
    );
  }
}
