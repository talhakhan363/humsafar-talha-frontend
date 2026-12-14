import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/screens/role_select_screen.dart';
import '../../features/onboarding/screens/welcome_screen.dart';
import '../../providers/app_mode_provider.dart';
import '../../features/guardian/screens/guardian_home_screen.dart';
import '../../features/guardian/screens/link_dependent_screen.dart';
import '../../features/guardian/screens/dependent_detail_screen.dart';
import '../../features/guardian/screens/invite_secondary_screen.dart';
import '../../features/guardian/screens/permissions_dashboard_screen.dart';
import '../../features/guardian/screens/my_access_screen.dart';
import '../../features/guardian/screens/live_map_screen.dart';
import '../../features/guardian/screens/care_schedules_screen.dart';
import '../../features/guardian/screens/alerts_screen.dart';
import '../../features/guardian/screens/missed_dose_screen.dart';
import '../../features/guardian/screens/emergency_settings_screen.dart';
import '../../features/records/screens/medical_vault_screen.dart';
import '../../features/records/screens/add_record_screen.dart';
import '../../features/records/screens/appointments_screen.dart';
import '../../features/records/screens/record_access_screen.dart';
import '../../features/records/screens/doctor_links_screen.dart';
import '../../features/vitals/screens/vitals_screen.dart';
import '../../features/vitals/screens/add_vital_reading_screen.dart';
import '../../features/wearable/screens/my_band_screen.dart';
import '../../features/wearable/screens/connect_band_screen.dart';
import '../../features/wearable/screens/live_band_screen.dart';
import '../../features/directory/screens/directory_screen.dart';
import '../../features/directory/screens/request_visit_screen.dart';
import '../../features/directory/screens/activity_log_screen.dart';
import '../../features/messaging/screens/messages_screen.dart';
import '../../features/messaging/screens/chat_screen.dart';
import '../../features/dependent/screens/dependent_home_screen.dart';
import '../../features/dependent/screens/dependent_notices_screen.dart';
import '../../features/dependent/screens/panic_screen.dart';
import '../../features/dependent/screens/wellness_check_screen.dart';
import '../../features/dependent/screens/medication_confirm_screen.dart';
import '../../features/dependent/screens/alarm_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/change_password_screen.dart';
import '../../features/guardian/screens/audit_log_screen.dart';
import '../../features/guardian/screens/close_my_account_screen.dart';
import '../../features/guardian/screens/close_dependent_screen.dart';
import '../../features/guardian/screens/about_screen.dart';
import '../../features/auth/screens/accept_invite_screen.dart';
import '../../features/legal/screens/privacy_policy_screen.dart';
import '../../features/legal/screens/terms_screen.dart';
import '../../features/kyc/screens/guardian_verification_screen.dart';
import '../../features/kyc/screens/dependent_kyc_screen.dart';
import '../../features/dependent/screens/share_id_screen.dart';
import '../../features/camera/screens/camera_screen.dart';
import '../../features/camera/screens/camera_clips_screen.dart';
import '../../features/camera/screens/camera_mode_screen.dart';
import '../../features/analytics/screens/analytics_screen.dart';
import '../../features/calls/screens/outgoing_call_screen.dart';
import '../../features/calls/screens/incoming_call_screen.dart';
import '../../features/calls/screens/call_screen.dart';
import '../guardian/dependent_summary.dart';
import '../platform/secure_screen.dart' show secureScreenRouteObserver;

