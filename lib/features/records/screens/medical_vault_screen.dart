import 'dart:typed_data';

import 'package:dio/dio.dart' show ResponseType;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/files/file_providers.dart';
import '../../../core/formatting/format_helpers.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/platform/secure_screen.dart';
import '../../../core/theme/accessibility_mode.dart';
import '../../../core/theme/accessibility_mode_provider.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/export_scope_sheet.dart';
import '../../../shared/widgets/language_switch_button.dart';
import '../../../shared/widgets/skeleton_loader.dart';

const _categories = ['prescription', 'lab_report', 'xray', 'other'];

/// Bug fix (P-11, Sarim's 1 Dec retest: "hidden record category still
/// shown as a filter chip / in the Add Record picker for a Secondary
/// without that category's access"): `GET
/// /dependents/{id}/records/access/me` (records_contract.md's Task 5.2
/// field-level access section — the Secondary-callable "mine"
/// counterpart to `record_access_screen.dart`'s Primary-only
/// `/records/access`) tells the caller which of the four categories
/// they can actually see. Shared between this screen's filter chips and
/// `add_record_screen.dart`'s category picker, so a category hidden from
/// a Secondary stops being offered in either place — previously neither
/// screen called this endpoint at all, so every Secondary always saw
/// all four regardless of what the Primary had actually hidden, a dead
/// end for the filter (an empty, "not found"-shaped result) and a
/// guaranteed `403 CATEGORY_NOT_ALLOWED` for Add Record.
///
/// Per the Progress Tracker's own 5.2 summary, nothing is hidden by
/// default and Primary/Dependent always see all four — so defaulting to
/// "every category visible" whenever this can't be read (network error,
/// an unexpected response shape, or a role this doesn't apply to) is
/// both the documented default AND the safe fail-open choice: the
/// backend's own per-category 403/"not found" enforcement is the real
/// security boundary regardless of what this UI offers, so failing open
/// here can make a hidden category's dead end reachable again at worst,
/// never leak data that the backend wouldn't already refuse.
Future<Set<String>> fetchVisibleRecordCategories(ApiClient apiClient, String dependentId) async {
  try {
    final response = await apiClient.get<Map<String, dynamic>>('/dependents/$dependentId/records/access/me');
    final categories = response.data?['categories'] as Map<String, dynamic>?;
    if (categories == null) return _categories.toSet();
    return _categories.where((category) => categories[category] as bool? ?? true).toSet();
  } catch (_) {
    return _categories.toSet();
  }
}

String categoryLabel(AppLocalizations l10n, String category) {
  switch (category) {
    case 'prescription':
      return l10n.recordCategoryPrescription;
    case 'lab_report':
      return l10n.recordCategoryLabReport;
    case 'xray':
      return l10n.recordCategoryXray;
    case 'other':
      return l10n.recordCategoryOther;
    default:
      return category;
  }
}

/// Task 5.6 — mockup 15 "Medical Vault", grounded in
/// `records_contract.md`. List of a Dependent's medical records, with
/// a category filter (re-queries the server per the contract's own
/// `category` query param, rather than filtering a client-side cache —
/// consistent with every other list screen's `include_inactive`-style
/// filter), add (`AddRecordScreen`), edit (same screen, file picker
/// hidden — the contract is explicit the file itself cannot be
/// replaced), and delete, each gated by the record's own `can_modify`.
///
/// **Named scope cut (flagged, not silent):** no in-app PDF/photo
/// viewer. Tapping a record's file icon downloads it
/// (`GET .../records/{id}/file`, same `ResponseType.bytes` pattern
/// Task 4.8 used for voice-message audio) and hands it straight to the
/// OS share sheet (`ShareSource`) instead of rendering it in-app. The
/// task is literally titled "list, upload, export" — viewing was never
/// asked for — and this is already the largest batch yet; adding a
/// PDF-rendering dependency on top of `file_picker`/`share_plus` would
/// have meant a third new, unvetted plugin in one delivery. Downloading
/// and sharing still gets the file open in the phone's own viewer app
/// (via whatever the OS share sheet offers), just one tap further than
/// an inline preview would be.
///
/// Export (15c) and Doctor links (15f) are reached from this screen's
/// app bar menu; Record access (15e, Primary-only) also lives there.
/// Appointments (15d) is a sibling screen reached directly from
/// `DependentDetailScreen`, not nested under the Vault, since nothing
/// in the contract ties appointments to a record category filter the
/// way the other three menu items share.
class MedicalVaultScreen extends ConsumerStatefulWidget {
  const MedicalVaultScreen({super.key, required this.dependentId, this.canManageAccess = false});

