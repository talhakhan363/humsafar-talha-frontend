import 'package:flutter/material.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../core/theme/humsafar_colors.dart';

/// SEC-06 — mockups 30f "Log out confirmation" (Guardian) and 32b "Log
/// out confirmation, Dependent" (`docs/design/coverage/README.md`'s
/// "Change password and log out" section, 2 Dec). One shared sheet, since
/// the two mockups differ only in copy, not structure — per that README's
/// own rule table: **"Stay logged in" is the filled default button,
/// "Log out" is the outline button, so a Guardian or Dependent does not
/// switch off alarms by a wrong tap.**
///
/// This sheet only confirms and renders copy — it does not itself call
/// `AuthRepository.logout()`. The caller's [onConfirmLogout] does that and
/// is awaited here so the sheet can show a brief loading state and then
/// close itself; the caller is still the one responsible for navigating
/// to `/login` afterward (both Home screens already do this in their own
/// `_logout()`, unchanged by this sheet).
Future<void> showLogoutConfirmationSheet(
  BuildContext context, {
  required bool isGuardian,
  required Future<void> Function() onConfirmLogout,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => _LogoutConfirmationSheet(isGuardian: isGuardian, onConfirmLogout: onConfirmLogout),
  );
}

class _LogoutConfirmationSheet extends StatefulWidget {
  const _LogoutConfirmationSheet({required this.isGuardian, required this.onConfirmLogout});

  final bool isGuardian;
  final Future<void> Function() onConfirmLogout;

  @override
  State<_LogoutConfirmationSheet> createState() => _LogoutConfirmationSheetState();
}

class _LogoutConfirmationSheetState extends State<_LogoutConfirmationSheet> {
  bool _isLoggingOut = false;

  Future<void> _confirm() async {
    setState(() => _isLoggingOut = true);
    // Per logout_contract.md: "the app must always delete its stored
    // tokens after calling logout, even if the call fails" — the actual
    // AuthRepository.logout() implementation already guarantees this
    // (try/catch around the POST, clear() unconditionally after), so this
    // sheet doesn't need its own error handling here; it just awaits and
    // closes either way.
    await widget.onConfirmLogout();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(color: HumsafarColors.muted, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Text(
            widget.isGuardian ? l10n.logoutConfirmTitleGuardian : l10n.logoutConfirmTitleDependent,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(widget.isGuardian ? l10n.logoutConfirmBodyGuardian : l10n.logoutConfirmBodyDependent),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: HumsafarColors.warningTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, color: HumsafarColors.warning, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.isGuardian ? l10n.logoutConfirmWarningGuardian : l10n.logoutConfirmWarningDependent,
                    style: const TextStyle(color: HumsafarColors.warning, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoggingOut ? null : () => Navigator.of(context).pop(),
              child: Text(l10n.stayLoggedInButtonLabel),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _isLoggingOut ? null : _confirm,
              child: _isLoggingOut
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.logoutButton),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              l10n.logoutNoInternetNote,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: HumsafarColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}
