import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/platform/secure_screen.dart';
import '../../../core/scheduling/schedule_helpers.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';

enum _AuditWhenFilter { all, last7Days, last30Days }

/// New screen (2026-12-05) for mockup 30's "Audit log" row — `audit_
/// contract.md` (Task 6.6, already built server-side): `GET /dependents/
/// {id}/audit-log`, Primary Guardian only, newest first, `{items[], total,
/// limit, offset}`. Reached from `DependentDetailScreen`'s Primary-only
/// branch, same `DependentSummary`-gated placement as Invite/Permissions
/// there — this screen itself also maps `403 NOT_PRIMARY_GUARDIAN` as a
/// defense-in-depth fallback, same "attempt it, map the denial" shape used
/// everywhere else in this app, in case a stale `DependentSummary` is ever
/// passed for a Guardian who lost Primary status since the list last
/// loaded.
///
/// `VisibilityAwareSecureScreenMixin` (SEC-15): this list can include
/// medical-record and camera activity, the same sensitivity class as the
/// Vault/Vitals screens that already carry this mixin.
///
/// Filter is "When" only (All time / Last 7 days / Last 30 days, mapped to
/// the contract's `since`) — `action`/`actor_id` filters exist in the
/// contract but aren't exposed here; a single-Dependent household rarely
/// has more than one or two Guardians to filter by, and the per-action
/// enum has no stable, translatable label list of its own (the contract
/// gives a server-rendered `label` per item instead, by design — "an
/// action the app does not know still has a readable label"). Pagination
/// is a manual "Load more" button (`total`/`limit`/`offset`), not infinite
/// scroll, matching this contract's shape rather than a cursor-based one.
class AuditLogScreen extends ConsumerStatefulWidget {
  const AuditLogScreen({super.key, required this.dependentId, required this.dependentLabel});

  final String dependentId;
  final String dependentLabel;

  @override
  ConsumerState<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends ConsumerState<AuditLogScreen>
    with VisibilityAwareSecureScreenMixin<AuditLogScreen> {
  static const _limit = 50;

  _AuditWhenFilter _when = _AuditWhenFilter.all;
  List<Map<String, dynamic>> _items = [];
  int _total = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  DateTime? _sinceFor(_AuditWhenFilter when) {
    final now = DateTime.now();
    switch (when) {
      case _AuditWhenFilter.all:
        return null;
      case _AuditWhenFilter.last7Days:
        return now.subtract(const Duration(days: 7));
      case _AuditWhenFilter.last30Days:
        return now.subtract(const Duration(days: 30));
    }
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
      _items = [];
      _total = 0;
    });
    await _fetchPage(offset: 0, replace: true);
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || _items.length >= _total) return;
    setState(() => _isLoadingMore = true);
    await _fetchPage(offset: _items.length, replace: false);
  }

  Future<void> _fetchPage({required int offset, required bool replace}) async {
    try {
      final since = _sinceFor(_when);
      final query = <String, dynamic>{
        'limit': _limit,
        'offset': offset,
        if (since != null) 'since': since.toUtc().toIso8601String(),
      };
      final response = await ref
          .read(apiClientProvider)
          .get<Map<String, dynamic>>('/dependents/${widget.dependentId}/audit-log', queryParameters: query);
      if (!mounted) return;
      final data = response.data ?? {};
      final newItems = (data['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
      setState(() {
        _items = replace ? newItems : [..._items, ...newItems];
        _total = data['total'] as int? ?? _items.length;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadError = e.message);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  void _onWhenChanged(_AuditWhenFilter when) {
    if (when == _when) return;
    setState(() => _when = when);
    _load();
  }

  IconData _iconFor(String action) {
    if (action.contains('camera')) return Icons.videocam_outlined;
    if (action.contains('permission')) return Icons.admin_panel_settings_outlined;
    if (action.contains('record') || action.contains('category')) return Icons.folder_shared_outlined;
    if (action.contains('vitals')) return Icons.monitor_heart_outlined;
    if (action.contains('appointment')) return Icons.event_outlined;
    if (action.contains('medication') || action.contains('dose')) return Icons.medication_outlined;
    if (action.contains('wellness')) return Icons.health_and_safety_outlined;
    if (action.contains('emergency') || action.contains('panic') || action.contains('alarm')) {
      return Icons.emergency_outlined;
    }
    if (action.contains('wearable') || action.contains('band')) return Icons.watch_outlined;
    if (action.contains('booking') || action.contains('visit')) return Icons.local_hospital_outlined;
    return Icons.history;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.auditLogScreenTitle),
        actions: const [LanguageSwitchButton(), AccessibilityToggleButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.auditLogFilterAllTime),
                  selected: _when == _AuditWhenFilter.all,
                  onSelected: (_) => _onWhenChanged(_AuditWhenFilter.all),
                ),
                ChoiceChip(
                  label: Text(l10n.auditLogFilterLast7Days),
                  selected: _when == _AuditWhenFilter.last7Days,
                  onSelected: (_) => _onWhenChanged(_AuditWhenFilter.last7Days),
                ),
                ChoiceChip(
                  label: Text(l10n.auditLogFilterLast30Days),
                  selected: _when == _AuditWhenFilter.last30Days,
                  onSelected: (_) => _onWhenChanged(_AuditWhenFilter.last30Days),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(l10n)),
        ],
      ),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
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
    if (_items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(l10n.auditLogEmptyMessage, textAlign: TextAlign.center),
        ),
      );
    }
    final hasMore = _items.length < _total;
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        padding: EdgeInsets.fromLTRB(16, 4, 16, 16 + MediaQuery.of(context).viewPadding.bottom),
        itemCount: _items.length + (hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= _items.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: _isLoadingMore
                    ? const CircularProgressIndicator()
                    : OutlinedButton(onPressed: _loadMore, child: Text(l10n.loadMoreButtonLabel)),
              ),
            );
          }
          final item = _items[index];
          final actor = item['actor'] as Map<String, dynamic>? ?? {};
          final occurredAt = DateTime.tryParse(item['occurred_at'] as String? ?? '');
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(_iconFor(item['action'] as String? ?? '')),
              title: Text(item['label'] as String? ?? (item['action'] as String? ?? '')),
              subtitle: Text(
                [
                  actor['full_name'] as String? ?? '',
                  if (occurredAt != null) formatAlertTimestamp(occurredAt, DateTime.now()),
                ].where((s) => s.isNotEmpty).join(' · '),
              ),
            ),
          );
        },
      ),
    );
  }
}
