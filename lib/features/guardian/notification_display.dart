import 'package:flutter/material.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../core/theme/humsafar_colors.dart';

/// Task 3.14 — small, pure (no network, no BuildContext-dependent state)
/// helpers for turning one `GET /notifications` item (notification_contract.md)
/// into display strings/colors. Shared between GuardianHomeScreen's "Needs
/// attention" preview and AlertsScreen's full list so the two don't grow
/// two slightly-different copies of the same type→label mapping.
///
/// Covers the Guardian-facing alert `type`s (per notification_contract.md's
/// "Who is told" table): `panic`, `missed_dose`, `wellness_check`,
/// `geofence_breach`, `low_battery`, `device_offline`, `external_contact`,
/// `remote_alarm_ended` (N-18, standard priority — Alerts screen's Notices
/// tab only, never Open/Seen); and, since N-21 (Sarim's 28 Nov retest),
/// also the Dependent-facing standard/informational types
/// `dependent_notices_screen.dart` lists: `appointment_update`,
/// `appointment_reminder`, `booking_update`, `camera_view`, `missed_call`.
/// Anything else (`medication_due`, `message`, `incoming_call`, ... — types
/// that open their own dedicated screen straight from a push tap instead
/// of ever appearing as a card here) falls back to [l10n.alertTypeGeneric]
/// and a plain grey icon, not to the server's own `title`/`body` text.

/// Title for a notification card (F-10 fix, QA ICP-3 Results v1.1): every
/// `external_contact` notice used to show the same generic
/// [alertTypeLabel] ("Emergency contact alert") no matter the outcome —
/// the server's own `title` and `data.result` were both ignored, so a
/// Guardian could not tell whether the SMS went out, failed, or there
/// was no contact to send it to at all (Run 1 of ICP-3: "no SMS went out
/// and Ali could not tell"). `external_contact`'s `data.result`
/// (`sent` / `no_contact` / `failed`, per
/// notification_contract.md/emergency_contact_contract.md) now picks
/// one of three specific, already-localized titles instead of the raw
/// server text — matching how every other notification type here is
/// already localized from its own fields rather than by displaying the
/// server's English `title` string directly. Every other type falls
/// through to [alertTypeLabel] unchanged.
String notificationTitle(AppLocalizations l10n, Map<String, dynamic> notification) {
  final type = notification['type'] as String? ?? '';
  if (type == 'external_contact') {
    final result = (notification['data'] as Map<String, dynamic>?)?['result'] as String?;
    switch (result) {
      case 'sent':
        return l10n.externalContactSentTitle;
      case 'no_contact':
        return l10n.externalContactNoContactTitle;
      case 'failed':
        return l10n.externalContactFailedTitle;
    }
  }
  // Bug fix (N-22, Sarim's 10 Dec retest on debug-apk-1.9.8): this always
  // showed "Alarm stopped" ("Ammi stopped the alarm") even for an alarm
  // nobody stopped — it simply timed out, and the backend's own expiry
  // job (Abdullah, 10 Dec) now sends this same notice type for that case
  // too, just with a different reason. Same pattern as external_contact
  // above: read the distinguishing field from `data` instead of hardcoding
  // one title for every reason this type can arrive for. Falls back to
  // the existing "Alarm stopped" wording whenever `data.reason` is
  // anything other than 'expired' (missing entirely, or a real manual
  // stop) — unchanged from before this fix.
  if (type == 'remote_alarm_ended') {
    final reason = (notification['data'] as Map<String, dynamic>?)?['reason'] as String?;
    if (reason == 'expired') return l10n.alertTypeAlarmEnded;
  }
  return alertTypeLabel(l10n, type);
}

/// Localized label for a notification's `type`.
String alertTypeLabel(AppLocalizations l10n, String type) {
  switch (type) {
    case 'panic':
      return l10n.alertTypePanic;
    case 'missed_dose':
      return l10n.alertTypeMissedDose;
    case 'wellness_check':
      return l10n.alertTypeWellnessCheck;
    case 'geofence_breach':
      return l10n.alertTypeGeofenceBreach;
    case 'low_battery':
      return l10n.alertTypeLowBattery;
    case 'device_offline':
      return l10n.alertTypeDeviceOffline;
    case 'external_contact':
      return l10n.alertTypeExternalContact;
    // Bug fix (N-18, Sarim 30 Nov retest on debug-apk-1.9.6): Abdullah's
    // remote_alarm_ended notice (Ali gets this when Ammi stops a remote
    // alarm) fell through to the generic alertTypeGeneric label, i.e. a
    // plain "Alert" with no indication of what happened. Title is fixed
    // ("Alarm stopped") per N-18's contract, no per-outcome variants like
    // external_contact's, so one switch case is enough here.
    case 'remote_alarm_ended':
      return l10n.alertTypeAlarmStopped;
    // Bug fix (N-21, Sarim's 28 Nov retest on 1.9.6: "every entry reads
    // 'Alert' with a time... no title or text says what happened"). These
    // five were dependent_notices_screen.dart's own named, deliberate
    // scope cut (see that file's doc comment) — the only types that
    // screen ever lists, and every one of them fell through to the
    // generic default below, exactly matching Sarim's screenshots (shots
    // 24, 28, 29). Giving them real labels here is the whole fix; nothing
    // in dependent_notices_screen.dart itself needed to change, since it
    // already calls notificationTitle/alertVisualsFor for every card.
    case 'appointment_update':
      return l10n.alertTypeAppointmentUpdate;
    case 'appointment_reminder':
      return l10n.alertTypeAppointmentReminder;
    case 'booking_update':
      return l10n.alertTypeBookingUpdate;
    case 'camera_view':
      return l10n.alertTypeCameraView;
    case 'missed_call':
      return l10n.alertTypeMissedCall;
    // Bug fix (N-21 continued): the Dependent's own alarm history (see
    // dependent_notices_screen.dart's fetchDependentNotices) — distinct
    // from remote_alarm_ended above, which is the Guardian-facing "the
    // alarm you started has now stopped" notice (N-18). These two are the
    // Dependent's own "an alarm rang for you" / "it was turned off".
    case 'remote_alarm':
      return l10n.alertTypeRemoteAlarm;
    case 'remote_alarm_stop':
      return l10n.alertTypeAlarmStopped;
    default:
      return l10n.alertTypeGeneric;
  }
}

