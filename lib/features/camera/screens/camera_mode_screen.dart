import 'dart:async';

import 'package:camera/camera.dart';
import 'package:dio/dio.dart' show FormData, MultipartFile;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
// 18 Dec: switched from zego_express_engine to zego_express_engine_for_uikit
// (byte-identical fork pub.dev package, same Android plugin class
// im.zego.zego_express_engine.ZegoExpressEnginePlugin, same Dart API,
// confirmed by reading both packages' pubspec.yaml/lib directly) — this is
// the exact same package zego_uikit_prebuilt_call already pulls in, so the
// app now ships ONE native Zego engine copy instead of two, fixing the real
// `:app:mergeExtDexDebug` "defined multiple times" build failure (confirmed
// on a real device: it still fired even after aligning both packages to the
// same 3.25.0 version, proving it was never a version mismatch — it was
// always two separate native AARs). No other code change needed; every
// class/method this file calls (ZegoExpressEngine, ZegoRoomConfig, etc.) is
// identical. Flagged, not hidden: ZegoCloud's own docs still warn against
// running a second raw engine instance while a call (zego_uikit_prebuilt_call)
// is simultaneously active on the SAME device — this fix removes the build
// conflict, not that narrower runtime risk, so the first real-device test
// pass should specifically try a live call and camera viewing at the same
// time on one phone, not just each feature alone.
import 'package:zego_express_engine_for_uikit/zego_express_engine.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/platform/camera_mode_state.dart';
import '../../../core/platform/secure_screen.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';

/// Task 6.10 — the spare-phone "camera mode" screen, per the Hardware
/// Document's locked decision (build our own camera-mode screen rather
/// than a third-party IP-camera app) and `camera_contract.md`'s own
/// framing: "The camera is a spare Android phone signed in as the
/// Dependent, in 'camera mode'." This screen is reached from the
/// Dependent home screen's "More" list (any Dependent account can open
/// it — in practice it's opened on a spare phone that's logged in as
/// that same Dependent, not the Dependent's own everyday phone, but
/// nothing in the account model distinguishes "the Dependent's phone"
/// from "a phone logged in as the Dependent" — that's a deployment
/// choice, not a code one).
///
/// Implements exactly the pairing + heartbeat state machine
/// `camera_contract.md` describes:
/// 1. `POST /dependents/{id}/camera` (optional `name`, max 60) pairs
///    this phone as the camera — 201 new / 200 renamed, either way
///    returns `CameraStatus`, read the same way `camera_screen.dart`
///    already reads `GET /dependents/{id}/camera` (`paired` bool).
/// 2. Once paired, `POST /dependents/{id}/camera/heartbeat` every
///    `next_poll_s` seconds (10s idle, 5s while watched or a `clip`
///    task is waiting — the contract's own adaptive interval, so this
///    reschedules itself off each response rather than using a fixed
///    `Timer.periodic`). The response's `should_publish` says whether a
///    Guardian is currently watching; `join` (when present) carries the
///    publisher token this phone would use to actually send video.
/// 3. `DELETE /dependents/{id}/camera` ends pairing (and every current
///    viewer) — offered here as "Stop being this Dependent's camera",
///    confirmed first since it's disruptive to anyone currently
///    watching.
///
/// **6.10 steps 15-19 (Talha's master 27-step list, 18 Dec): video
/// publish is now wired**, via the raw **Zego Express Engine** SDK per
/// Abdullah's 16 Dec decision, explicitly *not*
/// `zego_uikit_prebuilt_live_streaming`. `_startPublishing`/
/// `_stopPublishing` below log into the room `_sendHeartbeat`'s own
/// `join` (publisher token) names and start/stop sending camera+mic the
/// moment `should_publish` flips, using the exact `join` field names
/// `camera_contract.md` documents (`provider, app_id, room_id,
/// stream_id, user_id, token, expires_at`) — read from the real
/// contract file this time, not a written summary (see this screen's
/// own `_recordAndUploadClip` doc comment for what guessing that got
/// wrong before).
///
/// **Flagged, not hidden: see `zego_express_engine`'s own pubspec.yaml
/// comment for the one real open risk here** — ZegoCloud's docs warn
/// against calling `ZegoExpressEngine`'s own `createEngineWithProfile`/
/// `loginRoom`/`logoutRoom`/`destroyEngine` directly once
/// `zego_uikit_prebuilt_call` (Task 4.7) is already in the app, and this
/// screen does exactly that. Built anyway against ZegoCloud's own
/// published raw-SDK sample, because guessing a workaround through
/// `zego_uikit`'s undocumented internals isn't safer — but the first
/// real-device test of this screen must specifically watch for a build
/// failure or a crash, not assume this is settled. This screen is
/// exactly what Task 6.9's `CameraScreen` now also does on the Guardian
/// side (steps 20-23), for the same reason.
///
/// Not automated-tested as a full screen — same category as
/// `camera_screen.dart` and `dependent_home_screen.dart`: this one also
/// has no meaningful fake-free unit boundary without a real device, and
/// adding one now would just be testing this screen's own networking
/// glue, not anything a device test wouldn't already need to cover once
/// the video layer lands.
class CameraModeScreen extends ConsumerStatefulWidget {
  const CameraModeScreen({super.key, required this.dependentId});

