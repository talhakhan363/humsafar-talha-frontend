import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../core/wearable/ble_band_service.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';

/// Task 5.8 — mockup 27b "Connect band", grounded in
/// `wearable_contract.md`. **Originally a named scope decision** (no
/// real BLE scan — manual address entry only, exactly as the contract's
/// own body allows), now partly closed: Task 5.5 (Abdullah's 25 Nov
/// spec) adds a real scan via `BleBandService`, so this screen can now
/// find the real band and fill the address in automatically. Manual
/// entry stays as the fallback — scanning can fail (permissions
/// refused, Bluetooth off, band out of range), and the contract itself
/// still validates/accepts a typed address the same way either path
/// fills it in. **Not yet tested against a real band** — see
/// `ble_band_service.dart`'s own doc comment.
///
/// UI-29 (Sarim's 11 Dec Design-vs-App report, debug-apk-1.9.8): "Connect
/// band is a manual form, not a scan list" — true before this fix: a
/// successful scan silently filled two always-visible text boxes, so the
/// screen always read as a manual form even when scanning worked. Now the
/// found band shows as a single tappable list row (name + address, "Tap
/// to connect"), and the manual text fields are hidden behind an "Enter
/// the address manually instead" link, surfaced automatically if a scan
/// fails. `BleBandService.scanForDevice()` itself is unchanged — it
/// already finds exactly one device (the one named "Humsafar Band"), so
/// there's nothing to pick between; this only changes how that result is
/// shown. A real multi-device picker isn't meaningful here since the app
/// only ever pairs this one band model.
class ConnectBandScreen extends ConsumerStatefulWidget {
  const ConnectBandScreen({super.key, required this.dependentId});

  final String dependentId;

  @override
  ConsumerState<ConnectBandScreen> createState() => _ConnectBandScreenState();
}

class _ConnectBandScreenState extends ConsumerState<ConnectBandScreen> {
  final _addressController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isSaving = false;
  String? _error;

  final _scanService = BleBandService();
  bool _isScanning = false;

  // UI-29: which of the three states the body is in. A scan that finds
  // the band sets [_deviceFound]; tapping the fallback link, or a failed
  // scan with no result yet, sets [_showManualEntry]. Both false is the
  // initial "tap Scan" state.
  bool _deviceFound = false;
  bool _showManualEntry = false;

  @override
  void dispose() {
    _addressController.dispose();
    _nameController.dispose();
    _scanService.dispose();
    super.dispose();
  }