/// Icon + accent color for a notification's `type`, matching mockup 08's
/// red (panic) / amber (everything else critical) left-edge coloring.
({IconData icon, Color color}) alertVisualsFor(String type) {
  switch (type) {
    case 'panic':
      // Fix #2 (Design Handoff v1.0, section 3): tokenized, kept red on
      // purpose — this is literally the Panic alert type, matching the
      // handoff's "red for Panic and critical alerts" rule. Every other
      // type below moved to the warning token (amber), per this
      // function's own doc comment on mockup 08's convention.
      return (icon: Icons.warning_rounded, color: HumsafarColors.danger);
    case 'missed_dose':
      return (icon: Icons.medication_outlined, color: HumsafarColors.warning);
    case 'wellness_check':
      return (icon: Icons.favorite_border, color: HumsafarColors.warning);
    case 'geofence_breach':
      return (icon: Icons.location_off_outlined, color: HumsafarColors.warning);
    case 'low_battery':
      return (icon: Icons.battery_alert_outlined, color: HumsafarColors.warning);
    case 'device_offline':
      return (icon: Icons.phonelink_erase_outlined, color: HumsafarColors.warning);
    case 'external_contact':
      return (icon: Icons.sms_outlined, color: HumsafarColors.warning);
    // Bug fix (N-18): an all-clear ("the alarm you started has now been
    // stopped"), not a warning — success green, matching the handoff's
    // "Verified / inside safe zone / dose taken" use of this token.
    case 'remote_alarm_ended':
      return (icon: Icons.alarm_off, color: HumsafarColors.success);
    // Bug fix (N-21): same five types as alertTypeLabel's new cases above
    // — purely informational for a Dependent (not a warning/critical
    // state the way missed_dose/geofence are), so these use the primary
    // brand color rather than the warning token; missed_call keeps
    // warning since it's the one type here that could actually need
    // following up on.
    case 'appointment_update':
      return (icon: Icons.event_outlined, color: HumsafarColors.primary);
    case 'appointment_reminder':
      return (icon: Icons.event_available_outlined, color: HumsafarColors.primary);
    case 'booking_update':
      return (icon: Icons.assignment_turned_in_outlined, color: HumsafarColors.primary);
    case 'camera_view':
      return (icon: Icons.videocam_outlined, color: HumsafarColors.primary);
    case 'missed_call':
      return (icon: Icons.call_missed_outlined, color: HumsafarColors.warning);
    // Bug fix (N-21 continued): matches remote_alarm_ended's own tone
    // convention — a live alarm is the one genuinely urgent event this
    // screen ever shows (danger, same as panic), the all-clear afterwards
    // is success green, same as remote_alarm_ended already is above.
    case 'remote_alarm':
      return (icon: Icons.alarm_on, color: HumsafarColors.danger);
    case 'remote_alarm_stop':
      return (icon: Icons.alarm_off, color: HumsafarColors.success);
    default:
      return (icon: Icons.notifications_outlined, color: HumsafarColors.muted);
  }
}

/// "Level 1 · Primary" / "Level 2 · Secondary" / "Level 3 · SMS sent"
/// (mockup 08), straight from the notification's own `data.tier` — no
/// extra `GET /dependents/{id}/escalations` call needed, since
/// escalation_contract.md's three tier values (`primary`, `secondary`,
/// `external_contact`) are exactly notification_contract.md's own
/// `data.tier` values for an alert that has climbed the chain. Null
/// (panic's own `data` has no `tier`, nor do geofence/battery/offline,
/// which don't climb the chain at all) means "don't show a badge".
String? tierBadgeLabel(AppLocalizations l10n, String? tier) {
  switch (tier) {
    case 'primary':
      return l10n.tierLevel1PrimaryLabel;
    case 'secondary':
      return l10n.tierLevel2SecondaryLabel;
    case 'external_contact':
      return l10n.tierLevel3SmsLabel;
    default:
      return null;
  }
}
