import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/scheduling/schedule_helpers.dart';
import '../../../core/theme/accessibility_mode.dart';
import '../../../core/theme/accessibility_mode_provider.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';
import '../../../shared/widgets/skeleton_loader.dart';
import '../../guardian/notification_display.dart';

/// Fetches everything this screen shows: standard-priority notices
/// (`appointment_update`, `appointment_reminder`, `booking_update`,
/// `camera_view`, `missed_call`) plus the Dependent's own `remote_alarm`/
/// `remote_alarm_stop` history. Shared between this screen (the full
/// list) and `dependent_home_screen.dart` (just the count, for the bell
/// badge — see [countUnseenDependentNotices]), so the two don't grow two
/// slightly different copies of the same merge logic.
///
/// Bug fix (N-21, Sarim's 28 Nov retest on 1.9.6: "The alarm notices from
/// 8:59, 9:07 and 9:11 are not in the list"). `remote_alarm`/
/// `remote_alarm_stop` ARE sent to the Dependent's own account
/// (notification_contract.md: "to the Dependent's phone only"); they were
/// just being filtered out by this screen's old `priority: standard`-only
/// query, not actually missing from the backend. Fetched as a second,
/// separate call rather than just dropping the priority filter entirely,
/// and filtered client-side to only these two types —
/// `medication_reminder`/`wellness_check_prompt` etc. are deliberately
/// still excluded: those already open their own dedicated screen straight
/// from the push tap, and showing them here too was never reported as
/// missing, unlike the alarm history specifically.
Future<List<Map<String, dynamic>>> fetchDependentNotices(ApiClient client) async {
  final results = await Future.wait([
    client.get<Map<String, dynamic>>('/notifications', queryParameters: {'priority': 'standard'}),
    client.get<Map<String, dynamic>>('/notifications', queryParameters: {'priority': 'critical'}),
  ]);
  final standardItems = (results[0].data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  final alarmItems = (results[1].data?['items'] as List<dynamic>? ?? [])
      .cast<Map<String, dynamic>>()
      .where((n) => n['type'] == 'remote_alarm' || n['type'] == 'remote_alarm_stop');
  final merged = [...standardItems, ...alarmItems];
  merged.sort((a, b) {
    final aAt = DateTime.tryParse(a['sent_at'] as String? ?? '') ?? DateTime(0);
    final bAt = DateTime.tryParse(b['sent_at'] as String? ?? '') ?? DateTime(0);
    return bAt.compareTo(aAt);
  });
  return merged;
}

/// Bug fix (N-21: "the bell has no number badge when something arrives").
/// There is no server-side "unread" concept for these notice types the
/// way `unacknowledged_critical` exists for a Guardian's critical alerts
/// (notification_contract.md's badge field) — this screen is explicitly
/// read-only/no-acknowledge (see this file's own class doc comment), and
/// nothing here ever marks one of these as "seen" server-side. So the
/// badge is tracked client-side instead: a plain `shared_preferences`
/// timestamp of the last time this screen was actually opened (same
/// "plain UI preference, not credential-adjacent" reasoning as
/// `accessibility_mode_provider.dart`'s own use of `shared_preferences`),
/// compared against each notice's `sent_at`.
const _lastViewedPrefsKey = 'humsafar_dependent_notices_last_viewed_at';

/// Public (not file-private) because `dependent_home_screen.dart` needs
/// this too, to compute its badge count without fully duplicating this
/// read.
Future<DateTime?> readDependentNoticesLastViewedAt() async {
  final prefs = await SharedPreferences.getInstance();
  final iso = prefs.getString(_lastViewedPrefsKey);
  return iso == null ? null : DateTime.tryParse(iso);
}

/// Call this once a fresh list has actually been shown to the person —
/// not on every Home-screen badge check, which would mark everything
/// "seen" before they ever opened the list.
Future<void> markDependentNoticesViewedNow() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_lastViewedPrefsKey, DateTime.now().toUtc().toIso8601String());
}

/// No `lastViewedAt` saved yet (a fresh install, or before this fix ever
/// shipped) counts everything as unseen, same as `_unreadMessages`'s own
/// "never fetched yet" default elsewhere on Home reads as needing a look.
int countUnseenDependentNotices(List<Map<String, dynamic>> notices, DateTime? lastViewedAt) {
  if (lastViewedAt == null) return notices.length;
  return notices.where((n) {
    final at = DateTime.tryParse(n['sent_at'] as String? ?? '');
    return at != null && at.isAfter(lastViewedAt);
  }).length;
}

