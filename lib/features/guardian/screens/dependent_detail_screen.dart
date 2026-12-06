import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/guardian/dependent_summary.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';
import '../../calls/widgets/call_type_picker.dart';

/// New screen for Task 2.5 Step E. Shows who is linked to a Dependent
/// (GET /dependents/{id}/guardians, linkage_contract.md section 2) and the
/// role-gated next actions: a Primary can invite a Secondary or manage
/// permissions; a Secondary can view their own access.
///
/// Task 3.15 (2026-10-21): added the "Care schedules" button (originally
/// two separate "Medication schedule" / "Wellness check schedule"
/// buttons, merged into one per UI-21 — see
/// care_schedules_screen.dart). It sits outside the Primary/Secondary
/// branch below (unlike Invite/Permissions, which are Primary-only)
/// because both contracts say "any Guardian can read" — a Secondary can
/// always open it to see either schedule; the screen itself gates
/// whether that Secondary can also edit it.
///
/// Task 3.14 (2026-10-21): added "Emergency settings" (mockup 14), same
/// placement reasoning as the two buttons above — `emergency_contact_
/// contract.md`'s GET is readable by a Secondary with `emergency_alerts`,
/// so this isn't Primary-only at the navigation level either; the
/// Remote Alarm half of that screen (Primary-only, no exceptions, per
/// `alarm_contract.md`) is gated inside emergency_settings_screen.dart.
///
/// Task 4.6 (2026-10-22): added "Message" — same placement reasoning
/// again (`messaging_contract.md`: "the Primary can always talk; a
/// Secondary needs the `communication` permission", not Primary-only at
/// the navigation level; `ChatScreen` itself attempts the send and maps
/// a `403 MODULE_ACCESS_DENIED` rather than this screen pre-checking).
/// Goes straight to `ChatScreen` with this Dependent as the peer,
/// skipping the Messages inbox entirely — the peer is already known
/// here, so there's nothing the inbox would add.
///
/// Task 6.9 (2026-10-22): added "Camera" — same "any Guardian can
/// attempt, the screen itself maps `MODULE_ACCESS_DENIED`" shape as
/// Live Map/Message above (`camera_contract.md`: Primary always,
/// Secondary needs `camera_viewing`). UI-only slice: `CameraScreen`
/// exercises the real pairing/watch-session calls but doesn't render
/// actual video yet — see that screen's own doc comment for why.
///
/// Task 7.3 (2026-10-22): added "Analytics" — placed right after
/// Vitals since it's the same "health data" family, before Wearable
/// Band. Unlike every button above, `AnalyticsScreen` doesn't map a
/// `MODULE_ACCESS_DENIED` exception itself — `analytics_contract.md`'s
/// combined endpoint returns `200` with a `null` section instead, so
/// the permission gating happens inside that screen's own body, not
/// via this button's placement.
///
/// Task 4.7 (2026-10-22): added "Call" right after Message — same
/// "communication" family, skips `ChatScreen`/the inbox entirely (the
/// peer is already known here), opens a Voice/Video picker
/// (`call_type_picker.dart`, shared with `ChatScreen`'s own call
/// button) then `OutgoingCallScreen`. See that screen's doc comment for
/// the named field-name caveat on `call_contract.md`'s assumed shape.
class DependentDetailScreen extends ConsumerStatefulWidget {
  const DependentDetailScreen({super.key, required this.summary});

  final DependentSummary summary;

  @override
  ConsumerState<DependentDetailScreen> createState() => _DependentDetailScreenState();
}

