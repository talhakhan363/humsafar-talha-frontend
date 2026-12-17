import 'dart:async';

import 'package:camera/camera.dart';
import 'package:dio/dio.dart' show FormData, MultipartFile;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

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
/// **Named, not hidden: this screen does NOT yet publish real video.**
/// Abdullah's 16 Dec roadmap resolved the open question this doc comment
/// used to flag (which Zego client to add alongside the already-pinned
/// `zego_uikit_prebuilt_call`): publish via the raw **Zego Express
/// Engine** SDK, explicitly *not* `zego_uikit_prebuilt_live_streaming`.
/// Not yet wired here — Talha's own task list treats the actual publish
/// call as the one step that needs live Zego keys to test against (not
/// live yet), so everything else in this screen's real lifecycle
/// (pairing, adaptive heartbeat, should_publish/viewers_now state,
/// unpairing) is built and real; the video send itself stays the one
/// remaining, named step rather than faked. This screen is exactly what
/// Task 6.9's `CameraScreen` already shipped as on the Guardian side for
/// the same reason.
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
          child: Container(
            width: double.infinity,
            color: Colors.black87,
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
                if (_viewerCount != null && _viewerCount! > 0) ...[
                  const SizedBox(height: 12),
                  Text(l10n.cameraViewerCountLabel(_viewerCount!), style: const TextStyle(color: Colors.white)),
                ],
                if (_isRecordingClip) ...[
                  const SizedBox(height: 12),
                  const Icon(Icons.fiber_manual_record, color: Colors.redAccent, size: 20),
                  const SizedBox(height: 4),
                  Text(l10n.cameraModeRecordingClipStatus, style: const TextStyle(color: Colors.white70)),
                ] else if (_clipRequestPending) ...[
                  const SizedBox(height: 12),
                  const Icon(Icons.fiber_manual_record, color: Colors.redAccent, size: 20),
                ],
              ],
            ),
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
