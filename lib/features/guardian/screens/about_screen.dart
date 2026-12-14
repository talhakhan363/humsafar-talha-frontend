import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';

/// New screen (2026-12-05) for mockup 30's "About" row. Static content
/// only — no API calls. Version is hardcoded to match the mockup's own
/// "v1.0" label rather than read from `package_info_plus` (not a
/// dependency of this project), consistent with this being a Final Year
/// Project prototype, not a versioned production release.
///
/// Links straight to the already-built `/legal/privacy` and `/legal/terms`
/// screens (Sarim's 23 Nov consent-line spec, reused here rather than
/// duplicating their copy) — the natural pairing for an "About" screen,
/// and the only two static informational screens this app already has.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.aboutScreenTitle),
        actions: const [LanguageSwitchButton(), AccessibilityToggleButton()],
      ),
      body: SafeArea(
        bottom: true,
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewPadding.bottom),
          children: [
            Center(
              child: Column(
                children: [
                  const Icon(Icons.favorite, size: 48),
                  const SizedBox(height: 12),
                  Text('Humsafar', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  // Bug fix (NEW-1, Sarim's release-apk-1.0 test, 14 Dec): was
                  // hardcoded 'v1.0', not matching Android's own versionName
                  // ('0.1.0', read from pubspec.yaml's `version:` field) that
                  // Settings/App info shows for this exact build — confusing
                  // side by side. Matched to the real build number rather
                  // than bumping pubspec.yaml's version (which would also
                  // move the Android versionCode/versionName used elsewhere),
                  // so this fix touches only this one label.
                  Text('${l10n.aboutVersionLabel} v0.1.0', style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(l10n.aboutAppTagline, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              l10n.aboutAppDescription,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(l10n.legalPrivacyTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/legal/privacy'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(l10n.legalTermsTitle),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/legal/terms'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