class _DependentDetailScreenState extends ConsumerState<DependentDetailScreen> {
  List<Map<String, dynamic>>? _guardians;
  String? _loadError;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGuardians();
  }

  Future<void> _loadGuardians() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final response = await ref
          .read(apiClientProvider)
          .get<List<dynamic>>('/dependents/${widget.summary.dependentId}/guardians');
      if (!mounted) return;
      setState(() => _guardians = (response.data ?? []).cast<Map<String, dynamic>>());
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadError = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _startCall(DependentSummary summary) async {
    final isVideo = await showCallTypePicker(context);
    if (isVideo == null || !mounted) return;
    // (F-04 fix) summary.displayName, not .email — see DependentSummary.
    context.push('/calls/outgoing', extra: {'calleeId': summary.dependentId, 'calleeName': summary.displayName, 'isVideo': isVideo});
  }

  String _kycStatusLabel(AppLocalizations l10n, String status) {
    switch (status) {
      case 'pending':
        return l10n.kycStatusPending;
      case 'verified':
        return l10n.kycStatusVerified;
      case 'failed':
        return l10n.kycStatusFailed;
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        // (F-04 fix) see DependentSummary.displayName.
        title: Text(summary.displayName),
        actions: const [LanguageSwitchButton(), AccessibilityToggleButton()],
      ),
      body: RefreshIndicator(
        onRefresh: _loadGuardians,
        // Bug fix (2026-10-30): bottom-nav-bar overlap, see vitals_screen.dart.
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewPadding.bottom),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${l10n.yourRoleLabel} ${summary.isPrimary ? l10n.primaryGuardianFullLabel : l10n.secondaryGuardianFullLabel}',
                    ),
                    Text('${l10n.kycStatusColonLabel} ${_kycStatusLabel(l10n, summary.kycStatus)}'),
                    Text('${l10n.accountActiveColonLabel} ${summary.accountActive ? l10n.yesLabel : l10n.notYetLabel}'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.linkedGuardiansHeader, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (_isLoading) const Center(child: CircularProgressIndicator()),
            if (_loadError != null) Text(_loadError!),
            if (_guardians != null)
              ..._guardians!.map(
                (guardian) => Card(
                  child: ListTile(
                    leading: Icon(guardian['guardian_role'] == 'primary' ? Icons.shield : Icons.visibility),
                    // Bug fix (F-04, ICP-1 Results v1.1): the linked-Guardians
                    // list now carries full_name too (Abdullah, 2026-11-08) —
                    // empty string, not null, when a Guardian never set one.
                    title: Text(
                      (() {
                        final name = guardian['full_name'] as String? ?? '';
                        return name.isEmpty ? (guardian['email'] as String? ?? '') : name;
                      })(),
                    ),
                    subtitle: Text(
                      '${guardian['guardian_role'] == 'primary' ? l10n.primaryGuardianFullLabel : l10n.secondaryGuardianFullLabel} · '
                      '${(guardian['verified'] as bool? ?? false) ? l10n.verifiedLabel : l10n.notVerifiedLabel}',
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 24),
            // Viewing location is Primary-always / Secondary-with-permission
            // (location_contract.md, geofence_contract.md) - not Primary-only
            // like Invite/Permissions below, so this sits outside that branch.
            ElevatedButton.icon(
              onPressed: () => context.push('/guardian/live-map', extra: summary),
              icon: const Icon(Icons.map_outlined),
              label: Text(l10n.liveMapButton),
            ),
            const SizedBox(height: 12),
            // Task 4.6 — same "any Guardian can attempt, the screen gates
            // the actual write" shape as Live Map above.
            ElevatedButton.icon(
              // (F-04 fix) see DependentSummary.displayName.
              onPressed: () => context.push('/messages/chat', extra: {'peerId': summary.dependentId, 'peerName': summary.displayName}),
              icon: const Icon(Icons.chat_bubble_outline),
              label: Text(l10n.messageButtonLabel),
            ),
            const SizedBox(height: 12),
            // Task 4.7 — same "any Guardian can attempt" shape as
            // Message above, skips ChatScreen entirely.
            ElevatedButton.icon(
              onPressed: () => _startCall(summary),
              icon: const Icon(Icons.call_outlined),
              label: Text(l10n.callDependentButtonLabel),
            ),
            const SizedBox(height: 12),
            // Task 6.9 — same shape as Live Map/Message above.
            ElevatedButton.icon(
              onPressed: () => context.push('/guardian/camera', extra: summary),
              icon: const Icon(Icons.videocam_outlined),
              label: Text(l10n.cameraButtonLabel),
            ),
            const SizedBox(height: 12),
            // Task 3.15 — same "any Guardian can read, permission only
            // gates editing" shape as Live Map above, so this also sits
            // outside the Primary/Secondary branch.
            // Bug fix (UI-21): was two separate buttons here
            // (Medication schedule, Wellness check schedule), each
            // opening its own screen — merged into one button opening
            // one tabbed "Care schedules" screen, see
            // care_schedules_screen.dart's doc comment.
            ElevatedButton.icon(
              onPressed: () => context.push('/guardian/care-schedules', extra: summary),
              icon: const Icon(Icons.medication_outlined),
              label: Text(l10n.careSchedulesButton),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => context.push('/guardian/emergency-settings', extra: summary),
              icon: const Icon(Icons.emergency_outlined),
              label: Text(l10n.emergencySettingsButton),
            ),
            const SizedBox(height: 12),
            // Tasks 5.6/5.7/5.8/6.8 (2026-10-22) — same "any health-data
            // reader can open, the screen itself maps a MODULE_ACCESS_
            // DENIED" shape as the buttons above. "Record access" is
            // Primary-only, so only the Medical records button carries
            // `canManageAccess: summary.isPrimary` — the records screen
            // decides whether to show that menu item, not this screen.
            ElevatedButton.icon(
              onPressed: () => context.push('/records', extra: {'dependentId': summary.dependentId, 'canManageAccess': summary.isPrimary}),
              icon: const Icon(Icons.folder_shared_outlined),
              label: Text(l10n.medicalRecordsButton),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => context.push('/appointments', extra: summary.dependentId),
              icon: const Icon(Icons.event_outlined),
              label: Text(l10n.appointmentsButton),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => context.push('/vitals', extra: summary.dependentId),
              icon: const Icon(Icons.monitor_heart_outlined),
              label: Text(l10n.vitalsButton),
            ),
            const SizedBox(height: 12),
            // Task 7.3 — same shape as Live Map/Message/Camera above.
            ElevatedButton.icon(
              onPressed: () => context.push('/guardian/analytics', extra: summary),
              icon: const Icon(Icons.insights_outlined),
              label: Text(l10n.analyticsButtonLabel),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => context.push('/wearable', extra: summary.dependentId),
              icon: const Icon(Icons.watch_outlined),
              label: Text(l10n.wearableBandButton),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => context.push('/directory', extra: summary.dependentId),
              icon: const Icon(Icons.local_hospital_outlined),
              label: Text(l10n.directoryButton),
            ),
            const SizedBox(height: 12),
            if (summary.isPrimary) ...[
              ElevatedButton.icon(
                onPressed: () => context.push('/guardian/invite-secondary', extra: summary.dependentId),
                icon: const Icon(Icons.person_add_alt),
                label: Text(l10n.inviteASecondaryButton),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => context.push('/guardian/permissions', extra: summary.dependentId),
                icon: const Icon(Icons.admin_panel_settings),
                label: Text(l10n.managePermissionsButton),
              ),
              const SizedBox(height: 12),
              // New (2026-12-05) — audit_contract.md (Task 6.6, already
              // built server-side): "Only the Primary Guardian can read
              // it", so placed in this Primary-only branch like Invite/
              // Permissions above, not with the any-Guardian buttons.
              ElevatedButton.icon(
                onPressed: () => context.push('/guardian/audit-log', extra: summary),
                icon: const Icon(Icons.history),
                label: Text(l10n.auditLogButtonLabel),
              ),
              const SizedBox(height: 12),
              // New (2026-12-05) — account_contract.md (Task 6.7, already
              // built server-side): "the Dependent's Primary Guardian"
              // only. Styled as a destructive action (outlined, danger
              // colour) rather than a filled button like the rest of this
              // screen, since it's the one button here with irreversible
              // consequences for the Dependent.
              OutlinedButton.icon(
                onPressed: () => context.push('/guardian/close-dependent', extra: summary),
                style: OutlinedButton.styleFrom(foregroundColor: HumsafarColors.danger),
                icon: const Icon(Icons.person_off_outlined),
                label: Text(l10n.closeDependentButtonLabel),
              ),
            ] else
              ElevatedButton.icon(
                onPressed: () => context.push('/guardian/my-access', extra: summary.dependentId),
                icon: const Icon(Icons.lock_outline),
                label: Text(l10n.myAccessButton),
              ),
          ],
        ),
      ),
    );
  }
}
