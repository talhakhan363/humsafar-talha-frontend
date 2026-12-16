import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/guardian/dependent_summary.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/scheduling/schedule_helpers.dart';
import '../../../core/theme/accessibility_mode.dart';
import '../../../core/theme/accessibility_mode_provider.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';
import '../../../shared/widgets/skeleton_loader.dart';
import '../notification_display.dart';

/// Task 3.14 — the cross-Dependent notification inbox (mockup 08),
/// grounded in `notification_contract.md`'s `GET /notifications` /
/// `POST /notifications/{id}/acknowledge`. Deliberately NOT scoped to one
/// `DependentSummary` like the Live Map / schedule screens — the inbox
/// itself is one list per Guardian covering every linked Dependent, so
/// this screen takes no constructor args and reads `/notifications`
/// exactly as the contract describes it.
///
/// Open/Seen tabs: one `GET /notifications?priority=critical` call loads
/// every critical notification (the contract's example response shows
/// `is_acknowledged` on each item either way), then "Open" and "Seen"
/// are just a client-side filter on that one field — simpler than two
/// separate requests, and there's no server-side "acknowledged=true"
/// filter to ask for anyway (only `unacknowledged=true` exists, as the
/// convenience the home-screen badge count uses).
///
/// Bug fix (F-12, QA ICP-3 Results v1.1, steps 5 & 7): standard
/// (all-clear / informational) notifications used to not be fetched at
/// all, anywhere in the app — a Guardian had no way to see
/// "Emergency contact messaged" or "Panic alert closed" even though the
/// server saved them. A third "Notices" tab now does a second
/// `GET /notifications?priority=standard` call and lists them
/// read-only (no "I've seen it" button — nothing here needs
/// acknowledgment; that is still Open/Seen's job for critical alerts
/// only, unchanged above).
///
/// Tapping "I've seen it" on a `missed_dose` row opens the Missed dose
/// screen (mockup 08b) with everything that screen needs taken straight
/// from this row's own fields (`notification_id`, `data.confirmation_id`,
/// `dependent_id`) — not re-fetched — so the two screens share one
/// source of truth for which alert is which. Every other type's
/// "I've seen it" just acknowledges in place; there's no deeper screen
/// for geofence/battery/offline/wellness_check/panic/external_contact yet
/// (flagged in the delivery notes as an open item, same as the other
/// named scope cuts this task made).
class AlertsScreen extends ConsumerStatefulWidget {
  const AlertsScreen({super.key});

  @override
  ConsumerState<AlertsScreen> createState() => _AlertsScreenState();
}

/// Bug fix (N-19, Sarim's spec, 10 Dec): the Notices tab has no way to
/// clear itself and only ever grows. Per the agreed spec, this is a
/// phone-local clear, not a delete — nothing is removed server-side and
/// there is no per-notice delete, only "clear everything up to now" on
/// this one phone. Tracked the same way `dependent_notices_screen.dart`
/// already tracks its own "last viewed" timestamp: a plain
/// `shared_preferences` value (not credential-adjacent, same reasoning as
/// that file's own doc comment), compared against each notice's
/// `sent_at` on every load. Deliberately survives logout/login on this
/// phone (that's the point — it's a phone preference, not an account
/// one), and a notice that arrives after the clear shows normally again.
const _noticesClearedAtPrefsKey = 'humsafar_guardian_notices_cleared_at';

Future<DateTime?> _readGuardianNoticesClearedAt() async {
  final prefs = await SharedPreferences.getInstance();
  final iso = prefs.getString(_noticesClearedAtPrefsKey);
  return iso == null ? null : DateTime.tryParse(iso);
}

Future<void> _writeGuardianNoticesClearedAtNow() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_noticesClearedAtPrefsKey, DateTime.now().toUtc().toIso8601String());
}

/// (N-19 fix, part 2 — single-notice swipe-dismiss) Sarim's spec asked for
/// both: "Clear all" (above) AND a swipe-to-dismiss on one notice at a
/// time. The two are independent phone-local mechanisms, not one
/// reimplemented in terms of the other, because a single dismiss has no
/// sensible "before this time" meaning (the notices before and after it
/// in the list must stay). Same phone-local, survives-logout,
/// nothing-server-side reasoning as `_noticesClearedAtPrefsKey` — just
/// keyed by `notification_id` (the same stable id `_acknowledge` already
/// trusts) instead of a timestamp. Pruned against the server's own list on
/// every load so this never grows forever: an id the server stops
/// returning (old enough to fall out of its own retention) is dropped
/// from here too, rather than silently accumulating dead ids.
const _dismissedNoticeIdsPrefsKey = 'humsafar_guardian_dismissed_notice_ids';

