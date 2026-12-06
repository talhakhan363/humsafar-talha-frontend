import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/guardian/dependent_summary.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/platform/secure_screen.dart';
import '../../../core/scheduling/schedule_helpers.dart';
import '../../../core/theme/accessibility_mode.dart';
import '../../../core/theme/accessibility_mode_provider.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';
import '../../../shared/widgets/logout_confirmation_sheet.dart';
import '../../../shared/widgets/skeleton_loader.dart';
import '../notification_display.dart';

// SEC-06/07 account menu, see the AppBar actions' own doc comment below.
// 2026-12-05: added closeMyAccount/about (account_contract.md Task 6.7 —
// already built server-side, only these two rows from mockup 30 were
// still missing from the frontend).
enum _AccountMenuAction { changePassword, closeMyAccount, about, logout }

/// Task 1.8/1.11 built this as a static placeholder. Task 2.5 Step E wires
/// it to the real GET /guardians/me/dependents (linkage_contract.md
/// section 2) - the Dependent switcher FR-B4 asks for.
///
/// New screens reachable from here (link a Dependent, invite a Secondary,
/// manage/view permissions, accept an invite as an existing Secondary) are
/// their own new files - see dependent_detail_screen.dart,
/// link_dependent_screen.dart, invite_secondary_screen.dart,
/// permissions_dashboard_screen.dart, my_access_screen.dart, and
/// accept_invite_screen.dart.
///
/// Task 2.5 Step F closed the l10n gap this class comment used to flag:
/// every string on this screen and the linkage/permissions screens below
/// it now has an app_en.arb/app_ur.arb key pair, including the dynamic
/// kyc_status value mapped in [_kycStatusLabel].
///
/// Task 3.14 (2026-10-21) adds mockup 07's panic banner and "Needs
/// attention" alerts preview, both grounded in the same cross-Dependent
/// `GET /notifications?priority=critical&unacknowledged=true` AlertsScreen
/// uses, loaded alongside the dependent list. Two named scope cuts from
/// the mockup, flagged here rather than silently dropped:
///
/// 1. This screen still lists every linked Dependent (Task 2.5's original
///    design) rather than becoming mockup 07's single-Dependent switcher
///    with per-Dependent battery/last-active/safe-zone status tiles.
///    Those three tiles need a per-Dependent "current status" summary
///    (live battery reading, last location fix, geofence state) that no
///    Task 3.14 contract provides in one cross-Dependent call — building
///    it would mean a `GET` per Dependent card (N+1) or a new backend
///    summary endpoint, both bigger than this task's push/alerts scope.
///    A full single-Dependent Home redesign is left as a follow-up item.
/// 2. No Home-level "Map / Call / Alarm / Camera" quick-actions row
///    either, for the same reason: those actions need a *selected*
///    Dependent, which this list-based Home doesn't have. Map and the
///    new Emergency settings (Alarm) action are both already one tap away
///    on DependentDetailScreen; Camera has no screen built in any task
///    yet.
///
/// Task 4.6 (2026-10-22) adds a Messages icon in the AppBar (mockup 07's
/// own bottom-nav "Chat" tab, built here as an AppBar action instead
/// since this app has no bottom-nav shell at all — see
/// `app_router.dart`'s Task 4.6 doc comment) with a best-effort unread
/// badge from `GET /messages/conversations`'s own `total_unread`, loaded
/// the same best-effort way as the alerts preview below: a Guardian
/// offline or with zero conversations still sees their Dependent list
/// normally.
class GuardianHomeScreen extends ConsumerStatefulWidget {
  const GuardianHomeScreen({super.key});

  @override
  ConsumerState<GuardianHomeScreen> createState() => _GuardianHomeScreenState();
}