  final String dependentId;

  /// True only when opened by the Primary Guardian — shows the
  /// "Record access" menu item (mockup 15e, Primary-only per
  /// `records_contract.md`'s `NOT_PRIMARY_GUARDIAN` error). False for
  /// a Secondary Guardian or a Dependent viewing their own vault.
  final bool canManageAccess;

  @override
  ConsumerState<MedicalVaultScreen> createState() => _MedicalVaultScreenState();
}

// Bug fix (SEC-15, Sarim's 22 Nov security review): see
// secure_screen.dart's own doc comment — this screen shows real PHI
// (prescriptions, lab reports, x-rays), so screenshots/screen recording
// are blocked for as long as it's on screen.
class _MedicalVaultScreenState extends ConsumerState<MedicalVaultScreen>
    with SecureScreenMixin<MedicalVaultScreen>, SkeletonTimeoutMixin<MedicalVaultScreen> {
  static const _pageSize = 30;

  List<Map<String, dynamic>> _records = [];
  String? _categoryFilter;
  int _total = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _loadError;
  final Set<String> _pendingDelete = {};
  final Set<String> _pendingDownload = {};
  // Bug fix (P-11): all four shown until the real answer loads, so this
  // never flashes a too-narrow set first — see
  // fetchVisibleRecordCategories's own doc comment for why "show all" is
  // also the correct fail-open default, not just a loading placeholder.
  Set<String> _visibleCategories = _categories.toSet();
  // Bug fix (P-12, Sarim's 1 Dec retest: "Secondary's Health-Records-OFF
  // state still shows the + button and Export/Doctor-links menu
  // entries, both refused server-side"): `build()`'s FloatingActionButton
  // and the Export/Doctor-links PopupMenuItems were rendered
  // unconditionally, completely independent of whether `_load()` just
  // failed with `MODULE_ACCESS_DENIED` (the Secondary's `health_records`
  // module switched off entirely) — `_buildBody` already showed the
  // right denied message for the list itself, but the add/export/
  // doctor-links affordances sat right above it as if nothing were
  // wrong, each one a guaranteed 403 if tapped. Tracked separately from
  // `_loadError` (which also covers plain network failures, where these
  // should stay available for a retry) so only the specific
  // permission-denied case hides them.
  bool _moduleAccessDenied = false;

  @override
  void initState() {
    super.initState();
    _loadVisibleCategories();
    _load();
  }

  /// (P-11 fix) see fetchVisibleRecordCategories's own doc comment.
  /// Independent of [_load] (and never blocks it) since it's a separate
  /// endpoint — if this fails, [_visibleCategories] just stays at its
  /// fail-open "all four" default.
  Future<void> _loadVisibleCategories() async {
    final visible = await fetchVisibleRecordCategories(ref.read(apiClientProvider), widget.dependentId);
    if (!mounted) return;
    setState(() => _visibleCategories = visible);
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
      _moduleAccessDenied = false;
    });
    // Handoff README, "Loading states": a skeleton never loops forever —
    // after ~10s it becomes the same "Can't reach the server" message a
    // real failure would show (F-21). See skeleton_loader.dart's
    // SkeletonTimeoutMixin doc comment.
    startSkeletonTimeout(() {
      setState(() {
        _isLoading = false;
        _loadError = AppLocalizations.of(context)!.cantReachServerError;
      });
    });
    try {
      final response = await ref.read(apiClientProvider).get<Map<String, dynamic>>(
        '/dependents/${widget.dependentId}/records',
        queryParameters: {if (_categoryFilter != null) 'category': _categoryFilter, 'limit': _pageSize, 'offset': 0},
      );
      if (!mounted) return;
      setState(() {
        _records = (response.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        _total = response.data?['total'] as int? ?? _records.length;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      // (P-12 fix) see _moduleAccessDenied's own doc comment.
      setState(() {
        _loadError = _messageFor(e);
        _moduleAccessDenied = e.code == 'MODULE_ACCESS_DENIED';
      });
    } finally {
      cancelSkeletonTimeout();
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _loadMore() async {
    setState(() => _isLoadingMore = true);
    try {
      final response = await ref.read(apiClientProvider).get<Map<String, dynamic>>(
        '/dependents/${widget.dependentId}/records',
        queryParameters: {
          if (_categoryFilter != null) 'category': _categoryFilter,
          'limit': _pageSize,
          'offset': _records.length,
        },
      );
      if (!mounted) return;
      setState(() => _records = [..._records, ...(response.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>()]);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_messageFor(e))));
    } finally {
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  String _messageFor(ApiException e) {
    final l10n = AppLocalizations.of(context)!;
    switch (e.code) {
      case 'MODULE_ACCESS_DENIED':
        return l10n.healthRecordsAccessDeniedMessage;
      case 'RECORD_NOT_FOUND':
        return l10n.recordNotFoundMessage;
      default:
        return e.message;
    }
  }

  Future<void> _downloadFile(Map<String, dynamic> record) async {
    final recordId = record['record_id'] as String;
    setState(() => _pendingDownload.add(recordId));
    try {
      final response = await ref.read(apiClientProvider).get<List<int>>(
            '/dependents/${widget.dependentId}/records/$recordId/file',
            responseType: ResponseType.bytes,
          );
      final bytes = Uint8List.fromList(response.data ?? []);
      final fileName = record['file_name'] as String? ?? 'record_$recordId';
      await ref.read(shareSourceProvider).shareBytes(bytes: bytes, fileName: fileName);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_messageFor(e))));
    } finally {
      if (mounted) setState(() => _pendingDownload.remove(recordId));
    }
  }

  Future<void> _delete(Map<String, dynamic> record) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteRecordConfirmTitle),
        content: Text(l10n.deleteRecordConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.cancelButton)),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.deleteButtonLabel)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final recordId = record['record_id'] as String;
    setState(() => _pendingDelete.add(recordId));
    try {
      await ref.read(apiClientProvider).delete('/dependents/${widget.dependentId}/records/$recordId');
      if (!mounted) return;
      setState(() {
        _records.removeWhere((r) => r['record_id'] == recordId);
        _total -= 1;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_messageFor(e))));
    } finally {
      if (mounted) setState(() => _pendingDelete.remove(recordId));
    }
  }

  Future<void> _openAdd() async {
    final added = await context.push<bool>('/records/add', extra: widget.dependentId);
    if (added == true) _load();
  }

  Future<void> _openEdit(Map<String, dynamic> record) async {
    final changed = await context.push<bool>(
      '/records/edit',
      extra: {'dependentId': widget.dependentId, 'record': record},
    );
    if (changed == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.medicalVaultScreenTitle),
        actions: [
          const LanguageSwitchButton(),
          const AccessibilityToggleButton(),
          // Bug fix (O-16, Sarim's 2 Dec retest: "a denied Vault still
          // shows... the 3-dot menu does nothing"): with the module off
          // and no record-access item to show either (not the Primary),
          // the itemBuilder below returns an empty list — the button
          // still rendered and still opened an empty, do-nothing menu on
          // tap. Same "nothing left to offer, so don't show the
          // affordance at all" reasoning as P-12's FAB/menu-item fix
          // above, just extended to the button itself rather than just
          // its items.
          if (!_moduleAccessDenied || widget.canManageAccess)
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'export':
                    showExportScopeSheet(
                      context: context,
                      ref: ref,
                      exportPath: '/dependents/${widget.dependentId}/records/export',
                      fileNamePrefix: 'medical_records',
                    );
                  case 'doctor_links':
                    context.push('/records/doctor-links', extra: widget.dependentId);
                  case 'record_access':
                    context.push('/records/access', extra: widget.dependentId);
                }
              },
              itemBuilder: (context) => [
                // (P-12 fix) see _moduleAccessDenied's own doc comment —
                // both of these are guaranteed 403s with the module off,
                // so there's nothing to offer while that's the case.
                if (!_moduleAccessDenied) ...[
                  PopupMenuItem(value: 'export', child: Text(l10n.exportRecordsMenuItem)),
                  PopupMenuItem(value: 'doctor_links', child: Text(l10n.doctorLinksMenuItem)),
                ],
                if (widget.canManageAccess) PopupMenuItem(value: 'record_access', child: Text(l10n.recordAccessMenuItem)),
              ],
            ),
        ],
      ),
      // (P-12 fix) same reasoning as the Export/Doctor-links menu items
      // above — adding a record is just as guaranteed to 403 with the
      // module off.
      floatingActionButton:
          _moduleAccessDenied ? null : FloatingActionButton(onPressed: _openAdd, child: const Icon(Icons.add)),
      body: Column(
        children: [
          // Bug fix (O-16, Sarim's 2 Dec retest: "a denied Vault still
          // shows filter chips"): same reasoning as P-12's FAB/menu fix
          // above — filtering a list the server has already refused with
          // `MODULE_ACCESS_DENIED` is a guaranteed dead end (`_buildBody`
          // below already shows the denied message instead of any list
          // to filter), so the chip row has nothing useful to offer while
          // that's the case either.
          if (!_moduleAccessDenied)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip(l10n, null, l10n.recordCategoryAll),
                    // (P-11 fix) see _visibleCategories's own doc comment.
                    for (final category in _categories)
                      if (_visibleCategories.contains(category)) _buildFilterChip(l10n, category, categoryLabel(l10n, category)),
                  ],
                ),
              ),
            ),
          // Bug fix (2026-10-30): bottom-nav-bar overlap, see vitals_screen.dart.
          Expanded(child: SafeArea(bottom: true, top: false, child: RefreshIndicator(onRefresh: _load, child: _buildBody(l10n)))),
        ],
      ),
    );
  }

  Widget _buildFilterChip(AppLocalizations l10n, String? category, String label) {
    final selected = _categoryFilter == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          setState(() => _categoryFilter = category);
          _load();
        },
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    // Bug fix (Sarim's 22 Nov loading-states spec): grey skeleton rows
    // instead of a spinner while records load (mockup 26s — not fetched
    // into this pass, built from the handoff README's own written rules;
    // see skeleton_loader.dart). The category filter chips above this
    // body already render unconditionally (see build()), so they already
    // "stay real" during loading without any change here.
    if (_isLoading) {
      final highContrast = ref.watch(accessibilityModeProvider) == AccessibilityMode.highContrast;
      return SkeletonShimmer(
        highContrast: highContrast,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: const [
            SkeletonListCard(leadingIsCircle: false),
            SkeletonListCard(leadingIsCircle: false),
            SkeletonListCard(leadingIsCircle: false),
            SkeletonListCard(leadingIsCircle: false),
          ],
        ),
      );
    }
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
    if (_records.isEmpty) {
      return Center(child: Text(l10n.noRecordsMessage, textAlign: TextAlign.center));
    }
    final languageCode = Localizations.localeOf(context).languageCode;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        ..._records.map((record) {
          final recordId = record['record_id'] as String;
          final hasFile = record['has_file'] as bool? ?? false;
          final canModify = record['can_modify'] as bool? ?? false;
          final recordDate = DateTime.tryParse(record['record_date'] as String? ?? '');
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: Icon(hasFile ? Icons.insert_drive_file_outlined : Icons.sticky_note_2_outlined),
              title: Text(record['title'] as String? ?? ''),
              // Bug fix (P-05, QA 5.10 Results v1.0, R-01): the server
              // already sends `uploaded_by_name` on every record — this
              // just never read it, so the list had no way to tell who
              // added something (relevant once more than one Guardian
              // can add records for the same Dependent).
              subtitle: Text(
                '${categoryLabel(l10n, record['category'] as String? ?? '')}'
                '${recordDate == null ? '' : ' · ${formatDateDisplay(recordDate, languageCode)}'}'
                '${record['uploaded_by_name'] == null ? '' : ' · ${l10n.addedByLabel(record['uploaded_by_name'] as String)}'}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasFile)
                    IconButton(
                      icon: _pendingDownload.contains(recordId)
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.download_outlined),
                      tooltip: l10n.downloadFileTooltip,
                      onPressed: _pendingDownload.contains(recordId) ? null : () => _downloadFile(record),
                    ),
                  // Bug fix (N-08, QA 3.16 Accessibility Results v1.0,
                  // C-02): these two had no tooltip, unlike the download
                  // button right above them.
                  if (canModify) ...[
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: l10n.editButtonLabel,
                      onPressed: () => _openEdit(record),
                    ),
                    IconButton(
                      icon: _pendingDelete.contains(recordId)
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.delete_outline),
                      tooltip: l10n.deleteButtonLabel,
                      onPressed: _pendingDelete.contains(recordId) ? null : () => _delete(record),
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
        if (_records.length < _total)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: _isLoadingMore ? const CircularProgressIndicator() : OutlinedButton(onPressed: _loadMore, child: Text(l10n.loadMoreButtonLabel)),
            ),
          ),
      ],
    );
  }
}