// Task 1.8 — Navigation shell. Task 1.11 — added auth/KYC routes. Task 2.5
// Step E — added the linkage/permissions routes below. These all use
// `extra` rather than path params to pass data forward (a dependent
// summary or a dependent id) - consistent with how the rest of this
// router already works, and this app doesn't do real deep-linking yet so
// static paths are enough; no need for :id segments.
//
// Fix (post-1.11): switched every route from `builder:` to `pageBuilder:`
// with `NoTransitionPage`. Reason: the default page-transition animation
// keeps the outgoing AND incoming screen mounted at once for its
// duration. Toggling the accessibility theme rebuilds the whole app
// (theme: lives on MaterialApp.router, the root), and if that rebuild
// landed while two screens' Material widgets were both alive mid-
// transition, it triggered a "GlobalKey used multiple times" crash in
// Flutter's internal ink-rendering code. Removing the transition removes
// the overlap window entirely.
//
// Task 3.13 (2026-10-21): `/dependent/medication` now opens the real
// MedicationConfirmScreen instead of ComingSoonScreen — the last of the
// three Task 3.10 placeholders is gone, so ComingSoonScreen itself (and
// its test) was deleted as dead code rather than left unused. `extra`
// here is a plain `bool?` ("did Home already establish a dose is due
// right now and skip straight to step 2?") - see
// dependent_home_screen.dart's doc comment and
// medication_confirm_screen.dart's `skipPrompt`.
//
// Task 3.15 (2026-10-21): added the two Guardian-side schedule
// configuration routes, following the same `extra: DependentSummary`
// pattern as `/guardian/live-map` (both need `dependentId` plus
// `isPrimary` for permission gating, not just the raw id string the
// permissions/my-access routes take).
//
// Task 3.14 (2026-10-21): added `rootNavigatorKey`, used by
// PushService's notification-tap handler (lib/core/push/push_service.dart
// + main.dart) to navigate from outside the widget tree — a push can be
// tapped from a background or cold-started app, where there's no
// existing BuildContext to call GoRouter.of(context) from. Also added:
// `/guardian/alerts` (mockup 08, the cross-Dependent notification inbox —
// deliberately NOT scoped to one DependentSummary like the routes above
// it, since `GET /notifications` itself is cross-Dependent, one list per
// Guardian covering every linked Dependent); `/guardian/missed-dose`
// (mockup 08b, reached by tapping a missed_dose row in Alerts, `extra` is
// a `{confirmationId, dependentId}` map taken straight from that
// notification's own `data`, not re-fetched); `/guardian/emergency-
// settings` (mockup 14, same `extra: DependentSummary` pattern as the
// 3.15 schedule screens, reached from DependentDetailScreen); and
// `/dependent/alarm` (mockup 24, self-resolving like panic/wellness-
// check/medication, reached only via a remote_alarm push tap for now —
// see alarm_screen.dart's doc comment for the named scope cut on waking
// a locked screen).
//
// Task 4.6/4.8 (2026-10-22): added `/messages` (the cross-peer inbox,
// mockups 17/25 — deliberately NOT scoped to one DependentSummary, same
// reasoning as `/guardian/alerts`: `GET /messages/conversations` is
// already cross-peer, one list regardless of role) and `/messages/chat`
// (mockups 17b/25b, `extra` is a `{peerId, peerName}` map — one screen
// for both roles, see chat_screen.dart's doc comment for why). Both
// paths are role-neutral (no `/guardian/`/`/dependent/` prefix) because
// the same `MessagesScreen`/`ChatScreen` widgets serve either role by
// reading `currentUserProvider` themselves — there's nothing left for
// the route itself to disambiguate.
final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    // SEC-15 proper fix (Talha, 5 Dec): VisibilityAwareSecureScreenMixin
    // (secure_screen.dart) needs this observer registered to actually get
    // didPush/didPopNext/didPushNext/didPop callbacks — without it, that
    // mixin's SecureScreen.enable()/disable() calls never fire at all.
    // See secure_screen.dart's own doc comments for the Home/Chat
    // "FLAG_SECURE stuck on forever" incident this exists to fix.
    observers: [secureScreenRouteObserver],
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const SplashScreen()),
      ),
      // Bug fix (Sarim's 22 Nov Welcome-screen handoff, UI-01/F-07): the
      // dev-only /role-select screen is still registered (kept reachable
      // for quick manual testing, by typing the route directly) but is
      // no longer where splash_screen.dart sends a signed-out user —
      // that's /welcome now.
      GoRoute(
        path: '/role-select',
        name: 'role-select',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const RoleSelectScreen()),
      ),
      GoRoute(
        path: '/welcome',
        name: 'welcome',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const WelcomeScreen()),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        // welcome_screen.dart pushes here with `extra: AppMode.guardian`
        // or `AppMode.dependent` so the role toggle on this screen is
        // already set to whatever card the person tapped; every other
        // caller (the dev "Preview" link) passes no extra and keeps the
        // screen's own default.
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: RegisterScreen(initialRole: state.extra as AppMode?)),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        // Design 02b (2 Dec, `change_password_contract.md`/`logout_
        // contract.md`'s shared "signed out elsewhere" screen): `extra`
        // is a plain `bool?`, true only when this navigation came from
        // `providers.dart`'s `onSessionRevoked` (a 401 TOKEN_REVOKED —
        // another phone logged out, or the password changed). A normal
        // Cancel-from-register or logout-button navigation here passes no
        // extra at all, so the banner only shows for the case 02b
        // actually documents.
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: LoginScreen(showSignedOutNotice: state.extra as bool? ?? false)),
      ),
      GoRoute(
        path: '/account/change-password',
        name: 'change-password',
        // SEC-07, mockups 30d/30e — Guardian only; see change_password_
        // screen.dart's own doc comment for why the gate lives at the
        // entry point (guardian_home_screen.dart's account menu) and not
        // here.
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const ChangePasswordScreen()),
      ),
      // New routes (2026-12-05) for mockup 30's Audit log / Close my
      // account / Close Dependent / About rows — `account_contract.md`
      // (Task 6.7) and `audit_contract.md` (Task 6.6) are both already
      // built server-side; only the frontend screens were missing. See
      // each screen's own doc comment for the contract it calls.
      GoRoute(
        path: '/guardian/audit-log',
        name: 'audit-log',
        pageBuilder: (context, state) {
          final summary = state.extra as DependentSummary;
          return NoTransitionPage(
            key: state.pageKey,
            child: AuditLogScreen(dependentId: summary.dependentId, dependentLabel: summary.displayName),
          );
        },
      ),
      GoRoute(
        path: '/account/close',
        name: 'close-my-account',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const CloseMyAccountScreen()),
      ),
      GoRoute(
        path: '/guardian/close-dependent',
        name: 'close-dependent',
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: CloseDependentScreen(summary: state.extra as DependentSummary),
        ),
      ),
      GoRoute(
        path: '/account/about',
        name: 'about',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const AboutScreen()),
      ),
      // Sarim's 23 Nov Privacy/Terms spec (docs/design/1.12_identity_access/
      // README.md's "Consent line, Privacy Policy and Terms" section):
      // mockups 03b/03c, opened from the new consent line under Create
      // account's button (register_screen.dart). No `extra`, no auth
      // required to view — these are plain static text screens, reachable
      // the same way regardless of sign-in state.
      GoRoute(
        path: '/legal/privacy',
        name: 'legal-privacy',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const PrivacyPolicyScreen()),
      ),
      GoRoute(
        path: '/legal/terms',
        name: 'legal-terms',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const TermsScreen()),
      ),
      GoRoute(
        path: '/invitations/accept',
        name: 'accept-invite',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const AcceptInviteScreen()),
      ),
      GoRoute(
        path: '/kyc/guardian',
        name: 'kyc-guardian',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: const GuardianVerificationScreen()),
      ),
      GoRoute(
        path: '/kyc/dependent',
        name: 'kyc-dependent',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const DependentKycScreen()),
      ),
      GoRoute(
        path: '/guardian',
        name: 'guardian-home',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const GuardianHomeScreen()),
      ),
      GoRoute(
        path: '/guardian/link-dependent',
        name: 'link-dependent',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const LinkDependentScreen()),
      ),
      GoRoute(
        path: '/guardian/dependent-detail',
        name: 'dependent-detail',
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: DependentDetailScreen(summary: state.extra as DependentSummary),
        ),
      ),
      GoRoute(
        path: '/guardian/invite-secondary',
        name: 'invite-secondary',
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: InviteSecondaryScreen(dependentId: state.extra as String),
        ),
      ),
      GoRoute(
        path: '/guardian/permissions',
        name: 'permissions-dashboard',
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: PermissionsDashboardScreen(dependentId: state.extra as String),
        ),
      ),
      GoRoute(
        path: '/guardian/my-access',
        name: 'my-access',
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: MyAccessScreen(dependentId: state.extra as String),
        ),
      ),
      GoRoute(
        path: '/guardian/live-map',
        name: 'live-map',
        pageBuilder: (context, state) {
          final summary = state.extra as DependentSummary;
          return NoTransitionPage(
            key: state.pageKey,
            child: LiveMapScreen(dependentId: summary.dependentId, dependentLabel: summary.email),
          );
        },
      ),
      GoRoute(
        // Bug fix (UI-21): was two separate routes/screens
        // (medication-schedule, wellness-schedule), merged into one
        // tabbed screen — see care_schedules_screen.dart's doc comment.
        path: '/guardian/care-schedules',
        name: 'care-schedules',
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: CareSchedulesScreen(summary: state.extra as DependentSummary),
        ),
      ),
      GoRoute(
        path: '/guardian/alerts',
        name: 'guardian-alerts',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const AlertsScreen()),
      ),
      GoRoute(
        path: '/guardian/missed-dose',
        name: 'missed-dose',
        pageBuilder: (context, state) {
          final args = state.extra as Map<String, String>;
          return NoTransitionPage(
            key: state.pageKey,
            child: MissedDoseScreen(
              confirmationId: args['confirmationId']!,
              dependentId: args['dependentId']!,
              notificationId: args['notificationId'],
            ),
          );
        },
      ),
      GoRoute(
        path: '/guardian/emergency-settings',
        name: 'emergency-settings',
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: EmergencySettingsScreen(summary: state.extra as DependentSummary),
        ),
      ),
      // Task 7.3 — same `DependentSummary` extra as `/guardian/live-map`
      // (both need dependentId + email for the AppBar title).
      GoRoute(
        path: '/guardian/analytics',
        name: 'analytics',
        pageBuilder: (context, state) {
          final summary = state.extra as DependentSummary;
          return NoTransitionPage(
            key: state.pageKey,
            child: AnalyticsScreen(dependentId: summary.dependentId, dependentLabel: summary.email),
          );
        },
      ),
      // Tasks 5.6/5.7/5.8/6.8 (2026-10-22): records/appointments/vitals/
      // wearable/directory routes are role-neutral (no `/guardian/` or
      // `/dependent/` prefix), same reasoning as `/messages` above — each
      // screen takes a plain `dependentId`, not a `DependentSummary`, so
      // either a Guardian (reached via DependentDetailScreen, passing that
      // Dependent's id) or the Dependent themselves (reached via Home,
      // passing their own id) can open the identical screen; the backend
      // contracts already gate who may read/write per-id, same
      // "attempt it, map the denial" pattern as every screen above.
      GoRoute(
        path: '/records',
        name: 'medical-vault',
        pageBuilder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          return NoTransitionPage(
            key: state.pageKey,
            child: MedicalVaultScreen(
              dependentId: args['dependentId'] as String,
              canManageAccess: args['canManageAccess'] as bool? ?? false,
            ),
          );
        },
      ),
      GoRoute(
        path: '/records/add',
        name: 'add-record',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: AddRecordScreen(dependentId: state.extra as String)),
      ),
      GoRoute(
        path: '/records/edit',
        name: 'edit-record',
        pageBuilder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          return NoTransitionPage(
            key: state.pageKey,
            child: AddRecordScreen(
              dependentId: args['dependentId'] as String,
              existing: args['record'] as Map<String, dynamic>,
            ),
          );
        },
      ),
      GoRoute(
        path: '/records/doctor-links',
        name: 'doctor-links',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: DoctorLinksScreen(dependentId: state.extra as String)),
      ),
      GoRoute(
        path: '/records/access',
        name: 'record-access',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: RecordAccessScreen(dependentId: state.extra as String)),
      ),
      GoRoute(
        path: '/appointments',
        name: 'appointments',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: AppointmentsScreen(dependentId: state.extra as String)),
      ),
      GoRoute(
        path: '/vitals',
        name: 'vitals',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: VitalsScreen(dependentId: state.extra as String)),
      ),
      GoRoute(
        path: '/vitals/add',
        name: 'add-vital-reading',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: AddVitalReadingScreen(dependentId: state.extra as String)),
      ),
      GoRoute(
        path: '/wearable',
        name: 'my-band',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: MyBandScreen(dependentId: state.extra as String)),
      ),
      GoRoute(
        path: '/wearable/connect',
        name: 'connect-band',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: ConnectBandScreen(dependentId: state.extra as String)),
      ),
      // Task 5.5 (Abdullah's 25 Nov spec) — the live BLE session with the
      // real band, separate from '/wearable/connect' above (one-time
      // server registration only). See live_band_screen.dart's own doc
      // comment for the split.
      GoRoute(
        path: '/wearable/live',
        name: 'live-band',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: LiveBandScreen(dependentId: state.extra as String)),
      ),
      GoRoute(
        path: '/directory',
        name: 'directory',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: DirectoryScreen(dependentId: state.extra as String)),
      ),
      GoRoute(
        path: '/directory/request-visit',
        name: 'request-visit',
        pageBuilder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          return NoTransitionPage(
            key: state.pageKey,
            child: RequestVisitScreen(
              dependentId: args['dependentId'] as String,
              provider: args['provider'] as Map<String, dynamic>,
            ),
          );
        },
      ),
      GoRoute(
        path: '/directory/activity',
        name: 'activity-log',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: ActivityLogScreen(dependentId: state.extra as String)),
      ),
      GoRoute(
        path: '/messages',
        name: 'messages',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const MessagesScreen()),
      ),
      GoRoute(
        path: '/messages/chat',
        name: 'messages-chat',
        pageBuilder: (context, state) {
          final args = state.extra as Map<String, String>;
          return NoTransitionPage(
            key: state.pageKey,
            child: ChatScreen(peerId: args['peerId']!, peerName: args['peerName']!),
          );
        },
      ),
      // Task 4.7 — mockups 17d-17f (Guardian/caller side), 25d
      // (Dependent/callee side). Three routes for the three phases: this
      // app's own "Calling..."/"Incoming call" screens (see
      // outgoing_call_screen.dart's doc comment for the named field-name
      // caveat and why ZegoCloud's own Call Invitation UI isn't used),
      // then `/calls/active` once both sides have a real join token.
      // Role-neutral paths, like `/messages`/`/messages/chat` — either
      // role can be the caller or the callee.
      GoRoute(
        path: '/calls/outgoing',
        name: 'calls-outgoing',
        pageBuilder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          return NoTransitionPage(
            key: state.pageKey,
            child: OutgoingCallScreen(
              calleeId: args['calleeId'] as String,
              calleeName: args['calleeName'] as String,
              isVideo: args['isVideo'] as bool,
            ),
          );
        },
      ),
      GoRoute(
        path: '/calls/incoming',
        name: 'calls-incoming',
        pageBuilder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          return NoTransitionPage(
            key: state.pageKey,
            // Bug fix (F-29/F-24, Sarim's 1.9.5 retest): no more
            // `callerName` extra — see incoming_call_screen.dart's doc
            // comment, the real name now comes from this screen's own
            // `GET /calls/{id}` call.
            child: IncomingCallScreen(
              callId: args['callId'] as String,
              isVideo: args['isVideo'] as bool,
            ),
          );
        },
      ),
      GoRoute(
        path: '/calls/active',
        name: 'calls-active',
        pageBuilder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          return NoTransitionPage(
            key: state.pageKey,
            child: CallScreen(
              callId: args['callId'] as String,
              roomId: args['roomId'] as String,
              appId: args['appId'] as int,
              token: args['token'] as String,
              userId: args['userId'] as String,
              userName: args['userName'] as String,
              isVideo: args['isVideo'] as bool,
              // Bug fix (UI-20): only OutgoingCallScreen passes these —
              // IncomingCallScreen doesn't, and CallScreen's own
              // constructor defaults (mic on, not on speaker) cover that
              // case the same way it always behaved.
              turnOnMicrophoneWhenJoining: args['turnOnMicrophoneWhenJoining'] as bool? ?? true,
              useSpeakerWhenJoining: args['useSpeakerWhenJoining'] as bool? ?? false,
            ),
          );
        },
      ),
      GoRoute(
        path: '/dependent',
        name: 'dependent-home',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const DependentHomeScreen()),
      ),
      // Bug fix (F-28 continuation, Sarim's 1.9.5 retest) — see
      // dependent_notices_screen.dart's own doc comment for why this is a
      // new, purpose-built screen rather than reusing `/guardian/alerts`.
      GoRoute(
        path: '/dependent/notices',
        name: 'dependent-notices',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const DependentNoticesScreen()),
      ),
      GoRoute(
        path: '/dependent/panic',
        name: 'dependent-panic',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const PanicScreen()),
      ),
      GoRoute(
        path: '/dependent/wellness-check',
        name: 'dependent-wellness-check',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const WellnessCheckScreen()),
      ),
      GoRoute(
        path: '/dependent/medication',
        name: 'dependent-medication',
        pageBuilder: (context, state) => NoTransitionPage(
          key: state.pageKey,
          child: MedicationConfirmScreen(skipPrompt: state.extra as bool? ?? false),
        ),
      ),
      GoRoute(
        path: '/dependent/alarm',
        name: 'dependent-alarm',
        pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: const AlarmScreen()),
      ),
      // Screen 05 fix — reachable from both the KYC outcome view
      // (unauthenticated, `extra` is the just-registered id) and
      // Home's "More" footer (authenticated, `extra` is the Dependent's
      // own id). Plain `dependentId` extra, no API calls of its own —
      // see ShareIdScreen's doc comment for why that makes both entry
      // points safe.
      GoRoute(
        path: '/dependent/share-id',
        name: 'share-id',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: ShareIdScreen(dependentId: state.extra as String)),
      ),
      // Task 6.10 — reached from the Dependent home screen's "More"
      // list, same plain `dependentId` extra pattern as `/dependent/
      // share-id` just above (this screen makes its own `/camera` calls
      // with that id; nothing sensitive travels through the route extra).
      GoRoute(
        path: '/dependent/camera-mode',
        name: 'camera-mode',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: CameraModeScreen(dependentId: state.extra as String)),
      ),
      // Task 6.9 — same `DependentSummary` extra as `/guardian/live-map`
      // (both need dependentId + email for the AppBar title).
      GoRoute(
        path: '/guardian/camera',
        name: 'camera',
        pageBuilder: (context, state) {
          final summary = state.extra as DependentSummary;
          return NoTransitionPage(
            key: state.pageKey,
            child: CameraScreen(dependentId: summary.dependentId, dependentLabel: summary.email),
          );
        },
      ),
      GoRoute(
        path: '/guardian/camera/clips',
        name: 'camera-clips',
        pageBuilder: (context, state) =>
            NoTransitionPage(key: state.pageKey, child: CameraClipsScreen(dependentId: state.extra as String)),
      ),
    ],
  );
});
