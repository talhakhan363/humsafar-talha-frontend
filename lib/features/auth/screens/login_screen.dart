import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';

/// Task 1.11 built this UI against dummy data; Task 2.5 wires `_submit` to
/// the real /auth/login, then routes by the returned role — a Guardian
/// goes to verification-or-home depending on status, a Dependent straight
/// home (a Dependent only reaches a successful login once already active —
/// ACCOUNT_NOT_ACTIVATED blocks it otherwise, per auth_contract.md).
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.showSignedOutNotice = false});

  // Design 02b (2 Dec, change_password_contract.md/logout_contract.md):
  // true only when app_router.dart's `/login` route was reached via
  // providers.dart's `onSessionRevoked` (a genuine 401 TOKEN_REVOKED) —
  // see that route's own doc comment.
  final bool showSignedOutNotice;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;
  // UI-28 (Sarim's 11 Dec Design-vs-App report, debug-apk-1.9.8): none of
  // this app's password fields had a show/hide eye icon. Added here and on
  // register_screen.dart/change_password_screen.dart.
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // (6.10 fix, 17 Dec, Talha's explicit decision — not a QR/no-password
  // pairing flow, which would need a new backend endpoint from Abdullah;
  // this is pure frontend, same login call, different destination on
  // success) Before this, nothing distinguished "this is the Dependent's
  // own everyday phone" from "this is just a spare phone acting as their
  // camera" — both used the exact same login. [cameraOnly] is only ever
  // true when the new "Set up this phone as a camera" button below was
  // the one tapped, not the normal Log In button.
  Future<void> _submit({bool cameraOnly = false}) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      final user = await ref.read(authRepositoryProvider).login(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      if (!mounted) return;

      if (user.isGuardian) {
        // A Guardian account has nothing to pair as a camera — tell them
        // plainly rather than silently ignoring the button they tapped,
        // then fall through to their normal Guardian routing below, same
        // as the regular Log In button would have done.
        if (cameraOnly) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.cameraOnlyLoginGuardianError)));
        }
        bool verified = false;
        try {
          final response = await ref.read(apiClientProvider).get<Map<String, dynamic>>('/guardians/me/verification');
          verified = (response.data?['verified'] as bool?) ?? false;
        } on ApiException {
          verified = false; // fail safe: treat a failed status check as unverified
        }
        if (!mounted) return;
        context.go(verified ? '/guardian' : '/kyc/guardian');
      } else if (cameraOnly) {
        // Straight into camera mode, never the normal Dependent home —
        // this is a `go()`, not a `push()`, so there is nothing to pop
        // back to: camera_mode_screen.dart's AppBar won't even show a
        // back arrow for this entry path (Flutter's own default
        // `automaticallyImplyLeading` behavior, since `canPop()` is
        // false here), while the normal push from Dependent home's
        // "More" list still shows one, correctly, for that path.
        context.go('/dependent/camera-mode', extra: user.userId);
      } else {
        context.go('/dependent');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_messageFor(e))));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _messageFor(ApiException e) {
    final l10n = AppLocalizations.of(context)!;
    switch (e.code) {
      case 'INVALID_CREDENTIALS':
        return l10n.invalidCredentialsError;
      case 'ACCOUNT_NOT_ACTIVATED':
        return l10n.accountNotActivatedError;
      case 'VALIDATION_ERROR':
        return l10n.genericValidationError;
      // Bug fix (F-21, Sarim's 9 Nov report, debug-apk-1.9): a connection
      // timeout (api_client.dart's ApiException.unexpected, no server
      // envelope at all) fell to `default` and showed Dio's raw
      // exception text ("The request connection took longer than
      // 0:00:00.000000...") verbatim.
      case 'unexpected_error':
        // Bug fix (F-33 REAL blocker, 21 Dec — Talha's live debugging):
        // this unconditionally discarded `e.message`, which is exactly
        // where every `ApiException.unexpected(...)` call lands,
        // INCLUDING the `[DEBUG] ...` diagnostic text api_client.dart's
        // `_wrap` was built to surface. That text was being thrown
        // correctly every single time — this screen just never showed
        // it, debug or release, since this `case` existed (F-21, 9 Nov).
        // In debug builds, show the real message now; release keeps the
        // original F-21 behavior (never show raw text to a real user).
        return kDebugMode ? e.message : l10n.cantReachServerError;
      default:
        return e.message;
    }
  }

  // Bug fix (2026-10-30, user-reported): back from this screen used to
  // exit the app directly instead of returning to where it was reached
  // from. Reached via a push (originally role_select_screen.dart's
  // "Preview" link, now welcome_screen.dart's "Log in" link),
  // `context.pop()` already does the right thing on its own — this only
  // kicks in on the other path here, straight after logout
  // (`context.go('/login')`), which resets the whole stack and leaves
  // nothing to pop back to.
  //
  // Bug fix (Sarim's 22 Nov Welcome-screen handoff): falls back to
  // /welcome now, not /role-select — see splash_screen.dart's doc
  // comment on why /role-select is no longer where a signed-out user
  // should land.
  void _onBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _onBack(context);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.loginScreenTitle),
          actions: const [LanguageSwitchButton(), AccessibilityToggleButton()],
        ),
        // Bug fix (2026-10-30): bottom-nav-bar overlap, see vitals_screen.dart.
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.of(context).viewPadding.bottom),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Design 02b — see this widget's own `showSignedOutNotice`
                // doc comment for exactly when this is true.
                if (widget.showSignedOutNotice) ...[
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
                                l10n.signedOutNoticeTitle,
                                style: const TextStyle(color: HumsafarColors.primaryDark, fontWeight: FontWeight.bold),
                              ),
                              Text(l10n.signedOutNoticeBody),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: l10n.emailLabel),
                  validator: (value) => (value == null || value.trim().isEmpty) ? l10n.fieldRequiredError : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: l10n.passwordLabel,
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      tooltip: _obscurePassword ? l10n.showPasswordTooltip : l10n.hidePasswordTooltip,
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (value) => (value == null || value.isEmpty) ? l10n.fieldRequiredError : null,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l10n.loginButton),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _isSubmitting ? null : () => context.push('/register'),
                  child: Text(l10n.dontHaveAccountPrompt),
                ),
                // (6.10 fix, 17 Dec) See _submit's own doc comment above
                // for why this button exists and what makes it different
                // from the one above it — same form, same credentials,
                // different destination on success. Deliberately set
                // apart (divider + caption + outlined style) so it reads
                // as a distinct, deliberate choice, not a second way to
                // do the same normal login.
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 12),
                Text(
                  l10n.cameraOnlyLoginHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _isSubmitting ? null : () => _submit(cameraOnly: true),
                  icon: const Icon(Icons.videocam_outlined),
                  label: Text(l10n.cameraOnlyLoginButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