  final String dependentId;

  @override
  ConsumerState<CameraModeScreen> createState() => _CameraModeScreenState();
}

// (SEC-27 fix, 17 Dec) This screen shows this phone's live camera-mode
// status (pairing, who's watching, clip recording) — genuinely
// screenshot/screen-recording-sensitive the same way the Guardian-side
// camera screens and the PHI records screens already are. Reached via
// a normal push from Dependent home's "More" list, but ALSO landed on
// directly by splash_screen.dart's restart-persistence go() (this phone
// coming straight back into camera mode after a restart, before Home
// ever builds) — exactly the "root/shell screen reached by context.go(),
// not always by push/pop" case SecureScreenMixin's own doc comment warns
// about (same reasoning as Home/Chat), so this uses the visibility-aware
// variant, not the plain push/pop-counted one.
class _CameraModeScreenState extends ConsumerState<CameraModeScreen> with VisibilityAwareSecureScreenMixin {
  static const _defaultPollInterval = Duration(seconds: 10);

  bool _isLoadingStatus = true;
  String? _statusLoadError;
  bool _isPaired = false;

  final _nameController = TextEditingController();
  bool _isPairing = false;
  String? _pairError;

  bool _isUnpairing = false;

  Timer? _heartbeatTimer;
  bool _shouldPublish = false;
  int? _viewerCount;
  bool _clipRequestPending = false;
  String? _heartbeatError;

  // (Task 6.10 — clip record+upload)
  bool _isRecordingClip = false;
  String? _lastHandledClipId;
  String? _clipError;

  // (6.10 steps 15-19 — Zego Express Engine video publish) The engine
  // itself is created once per screen lifetime and reused across
  // publish sessions; only loginRoom/startPublishingStream and their
  // reverse happen per should_publish toggle.
  bool _zegoEngineReady = false;
  bool _isPublishing = false;
  String? _publishRoomId;
  int? _localPreviewViewId;
  Widget? _localPreviewWidget;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  @override
  void dispose() {
    _heartbeatTimer?.cancel();
    _nameController.dispose();
    // (Task 6.10 fix) release the screen-on lock whenever this screen
    // itself goes away, regardless of why — leaving it held past the
    // screen's own lifetime would keep the phone awake for no reason.
    unawaited(WakelockPlus.disable());
    // (6.10 steps 15-19) same "leave everything in a clean state
    // regardless of why this screen is going away" reasoning — a
    // screen pop/replace must not leave the engine logged into a room
    // and publishing in the background. Chained (not fired in
    // parallel) so destroyEngine can't race ahead of the stop/logout
    // calls still in flight — `destroyEngine()` itself is documented to
    // log out automatically, but running it concurrently with an
    // in-progress `logoutRoom`/`stopPublishingStream` call is an
    // avoidable ordering risk, not a necessary one.
    if (_isPublishing) {
      unawaited(_stopPublishing().then((_) {
        if (_zegoEngineReady) ZegoExpressEngine.destroyEngine();
      }));
    } else if (_zegoEngineReady) {
      unawaited(ZegoExpressEngine.destroyEngine());
    }
    super.dispose();
  }

