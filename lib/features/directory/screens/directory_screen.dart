import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/formatting/format_helpers.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';

/// Task 6.8 — mockups 18/18b "Directory"/"Home care providers",
/// grounded in `directory_contract.md`. Two tabs over the same screen
/// (organizations, home-care providers) rather than two separate
/// routes — both are read-only lists sharing the same search/near-me/
/// Call shape, and splitting them would mean two nearly-identical
/// screens for no behavioural difference. "Near me" sends the
/// device's one-shot position (`Geolocator.getCurrentPosition`, not a
/// continuous stream like Task 2.7's background service — this screen
/// only ever needs one fix to sort by) only after the person opts in.
///
/// Calling an organization first logs the contact
/// (`POST .../directory/contacts`, `booking_contract.md`) and then
/// opens the device dialer (`tel:`, same `url_launcher` pattern Task
/// 3.14 established) — a `is_sample` entry's Call button is disabled
/// instead, per the contract's own "do not let the demo dial a sample
/// number as if real."
///
/// Activity log (18d) and requesting a visit (18c) are reached from
/// here; `ActivityLogScreen` itself also renders a booking's detail
/// (18e) in a bottom sheet rather than as a fifth separate route —
/// same data and actions mockup 18e shows, named scope decision to
/// keep this already-large batch's route/test count down.
///
/// **UI-26 design check (17 Dec, Talha's "build what Sarim's design
/// has" decision):** compared live against `Humsafar_Design_18_
/// Directory_v0.3.png` and found genuinely missing, not just styled
/// differently, so added here: the `type` filter chips (All/Hospital/
/// Pharmacy/Ambulance — `directory_contract.md`'s own `type` query
/// param), the "Near you"/"Open 24h only" row (`open_24h` query
/// param, also already in the contract), a "Nearest first" header
/// above the located list, and the "Calls go from your phone and are
/// logged" footer note. The national-numbers row is now a row of
/// boxes (closer to the mockup) instead of plain list cards. The tab
/// labels themselves ("Organizations"/"Home Care" vs the mockup's
/// "Emergency help"/"Home care") were left alone — a wording change,
/// not a missing-feature one, and renaming a label that existing
/// tests may assert on verbatim isn't worth the risk without a real
/// `flutter test` run to check first.
class DirectoryScreen extends ConsumerStatefulWidget {
  const DirectoryScreen({super.key, required this.dependentId});

  final String dependentId;