/// Bug fix (F-28 continuation, Sarim's 1.9.5 retest): "the Dependent side
/// has no way in" — `GuardianHomeScreen` has had a bell icon into
/// `AlertsScreen` since this same F-28's first half, but there was no
/// equivalent anywhere in Dependent Mode at all.
///
/// **Deliberately NOT a reuse of `AlertsScreen`.** `notification_contract.md`'s
/// own "Who is told" table (line 18) is explicit: "The Dependent | Never
/// told about their own alert (they use the Dependent Mode screens)" — a
/// Dependent structurally never receives the Guardian-facing
/// critical/escalation types (`panic`, `missed_dose`, `geofence_breach`,
/// ...) that `AlertsScreen`'s Open/Seen tabs and acknowledge flow exist
/// for, and that screen's own `_load()` calls `GET /guardians/me/dependents`
/// to resolve whose alert is whose — a Guardian-only endpoint a Dependent
/// account cannot call. Reusing it as-is would have been wrong, not just
/// inconvenient.
///
/// What a Dependent DOES get, per the same contract, that has no screen
/// of its own yet: every type that is informational rather than
/// self-resolving-via-its-own-push-tap. The critical Dependent-facing
/// types (`medication_reminder`/`medication_due`/`medication_extended`,
/// `wellness_check_prompt`, `incoming_call`) already each open their own
/// dedicated screen straight from the push tap
/// (`push_service.dart`'s `routeForNotificationType`/`incomingCallPushData`)
/// and are deliberately still NOT shown here. `remote_alarm`/
/// `remote_alarm_stop` are the one exception (see [fetchDependentNotices]'s
/// own doc comment, N-21) — their own dedicated Alarm screen is for the
/// live moment, but Sarim's retest expected the history to also survive
/// here afterwards, the same way a phone's own call log keeps missed/past
/// calls after the ringing screen is gone. This screen is for the rest:
/// `appointment_update`,
/// `appointment_reminder`, `booking_update`, `camera_view`, `missed_call`,
/// all `priority: "standard"` — exactly `AlertsScreen`'s own "Notices" tab,
/// just without the Open/Seen/acknowledge machinery that tab's siblings
/// need and this screen's audience never will.
///
/// Read-only by design: `notification_contract.md` never asks for
/// acknowledgment on a `standard` notification (that's an Open/Seen,
/// critical-only concept), so there's nothing here to confirm.
///
/// **Bug fix (N-21, Sarim's 28 Nov retest on 1.9.6): "every entry reads
/// Alert" — closed.** This screen's own 5 types (`appointment_update`,
/// `appointment_reminder`, `booking_update`, `camera_view`, `missed_call`)
/// previously had no case in `notification_display.dart`'s
/// `alertTypeLabel`/`alertVisualsFor`, so every card here fell through to
/// their shared generic default (plain bell icon, `l10n.alertTypeGeneric`
/// — literally "Alert", matching the retest's screenshots exactly). Now
/// mapped there, the same way the Guardian-facing types already were —
/// nothing in this file needed to change, since it already calls
/// [notificationTitle]/[alertVisualsFor] per card, same as `AlertsScreen`.
class DependentNoticesScreen extends ConsumerStatefulWidget {
  const DependentNoticesScreen({super.key});

  @override
  ConsumerState<DependentNoticesScreen> createState() => _DependentNoticesScreenState();
}

class _DependentNoticesScreenState extends ConsumerState<DependentNoticesScreen>
    with SkeletonTimeoutMixin<DependentNoticesScreen> {
  List<Map<String, dynamic>> _notices = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    // Same "a skeleton never loops forever" rule as AlertsScreen/every
    // other skeleton-loading screen in this app — see
    // skeleton_loader.dart's SkeletonTimeoutMixin doc comment.
    startSkeletonTimeout(() {
      setState(() {
        _isLoading = false;
        _loadError = AppLocalizations.of(context)!.cantReachServerError;
      });
    });
    try {
      final notices = await fetchDependentNotices(ref.read(apiClientProvider));
      if (!mounted) return;
      setState(() => _notices = notices);
      // Bug fix (N-21 badge): only mark "viewed" once the list has
      // actually loaded and been shown — not on a failed load, which
      // would otherwise silently hide notices the person never saw.
      unawaited(markDependentNoticesViewedNow());
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadError = e.message);
    } finally {
      cancelSkeletonTimeout();
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dependentNoticesScreenTitle),
        actions: const [LanguageSwitchButton(), AccessibilityToggleButton()],
      ),
      body: SafeArea(bottom: true, top: false, child: RefreshIndicator(onRefresh: _load, child: _buildBody(l10n))),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_loadError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _load, child: Text(l10n.retryButton)),
            ],
          ),
        ),
      );
    }
    if (_isLoading) {
      return SkeletonShimmer(
        highContrast: ref.watch(accessibilityModeProvider) == AccessibilityMode.highContrast,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          children: const [
            SkeletonListCard(leadingIsCircle: false),
            SkeletonListCard(leadingIsCircle: false),
            SkeletonListCard(leadingIsCircle: false),
          ],
        ),
      );
    }
    if (_notices.isEmpty) {
      return Center(child: Text(l10n.alertsEmptyNoticesMessage, textAlign: TextAlign.center));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      children: _notices.map((n) => _NoticeCard(notification: n)).toList(),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({required this.notification});

  final Map<String, dynamic> notification;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = notification['type'] as String? ?? '';
    final visuals = alertVisualsFor(type);
    final sentAt = DateTime.tryParse(notification['sent_at'] as String? ?? '');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: visuals.color, width: 4)),
        borderRadius: BorderRadius.circular(8),
        color: Theme.of(context).cardColor,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 3, offset: const Offset(0, 1))],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(visuals.icon, color: visuals.color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    notificationTitle(l10n, notification),
                    style: TextStyle(fontWeight: FontWeight.bold, color: visuals.color),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              sentAt == null ? (notification['body'] as String? ?? '') : formatAlertTimestamp(sentAt, DateTime.now()),
              style: const TextStyle(color: HumsafarColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
