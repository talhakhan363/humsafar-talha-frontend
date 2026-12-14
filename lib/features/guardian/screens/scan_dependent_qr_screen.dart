import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import 'package:humsafar_frontend/l10n/app_localizations.dart';

/// New screen for NEW-2 (Sarim's 14 Dec design-check list, "Link a
/// Dependent" row): the Dependent's own "My ID" screen
/// (share_id_screen.dart) already shows a QR code, but until now it
/// was decorative - there was no way to scan it, only type the ID in
/// by hand. That QR encodes nothing but the Dependent's own
/// [dependentId] as a plain string (see `QrImageView(data:
/// dependentId, ...)` in share_id_screen.dart - no JSON wrapper, no
/// prefix), so this screen's only job is to open the camera, read
/// that same plain string back, and hand it to whoever pushed this
/// screen (link_dependent_screen.dart) via `Navigator.pop`, exactly
/// as if the Guardian had typed it into the text field themselves.
/// Pops with `null` if the Guardian backs out without scanning
/// anything.
///
/// Uses `mobile_scanner` rather than the older/unmaintained
/// `qr_code_scanner`: it has no `camera` or `permission_handler`
/// dependency of its own (handles the native camera permission
/// prompt and its own CameraX/AVFoundation capture internally), so it
/// doesn't reopen the kind of pub version conflict this project has
/// hit before pinning `zego_uikit_prebuilt_call`/`file_picker`. The
/// app's `android.permission.CAMERA` entry already exists in
/// AndroidManifest.xml (added earlier for image_picker's camera
/// capture in add_record_screen.dart / dependent_kyc_screen.dart), so
/// no manifest change was needed for this screen.
class ScanDependentQrScreen extends StatefulWidget {
  const ScanDependentQrScreen({super.key});

  @override
  State<ScanDependentQrScreen> createState() => _ScanDependentQrScreenState();
}

class _ScanDependentQrScreenState extends State<ScanDependentQrScreen> {
  final MobileScannerController _controller = MobileScannerController();
  // Guards against the camera firing onDetect more than once for the
  // same code (it keeps scanning every frame until the screen pops) -
  // without this, a slow Navigator.pop could let a second detection
  // through on the frame right after the first.
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled || capture.barcodes.isEmpty) return;
    final value = capture.barcodes.first.rawValue?.trim();
    if (value == null || value.isEmpty) return;
    _handled = true;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scanDependentQrTitle)),
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.cameraPermissionDeniedMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                l10n.scanDependentQrInstructions,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, shadows: [Shadow(blurRadius: 6, color: Colors.black)]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
