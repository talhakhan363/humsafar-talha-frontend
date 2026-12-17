import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/auth/current_user_provider.dart';
import '../../../core/location/device_location_source.dart';
import '../../../core/location/location_polling_service.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/platform/camera_mode_state.dart';
import '../../../core/platform/secure_screen.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../core/push/push_service.dart' show forgetRememberedRemoteAlarmId, readLastRememberedRemoteAlarmId;
// providers.dart (above) also carries authRepositoryProvider, used by
// _logout below.
import '../../../core/scheduling/schedule_helpers.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';
import '../../../shared/widgets/logout_confirmation_sheet.dart';
import '../widgets/camera_viewing_banner.dart';
import '../widgets/location_status_banner.dart';
import '../widgets/safety_action_buttons.dart';
import 'dependent_notices_screen.dart' show fetchDependentNotices, readDependentNoticesLastViewedAt, countUnseenDependentNotices;

/// Task 3.10 — the real Dependent Mode home screen (mockup screen 20:
/// greeting, Panic, "I am OK", "My medicine"), replacing the Task 1.11
/// placeholder. Task 2.7's location-sharing service/banner, previously
/// wired into that placeholder, moves here unchanged — this is the named
/// follow-up flagged when 2.7 shipped.
///
/// "What's next" for medication/wellness check is computed client-side
/// from the active *schedules* (`GET .../medications`,
/// `GET .../wellness-checks`), not from the dose-list endpoint — a dose
/// only exists in the system from 15 minutes before it's due
/// (medication_contract.md), so it can't tell you about something hours
/// away. The schedule's own `time`/`frequency`/`days` can, via
/// `schedule_helpers.dart`'s `earliestUpcoming`.
///
/// Panic / "I am OK" route to their real destinations (Tasks 3.11/3.12).
///
/// Task 3.13 (medicine button, mockup 20 v0.2, Sarim 2026-10-21):
/// alongside the schedule-based "next dose" lookup above, this screen
/// also checks `GET .../medication-doses?status=pending` — the
/// *currently due* dose, if any exists right now. When one does, the
/// button itself becomes the first half of the dual confirmation:
/// its label switches to "I took my medicine · Step 1 of 2" and tapping
/// it opens MedicationConfirmScreen with `skipPrompt: true`, which
/// immediately fires step 1 and lands straight on the step-2 UI
/// (mockup 23b) — matching NFR-07's "every safety action within 2 taps
/// from Home." When nothing is currently due, the button falls back to
/// its previous behaviour: generic label + the schedule-based "next
/// dose" subtitle, opening the screen with nothing attached (it
/// self-resolves, same as before — see MedicationConfirmScreen's doc
/// comment). Mockup 23 (the step-1 prompt) is still reachable this way
/// and will also be reachable from Task 3.14's FCM reminder once that
/// ships.
///
/// Task 4.6 (2026-10-22): added a fourth action button, "Messages"
/// (mockup 20's "More" area graduates its first real destination out of
/// the placeholder footer — see the test case log's resolved note on
/// this), with a best-effort unread-count subtitle from
/// `GET /messages/conversations`'s own `total_unread`. Deliberately a
/// `SafetyActionButton` like "I am OK"/"My medicine" rather than a
/// smaller link, matching mockup 25's "one big row" sizing rule for
/// Dependent screens (NFR-07/22-38px text, 96-200px buttons) — messaging
/// a Guardian is a normal, frequent action here, not a rare "more"
/// destination.
///
/// Not automated-tested as a full screen, same reasoning as the old
/// placeholder: `_startLocationSharing` calls through to the real
/// Geolocator plugin, which has no platform channel under `flutter
/// test`. What IS tested without a device: `schedule_helpers.dart`'s
/// pure scheduling math, `PanicButton`/`SafetyActionButton`'s rendering,
/// and the real Panic/Wellness/Medication/Messages screens' own test
/// files.
///
/// Task 6.9 (2026-10-22): added `CameraViewingBanner` (FR-K1.3's
/// always-visible "a Guardian is watching" notice, mockup 29) right
/// below the location banner — both are passive status rows, so they
/// read as one group. It's its own `ConsumerStatefulWidget` with its own
/// test file precisely so adding it here doesn't touch this screen's
/// existing "not automated-tested as a full screen" situation.
///
/// Screen 05 fix (2026-10-22): added a 5th "More" row, "My ID", opening
/// the same `ShareIdScreen` the KYC outcome view now also opens — a
/// Dependent may need to share their ID again later (e.g. for a second
/// Guardian invite), not just once right after registration.
class DependentHomeScreen extends ConsumerStatefulWidget {
  const DependentHomeScreen({super.key});