  Future<void> _loadStatus() async {
    setState(() {
      _isLoadingStatus = true;
      _statusLoadError = null;
    });
    try {
      final response =
          await ref.read(apiClientProvider).get<Map<String, dynamic>>('/dependents/${widget.dependentId}/camera');
      if (!mounted) return;
      final paired = (response.data?['paired'] as bool?) ?? false;
      setState(() {
        _isPaired = paired;
        _isLoadingStatus = false;
      });
      // (Task 6.10 fix) reopening this screen on an already-paired phone
      // (app restart, screen re-entry) must re-apply both effects, not
      // just the first time `_pair()` itself runs.
      unawaited(setCameraModeActive(paired));
      if (paired) {
        unawaited(WakelockPlus.enable());
        _scheduleHeartbeat(Duration.zero);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingStatus = false;
        _statusLoadError = e.message;
      });
    }
  }

  Future<void> _pair() async {
    setState(() {
      _isPairing = true;
      _pairError = null;
    });
    try {
      final name = _nameController.text.trim();
      await ref.read(apiClientProvider).post<Map<String, dynamic>>(
        '/dependents/${widget.dependentId}/camera',
        data: name.isEmpty ? const {} : {'name': name},
      );
      if (!mounted) return;
      setState(() {
        _isPaired = true;
        _isPairing = false;
      });
      // (Task 6.10 fix) see camera_mode_state.dart's doc comment — must
      // be set the moment pairing actually succeeds, not only on the
      // next `_loadStatus()` re-check.
      unawaited(setCameraModeActive(true));
      unawaited(WakelockPlus.enable());
      _scheduleHeartbeat(Duration.zero);
      unawaited(_ensureExitPinIsSet());
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isPairing = false;
        _pairError = e.message;
      });
    }
  }

  /// (Task 6.10 — "leaving camera mode requires a PIN", Abdullah's 16 Dec
  /// spec) Prompts to set a PIN right after a successful pairing, if this
  /// phone doesn't already have one (a fresh pairing, or one from before
  /// this fix shipped). An accident guard, not a security boundary — see
  /// camera_mode_state.dart's doc comment.
  Future<void> _ensureExitPinIsSet() async {
    final existing = await readCameraModeExitPin();
    if (existing != null || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    String? chosenPin;
    while (chosenPin == null && mounted) {
      final controller = TextEditingController();
      final entered = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.cameraModeSetPinTitle),
          content: TextField(
            controller: controller,
            autofocus: true,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: InputDecoration(hintText: l10n.cameraModePinFieldHint),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()),
              child: Text(l10n.cameraModeSetPinButton),
            ),
          ],
        ),
      );
      if (entered != null && entered.length == 4 && int.tryParse(entered) != null) {
        chosenPin = entered;
      }
      // A cancelled/invalid entry just re-shows the same dialog — this is
      // deliberately not skippable (exactly the point of the PIN), same
      // "not skippable" reasoning as the stop-confirm dialog below.
    }
    if (chosenPin != null) await setCameraModeExitPin(chosenPin);
  }

  /// (Task 6.10 fix) Required before `_confirmAndUnpair` actually calls
  /// the unpair API — see camera_mode_state.dart's doc comment. Returns
  /// false (and shows an inline error) on a wrong PIN rather than
  /// throwing, so a mistyped PIN just means "try again," not a crash.
  Future<bool> _promptForExitPin() async {
    final correctPin = await readCameraModeExitPin();
    // No PIN stored at all (shouldn't happen once _ensureExitPinIsSet has
    // run, but a phone paired before this fix shipped has no PIN yet) —
    // nothing to check against, so don't block the exit on a PIN that was
    // never actually set.
    if (correctPin == null || !mounted) return true;
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController();
    String? error;
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => StatefulBuilder(
            builder: (dialogContext, setDialogState) => AlertDialog(
              title: Text(l10n.cameraModeEnterPinTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: controller,
                    autofocus: true,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    decoration: InputDecoration(hintText: l10n.cameraModePinFieldHint),
                  ),
                  if (error != null) Text(error!, style: const TextStyle(color: HumsafarColors.warning)),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.cancelButton)),
                TextButton(
                  onPressed: () {
                    if (controller.text.trim() == correctPin) {
                      Navigator.of(dialogContext).pop(true);
                    } else {
                      setDialogState(() => error = l10n.cameraModeWrongPinError);
                    }
                  },
                  child: Text(l10n.cameraModeStopButton),
                ),
              ],
            ),
          ),
        ) ??
        false;
  }

  void _scheduleHeartbeat(Duration delay) {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = Timer(delay, _sendHeartbeat);
  }

  /// Fires `POST /dependents/{id}/camera/heartbeat` and reschedules
  /// itself using the response's own `next_poll_s` — a self-rescheduling
  /// single-shot `Timer`, not `Timer.periodic`, exactly because the
  /// contract's interval is adaptive (5s watched / 10s idle), not fixed.
  /// Best-effort on failure, same "a transient network blip must never
  /// tear down the loop" reasoning as `camera_screen.dart`'s own renewal
  /// — just backs off to the default interval and tries again, rather
  /// than stopping outright (unpairing elsewhere is the only thing that
  /// should stop this).
  Future<void> _sendHeartbeat() async {
    try {
      final response = await ref
          .read(apiClientProvider)
          .post<Map<String, dynamic>>('/dependents/${widget.dependentId}/camera/heartbeat');
      if (!mounted) return;
      final data = response.data ?? const {};
      final nextPollS = data['next_poll_s'] as int?;
      // Named guess, not read from camera_contract.md (not in this repo)
      // — see _recordAndUploadClip's own doc comment.
      final clipData = data['clip'] as Map<String, dynamic>?;
      final clipId = clipData?['clip_id'] as String?;
      setState(() {
        _shouldPublish = (data['should_publish'] as bool?) ?? false;
        _viewerCount = data['viewers_now'] as int?;
        _clipRequestPending = clipData != null;
        _heartbeatError = null;
      });
      // (6.10 steps 15-19) `join` (the publisher token) is only present
      // while `should_publish` is true, per camera_contract.md's own
      // heartbeat row — start sending video the moment it appears, stop
      // the moment should_publish flips back to false (a Guardian
      // stopped watching, or the last one did).
      final joinData = data['join'] as Map<String, dynamic>?;
      if (_shouldPublish && joinData != null && !_isPublishing) {
        unawaited(_startPublishing(joinData));
      } else if (!_shouldPublish && _isPublishing) {
        unawaited(_stopPublishing());
      }
      // (Task 6.10 fix) a new clip request this phone hasn't already
      // handled, and not already mid-recording for a previous one —
      // `_lastHandledClipId` only updates on a confirmed successful
      // upload (see below), so a failed attempt is retried on the next
      // heartbeat rather than silently dropped.
      if (clipId != null && clipId != _lastHandledClipId && !_isRecordingClip) {
        unawaited(_recordAndUploadClip(clipId));
      }
      _scheduleHeartbeat(nextPollS != null ? Duration(seconds: nextPollS) : _defaultPollInterval);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _heartbeatError = e.message);
      _scheduleHeartbeat(_defaultPollInterval);
    }
  }

  /// (Task 6.10 — "clip upload via POST /dependents/{id}/camera/clips/
  /// {clip_id}... when heartbeat flags a clip request", Abdullah's 16 Dec
  /// spec, step 6) Records a 20-second video clip and uploads it.
  ///
  /// **Named, not hidden: the upload body shape below is a best guess,
  /// not read from `camera_contract.md`.** That file isn't in this repo
  /// (no `docs/` folder at all) to check against — and this exact kind of
  /// guess has already caused two real, reported bugs in this feature
  /// before (`camera_screen.dart`/`camera_clips_screen.dart`'s own
  /// "Field-name fix" doc comments, both from building off a written
  /// contract summary instead of the real file). Multipart with field
  /// name `file` mirrors `add_record_screen.dart`'s own file upload — the
  /// closest precedent in this app for "send a binary file to this
  /// backend" — but `voice_recorder_sheet.dart`'s own upload uses a
  /// DIFFERENT field name (`audio`) for a different content type, so this
  /// is a plausible guess, not a safe one. Confirm the real shape against
  /// `camera_contract.md` before trusting this against the real backend.
  ///
  /// Also unverified: the ≤30MB contract limit. `ResolutionPreset.medium`
  /// for 20 seconds should land well under that on a phone camera, but
  /// this doesn't measure the file and refuse/compress an oversized one —
  /// a real-device check of the actual file size is still needed.
  Future<void> _recordAndUploadClip(String clipId) async {
    if (!mounted) return;
    setState(() {
      _isRecordingClip = true;
      _clipError = null;
    });
    CameraController? controller;
    try {
      final cameraGranted = await Permission.camera.request();
      final micGranted = await Permission.microphone.request();
      if (!cameraGranted.isGranted || !micGranted.isGranted) {
        throw Exception('Camera/microphone permission not granted.');
      }
      final cameras = await availableCameras();
      if (cameras.isEmpty) throw Exception('No camera available on this phone.');
      controller = CameraController(cameras.first, ResolutionPreset.medium, enableAudio: true);
      await controller.initialize();
      await controller.startVideoRecording();
      await Future.delayed(const Duration(seconds: 20));
      final file = await controller.stopVideoRecording();
      await controller.dispose();
      controller = null;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: 'clip.mp4'),
      });
      await ref
          .read(apiClientProvider)
          .post('/dependents/${widget.dependentId}/camera/clips/$clipId', data: formData);
      _lastHandledClipId = clipId;
    } on ApiException catch (e) {
      if (mounted) setState(() => _clipError = e.message);
    } catch (e) {
      if (mounted) setState(() => _clipError = e.toString());
    } finally {
      await controller?.dispose();
      if (mounted) setState(() => _isRecordingClip = false);
    }
  }

  /// (6.10 steps 15-19) Starts actually sending video once a heartbeat
  /// response says `should_publish: true` and hands a publisher `join`.
  /// Field names read exactly as `camera_contract.md` documents the
  /// `join` shape: `{provider, app_id, room_id, stream_id, user_id,
  /// token, expires_at}` — the same shape `camera_screen.dart`'s
  /// viewer-side `join` uses, confirmed from the real contract file (see
  /// this class's own doc comment on why that specifically matters
  /// here). `app_id` is read defensively as either an int or a numeric
  /// string — `call_screen.dart`'s own history shows this backend has
  /// sent it as a string before.
  ///
  /// Auth is token-only (`ZegoRoomConfig.token`), no `appSign` — the
  /// Server Secret never ships in this app, same as every other Zego
  /// auth path here. Shows the local camera preview in this screen's own
  /// black status area while publishing, so Talha can visually confirm
  /// the camera is actually capturing during a real-device test, not
  /// just that the API calls didn't throw.
  Future<void> _startPublishing(Map<String, dynamic> join) async {
    if (_isPublishing) return;
    try {
      final rawAppId = join['app_id'];
      final appId = rawAppId is int ? rawAppId : int.parse(rawAppId as String);
      final roomId = join['room_id'] as String;
      final streamId = join['stream_id'] as String;
      final userId = join['user_id'] as String;
      final token = join['token'] as String;

      final cameraGranted = await Permission.camera.request();
      final micGranted = await Permission.microphone.request();
      if (!cameraGranted.isGranted || !micGranted.isGranted) {
        if (mounted) setState(() => _heartbeatError = 'Camera/microphone permission not granted.');
        return;
      }

      if (!_zegoEngineReady) {
        await ZegoExpressEngine.createEngineWithProfile(ZegoEngineProfile(appId, ZegoScenario.Default));
        _zegoEngineReady = true;
      }
      final roomConfig = ZegoRoomConfig.defaultConfig()..token = token;
      await ZegoExpressEngine.instance.loginRoom(roomId, ZegoUser(userId, userId), config: roomConfig);

      final previewWidget = await ZegoExpressEngine.instance.createCanvasView((viewId) {
        _localPreviewViewId = viewId;
        unawaited(
          ZegoExpressEngine.instance.startPreview(canvas: ZegoCanvas(viewId, viewMode: ZegoViewMode.AspectFill)),
        );
      });
      await ZegoExpressEngine.instance.startPublishingStream(streamId);

      if (!mounted) return;
      setState(() {
        _isPublishing = true;
        _publishRoomId = roomId;
        _localPreviewWidget = previewWidget;
      });
    } catch (e) {
      // Best-effort, same reasoning as the heartbeat loop that calls
      // this — a failed publish attempt must not crash the screen or
      // stop the heartbeat; the next heartbeat where should_publish is
      // still true tries again on its own.
      if (mounted) setState(() => _heartbeatError = e.toString());
    }
  }

  /// Reverse of `_startPublishing` — stops sending video and leaves the
  /// Zego room, but does NOT destroy the engine itself (that stays alive
  /// for the rest of this screen's lifetime so the next should_publish
  /// toggle doesn't have to recreate it; see `dispose()` for the one
  /// place the engine itself is torn down).
  Future<void> _stopPublishing() async {
    if (!_isPublishing) return;
    // (Bug fix — same mechanism Talha's real `flutter test` run caught in
    // camera_screen.dart's `_disconnectFromRoom`, see its doc comment:
    // `dispose()` chains this method with `.then(...)`, and when every
    // `if` below is false, this whole `async` body would otherwise run
    // synchronously inside `dispose()` itself, before `mounted` can be
    // trusted. This screen has no automated widget test of its own (see
    // the class doc comment), so this exact crash wouldn't have shown up
    // in `flutter test` here — fixed proactively rather than waiting for
    // a real-device repro of the same bug class.
    await Future<void>.value();
    try {
      await ZegoExpressEngine.instance.stopPublishingStream();
      await ZegoExpressEngine.instance.stopPreview();
      if (_localPreviewViewId != null) {
        await ZegoExpressEngine.instance.destroyCanvasView(_localPreviewViewId!);
      }
      if (_publishRoomId != null) {
        await ZegoExpressEngine.instance.logoutRoom(_publishRoomId!);
      }
    } catch (_) {
      // best-effort cleanup — see _confirmAndUnpair's own "leaving
      // either way" reasoning.
    } finally {
      _localPreviewViewId = null;
      _publishRoomId = null;
      if (mounted) {
        setState(() {
          _isPublishing = false;
          _localPreviewWidget = null;
        });
      }
    }
  }

  Future<void> _confirmAndUnpair() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.cameraModeStopConfirmTitle),
        content: Text(l10n.cameraModeStopConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.cancelButton)),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.cameraModeStopButton)),
        ],
      ),
    );
    if (confirmed != true) return;
    // (Task 6.10 fix) the PIN check, not just the plain confirm above —
    // see _promptForExitPin's own doc comment.
    final pinOk = await _promptForExitPin();
    if (!pinOk || !mounted) return;
    setState(() => _isUnpairing = true);
    try {
      await ref.read(apiClientProvider).delete('/dependents/${widget.dependentId}/camera');
    } on ApiException {
      // Leaving either way — a failed unpair call shouldn't trap the
      // person on this screen; they can reopen it to retry if the
      // server still thinks this phone is paired.
    } finally {
      _heartbeatTimer?.cancel();
      // (6.10 steps 15-19) unpairing ends every viewer server-side
      // (camera_contract.md's own DELETE row) — stop actually sending
      // video too, regardless of whether the delete call above
      // succeeded (same "leaving either way" reasoning).
      if (_isPublishing) await _stopPublishing();
      // (Task 6.10 fix) this phone is no longer acting as a camera —
      // release everything camera-mode-only, regardless of whether the
      // delete call above actually succeeded (see the ApiException
      // comment just above: leaving either way).
      unawaited(setCameraModeActive(false));
      unawaited(WakelockPlus.disable());
      unawaited(clearCameraModeExitPin());
      if (mounted) {
        setState(() {
          _isPaired = false;
          _isUnpairing = false;
          _shouldPublish = false;
          _viewerCount = null;
          _clipRequestPending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.cameraModeScreenTitle),
        actions: const [LanguageSwitchButton(), AccessibilityToggleButton()],
      ),
      body: SafeArea(child: _buildBody(l10n)),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoadingStatus) return const Center(child: CircularProgressIndicator());
    if (_statusLoadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_statusLoadError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _loadStatus, child: Text(l10n.retryButton)),
            ],
          ),
        ),
      );
    }
    return _isPaired ? _buildActive(l10n) : _buildPairingForm(l10n);
  }

  Widget _buildPairingForm(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.videocam_outlined, size: 48, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(l10n.cameraModeIntroMessage, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: l10n.cameraModeNameFieldLabel,
              hintText: l10n.cameraModeNameFieldHint,
              border: const OutlineInputBorder(),
            ),
          ),
          if (_pairError != null) ...[
            const SizedBox(height: 12),
            Text(_pairError!, style: const TextStyle(color: HumsafarColors.warning)),
          ],
          const SizedBox(height: 20),
          _isPairing
              ? const CircularProgressIndicator()
              : ElevatedButton.icon(
                  onPressed: _pair,
                  icon: const Icon(Icons.videocam),
                  label: Text(l10n.cameraModePairButton),
                ),
        ],
      ),
    );
  }

  Widget _buildActive(AppLocalizations l10n) {
    return Column(
      children: [
        if (_heartbeatError != null)
          Container(
            width: double.infinity,
            color: HumsafarColors.warningTint,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(_heartbeatError!, style: const TextStyle(color: HumsafarColors.warning)),
          ),
        if (_clipError != null)
          Container(
            width: double.infinity,
            color: HumsafarColors.warningTint,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text(_clipError!, style: const TextStyle(color: HumsafarColors.warning)),
          ),
        Expanded(
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                height: double.infinity,
                color: Colors.black87,
                // (6.10 steps 15-19) once actually publishing, show the
                // real local camera preview instead of the icon — lets
                // Talha visually confirm on a real device that the
                // camera is genuinely capturing, not just that the API
                // calls returned without throwing.
                child: _isPublishing && _localPreviewWidget != null
                    ? _localPreviewWidget!
                    : Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _shouldPublish ? Icons.videocam : Icons.videocam_outlined,
                              color: _shouldPublish ? Colors.redAccent : Colors.white54,
                              size: 48,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _shouldPublish ? l10n.cameraModeVideoPendingNote : l10n.cameraModePairedIdleStatus,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
              ),
              if (_viewerCount != null && _viewerCount! > 0)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                    child: Text(l10n.cameraViewerCountLabel(_viewerCount!), style: const TextStyle(color: Colors.white)),
                  ),
                ),
              if (_isRecordingClip || _clipRequestPending)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Column(
                    children: [
                      const Icon(Icons.fiber_manual_record, color: Colors.redAccent, size: 20),
                      if (_isRecordingClip)
                        Text(l10n.cameraModeRecordingClipStatus, style: const TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text(l10n.cameraModeKeepOpenHint, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              _isUnpairing
                  ? const CircularProgressIndicator()
                  : OutlinedButton.icon(
                      onPressed: _confirmAndUnpair,
                      icon: const Icon(Icons.stop_circle_outlined),
                      label: Text(l10n.cameraModeStopButton),
                    ),
            ],
          ),
        ),
      ],
    );
  }
}