  /// Short discovery-only scan — connects to nothing, just finds the
  /// band's platform id (its BLE address on Android) and name, then
  /// fills both fields so the existing manual-entry `_pair()` flow below
  /// can run unchanged. Falls back to leaving the fields for manual
  /// entry on any failure (permission refused, Bluetooth off, band not
  /// found) rather than blocking the screen.
  Future<void> _scanForBand() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isScanning = true;
      _error = null;
    });
    try {
      final granted = await _scanService.requestPermissions();
      if (!granted) {
        if (!mounted) return;
        setState(() => _error = l10n.bandBluetoothPermissionDeniedMessage);
        return;
      }
      // New backlog item (Talha, 2 Dec): this used to go straight into a
      // scan with Bluetooth off, which just timed out with the generic
      // "couldn't find a nearby band" message — indistinguishable from
      // the band genuinely being out of range. Checked explicitly so the
      // person gets the one message that's actually actionable here.
      if (!await _scanService.isBluetoothOn()) {
        await _scanService.requestEnableBluetooth();
        if (!mounted) return;
        if (!await _scanService.isBluetoothOn()) {
          setState(() => _error = l10n.bandBluetoothOffMessage);
          return;
        }
      }
      final device = await _scanService.scanForDevice();
      if (!mounted) return;
      if (device == null) {
        setState(() {
          _error = l10n.bandScanTimeoutMessage;
          _showManualEntry = true;
        });
        return;
      }
      setState(() {
        _addressController.text = device.remoteId.str;
        _nameController.text = BleBandService.deviceName;
        _deviceFound = true;
        _showManualEntry = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = l10n.bandScanTimeoutMessage;
        _showManualEntry = true;
      });
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  // UI-29: "Not your band? Scan again" on the found-device tile — drops
  // the found result and scans once more, same as a fresh screen open.
  void _resetAndRescan() {
    setState(() {
      _deviceFound = false;
      _error = null;
      _addressController.clear();
      _nameController.clear();
    });
    _scanForBand();
  }

  Future<void> _pair() async {
    final l10n = AppLocalizations.of(context)!;
    final address = _addressController.text.trim();
    if (address.isEmpty) {
      setState(() => _error = l10n.fieldRequiredError);
      return;
    }
    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await ref.read(apiClientProvider).post(
            '/dependents/${widget.dependentId}/wearable',
            data: {'ble_address': address, if (_nameController.text.trim().isNotEmpty) 'name': _nameController.text.trim()},
          );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _error = _messageFor(l10n, e);
      });
    }
  }

  String _messageFor(AppLocalizations l10n, ApiException e) {
    switch (e.code) {
      case 'BAND_ALREADY_PAIRED':
        return l10n.bandAlreadyPairedMessage;
      case 'NOT_PRIMARY_GUARDIAN':
        return l10n.notPrimaryGuardianMessage;
      case 'VALIDATION_ERROR':
        return l10n.recordValidationErrorMessage;
      default:
        return e.message;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.connectBandScreenTitle),
        actions: const [LanguageSwitchButton(), AccessibilityToggleButton()],
      ),
      // Bug fix (2026-10-30): bottom-nav-bar overlap, see vitals_screen.dart.
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewPadding.bottom),
        children: [
          Text(l10n.connectBandInstructions),
          const SizedBox(height: 16),
          if (_deviceFound)
            ..._foundDeviceSection(l10n)
          else if (_showManualEntry)
            ..._manualEntrySection(l10n)
          else
            ..._scanSection(l10n),
        ],
      ),
    );
  }

  // UI-29: the found band, shown as a single tappable list row instead of
  // silently-filled text boxes — tapping it is the same `_pair()` call the
  // button below used to be the only way to reach.
  List<Widget> _foundDeviceSection(AppLocalizations l10n) {
    return [
      Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          leading: const Icon(Icons.bluetooth_connected, color: HumsafarColors.primaryDark),
          title: Text(_nameController.text.isNotEmpty ? _nameController.text : BleBandService.deviceName),
          subtitle: Text(_isSaving ? l10n.bandScanningMessage : '${_addressController.text}\n${l10n.bandTapToConnectHint}'),
          isThreeLine: true,
          trailing: _isSaving
              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Icon(Icons.chevron_right),
          onTap: _isSaving ? null : _pair,
        ),
      ),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: _isSaving ? null : _resetAndRescan,
          child: Text(l10n.bandScanAgainLinkLabel),
        ),
      ),
      if (_error != null) ...[
        const SizedBox(height: 8),
        Text(_error!, style: const TextStyle(color: HumsafarColors.warning)),
      ],
    ];
  }

  // UI-29: initial/scanning state — a Scan button plus a quiet fallback
  // link, instead of two always-visible text boxes doing double duty as
  // both the scan result and the manual-entry form.
  List<Widget> _scanSection(AppLocalizations l10n) {
    return [
      OutlinedButton.icon(
        onPressed: _isScanning ? null : _scanForBand,
        icon: _isScanning
            ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.bluetooth_searching),
        label: Text(_isScanning ? l10n.bandScanningMessage : l10n.bandScanButtonLabel),
      ),
      if (_error != null) ...[
        const SizedBox(height: 12),
        Text(_error!, style: const TextStyle(color: HumsafarColors.warning)),
      ],
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: () => setState(() => _showManualEntry = true),
          child: Text(l10n.bandEnterManuallyLinkLabel),
        ),
      ),
    ];
  }

  // Original manual-entry form (pre-UI-29 behavior), now the fallback
  // path only: reached from the link above, or automatically after a
  // failed scan.
  List<Widget> _manualEntrySection(AppLocalizations l10n) {
    return [
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: () => setState(() {
            _showManualEntry = false;
            _error = null;
          }),
          child: Text(l10n.bandBackToScanLinkLabel),
        ),
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _addressController,
        decoration: InputDecoration(labelText: l10n.bandAddressFieldLabel, hintText: 'C4:5B:BE:12:34:56'),
      ),
      const SizedBox(height: 12),
      TextField(controller: _nameController, decoration: InputDecoration(labelText: l10n.bandNameFieldLabel)),
      if (_error != null) ...[
        const SizedBox(height: 12),
        Text(_error!, style: const TextStyle(color: HumsafarColors.warning)),
      ],
      const SizedBox(height: 24),
      ElevatedButton(
        onPressed: _isSaving ? null : _pair,
        child: _isSaving
            ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : Text(l10n.pairButtonLabel),
      ),
    ];
  }
}