  @override
  ConsumerState<DependentHomeScreen> createState() => _DependentHomeScreenState();
}

// Bug fix (SEC-15, Sarim's 2 Dec retest: "Home and Chat capturable"):
// this screen shows upcoming medication/wellness-check details and the
// Dependent's own location-sharing status, so it gets the same
// FLAG_SECURE protection as the Vault/Vitals/records screens — see
// secure_screen.dart's doc comment.
class _DependentHomeScreenState extends ConsumerState<DependentHomeScreen>
    with WidgetsBindingObserver, VisibilityAwareSecureScreenMixin<DependentHomeScreen> {
  LocationPollingService? _locationService;
  LocationPermissionStatus? _permissionStatus;

  bool _isLoadingSchedules = true;
  String? _scheduleLoadError;
  ({Map<String, dynamic> item, DateTime at})? _nextMedication;
  ({Map<String, dynamic> item, DateTime at})? _nextWellnessCheck;
  Map<String, dynamic>? _duePendingDose;
  // (N-10 fix) see _loadUpcoming's doc comment below.
  bool _hasDuePendingWellnessCheck = false;
  int _unreadMessages = 0;
  // (N-21 fix) see _loadUnseenNotices's doc comment below.
  int _unseenNotices = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startLocationSharing();
    _loadUpcoming();
    _loadUnreadMessages();
    _loadUnseenNotices();
    // (N-22 fix) see _reconcileStuckAlarmNotification's own doc comment.
    // Covers the cold-open case; didChangeAppLifecycleState below covers
    // every resume after that.
    unawaited(_reconcileStuckAlarmNotification());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _locationService?.stop();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startLocationSharing();
      // Bug fix (N-20, Sarim's report: "Ammi's My medicine and Home
      // stale after more time"): a Guardian's "give more time" action
      // (medication_contract.md's /extend) flips a dose straight back
      // to pending server-side while this screen may be sitting in the
      // background the whole time - nothing here used to notice when
      // the person came back. This mirrors the reload this screen
      // already does when the person returns from actually opening the
      // medicine/wellness-check screens themselves (the `.then((_) =>
      // _loadUpcoming())` calls below) - resuming the app from the
      // background is the same kind of "might be stale now" moment.
      _loadUpcoming();
      // (N-22 fix) same "might be stale now" reasoning as _loadUpcoming
      // just above, applied to Sarim's 11 Dec ask: a push-based cancel
      // (remote_alarm_stop/remote_alarm_ended) only clears a stuck alarm
      // notification if that push actually arrives — this re-checks the
      // server directly every time the person comes back to the app, so
      // a lost push is no longer the only way this ever gets cleared.
      unawaited(_reconcileStuckAlarmNotification());
    } else {
      _locationService?.stop();
    }
  }

  Future<void> _startLocationSharing() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    // (Task 6.10 fix, Abdullah's 16 Dec camera-mode requirement) — see
    // camera_mode_state.dart's doc comment for why this specific check
    // exists: this phone must not send its own location once it's acting
    // as this Dependent's camera, or it overwrites Ammi's real location.
    if (await isCameraModeActive()) {
      _locationService?.stop();
      return;
    }
    _locationService ??= LocationPollingService(apiClient: ref.read(apiClientProvider), dependentId: user.userId);
    final status = await _locationService!.start();
    if (!mounted) return;
    setState(() => _permissionStatus = status);
  }

  /// Bug fix (N-22, Sarim's 11 Dec report — "clearing a notification
  /// depends on a push arriving; if that push is lost, the notification
  /// stays, and that is app logic, not only a phone limit"): a pull-based
  /// backstop alongside the existing push-based cancel
  /// (`remote_alarm_stop`/`remote_alarm_ended`, see push_service.dart's
  /// own N-22 comments) — this phone's last-shown `remote_alarm`
  /// notification (if any, see `rememberRemoteAlarmId`) is checked
  /// against the server directly, every time this screen first loads or
  /// the app comes back to the foreground, with no dependency on any
  /// further push ever arriving.
  ///
  /// Deliberately conservative: a failed status check (network error,
  /// 403, anything) leaves the notification exactly as it was rather than
  /// risk cancelling one for an alarm that might still genuinely be
  /// active — this only ever acts on an explicit `active: false` from the
  /// server, never on "couldn't tell."
  Future<void> _reconcileStuckAlarmNotification() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    final alarmId = await readLastRememberedRemoteAlarmId();
    if (alarmId == null) return;
    try {
      final response = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/dependents/${user.userId}/alarm');
      if (!mounted) return;
      if (response.data?['active'] == true) return; // still genuinely ringing — leave it alone
    } on ApiException {
      return; // best-effort only, see this method's own doc comment
    }
    await FlutterLocalNotificationsPlugin().cancel(alarmId.hashCode);
    await forgetRememberedRemoteAlarmId(alarmId);
  }

  void _openSettings() {
    if (_permissionStatus == LocationPermissionStatus.serviceDisabled) {
      unawaited(Geolocator.openLocationSettings());
    } else {
      unawaited(Geolocator.openAppSettings());
    }
  }

  // Bug fix (2026-10-28, found live during ICP-1 step 23): there was no
  // way to actually log out anywhere in the app - the swap_horiz icon
  // above only goes to the dev-only /role-select screen, which doesn't
  // clear the session. AuthRepository.logout() was already fully built
  // and correct (clears tokens, unregisters push, clears
  // currentUserProvider); it just had no button calling it. Wired up
  // here via the "More" list, same pattern as My ID/Vitals/etc. above.
  Future<void> _logout() async {
    await ref.read(authRepositoryProvider).logout();
    if (mounted) context.go('/login');
  }

  // Bug fix (F-19, QA Retest debug-apk-1.8 v1.0, check 1.8-b): the
  // finding's own fix note says "wrap the signed-in Home screens" —
  // plural. guardian_home_screen.dart got this confirm-exit dialog
  // first (QA only tested the Guardian account); this screen is the
  // other signed-in Home a back swipe could silently close the app
  // from, so the same fix applies here. Same pattern as
  // guardian_home_screen.dart's own `_confirmExit`, reused rather than
  // invented fresh.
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

  Future<void> _loadUpcoming() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    setState(() {
      _isLoadingSchedules = true;
      _scheduleLoadError = null;
    });
    try {
      final now = DateTime.now();
      final apiClient = ref.read(apiClientProvider);
      final medsResponse = await apiClient.get<Map<String, dynamic>>('/dependents/${user.userId}/medications');
      final wellnessResponse = await apiClient.get<Map<String, dynamic>>('/dependents/${user.userId}/wellness-checks');
      final dueDosesResponse = await apiClient.get<Map<String, dynamic>>(
        '/dependents/${user.userId}/medication-doses',
        queryParameters: {'status': 'pending'},
      );
      // Bug fix (N-10, QA 3.16 Accessibility Results v1.0, A-03): "Next
      // check" was computed purely from the schedule's own `time` via
      // `earliestUpcoming`, which (by design — see
      // schedule_helpers.dart's `nextOccurrenceForTime`, `isAfter(now)`
      // only) always rolls forward to a FUTURE occurrence and can never
      // say "due now". A check that's actually due right now already has
      // its own pending response row — same endpoint
      // wellness_check_screen.dart already self-resolves from — so Home
      // checks that too, same pattern `_duePendingDose` above already
      // uses for medicine.
      final duePendingWellnessResponse = await apiClient.get<Map<String, dynamic>>(
        '/dependents/${user.userId}/wellness-check-responses',
        queryParameters: {'status': 'pending'},
      );

      final medItems = (medsResponse.data?['items'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>()
          .where((m) => m['active'] == true)
          .toList();
      final wellnessItems = (wellnessResponse.data?['items'] as List<dynamic>? ?? [])
          .cast<Map<String, dynamic>>()
          .where((w) => w['active'] == true)
          .toList();
      final dueDoses = (dueDosesResponse.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>()
        ..sort((a, b) => (a['scheduled_for'] as String).compareTo(b['scheduled_for'] as String));
      final duePendingWellnessChecks = (duePendingWellnessResponse.data?['items'] as List<dynamic>? ?? []);

      final nextMed = earliestUpcoming<Map<String, dynamic>>(
        items: medItems,
        timeOf: (m) => m['time'] as String,
        daysOf: (m) => (m['days'] as List<dynamic>?)?.cast<String>(),
        now: now,
      );
      final nextWellness = earliestUpcoming<Map<String, dynamic>>(
        items: wellnessItems,
        timeOf: (w) => w['time'] as String,
        now: now,
      );

      if (!mounted) return;
      setState(() {
        _nextMedication = nextMed;
        _nextWellnessCheck = nextWellness;
        _duePendingDose = dueDoses.isEmpty ? null : dueDoses.first;
        _hasDuePendingWellnessCheck = duePendingWellnessChecks.isNotEmpty;
        _isLoadingSchedules = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingSchedules = false;
        _scheduleLoadError = e.message;
      });
    }
  }

  /// Best-effort, same reasoning as the schedule load above but never
  /// allowed to block it: a Dependent with no conversations yet, or
  /// temporarily offline, still sees Home normally. `MessagesScreen` is
  /// the real inbox — this is only a count.
  Future<void> _loadUnreadMessages() async {
    try {
      final response = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/messages/conversations');
      if (!mounted) return;
      setState(() => _unreadMessages = response.data?['total_unread'] as int? ?? 0);
    } on ApiException {
      // best-effort, see doc comment above
    }
  }

  /// Bug fix (N-21, Sarim's 28 Nov retest: "the bell has no number badge
  /// when something arrives"). Best-effort, same "never blocks the rest
  /// of Home" reasoning as [_loadUnreadMessages] right above — a count
  /// here is a convenience, not something worth a loading state over.
  /// Deliberately does NOT call `markDependentNoticesViewedNow()` — that
  /// only happens once the person actually opens the Notices list itself
  /// (see dependent_notices_screen.dart's `_load()`); doing it here would
  /// mark everything "seen" on every Home-screen load, before the person
  /// ever looked, which defeats the whole point of the badge.
  Future<void> _loadUnseenNotices() async {
    try {
      final apiClient = ref.read(apiClientProvider);
      // Bug fix (`flutter analyze`): Future.wait needs every Future in the
      // list to share one type parameter — fetchDependentNotices and
      // readDependentNoticesLastViewedAt don't, so these just run as two
      // ordinary concurrent awaits (both already started before the first
      // `await` below) instead.
      final noticesFuture = fetchDependentNotices(apiClient);
      final lastViewedFuture = readDependentNoticesLastViewedAt();
      final notices = await noticesFuture;
      final lastViewedAt = await lastViewedFuture;
      if (!mounted) return;
      setState(() => _unseenNotices = countUnseenDependentNotices(notices, lastViewedAt));
    } on ApiException {
      // best-effort, see doc comment above
    }
  }

  Future<void> _refreshAll() async {
    await Future.wait([_loadUpcoming(), _loadUnreadMessages(), _loadUnseenNotices()]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(currentUserProvider);
    final languageCode = Localizations.localeOf(context).languageCode;
    final now = DateTime.now();
    final doseDue = _duePendingDose;

    // Bug fix (N-05, QA 3.16 Accessibility Results v1.0, B-05): at the
    // phone's own maximum font-size setting STACKED on top of this app's
    // own large-text/high-contrast mode, PANIC/"I am OK"/"My medicine"
    // grew tall enough that PANIC was only partly visible without
    // scrolling — on what's meant to be the most reachable screen in the
    // app. Clamping the OS-level scaler here (not removing it — large
    // text still gets meaningfully bigger, just not unbounded on top of
    // the app's own 1.25x) keeps this one screen usable at any phone
    // setting; nothing else in the app needed this, so it's scoped here
    // rather than globally in main.dart.
    final clampedScaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _confirmExit(context);
      },
      child: MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: clampedScaler),
      child: Scaffold(
      appBar: AppBar(
        title: Text(l10n.dependentHomeTitle),
        actions: [
          // Bug fix (F-28 continuation, Sarim's 1.9.5 retest: "the
          // Dependent side has no way in"), now with the same badged
          // Stack GuardianHomeScreen's bell uses (N-21, Sarim's 28 Nov
          // retest: "the bell has no number badge"). Unlike the
          // Guardian's badge, this one is NOT `unacknowledged_critical`
          // (a Guardian-only acknowledge concept this screen's notices
          // deliberately don't use — see dependent_notices_screen.dart's
          // own doc comment for why `AlertsScreen` itself isn't reused
          // here) — it's `_unseenNotices`, a plain client-side "new since
          // I last opened this" count (see `_loadUnseenNotices`'s doc
          // comment).
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                tooltip: l10n.dependentNoticesScreenTitle,
                onPressed: () {
                  context.push('/dependent/notices').then((_) => _loadUnseenNotices());
                },
              ),
              if (_unseenNotices > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    decoration: const BoxDecoration(color: HumsafarColors.danger, shape: BoxShape.circle),
                    child: Text(
                      '$_unseenNotices',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
          const LanguageSwitchButton(),
          const AccessibilityToggleButton(),
          // Bug fix (F-32, Sarim's 22 Nov security review): see
          // guardian_home_screen.dart's matching comment — this dev-only
          // shortcut must not reach a release build.
          if (kDebugMode)
            IconButton(
              icon: const Icon(Icons.swap_horiz),
              tooltip: l10n.switchModeTooltip,
              onPressed: () => context.go('/role-select'),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshAll,
        child: ListView(
          // Bug fix (2026-10-28, found live tonight): plain EdgeInsets.all(16)
          // left the last "More" row (now Logout) sitting right behind a
          // 3-button-nav phone's on-screen system bar - still tappable, but
          // visually covered. Padding the bottom by the real system inset
          // (MediaQuery's viewPadding, same signal SafeArea itself reads)
          // keeps the last row clear on every nav style - gesture nav has
          // viewPadding.bottom near 0, so this is a no-op there.
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewPadding.bottom),
          children: [
            LocationStatusBanner(status: _permissionStatus, onRetry: _startLocationSharing, onOpenSettings: _openSettings),
            if (user != null) CameraViewingBanner(dependentId: user.userId),
            const SizedBox(height: 16),
            Text(l10n.dependentHomeGreeting(user?.fullName ?? ''), style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(
              '${weekdayName(now, languageCode)} · ${formatClockTime(now)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: HumsafarColors.muted),
            ),
            const SizedBox(height: 20),
            PanicButton(
              onTap: () => context.push('/dependent/panic'),
              label: l10n.panicButtonLabel,
              subtitle: l10n.panicButtonSubtitle,
            ),
            const SizedBox(height: 16),
            SafetyActionButton(
              // Bug fix (N-10, second half): re-load on return so a just-
              // answered check's "due now" doesn't keep showing stale.
              onTap: () => context.push('/dependent/wellness-check').then((_) => _loadUpcoming()),
              label: l10n.iAmOkButtonLabel,
              subtitle: _isLoadingSchedules
                  ? ''
                  // (N-10 fix) see _loadUpcoming's doc comment — a
                  // pending response takes priority over the
                  // schedule-computed future time, which by design can
                  // never itself say "due now".
                  : (_hasDuePendingWellnessCheck
                      ? l10n.wellnessCheckDueNowLabel
                      : (_nextWellnessCheck != null
                          ? l10n.nextWellnessCheckMessage(formatClockTime(_nextWellnessCheck!.at))
                          : l10n.noWellnessCheckScheduledMessage)),
            ),
            const SizedBox(height: 16),
            SafetyActionButton(
              onTap: () => (doseDue != null
                      ? context.push('/dependent/medication', extra: true)
                      : context.push('/dependent/medication'))
                  .then((_) => _loadUpcoming()),
              label: doseDue != null ? l10n.medicineStep1OfTwoLabel : l10n.myMedicineButtonLabel,
              // Bug fix (UI-17, Sarim's 1.9.5 design-vs-app pass): "the
              // Home button only says 'Step 1 of 2' ... the person can't
              // tell which medicine it is" — design 20 shows the drug
              // name, dose and time on it. `doseDue` already carries
              // `drug_name`/`dosage`/`scheduled_for` (medication_contract.md's
              // dose-list shape), this just displays them instead of a
              // blank subtitle.
              subtitle: doseDue != null
                  ? l10n.medicineDueNowSubtitle(
                      doseDue['drug_name'] as String? ?? '',
                      doseDue['dosage'] as String? ?? '',
                      formatClockTime(DateTime.tryParse(doseDue['scheduled_for'] as String? ?? '')?.toLocal() ?? now),
                    )
                  : (_isLoadingSchedules
                      ? ''
                      : (_nextMedication != null
                          ? l10n.nextMedicationMessage(_nextMedication!.item['drug_name'] as String, formatClockTime(_nextMedication!.at))
                          : l10n.noMedicationScheduledMessage)),
            ),
            const SizedBox(height: 16),
            SafetyActionButton(
              onTap: () => context.push('/messages'),
              label: l10n.messagesButtonLabel,
              subtitle: _unreadMessages > 0 ? l10n.unreadMessagesSubtitle(_unreadMessages) : '',
            ),
            if (_scheduleLoadError != null) ...[
              const SizedBox(height: 12),
              // Fixed 2026-10-25 — Design Handoff v1.0 fix #5: this was red,
              // but red is reserved for Panic/critical alerts only (section
              // 2.5). A load error here is a warning, not a Panic.
              Text(_scheduleLoadError!, style: const TextStyle(color: HumsafarColors.warning)),
            ],
            const SizedBox(height: 24),
            // Tasks 5.6/5.7/5.8/6.8 (2026-10-22): the first four real
            // destinations to graduate out of this "More" footer (same
            // move 4.6's Messages button already made) — a Dependent's
            // own records/vitals/band/directory, each opening the exact
            // same role-neutral screen a Guardian reaches via
            // DependentDetailScreen, just with `user.userId` as the
            // dependentId instead of a linked Dependent's.
            Text(l10n.moreSectionHeader, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            if (user != null) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.folder_shared_outlined),
                title: Text(l10n.medicalRecordsButton),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/records', extra: {'dependentId': user.userId, 'canManageAccess': false}),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.monitor_heart_outlined),
                title: Text(l10n.vitalsButton),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/vitals', extra: user.userId),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.watch_outlined),
                title: Text(l10n.wearableBandButton),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/wearable', extra: user.userId),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.local_hospital_outlined),
                title: Text(l10n.directoryButton),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/directory', extra: user.userId),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.qr_code),
                title: Text(l10n.myIdMenuLabel),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/dependent/share-id', extra: user.userId),
              ),
              // Task 6.10 — same "More" row pattern as My ID above.
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.videocam_outlined),
                title: Text(l10n.cameraModeMenuLabel),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/dependent/camera-mode', extra: user.userId),
              ),
              // Bug fix (NEW-5, Sarim's 14 Dec finding: "Dependent has no
              // Change password, About or Close my account"): About and
              // Close my account reuse the exact same generic screens/
              // routes the Guardian's account menu already uses — neither
              // screen has any Guardian-only assumption baked in
              // (`CloseMyAccountScreen` just posts `/account/close` for
              // whichever account is currently signed in, per
              // `account_contract.md` Task 6.7; `AboutScreen` is static).
              //
              // Change password (17 Dec, Talha's explicit decision):
              // `change_password_screen.dart`'s doc comment had recorded an
              // earlier design note — "the Dependent has no password screen
              // in My settings 32; a Guardian helps if the Dependent forgets
              // it" — as the reason this was left out alongside the other
              // two. Talha reviewed that note and explicitly chose to
              // reverse it rather than leave the gap, so this row is added
              // too; see that screen's own doc comment for the same update.
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.lock_outline),
                title: Text(l10n.changePasswordScreenTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/account/change-password'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.info_outline),
                title: Text(l10n.aboutScreenTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/account/about'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_remove_outlined, color: HumsafarColors.danger),
                title: Text(l10n.closeMyAccountButtonLabel, style: const TextStyle(color: HumsafarColors.danger)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/account/close'),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.logout),
                title: Text(l10n.logoutButton),
                trailing: const Icon(Icons.chevron_right),
                // SEC-06 (2 Dec, mockup 32b): this used to call _logout()
                // directly with no confirmation at all — now shows the
                // shared confirmation sheet first (same "Stay logged in"
                // default / "Log out" outline-button shape as the
                // Guardian's own 30f), see logout_confirmation_sheet.dart.
                onTap: () => showLogoutConfirmationSheet(context, isGuardian: false, onConfirmLogout: _logout),
              ),
            ],
          ],
        ),
      ),
      ),
      ),
    );
  }
}
