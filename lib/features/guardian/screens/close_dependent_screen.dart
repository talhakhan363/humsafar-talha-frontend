import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/guardian/dependent_summary.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';

/// New screen (2026-12-05) — the Primary-only half of mockup 30's "Close
/// Dependent" flow, `account_contract.md` (Task 6.7, already built
/// server-side): `POST /dependents/{id}/close` with `{password}` — the
/// **Primary Guardian's own** password, not the Dependent's (the
/// Dependent cannot close their own account at all, per the contract).
/// Reached from `DependentDetailScreen`'s Primary-only branch, alongside
/// Invite/Permissions.
///
/// Same confirm-with-password / lockout-countdown shape as
/// `change_password_screen.dart` and `close_my_account_screen.dart`.
///
/// On `200`: the Primary stays signed in (only the Dependent is signed
/// out), so this does not touch local tokens — it goes back to Guardian
/// Home with `context.go('/guardian')` (a full-stack replace, not a pop),
/// which remounts `GuardianHomeScreen` and re-fetches its Dependent list,
/// the simplest way to make the now-closed Dependent disappear from that
/// list without wiring a manual refresh callback through two screens.
class CloseDependentScreen extends ConsumerStatefulWidget {
  const CloseDependentScreen({super.key, required this.summary});

  final DependentSummary summary;

  @override
  ConsumerState<CloseDependentScreen> createState() => _CloseDependentScreenState();
}

class _CloseDependentScreenState extends ConsumerState<CloseDependentScreen> {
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
      await ref.read(apiClientProvider).post<void>(
            '/dependents/${widget.summary.dependentId}/close',
            data: {'password': _passwordController.text},
          );
      if (!mounted) return;
      context.go('/guardian');
    } on ApiException catch (e) {
      if (!mounted) return;
      switch ((e.statusCode, e.code)) {
        case (403, 'WRONG_PASSWORD'):
          setState(() => _passwordFieldError = l10n.wrongConfirmationPasswordError);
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
        title: Text(l10n.closeDependentScreenTitle(widget.summary.displayName)),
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
                      Expanded(child: Text(l10n.closeDependentWarningBody(widget.summary.displayName))),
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
                Text(l10n.yourPasswordLabel, style: Theme.of(context).textTheme.bodyMedium),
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
                      : Text(l10n.closeDependentConfirmButton),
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
