import 'package:flutter/material.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../core/theme/humsafar_colors.dart';

/// Task 3.14 — small, pure (no network, no BuildContext-dependent state)
/// helpers for turning one `GET /notifications` item (notification_contract.md)
/// into display strings/colors. Shared between GuardianHomeScreen's "Needs
/// attention" preview and AlertsScreen's full list so the two don't grow
/// two slightly-different copies of the same type→label mapping.
///
/// Only the alert `type`s a Guardian can receive are mapped here (per
/// notification_contract.md's "Who is told" table): `panic`,
/// `missed_dose`, `wellness_check`, `geofence_breach`, `low_battery`,
/// `device_offline`, `external_contact`, `remote_alarm_ended` (N-18,
/// standard priority — Alerts screen's Notices tab only, never Open/Seen).
/// Anything else falls back to [l10n.alertTypeGeneric] and a plain grey
/// icon, not to the server's own `title`/`body` text — this screen never
/// receives the Dependent-facing or Phase-4/5 types (`medication_due`,
/// `message`, `incoming_call`, ...), so a fallback is enough, not a gap.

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