// Bug fix (SEC-15, Sarim's 2 Dec retest: "Home and Chat capturable"):
// this screen shows each linked Dependent's name/status and critical
// alert content, so it gets the same FLAG_SECURE protection as the
// Vault/Vitals/records screens — see secure_screen.dart's doc comment.
class _GuardianHomeScreenState extends ConsumerState<GuardianHomeScreen>
    with VisibilityAwareSecureScreenMixin<GuardianHomeScreen>, SkeletonTimeoutMixin<GuardianHomeScreen> {
  List<DependentSummary>? _dependents;
  String? _loadError;
  bool _isLoading = true;
  List<Map<String, dynamic>> _criticalAlerts = [];
  int _unacknowledgedCriticalCount = 0;
  int _unreadMessages = 0;

  @override
  void initState() {
    super.initState();
    _loadDependents();
    _loadAlerts();
    _loadUnreadMessages();
  }

  Future<void> _loadDependents() async {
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
      final response = await ref.read(apiClientProvider).get<List<dynamic>>('/guardians/me/dependents');
      final list =
          (response.data ?? []).map((e) => DependentSummary.fromJson(e as Map<String, dynamic>)).toList();
      if (!mounted) return;
      setState(() => _dependents = list);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadError = e.message);
    } finally {
      cancelSkeletonTimeout();
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Best-effort, deliberately silent on failure: a Guardian with no
  /// alerts (or offline) should still see their Dependent list normally.
  /// [AlertsScreen] is the real inbox with its own retry UI — this is
  /// only a preview.
  Future<void> _loadAlerts() async {
    try {
      final response = await ref.read(apiClientProvider).get<Map<String, dynamic>>(
            '/notifications',
            queryParameters: {'priority': 'critical', 'unacknowledged': true, 'limit': 10},
          );
      if (!mounted) return;
      setState(() {
        _criticalAlerts = (response.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        // Bug fix (F-28, Sarim's 9 Nov/25 Nov reports: "no way to open
        // Alerts without an open alert"): notification_contract.md is
        // explicit that `unacknowledged_critical` (not the page of
        // `items`, which is capped at `limit: 10` above) is the right
        // count for a badge, since it counts every waiting critical
        // alert, not just the ones fetched for this preview.
        _unacknowledgedCriticalCount = response.data?['unacknowledged_critical'] as int? ?? _criticalAlerts.length;
      });
    } on ApiException {
      // best-effort, see doc comment above
    }
  }

  /// Same best-effort reasoning as [_loadAlerts], for the Messages icon's
  /// badge (Task 4.6). `MessagesScreen` is the real inbox — this is only
  /// a count.
  Future<void> _loadUnreadMessages() async {
    try {
      final response = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/messages/conversations');
      if (!mounted) return;
      setState(() => _unreadMessages = response.data?['total_unread'] as int? ?? 0);
    } on ApiException {
      // best-effort, see doc comment above
    }
  }

  Future<void> _refreshAll() async {
    await Future.wait([_loadDependents(), _loadAlerts(), _loadUnreadMessages()]);
  }

  Future<void> _linkDependent() async {
    final linked = await context.push<bool>('/guardian/link-dependent');
    if (linked == true) _loadDependents();
  }

  // Bug fix (2026-10-28, found live during ICP-1 step 23 - see
  // dependent_home_screen.dart's matching doc comment for the full
  // story): no screen in the app had a real logout button, even though
  // AuthRepository.logout() was already fully built and correct.
  //
  // SEC-06 (2 Dec, mockup 30f): this used to fire directly from a bare
  // AppBar icon tap — now only called after showLogoutConfirmationSheet's
  // own "Log out" button confirms, see the AppBar actions below. Left as
  // its own method (rather than inlined into the sheet call) since the
  // sheet takes a plain `Future<void> Function()` and awaits it itself.
  Future<void> _logout() async {
    await ref.read(authRepositoryProvider).logout();
    if (mounted) context.go('/login');
  }

  // Bug fix (F-04, ICP-1 Results v1.1): now the Dependent's real name via
  // DependentSummary.displayName (falls back to email itself if the
  // backend's full_name is still empty), not the email directly.
  String? _emailFor(String? dependentId) {
    if (dependentId == null) return null;
    final match = (_dependents ?? []).where((d) => d.dependentId == dependentId);
    return match.isEmpty ? null : match.first.displayName;
  }

  // Bug fix (F-19, QA Retest debug-apk-1.8 v1.0, check 1.8-b): the
  // 1.8 note said back always ends on the role-select screen with
  // "Exit the app?" (role_select_screen.dart) — that held for the
  // preview/dev screens only. Signed in, a back swipe on this (the
  // real Home once logged in) closed the app at once, no question
  // asked. Same confirm-dialog pattern as role_select_screen.dart's
  // own _confirmExit, reused here rather than invented fresh.
  Future<void> _confirmExit(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.exitAppConfirmTitle),
        content: Text(l10n.exitAppConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.cancelButton)),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.exitAppButtonLabel)),
        ],
      ),
    );
    if (shouldExit == true) {
      SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _confirmExit(context);
      },
      child: Scaffold(
      appBar: AppBar(
        title: Text(l10n.guardianAppTitle),
        actions: [
          const LanguageSwitchButton(),
          const AccessibilityToggleButton(),
          // Bug fix (F-28, Sarim's 9 Nov/25 Nov reports: "no way to open
          // Alerts without an open alert"): before this, `/guardian/alerts`
          // was only reachable from the Panic banner or a "Needs attention"
          // preview row below — both of which only render when there's
          // currently something to preview (see this screen's own build()
          // further down). A Guardian with zero open critical alerts at the
          // moment they open the app had no way at all to reach the Alerts
          // inbox (open/seen/notices tabs) to check history. Same
          // Stack+badge pattern as the Messages icon right after this one.
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                tooltip: l10n.alertsScreenTitle,
                onPressed: () => context.push('/guardian/alerts'),
              ),
              if (_unacknowledgedCriticalCount > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    decoration: const BoxDecoration(color: HumsafarColors.danger, shape: BoxShape.circle),
                    child: Text(
                      '$_unacknowledgedCriticalCount',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chat_bubble_outline),
                tooltip: l10n.messagesScreenTitle,
                onPressed: () => context.push('/messages'),
              ),
              if (_unreadMessages > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    decoration: const BoxDecoration(color: HumsafarColors.danger, shape: BoxShape.circle),
                    child: Text(
                      '$_unreadMessages',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
          // Bug fix (F-32, Sarim's 22 Nov security review): this dev-only
          // role switcher was still visible on release builds — an app a
          // real family installs should never show a button that jumps
          // straight into someone else's account type with no sign-in.
          // `kDebugMode` is false in every profile/release build
          // (`flutter build apk --release`), true only under `flutter
          // run`/debug builds, so this stays available for day-to-day
          // dev work without shipping to anyone outside the team.
          if (kDebugMode)
            IconButton(
              icon: const Icon(Icons.swap_horiz),
              tooltip: l10n.switchModeTooltip,
              onPressed: () => context.go('/role-select'),
            ),
          // SEC-06/07 (2 Dec, mockups 30/30d/30f): this used to be a bare
          // Logout icon with no confirmation and no way to reach Change
          // password at all. This screen has no "More" list or dedicated
          // Settings screen to put two separate rows in (see this
          // screen's own class doc comment on why — no Task has built
          // mockup 30's full Settings screen yet), so both new SEC-06/07
          // actions are exposed here as a small account menu instead,
          // rather than inventing a whole Settings screen scope this
          // session didn't ask for.
          PopupMenuButton<_AccountMenuAction>(
            tooltip: l10n.accountMenuTooltip,
            icon: const Icon(Icons.account_circle_outlined),
            onSelected: (action) {
              switch (action) {
                case _AccountMenuAction.changePassword:
                  context.push('/account/change-password');
                case _AccountMenuAction.closeMyAccount:
                  context.push('/account/close');
                case _AccountMenuAction.about:
                  context.push('/account/about');
                case _AccountMenuAction.logout:
                  showLogoutConfirmationSheet(context, isGuardian: true, onConfirmLogout: _logout);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _AccountMenuAction.changePassword,
                child: Text(l10n.changePasswordScreenTitle),
              ),
              PopupMenuItem(
                value: _AccountMenuAction.about,
                child: Text(l10n.aboutScreenTitle),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: _AccountMenuAction.closeMyAccount,
                child: Text(l10n.closeMyAccountButtonLabel, style: const TextStyle(color: HumsafarColors.danger)),
              ),
              PopupMenuItem(
                value: _AccountMenuAction.logout,
                child: Text(l10n.logoutButton),
              ),
            ],
          ),
        ],
      ),
      // Bug fix (2026-10-30): bottom-nav-bar overlap, see vitals_screen.dart.
      body: SafeArea(bottom: true, top: false, child: RefreshIndicator(onRefresh: _refreshAll, child: _buildBody())),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'accept-invite',
            onPressed: () => context.push('/invitations/accept'),
            icon: const Icon(Icons.mail_outline),
            label: Text(l10n.haveInviteCodeButton),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'link-dependent',
            onPressed: _linkDependent,
            icon: const Icon(Icons.person_add),
            label: Text(l10n.linkADependentLabel),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildBody() {
    final l10n = AppLocalizations.of(context)!;
    // Bug fix (Sarim's 22 Nov loading-states spec): grey skeleton rows
    // instead of a spinner while the dependent list loads (mockups
    // 07s/08s — not fetched into this pass, built from the handoff
    // README's own written rules; see skeleton_loader.dart). Three rows
    // is a simplification (this screen doesn't know ahead of time
    // whether it'll end up showing 1 or 5 real dependent cards), not a
    // pixel match to the unseen mockup's exact row count.
    if (_isLoading) {
      final highContrast = ref.watch(accessibilityModeProvider) == AccessibilityMode.highContrast;
      return SkeletonShimmer(
        highContrast: highContrast,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          children: const [
            SkeletonListCard(),
            SkeletonListCard(),
            SkeletonListCard(),
          ],
        ),
      );
    }
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_loadError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _loadDependents, child: Text(l10n.retryButton)),
            ],
          ),
        ),
      );
    }
    final dependents = _dependents ?? [];
    final panic = _criticalAlerts.where((n) => n['type'] == 'panic');
    final others = _criticalAlerts.where((n) => n['type'] != 'panic').toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        if (panic.isNotEmpty) ...[
          _PanicBanner(notification: panic.first, dependentLabel: _emailFor(panic.first['dependent_id'] as String?)),
          const SizedBox(height: 16),
        ],
        if (others.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.needsAttentionHeader, style: Theme.of(context).textTheme.titleMedium),
              TextButton(
                onPressed: () => context.push('/guardian/alerts'),
                child: Text(l10n.seeAllLabel),
              ),
            ],
          ),
          ...others.take(3).map((n) => _AlertPreviewRow(notification: n)),
          const SizedBox(height: 16),
        ],
        if (dependents.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(l10n.noDependentsLinkedMessage, textAlign: TextAlign.center),
          )
        else
          ...dependents.map((dependent) => Card(
                child: ListTile(
                  leading: Icon(dependent.isPrimary ? Icons.shield : Icons.visibility),
                  // (F-04 fix) see _emailFor's doc comment above.
                  title: Text(dependent.displayName),
                  subtitle: Text(
                    '${dependent.isPrimary ? l10n.primaryRoleLabel : l10n.secondaryRoleLabel} · '
                    '${l10n.kycStatusPrefixLabel}: ${_kycStatusLabel(l10n, dependent.kycStatus)} · '
                    '${dependent.accountActive ? l10n.accountActiveLabel : l10n.accountNotActiveLabel}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/guardian/dependent-detail', extra: dependent),
                ),
              )),
      ],
    );
  }

  /// Maps the backend's raw kyc_status value (pending/verified/failed -
  /// kyc_contract.md) to its Urdu-capable label. Falls back to the raw
  /// value for anything the contract doesn't document yet, rather than
  /// hiding an unexpected status.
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
}

