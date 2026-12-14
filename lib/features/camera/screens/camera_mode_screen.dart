import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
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
/// `camera_contract.md` says video goes through "a hosted video room
/// (same provider as calls)" — ZegoCloud — but actually publishing a
/// stream from here needs one more decision this session flagged rather
/// than guessed: `zego_uikit_prebuilt_call` (already in this app, pinned
/// 4.24.5) and the raw `zego_express_engine` SDK share one underlying
/// native engine, and ZegoCloud's own Call Kit docs warn against a
/// second app-created engine instance alongside the prebuilt kit
/// (calling `createEngineWithProfile`/`loginRoom` directly isn't
/// supported once the Call UIKit is also in the app) — while
/// `zego_uikit_prebuilt_live_streaming` (a separate, sibling prebuilt
/// kit built for exactly this host/audience shape) looks like the
/// safer fit, but its own quick-start uses one `liveID` field where
/// `camera_contract.md`'s `join` gives a *pair* of ids (`room_id` AND
/// `stream_id`) — worth confirming with Abdullah which client shape his
/// contract was actually built against before adding either package,
/// rather than risking the already-working call feature or building
/// against the wrong one. Until that's confirmed, this screen is
/// exactly what Task 6.9's `CameraScreen` already shipped as on the
/// Guardian side for the same reason: the full real lifecycle (pairing,
/// adaptive heartbeat, should_publish/viewers_now state, unpairing),
/// with the video send itself named as the one remaining step rather
/// than faked.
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

class _CameraModeScreenState extends ConsumerState<CameraModeScreen> {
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

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  @override
  void dispose() {
    _heartbeatTimer?.cancel();
    _nameController.dispose();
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
      if (paired) _scheduleHeartbeat(Duration.zero);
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
      _scheduleHeartbeat(Duration.zero);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isPairing = false;
        _pairError = e.message;
      });
    }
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
      setState(() {
        _shouldPublish = (data['should_publish'] as bool?) ?? false;
        _viewerCount = data['viewers_now'] as int?;
        _clipRequestPending = data['clip'] != null;
        _heartbeatError = null;
      });
      _scheduleHeartbeat(nextPollS != null ? Duration(seconds: nextPollS) : _defaultPollInterval);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _heartbeatError = e.message);
      _scheduleHeartbeat(_defaultPollInterval);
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
    setState(() => _isUnpairing = true);
    try {
      await ref.read(apiClientProvider).delete('/dependents/${widget.dependentId}/camera');
    } on ApiException {
      // Leaving either way — a failed unpair call shouldn't trap the
      // person on this screen; they can reopen it to retry if the
      // server still thinks this phone is paired.
    } finally {
      _heartbeatTimer?.cancel();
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
                if (_clipRequestPending) ...[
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