Future<Set<String>> _readDismissedNoticeIds() async {
  final prefs = await SharedPreferences.getInstance();
  return (prefs.getStringList(_dismissedNoticeIdsPrefsKey) ?? const <String>[]).toSet();
}

Future<void> _writeDismissedNoticeIds(Set<String> ids) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(_dismissedNoticeIdsPrefsKey, ids.toList());
}

enum _AlertsTab { open, seen, notices }

class _AlertsScreenState extends ConsumerState<AlertsScreen> with SkeletonTimeoutMixin<AlertsScreen> {
  List<Map<String, dynamic>> _open = [];
  List<Map<String, dynamic>> _seen = [];
  List<Map<String, dynamic>> _notices = [];
  _AlertsTab _tab = _AlertsTab.open;
  bool _isLoading = true;
  String? _loadError;
  final Set<String> _pendingAck = {};
  // (N-07 fix) see _load's doc comment below. Renamed from
  // _dependentEmailById (F-04 fix): now the real name via
  // DependentSummary.displayName where the backend has one.
  Map<String, String> _dependentNameById = {};
  bool _isClearingNotices = false;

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
    // Handoff README, "Loading states": a skeleton never loops forever —
    // after ~10s it becomes the same "Can't reach the server" message a
    // real failure would show (F-21). See skeleton_loader.dart's
    // SkeletonTimeoutMixin doc comment.
    startSkeletonTimeout(() {
      setState(() {
        _isLoading = false;
        _loadError = AppLocalizations.of(context)!.cantReachServerError;
      });
    });
    try {
      final apiClient = ref.read(apiClientProvider);
      // Bug fix (F-12): two calls, one per priority — the contract has
      // no "both" query, and standard notices need none of the
      // Open/Seen acknowledgment bookkeeping the critical ones do.
      final criticalResponse =
          await apiClient.get<Map<String, dynamic>>('/notifications', queryParameters: {'priority': 'critical'});
      final standardResponse =
          await apiClient.get<Map<String, dynamic>>('/notifications', queryParameters: {'priority': 'standard'});
      // Bug fix (N-07, QA 3.16 Accessibility Results v1.0, F-02): a
      // Guardian with more than one linked Dependent had no way to tell
      // whose alert was whose — `notification_contract.md`'s response
      // carries `dependent_id`, not a name. There's no structured name
      // field yet anywhere in the API (same root cause as ICP-1 F-04,
      // per the Progress Tracker), so per the finding's own fix note,
      // this shows the email — the one thing `GET /guardians/me/dependents`
      // (linkage_contract.md) actually has — until F-04 adds a real name.
      final dependentsResponse = await apiClient.get<List<dynamic>>('/guardians/me/dependents');
      final dependents =
          (dependentsResponse.data ?? []).map((e) => DependentSummary.fromJson(e as Map<String, dynamic>)).toList();
      if (!mounted) return;
      final items = (criticalResponse.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
      final notices = (standardResponse.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
      // (N-19 fix) read every time, not just once in initState — this
      // screen's own _clearAllNotices sets it afresh without a full
      // navigation round-trip, and re-reading here keeps a single source
      // of truth instead of two copies that could drift.
      final clearedAt = await _readGuardianNoticesClearedAt();
      // (N-19 fix, part 2) same reasoning, for the per-notice dismiss set.
      final dismissedIds = await _readDismissedNoticeIds();
      if (!mounted) return;
      // Prune dismissed ids the server has already stopped returning
      // entirely (its own retention aged them out) — keeps the stored set
      // from growing forever. Written in the background; doesn't block
      // this load.
      final liveIds = notices.map((n) => n['notification_id'] as String?).whereType<String>().toSet();
      final prunedDismissedIds = dismissedIds.intersection(liveIds);
      if (prunedDismissedIds.length != dismissedIds.length) {
        unawaited(_writeDismissedNoticeIds(prunedDismissedIds));
      }
      setState(() {
        _open = items.where((n) => n['is_acknowledged'] != true).toList();
        _seen = items.where((n) => n['is_acknowledged'] == true).toList();
        _notices = notices.where((n) {
          final id = n['notification_id'] as String?;
          if (id != null && prunedDismissedIds.contains(id)) return false;
          if (clearedAt == null) return true;
          final sentAt = DateTime.tryParse(n['sent_at'] as String? ?? '');
          return sentAt == null || sentAt.isAfter(clearedAt);
        }).toList();
        _dependentNameById = {for (final d in dependents) d.dependentId: d.displayName};
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadError = e.message);
    } finally {
      cancelSkeletonTimeout();
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _acknowledge(Map<String, dynamic> notification) async {
    final notificationId = notification['notification_id'] as String;
    setState(() => _pendingAck.add(notificationId));
    try {
      await ref.read(apiClientProvider).post('/notifications/$notificationId/acknowledge');
      if (!mounted) return;
      _load();
      if (notification['type'] == 'missed_dose') {
        final data = notification['data'] as Map<String, dynamic>? ?? {};
        final confirmationId = data['confirmation_id'] as String?;
        final dependentId = notification['dependent_id'] as String?;
        if (confirmationId != null && dependentId != null) {
          context.push('/guardian/missed-dose', extra: {
            'confirmationId': confirmationId,
            'dependentId': dependentId,
            'notificationId': notificationId,
          });
        }
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message.isEmpty
          ? AppLocalizations.of(context)!.acknowledgeFailedSnackbar
          : e.message)));
    } finally {
      if (mounted) setState(() => _pendingAck.remove(notificationId));
    }
  }

  /// (N-19 fix) phone-local only — see _readGuardianNoticesClearedAt's own
  /// doc comment for why this never calls the server. Confirms first,
  /// exact wording from Sarim's spec; on confirm, clears the list
  /// immediately rather than re-fetching (nothing server-side changed to
  /// fetch anyway).
  Future<void> _clearAllNotices() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.clearAllNoticesConfirmTitle),
        content: Text(l10n.clearAllNoticesConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancelButton)),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.clearButtonLabel)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isClearingNotices = true);
    await _writeGuardianNoticesClearedAtNow();
    if (!mounted) return;
    setState(() {
      _notices = [];
      _isClearingNotices = false;
    });
  }

  /// (N-19 fix, part 2) Swipe-to-dismiss one notice. Removes it from the
  /// list immediately (the swipe gesture already animated it away —
  /// re-fetching here would just put it back until the next load), then
  /// persists it so it stays gone across app restarts and screen
  /// re-entries, same "phone preference, not an account one" reasoning as
  /// `_clearAllNotices`. Notices tab only — Open/Seen rows are never
  /// wrapped in a `Dismissible`, see `_buildBody`.
  Future<void> _dismissNotice(String notificationId) async {
    setState(() => _notices.removeWhere((n) => n['notification_id'] == notificationId));
    final dismissed = await _readDismissedNoticeIds();
    dismissed.add(notificationId);
    await _writeDismissedNoticeIds(dismissed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.alertsScreenTitle),
        actions: [
          // (N-19 fix) Notices tab only — Open/Seen are untouched, per
          // Sarim's spec. Disabled rather than hidden while there's
          // nothing to clear or a clear is already in flight, same
          // "don't offer a dead-end tap" reasoning as O-16's fix on the
          // Vault screen.
          if (_tab == _AlertsTab.notices)
            IconButton(
              icon: _isClearingNotices
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.clear_all),
              tooltip: l10n.clearAllNoticesButton,
              onPressed: (_isClearingNotices || _notices.isEmpty) ? null : _clearAllNotices,
            ),
          const LanguageSwitchButton(),
          const AccessibilityToggleButton(),
        ],
      ),
      // Bug fix (2026-10-30, the finding that triggered this app-wide
      // sweep — user reported the "Seen stops the chain" note cut off
      // at the bottom of this exact screen): bottom-nav-bar overlap,
      // see vitals_screen.dart.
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
    final rows = switch (_tab) {
      _AlertsTab.open => _open,
      _AlertsTab.seen => _seen,
      _AlertsTab.notices => _notices,
    };
    final emptyMessage = switch (_tab) {
      _AlertsTab.open => l10n.alertsEmptyOpenMessage,
      _AlertsTab.seen => l10n.alertsEmptySeenMessage,
      _AlertsTab.notices => l10n.alertsEmptyNoticesMessage,
    };
    // Bug fix (Sarim's 22 Nov loading-states spec): the tabs themselves
    // "stay real" while the list loads — only their counts are hidden
    // ("Open", not "Open (3)") until the real numbers are in, per the
    // handoff README. That means the tab row now has to render during
    // `_isLoading` too (it used to be hidden behind a full-screen
    // spinner), which is a deliberate UI change this fix makes, not a
    // leftover from before it.
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(_isLoading ? l10n.alertsOpenTabLabelNoCount : l10n.alertsOpenTabLabel(_open.length)),
                selected: _tab == _AlertsTab.open,
                onSelected: (_) => setState(() => _tab = _AlertsTab.open),
              ),
              ChoiceChip(
                label: Text(l10n.alertsSeenTabLabel),
                selected: _tab == _AlertsTab.seen,
                onSelected: (_) => setState(() => _tab = _AlertsTab.seen),
              ),
              // (F-12 fix) third tab: standard notices, see the class
              // doc comment.
              ChoiceChip(
                label:
                    Text(_isLoading ? l10n.alertsNoticesTabLabelNoCount : l10n.alertsNoticesTabLabel(_notices.length)),
                selected: _tab == _AlertsTab.notices,
                onSelected: (_) => setState(() => _tab = _AlertsTab.notices),
              ),
            ],
          ),
        ),
        Expanded(
          child: _isLoading
              ? SkeletonShimmer(
                  highContrast: ref.watch(accessibilityModeProvider) == AccessibilityMode.highContrast,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    children: const [
                      SkeletonListCard(leadingIsCircle: false),
                      SkeletonListCard(leadingIsCircle: false),
                      SkeletonListCard(leadingIsCircle: false),
                      SkeletonListCard(leadingIsCircle: false),
                    ],
                  ),
                )
              : rows.isEmpty
              ? Center(child: Text(emptyMessage, textAlign: TextAlign.center))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  children: [
                    ...rows.map((n) {
                      final card = _AlertCard(
                        notification: n,
                        dependentEmail: _dependentNameById[n['dependent_id']],
                        showAckButton: _tab == _AlertsTab.open,
                        isPending: _pendingAck.contains(n['notification_id']),
                        onAcknowledge: () => _acknowledge(n),
                      );
                      // (N-19 fix, part 2) Notices tab only, per Sarim's
                      // spec — Open/Seen rows stay plain, non-dismissible
                      // cards. A row with no notification_id (shouldn't
                      // happen per the contract, but this screen already
                      // treats every field as possibly absent elsewhere)
                      // falls back to the plain card rather than risk a
                      // swipe nothing can actually persist.
                      final id = n['notification_id'] as String?;
                      if (_tab != _AlertsTab.notices || id == null) return card;
                      return Dismissible(
                        key: ValueKey(id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: HumsafarColors.warning,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Semantics(
                            label: l10n.deleteButtonLabel,
                            child: const Icon(Icons.delete_outline, color: Colors.white),
                          ),
                        ),
                        onDismissed: (_) => _dismissNotice(id),
                        child: card,
                      );
                    }),
                    if (_tab == _AlertsTab.open && _open.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Card(
                        color: HumsafarColors.primaryTint,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.info_outline, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l10n.seenStopsChainTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    Text(l10n.seenStopsChainBody),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.notification,
    required this.dependentEmail,
    required this.showAckButton,
    required this.isPending,
    required this.onAcknowledge,
  });

  final Map<String, dynamic> notification;
  // (N-07 fix) null when this Guardian only has one linked Dependent, or
  // the lookup didn't resolve — nothing new to disambiguate in that case.
  // Despite the param name, this is the Dependent's real name once F-04
  // gives one — see alerts_screen.dart's _dependentNameById.
  final String? dependentEmail;
  final bool showAckButton;
  final bool isPending;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = notification['type'] as String? ?? '';
    final visuals = alertVisualsFor(type);
    final data = notification['data'] as Map<String, dynamic>? ?? {};
    final tierBadge = tierBadgeLabel(l10n, data['tier'] as String?);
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
                    // Bug fix (F-10): was alertTypeLabel(l10n, type),
                    // see notification_display.dart's doc comment.
                    notificationTitle(l10n, notification),
                    style: TextStyle(fontWeight: FontWeight.bold, color: visuals.color),
                  ),
                ),
              ],
            ),
            if (dependentEmail != null) ...[
              const SizedBox(height: 2),
              // (N-07 fix) see _load's doc comment.
              Text(dependentEmail!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: HumsafarColors.muted)),
            ],
            const SizedBox(height: 4),
            Text(
              // Bug fix (F-11): was formatClockTime(sentAt.toLocal()),
              // which had no date — see schedule_helpers.dart's
              // formatAlertTimestamp doc comment.
              sentAt == null ? (notification['body'] as String? ?? '') : formatAlertTimestamp(sentAt, DateTime.now()),
              style: const TextStyle(color: HumsafarColors.muted),
            ),
            if (tierBadge != null) ...[
              const SizedBox(height: 8),
              Chip(label: Text(tierBadge), visualDensity: VisualDensity.compact),
            ],
            if (showAckButton) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: isPending ? null : onAcknowledge,
                  child: isPending
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l10n.iveSeenItButton),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