class _PanicBanner extends StatelessWidget {
  const _PanicBanner({required this.notification, required this.dependentLabel});

  final Map<String, dynamic> notification;
  final String? dependentLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sentAt = DateTime.tryParse(notification['sent_at'] as String? ?? '');
    return Container(
      // Fix #2 (Design Handoff v1.0, section 3): tokenized, kept red on
      // purpose — this banner only ever renders for an active Panic
      // event (see PanicBanner's own doc comment / call sites), so it
      // falls squarely under "red for Panic and critical alerts".
      decoration: BoxDecoration(color: HumsafarColors.danger, borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.panicBannerTitle,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 4),
                Text(
                  l10n.panicBannerBody(
                    dependentLabel ?? '',
                    sentAt == null ? '' : formatClockTime(sentAt.toLocal()),
                  ),
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => context.push('/guardian/alerts'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: HumsafarColors.danger),
            child: Text(l10n.openButtonLabel),
          ),
        ],
      ),
    );
  }
}

class _AlertPreviewRow extends StatelessWidget {
  const _AlertPreviewRow({required this.notification});

  final Map<String, dynamic> notification;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final type = notification['type'] as String? ?? '';
    final visuals = alertVisualsFor(type);
    final data = notification['data'] as Map<String, dynamic>? ?? {};
    final tierBadge = tierBadgeLabel(l10n, data['tier'] as String?);
    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: ListTile(
        leading: Icon(visuals.icon, color: visuals.color),
        // Bug fix (F-10): was alertTypeLabel(l10n, type), see
        // notification_display.dart's doc comment.
        title: Text(notificationTitle(l10n, notification)),
        subtitle: tierBadge == null ? null : Text(tierBadge),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/guardian/alerts'),
      ),
    );
  }
}