  @override
  ConsumerState<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends ConsumerState<DirectoryScreen> {
  bool _showOrganizations = true;
  List<Map<String, dynamic>> _organizations = [];
  List<Map<String, dynamic>> _providers = [];
  bool _isLoading = true;
  String? _loadError;
  String _query = '';
  double? _lat;
  double? _lng;
  // UI-26 fix: `type`/`open_24h` are organization-only filters
  // (directory_contract.md) — never sent on the providers call.
  String? _typeFilter;
  bool _open24hOnly = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final apiClient = ref.read(apiClientProvider);
      if (_showOrganizations) {
        final response = await apiClient.get<Map<String, dynamic>>(
          '/directory/organizations',
          // Bug fix (N-27/D-19, Abdullah's 12 Dec reply): the server's own
          // default page size is 20 (the national emergency numbers plus
          // ~20 demo organizations already exceeds that), capped at 100 —
          // this screen never sent `limit` at all, so it silently got the
          // server's small default instead of everything there actually
          // is. No "load more" UI exists (or is needed) for a directory
          // this size, per Abdullah's own fix note, so asking for the
          // server's own max in one call is the whole fix.
          queryParameters: {
            if (_query.isNotEmpty) 'q': _query,
            if (_lat != null) 'lat': _lat,
            if (_lng != null) 'lng': _lng,
            if (_typeFilter != null) 'type': _typeFilter,
            if (_open24hOnly) 'open_24h': true,
            'limit': 100,
          },
        );
        if (!mounted) return;
        setState(() => _organizations = (response.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>());
      } else {
        final response = await apiClient.get<Map<String, dynamic>>(
          '/directory/providers',
          // (N-27 fix) same server-side default cap applies here — see
          // the organizations call just above.
          queryParameters: {if (_query.isNotEmpty) 'q': _query, 'limit': 100},
        );
        if (!mounted) return;
        setState(() => _providers = (response.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>());
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadError = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _useNearMe() async {
    try {
      final permission = await Geolocator.checkPermission();
      var granted = permission == LocationPermission.always || permission == LocationPermission.whileInUse;
      if (!granted) {
        final requested = await Geolocator.requestPermission();
        granted = requested == LocationPermission.always || requested == LocationPermission.whileInUse;
      }
      if (!granted) return;
      final position = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _lat = position.latitude;
        _lng = position.longitude;
      });
      _load();
    } catch (_) {
      // Best-effort — a location failure just means the list stays
      // sorted by name, same fallback the contract itself describes.
    }
  }

  Future<void> _call(Map<String, dynamic> organization) async {
    final phone = organization['phone'] as String?;
    if (phone == null) return;
    try {
      await ref.read(apiClientProvider).post('/dependents/${widget.dependentId}/directory/contacts', data: {'org_id': organization['org_id']});
    } on ApiException {
      // Best-effort — logging the contact should never block actually
      // placing the call; booking_contract.md doesn't treat this log
      // as required for the call to work.
    }
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.directoryScreenTitle),
        actions: [
          const LanguageSwitchButton(),
          const AccessibilityToggleButton(),
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            tooltip: l10n.activityLogMenuItem,
            onPressed: () => context.push('/directory/activity', extra: widget.dependentId),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: Text(l10n.directoryOrganizationsTabLabel),
                    selected: _showOrganizations,
                    onSelected: (_) {
                      setState(() => _showOrganizations = true);
                      _load();
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ChoiceChip(
                    label: Text(l10n.directoryProvidersTabLabel),
                    selected: !_showOrganizations,
                    onSelected: (_) {
                      setState(() => _showOrganizations = false);
                      _load();
                    },
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(hintText: l10n.searchDirectoryHint, prefixIcon: const Icon(Icons.search)),
                    onSubmitted: (value) {
                      _query = value;
                      _load();
                    },
                  ),
                ),
                if (_showOrganizations)
                  IconButton(icon: const Icon(Icons.my_location), tooltip: l10n.nearMeButtonLabel, onPressed: _useNearMe),
              ],
            ),
          ),
          // UI-26 fix: type filter chips + near-you/open-24h row, organizations only.
          if (_showOrganizations) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(l10n.recordCategoryAll),
                    selected: _typeFilter == null,
                    onSelected: (_) {
                      setState(() => _typeFilter = null);
                      _load();
                    },
                  ),
                  ChoiceChip(
                    label: Text(l10n.directoryTypeHospitalLabel),
                    selected: _typeFilter == 'hospital',
                    onSelected: (_) {
                      setState(() => _typeFilter = 'hospital');
                      _load();
                    },
                  ),
                  ChoiceChip(
                    label: Text(l10n.directoryTypePharmacyLabel),
                    selected: _typeFilter == 'pharmacy',
                    onSelected: (_) {
                      setState(() => _typeFilter = 'pharmacy');
                      _load();
                    },
                  ),
                  ChoiceChip(
                    label: Text(l10n.directoryTypeAmbulanceLabel),
                    selected: _typeFilter == 'ambulance',
                    onSelected: (_) {
                      setState(() => _typeFilter = 'ambulance');
                      _load();
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  if (_lat != null) ...[
                    const Icon(Icons.my_location, size: 16, color: HumsafarColors.primary),
                    const SizedBox(width: 4),
                    Text(
                      l10n.nearYouLabel,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(color: HumsafarColors.primary),
                    ),
                    const SizedBox(width: 12),
                  ],
                  FilterChip(
                    label: Text(l10n.openTwentyFourHoursOnlyLabel),
                    selected: _open24hOnly,
                    onSelected: (value) {
                      setState(() => _open24hOnly = value);
                      _load();
                    },
                  ),
                ],
              ),
            ),
          ],
          // Bug fix (2026-10-30): bottom-nav-bar overlap, see vitals_screen.dart.
          Expanded(child: SafeArea(bottom: true, top: false, child: RefreshIndicator(onRefresh: _load, child: _buildBody(l10n)))),
        ],
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_loadError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _load, child: Text(l10n.retryButton)),
            ],
          ),
        ),
      );
    }
    return _showOrganizations ? _buildOrganizations(l10n) : _buildProviders(l10n);
  }

  Widget _buildOrganizations(AppLocalizations l10n) {
    if (_organizations.isEmpty) return Center(child: Text(l10n.noDirectoryResultsMessage, textAlign: TextAlign.center));
    // Bug fix (G-03, QA 6.12 Directory Results v1.0, D-01): the national
    // emergency numbers (Rescue 1122, Edhi 115, ...) were sorted
    // alphabetically among ~20 demo entries instead of grouped at the
    // top, as in mockup screen 18. `directory_contract.md` says they're
    // the only entries with no position ("lat, lng (null for national
    // numbers)") — that's the one field that tells them apart from a
    // regular demo organization, so it's the grouping key, not name or
    // `is_sample` (every national number already has `is_sample: false`,
    // same as a hypothetical future real entry would).
    final national = _organizations.where((org) => org['lat'] == null).toList();
    final others = _organizations.where((org) => org['lat'] != null).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (national.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l10n.emergencyNumbersSectionHeader, style: Theme.of(context).textTheme.titleMedium),
          ),
          // UI-26 fix: the mockup shows these as a row of highlighted
          // boxes (big number, small label), not plain list cards like
          // every other entry — the one place this screen's layout
          // genuinely differs from the regular list below.
          SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: national.map(_buildNationalNumberBox).toList(),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (others.isNotEmpty) ...[
          // UI-26 fix: the mockup has a "Nearest first" header here —
          // missing before, even though the list really is nearest-first
          // once a position is sent (distance_km sort is the server's own
          // behaviour per directory_contract.md, not something this
          // screen re-sorts itself).
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(l10n.nearestFirstSectionHeader, style: Theme.of(context).textTheme.titleMedium),
          ),
          ...others.map((org) => _buildOrganizationCard(l10n, org)),
        ],
        const SizedBox(height: 12),
        // UI-26 fix: the mockup's own disclaimer line, missing before.
        Text(
          l10n.directoryCallDisclaimerNote,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: HumsafarColors.muted),
        ),
      ],
    );
  }

  Widget _buildNationalNumberBox(Map<String, dynamic> org) {
    final phone = org['phone'] as String?;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: phone == null ? null : () => _call(org),
        child: Container(
          width: 88,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: HumsafarColors.primaryTint,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: HumsafarColors.primarySoft),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                phone ?? '',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: HumsafarColors.primaryDark, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                org['name'] as String? ?? '',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrganizationCard(AppLocalizations l10n, Map<String, dynamic> org) {
    final isSample = org['is_sample'] as bool? ?? false;
    final distance = formatDistanceKm(org['distance_km'] as double?);
    final phone = org['phone'] as String?;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(org['name'] as String? ?? ''),
        subtitle: Text(
          '${org['city'] as String? ?? ''}${distance == null ? '' : ' · $distance'}'
          '${isSample ? ' · ${l10n.sampleEntryLabel}' : ''}',
        ),
        trailing: phone == null || isSample
            ? null
            // Bug fix (N-08, QA 3.16 Accessibility Results v1.0, C-02): no tooltip.
            : IconButton(icon: const Icon(Icons.call), tooltip: l10n.callButtonTooltip, onPressed: () => _call(org)),
      ),
    );
  }

  Widget _buildProviders(AppLocalizations l10n) {
    if (_providers.isEmpty) return Center(child: Text(l10n.noDirectoryResultsMessage, textAlign: TextAlign.center));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: _providers.map((provider) {
        final isSample = provider['is_sample'] as bool? ?? false;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(provider['name'] as String? ?? ''),
            subtitle: Text(
              '${provider['specialization'] as String? ?? ''} · ${formatPkrOrAsk(provider['service_charge'] as num?, l10n.askForPriceLabel)}'
              '${isSample ? ' · ${l10n.sampleEntryLabel}' : ''}',
            ),
            trailing: TextButton(
              onPressed: () => context.push('/directory/request-visit', extra: {'dependentId': widget.dependentId, 'provider': provider}),
              child: Text(l10n.requestVisitButtonLabel),
            ),
          ),
        );
      }).toList(),
    );
  }
}
