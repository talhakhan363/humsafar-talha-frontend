import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/auth/current_user_provider.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';

/// New screen (2026-12-05) for mockup 30's "Close my account" row —
/// `account_contract.md` (Task 6.7, already built server-side): `POST
/// /account/close` with `{password}`, the Guardian's own account. Reached
/// from `guardian_home_screen.dart`'s account menu, same placement
/// reasoning as `change_password_screen.dart`.
///
/// Same "confirm with current password" shape as Change password, and the
/// same lockout-countdown pattern for `429` — see that screen's doc
/// comment, copied here rather than invented fresh.
///
/// On `200`: this account is signed out everywhere at once (the contract's
/// own words). Unlike SEC-06/07's `changePassword`, there is no fresh
/// token pair to save — the account is closed, not re-authenticated — so
/// this clears the stored tokens locally (same shape as `AuthRepository.
/// logout()`'s own clear) and goes to `/login` with no `extra`: this is a
/// deliberate self-closure the person just confirmed on this screen, not
/// an unexpected revocation, so the 02b "You were signed out" banner
/// (which documents a DIFFERENT phone/password-change event) does not
/// apply here.
///
/// `409 CLOSE_DEPENDENTS_FIRST`: a Primary Guardian still linked to an
/// active Dependent cannot close (`details.dependent_ids`). Shown as a
/// plain message rather than resolving it here — the contract's own
/// suggested next step ("Close the Dependent's account first") is already
/// one tap away from Guardian Home's Dependent list, not from this screen.
class CloseMyAccountScreen extends ConsumerStatefulWidget {
  const CloseMyAccountScreen({super.key});

  @override
  ConsumerState<CloseMyAccountScreen> createState() => _CloseMyAccountScreenState();
}

class _CloseMyAccountScreenState extends ConsumerState<CloseMyAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();

  bool _isSubmitting = false;
  String? _passwordFieldError;
  int _lockedOutSeconds = 0;
  Timer? _lockoutTimer;

  @override
  void dispose() {
    _passwordController.dispose();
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
    setState(() => _passwordFieldError = null);
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    try {
      await ref.read(apiClientProvider).post<void>('/account/close', data: {'password': _passwordController.text});
      if (!mounted) return;
      await ref.read(tokenStorageProvider).clear();
      ref.read(currentUserProvider.notifier).state = null;
      if (!mounted) return;
      context.go('/login');
    } on ApiException catch (e) {
      if (!mounted) return;
      switch ((e.statusCode, e.code)) {
        case (403, 'WRONG_PASSWORD'):
          setState(() => _passwordFieldError = l10n.wrongConfirmationPasswordError);
        case (409, 'CLOSE_DEPENDENTS_FIRST'):
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.closeDependentsFirstError)));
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
        title: Text(l10n.closeMyAccountScreenTitle),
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
                  decoration: BoxDecoration(color: HumsafarColors.warningTint, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.warning_amber_outlined, color: HumsafarColors.warning),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l10n.closeMyAccountWarningBody)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (isLockedOut) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: HumsafarColors.dangerTint, borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      l10n.tooManyPasswordAttemptsMessage(_lockedOutSeconds),
                      style: const TextStyle(color: HumsafarColors.danger, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Text(l10n.passwordLabel, style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 4),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(prefixIcon: const Icon(Icons.lock_outline), errorText: _passwordFieldError),
                  validator: (value) => (value == null || value.isEmpty) ? l10n.fieldRequiredError : null,
                  onChanged: (_) {
                    if (_passwordFieldError != null) setState(() => _passwordFieldError = null);
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: HumsafarColors.danger, foregroundColor: Colors.white),
                  onPressed: (_isSubmitting || isLockedOut) ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l10n.closeMyAccountConfirmButton),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
                  child: Text(l10n.cancelButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
