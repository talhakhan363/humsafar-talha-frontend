import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';

/// SEC-07 — mockups 30d "Change password" and 30e "Change password:
/// states" (Sarim, 2 Dec, `docs/design/coverage/README.md`'s "Change
/// password and log out" section). Grounded in
/// `change_password_contract.md`: `POST /auth/change-password` with
/// `{current_password, new_password}`.
///
/// **Guardian only, by the contract's own design note** ("the Dependent
/// has no password screen in My settings 32; a Guardian helps if the
/// Dependent forgets it"). This screen itself doesn't re-check the role —
/// its only entry point is the "Change password" item on
/// `guardian_home_screen.dart`'s account menu, which is itself Guardian-
/// only by construction (there's no Dependent-side route to this screen
/// at all). If a Dependent-side entry point is ever added, the gate
/// belongs there, not here.
///
/// UI-28 (Sarim's 11 Dec Design-vs-App report, debug-apk-1.9.8): added the
/// password-visibility (eye icon) toggle to all three fields here, and to
/// login_screen.dart/register_screen.dart. This supersedes the screen's
/// earlier named scope cut (no toggle, to match the rest of the app, which
/// also had none) — Sarim's report asked for it explicitly, and all auth
/// screens now have it together, so the convention argument no longer
/// applies.
///
/// State handling (30e, exact per the contract's own table):
/// - `200`: replace the stored access/refresh tokens with the new pair in
///   the response body (done inside `AuthRepository.changePassword` —
///   see its own doc comment for why: skipping this would make this very
///   phone's next call 401 TOKEN_REVOKED a moment later, which is NOT
///   what SEC-06 intends for the phone that made the change). Show the
///   success snackbar and pop back to whatever opened this screen.
/// - `403 WRONG_PASSWORD`: message under the Current password field.
///   **Never treated as a sign-out trigger** — this is deliberately 403,
///   not 401, specifically so `api_client.dart`'s session-revoked
///   interceptor never fires for a plain typo.
/// - `422 PASSWORD_UNCHANGED`: message under the New password field.
/// - `422 VALIDATION_ERROR`: the server's own `details.fields[0].message`
///   replaces the three static rule lines under New password, per the
///   contract's own instruction ("replaces them").
/// - `429 TOO_MANY_REQUESTS`: a banner with a live countdown from
///   `details.retry_after_s`; the submit button stays disabled until it
///   reaches zero.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isSubmitting = false;
  String? _currentFieldError;
  String? _newFieldError;
  int _lockedOutSeconds = 0;
  Timer? _lockoutTimer;

  // UI-28: show/hide eye icon for all three password fields.
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    _lockoutTimer?.cancel();
    super.dispose();
  }

  void _startLockoutCountdown(int seconds) {
    _lockoutTimer?.cancel();
    setState(() => _lockedOutSeconds = seconds);
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_lockedOutSeconds <= 1) {
        timer.cancel();
        setState(() => _lockedOutSeconds = 0);
      } else {
        setState(() => _lockedOutSeconds -= 1);
      }
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _currentFieldError = null;
      _newFieldError = null;
    });
    if (!_formKey.currentState!.validate()) return;
    if (_newController.text != _confirmController.text) {
      setState(() => _newFieldError = l10n.passwordsDoNotMatchError);
      return;
    }
    setState(() => _isSubmitting = true);
    try {
      await ref.read(authRepositoryProvider).changePassword(
            currentPassword: _currentController.text,
            newPassword: _newController.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.changePasswordSuccessSnackbar)));
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      switch ((e.statusCode, e.code)) {
        case (403, 'WRONG_PASSWORD'):
          setState(() => _currentFieldError = l10n.wrongCurrentPasswordError);
        case (422, 'PASSWORD_UNCHANGED'):
          setState(() => _newFieldError = l10n.passwordUnchangedError);
        case (422, 'VALIDATION_ERROR'):
          final fields = e.details?['fields'] as List<dynamic>?;
          final first = (fields != null && fields.isNotEmpty) ? fields.first as Map<String, dynamic>? : null;
          setState(() => _newFieldError = (first?['message'] as String?) ?? e.message);
        case (429, 'TOO_MANY_REQUESTS'):
          final retryAfterS = (e.details?['retry_after_s'] as num?)?.toInt() ?? 300;
          _startLockoutCountdown(retryAfterS);
        default:
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLockedOut = _lockedOutSeconds > 0;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.changePasswordScreenTitle),
        actions: const [LanguageSwitchButton(), AccessibilityToggleButton()],
      ),
      body: SafeArea(
        bottom: true,
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 16, 24, 24 + MediaQuery.of(context).viewPadding.bottom),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: HumsafarColors.primaryTint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline, color: HumsafarColors.primaryDark),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.otherPhonesSignedOutNote,
                              style: const TextStyle(color: HumsafarColors.primaryDark, fontWeight: FontWeight.bold),
                            ),
                            Text(l10n.thisPhoneStaysSignedInNote),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (isLockedOut) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: HumsafarColors.dangerTint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      l10n.tooManyPasswordAttemptsMessage(_lockedOutSeconds),
                      style: const TextStyle(color: HumsafarColors.danger, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(l10n.currentPasswordLabel, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                TextFormField(
                  controller: _currentController,
                  obscureText: _obscureCurrent,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_outline),
                    errorText: _currentFieldError,
                    suffixIcon: IconButton(
                      icon: Icon(_obscureCurrent ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      tooltip: _obscureCurrent ? l10n.showPasswordTooltip : l10n.hidePasswordTooltip,
                      onPressed: () => setState(() => _obscureCurrent = !_obscureCurrent),
                    ),
                  ),
                  validator: (value) => (value == null || value.isEmpty) ? l10n.fieldRequiredError : null,
                  onChanged: (_) {
                    if (_currentFieldError != null) setState(() => _currentFieldError = null);
                  },
                ),
                const SizedBox(height: 16),
                Text(l10n.newPasswordLabel, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                TextFormField(
                  controller: _newController,
                  obscureText: _obscureNew,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_outline),
                    errorText: _newFieldError,
                    suffixIcon: IconButton(
                      icon: Icon(_obscureNew ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      tooltip: _obscureNew ? l10n.showPasswordTooltip : l10n.hidePasswordTooltip,
                      onPressed: () => setState(() => _obscureNew = !_obscureNew),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return l10n.fieldRequiredError;
                    if (value.length < 8) return l10n.passwordTooShortError;
                    return null;
                  },
                  onChanged: (_) {
                    if (_newFieldError != null) setState(() => _newFieldError = null);
                  },
                ),
                if (_newFieldError == null) ...[
                  const SizedBox(height: 4),
                  Text(l10n.newPasswordRule1, style: Theme.of(context).textTheme.bodySmall),
                  Text(l10n.newPasswordRule2, style: Theme.of(context).textTheme.bodySmall),
                  Text(l10n.newPasswordRule3, style: Theme.of(context).textTheme.bodySmall),
                ],
                const SizedBox(height: 16),
                // Bug fix (Sarim's 10 Dec retest on debug-apk-1.9.8: "the
                // Change password label says 'Confirm Password' (capital
                // P); the other labels use lower case"): this was reusing
                // register_screen.dart's confirmPasswordLabel, which is
                // deliberately Title Case to match THAT screen's own Full
                // Name/Email/Phone Number labels — wrong borrow here, since
                // this screen's other two labels (currentPasswordLabel,
                // newPasswordLabel) are sentence case. Own key now, matching
                // its actual siblings instead of a different screen's.
                Text(l10n.confirmNewPasswordLabel, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                TextFormField(
                  controller: _confirmController,
                  obscureText: _obscureConfirm,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      tooltip: _obscureConfirm ? l10n.showPasswordTooltip : l10n.hidePasswordTooltip,
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),
                  validator: (value) => (value == null || value.isEmpty) ? l10n.fieldRequiredError : null,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: (_isSubmitting || isLockedOut) ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l10n.changePasswordButtonLabel),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
                  child: Text(l10n.cancelButton),
                ),
                const SizedBox(height: 24),
                Text(
                  l10n.changePasswordServerOnlyNote,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: HumsafarColors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
