import 'package:shared_preferences/shared_preferences.dart';

/// Task 6.10 (Abdullah, 16 Dec): a spare phone signed in as the Dependent
/// to act as a camera cannot be told apart from the Dependent's own real
/// phone by the server — both are just "a phone signed in as this
/// Dependent," and a push goes to every signed-in phone, one token per
/// phone. Concretely named harm: if this phone also kept sending its own
/// location, it would overwrite Ammi's real location with the spare
/// phone's. This is a phone-local flag (`shared_preferences`, same
/// reasoning as every other phone-only preference in this app — see
/// `alerts_screen.dart`'s `_noticesClearedAtPrefsKey` for the pattern),
/// checked by whatever this phone would otherwise do that assumes it's
/// the Dependent's own everyday phone. Set true the moment this phone
/// successfully pairs as a camera (`CameraModeScreen._pair`/`_loadStatus`),
/// false the moment it unpairs (`CameraModeScreen._confirmAndUnpair`).
///
/// **Scope of this fix, named honestly:** only location sharing
/// (`DependentHomeScreen._startLocationSharing`) is gated by this flag so
/// far — the one concrete harm Abdullah actually described (Ammi's
/// location getting overwritten). Band sync, health reports, and the
/// full-screen remote-alarm/incoming-call screens are NOT yet gated by
/// this flag — real further work, not silently assumed done. Named here
/// rather than claimed finished.
const _cameraModeActivePrefsKey = 'humsafar_camera_mode_active';

Future<bool> isCameraModeActive() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_cameraModeActivePrefsKey) ?? false;
}

Future<void> setCameraModeActive(bool active) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_cameraModeActivePrefsKey, active);
}

/// Task 6.10 — "leaving camera mode requires a PIN (prevent accidental
/// exit)" (Abdullah, 16 Dec). This is an accident guard, not a security
/// boundary: the spare phone sits somewhere unattended running this
/// screen, and the PIN only exists so a stray tap/someone in the room
/// doesn't stop the camera without meaning to — same reasoning a phone's
/// own "swipe up twice to confirm" patterns use. Stored phone-local in
/// plain text accordingly (not `flutter_secure_storage`, which this app
/// reserves for actual credentials — see
/// `pending_dependent_registration_provider.dart`'s own doc comment on
/// that split). Set once, the first time this phone pairs as a camera;
/// cleared when it unpairs, so a later re-pair (possibly as a different
/// Dependent, or just someone else setting this phone up) starts fresh
/// rather than inheriting a PIN they never chose.
const _cameraModeExitPinPrefsKey = 'humsafar_camera_mode_exit_pin';

Future<String?> readCameraModeExitPin() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString(_cameraModeExitPinPrefsKey);
}

Future<void> setCameraModeExitPin(String pin) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_cameraModeExitPinPrefsKey, pin);
}

Future<void> clearCameraModeExitPin() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(_cameraModeExitPinPrefsKey);
}
