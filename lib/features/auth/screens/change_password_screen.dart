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
/// **Previously Guardian only**, per the contract's own original design
/// note ("the Dependent has no password screen in My settings 32; a
/// Guardian helps if the Dependent forgets it"). **Reversed 17 Dec 2026**
/// (NEW-5, Talha's explicit decision after reviewing that note): a
/// "Change password" row was added to `dependent_home_screen.dart`'s
/// account menu too, reusing this same screen unchanged — it never
/// re-checked the role itself, so no gate needed moving. Both entry
/// points now reach the identical screen and identical contract call.
///
/// Named scope cut from mockup 30d: no password-visibility (eye icon)
/// toggle — this app has no such toggle anywhere else either (register_
/// screen.dart's password fields are plain `obscureText: true`), so this
/// follows that existing convention rather than introducing a new pattern
/// for one screen.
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
                  obscureText: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_outline),
                    errorText: _currentFieldError,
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
                  obscureText: true,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_outline),
                    errorText: _newFieldError,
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
                  obscureText: true,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.lock_outline)),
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
