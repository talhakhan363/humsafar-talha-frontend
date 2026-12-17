import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/formatting/format_helpers.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/platform/secure_screen.dart';
import '../../../core/scheduling/schedule_helpers.dart';
import '../../../core/theme/accessibility_mode.dart';
import '../../../core/theme/accessibility_mode_provider.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/export_scope_sheet.dart';
import '../../../shared/widgets/language_switch_button.dart';
import '../../../shared/widgets/skeleton_loader.dart';

// Bug fix (new backlog item, Talha, 2 Dec): the history filter row used
// to be built from a separate `_manualMetrics` list (the four typeable
// metrics), leaving out `heart_rate` — the data was never lost (it still
// showed on the summary tile above and via "All"), it just had no
// dedicated chip of its own. The filter row now uses this same list the
// summary tiles already use, so every metric gets a chip. (Unrelated to
// `add_vital_reading_screen.dart`'s own `_manualMetrics` constant of the
// same name — that one correctly still excludes `heart_rate`, since the
// contract reserves it for the band and refuses a manual entry for it.)
const _allMetrics = ['blood_pressure', 'blood_sugar', 'spo2', 'temperature', 'heart_rate'];

// UI-06 fix (17 Dec): the mockup promotes blood_pressure to its own hero
// card with a trend chart (see _buildBloodPressureHero below) instead of
// one tile among five equal ones — this is the remaining four for the
// regular tile grid. `_allMetrics` is unchanged and still used by the
// history filter chips further down this screen.
const _secondaryMetrics = ['blood_sugar', 'spo2', 'temperature', 'heart_rate'];

String metricLabel(AppLocalizations l10n, String metric) {
  switch (metric) {
    case 'blood_pressure':
      return l10n.metricBloodPressure;
    case 'blood_sugar':
      return l10n.metricBloodSugar;
    case 'spo2':
      return l10n.metricSpo2;
    case 'temperature':
      return l10n.metricTemperature;
    case 'heart_rate':
      return l10n.metricHeartRate;
    default:
      return metric;
  }
}

/// Bug fix (P-07, QA 5.10 Results v1.0, H-02): `value`/`diastolic` are
/// real numbers, and Dart's default `$value` interpolation shows a
/// whole double as "138.0" — vitals_contract.md: "Values are rounded to
/// one decimal", which this reproduces without the trailing ".0" when
/// a value happens to be a whole number.
String _formatVitalNumber(dynamic value) {
  if (value is num) return value == value.roundToDouble() ? value.round().toString() : value.toStringAsFixed(1);
  return '$value';
}

/// (P-07 fix) "C"/"F" on their own read as a stray letter, not a
/// temperature — degree sign only applies to temperature; every other
/// metric's unit (mmHg, mg/dL, %) is shown as the server sends it.
String _unitLabel(String metric, String? unit) {
  if (metric == 'temperature') return '°${unit ?? 'C'}';
  return unit ?? '';
}

/// (P-07 fix) blood sugar's `context` (fasting / after_meal / random)
/// was saved and sent back but never shown — add_vital_reading_screen.dart
/// already has the matching localized labels for its own picker.
String? _sugarContextLabel(AppLocalizations l10n, Map<String, dynamic> reading) {
  if (reading['metric_type'] != 'blood_sugar') return null;
  switch (reading['context'] as String?) {
    case 'fasting':
      return l10n.sugarContextFasting;
    case 'after_meal':
      return l10n.sugarContextAfterMeal;
    case 'random':
      return l10n.sugarContextRandom;
    default:
      return null;
  }
}

/// Reading-object -> one display line, shared by the latest tiles and
/// the history list below. `vitals_contract.md` is explicit there is
/// no high/low/normal judgement — this only ever shows the number.
String _valueLine(AppLocalizations l10n, Map<String, dynamic>? reading) {
  if (reading == null) return '—';
  final metric = reading['metric_type'] as String? ?? '';
  final value = _formatVitalNumber(reading['value']);
  final unit = _unitLabel(metric, reading['unit'] as String?);
  final contextLabel = _sugarContextLabel(l10n, reading);
  final line = metric == 'blood_pressure'
      ? '$value/${_formatVitalNumber(reading['diastolic'])} $unit'.trim()
      : '$value $unit'.trim();
  return contextLabel == null ? line : '$line ($contextLabel)';
}

/// Tasks 5.7 — mockups 26/28 "Vitals"/"My health", grounded in
/// `vitals_contract.md`. Latest-value tiles for all five metrics (the
/// four typeable ones plus `heart_rate`, shown read-only as
/// band-sourced — `AddVitalReadingScreen` never offers it, matching
/// the contract's own 422 if a client tried), then a chronological
/// list with a metric filter and delete (`can_delete`).
///
/// Serves both roles from one screen (role-neutral route, same shape
/// as `/messages`/`/records`): a Guardian opens it with a linked
/// Dependent's id, the Dependent opens it with their own.
///
/// **UI-06 design check (17 Dec, Talha's "build what Sarim's design
/// has" decision) — reverses this class's own earlier scope cut:**
/// this used to say "no charts/trend lines" here, reasoning that a
/// trend visualization was a design call nothing in this task's own
/// wording asked for. Compared live against `Humsafar_Design_26_
/// Vitals_v0.3.png`, which does show one (a 7-day blood-pressure
/// sparkline on a hero card) — and the concern that scope cut was
/// really guarding against (a new dependency, a heavier screen) turned
/// out not to apply: `fl_chart` is already a dependency
/// (`analytics_screen.dart`, Task 7.3), so this reuses that, not a new
/// one. Only blood_pressure gets the hero/chart treatment, matching
/// the mockup; the other four metrics stay as equal tiles, same as
/// before. Also added here for the same reason: the Today/7 days/30
/// days range chips (`vitals_contract.md`'s own `from`/`to` query
/// params — this screen just never sent them before) and the
/// mockup's "Numbers only. Ask the doctor what they mean." note.
///
/// **Left alone, on purpose:** the mockup's full-width "+ Add reading"
/// button and "Export vitals PDF" text link, in place of this screen's
/// FloatingActionButton and AppBar share icon. Functionally identical
/// either way (same `_openAdd`/export call), so this is a placement
/// preference, not a missing feature — and swapping out an existing,
/// already-tested entry point for a cosmetic rearrangement isn't worth
/// the risk without a real `flutter test` run to check against first.
/// Flagged rather than silently done or silently skipped.
class VitalsScreen extends ConsumerStatefulWidget {
  const VitalsScreen({super.key, required this.dependentId});

  final String dependentId;

  @override
  ConsumerState<VitalsScreen> createState() => _VitalsScreenState();
}

// Bug fix (SEC-15, Sarim's 22 Nov security review): see
// secure_screen.dart's own doc comment — this screen shows real vitals
// history (PHI), so screenshots/screen recording are blocked for as long
// as it's on screen.
class _VitalsScreenState extends ConsumerState<VitalsScreen>
    with SecureScreenMixin<VitalsScreen>, SkeletonTimeoutMixin<VitalsScreen> {
  Map<String, dynamic>? _latest;
  List<Map<String, dynamic>> _history = [];
  String? _metricFilter;
  bool _isLoading = true;
  String? _loadError;
  final Set<String> _pendingDelete = {};
  // UI-06 fix: Today/7 days/30 days range for the blood-pressure trend
  // chart (see the class doc comment). 0 means "today".
  int _rangeDays = 7;
  List<Map<String, dynamic>> _bpTrend = [];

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
      final apiClient = ref.read(apiClientProvider);
      final latestResponse = await apiClient.get<Map<String, dynamic>>('/dependents/${widget.dependentId}/vitals/latest');
      final historyResponse = await apiClient.get<Map<String, dynamic>>(
        '/dependents/${widget.dependentId}/vitals',
        queryParameters: {if (_metricFilter != null) 'metric_type': _metricFilter},
      );
      // UI-06 fix: a separate call for the hero chart's own data — it
      // always wants blood_pressure specifically and the selected
      // Today/7/30-day range, independent of the history list's own
      // `_metricFilter` chips above.
      final range = _currentRange();
      final trendResponse = await apiClient.get<Map<String, dynamic>>(
        '/dependents/${widget.dependentId}/vitals',
        queryParameters: {
          'metric_type': 'blood_pressure',
          'from': range.from.toUtc().toIso8601String(),
          'to': range.to.toUtc().toIso8601String(),
          'limit': 200,
        },
      );
      if (!mounted) return;
      final trendItems = (trendResponse.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>()
        ..sort((a, b) => (a['recorded_at'] as String? ?? '').compareTo(b['recorded_at'] as String? ?? ''));
      setState(() {
        _latest = latestResponse.data?['latest'] as Map<String, dynamic>?;
        _history = (historyResponse.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        _bpTrend = trendItems;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadError = _messageFor(e));
    } finally {
      cancelSkeletonTimeout();
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _messageFor(ApiException e) {
    final l10n = AppLocalizations.of(context)!;
    if (e.code == 'MODULE_ACCESS_DENIED') return l10n.healthRecordsAccessDeniedMessage;
    return e.message;
  }

  Future<void> _delete(Map<String, dynamic> reading) async {
    final readingId = reading['reading_id'] as String;
    setState(() => _pendingDelete.add(readingId));
    try {
      await ref.read(apiClientProvider).delete('/dependents/${widget.dependentId}/vitals/$readingId');
      if (!mounted) return;
      setState(() => _history.removeWhere((r) => r['reading_id'] == readingId));
      _load(); // refresh the latest tiles too, in case the deleted reading was the newest
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _pendingDelete.remove(readingId));
    }
  }

  // UI-06 fix: "today" means the start of the local day; 7/30 means a
  // rolling window back from now — matches vitals_contract.md's own
  // `from`/`to` being "with a time zone", sent as UTC instants either way.
  ({DateTime from, DateTime to}) _currentRange() {
    final now = DateTime.now();
    final from = _rangeDays == 0 ? DateTime(now.year, now.month, now.day) : now.subtract(Duration(days: _rangeDays));
    return (from: from, to: now);
  }

  void _selectRange(int days) {
    if (days == _rangeDays) return;
    setState(() => _rangeDays = days);
    _load();
  }

  Future<void> _openAdd() async {
    final added = await context.push<bool>('/vitals/add', extra: widget.dependentId);
    if (added == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.vitalsScreenTitle),
        actions: [
          const LanguageSwitchButton(),
          const AccessibilityToggleButton(),
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: l10n.exportButtonLabel,
            onPressed: () => showExportScopeSheet(
              context: context,
              ref: ref,
              exportPath: '/dependents/${widget.dependentId}/vitals/export',
              fileNamePrefix: 'vitals',
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(onPressed: _openAdd, child: const Icon(Icons.add)),
      // Bug fix (2026-10-30, found live by the user): bottom content was
      // getting hidden behind the phone's 3-button nav bar on scroll, same
      // root cause as dependent_home_screen.dart's earlier fix — body
      // wasn't safe-area-aware at the bottom. SafeArea(top: false) avoids
      // double-padding the top (the AppBar already handles that).
      body: SafeArea(bottom: true, top: false, child: RefreshIndicator(onRefresh: _load, child: _buildBody(l10n))),
    );
  }

  Widget _buildBody(AppLocalizations l10n) {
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
    final languageCode = Localizations.localeOf(context).languageCode;
    // Bug fix (Sarim's 22 Nov loading-states spec): the "Vitals history"
    // heading and the metric filter chips below "stay real" while the
    // tiles/history load — only the data regions (the tiles grid, the
    // history rows) become skeletons (mockups 26s/15s — not fetched into
    // this pass, built from the handoff README's own written rules; see
    // skeleton_loader.dart). That means this body is no longer a single
    // early-return on `_isLoading` like before this fix — each data
    // region below checks it on its own instead.
    final highContrast = ref.watch(accessibilityModeProvider) == AccessibilityMode.highContrast;
    return ListView(
      // UI-06 fix: real root cause of the TC-5.7-04 test failure, not
      // just a test problem — this screen's FloatingActionButton always
      // sits in the same fixed bottom-right spot, and with the extra
      // content UI-06 added above the history list, a *short* history
      // (one or two readings — exactly what a newly-onboarded Dependent
      // has) can end with its last row's delete icon landing directly
      // behind the FAB, with no reserved space to scroll it clear. Extra
      // bottom padding (roughly the FAB's own footprint) fixes this for
      // real devices with a short list, not only for the test.
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        // UI-06 fix: Today/7 days/30 days — drives both the blood-pressure
        // hero chart below and (via `_load()`) its own fetch. Unrelated to
        // the metric filter chips further down (those keep `_metricFilter`).
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(label: Text(l10n.vitalsRangeTodayLabel), selected: _rangeDays == 0, onSelected: (_) => _selectRange(0)),
            ChoiceChip(label: Text(l10n.vitalsRangeSevenDaysLabel), selected: _rangeDays == 7, onSelected: (_) => _selectRange(7)),
            ChoiceChip(label: Text(l10n.vitalsRangeThirtyDaysLabel), selected: _rangeDays == 30, onSelected: (_) => _selectRange(30)),
          ],
        ),
        const SizedBox(height: 12),
        _isLoading
            ? SkeletonShimmer(
                highContrast: highContrast,
                child: const SkeletonListCard(leadingIsCircle: false, showTrailing: false),
              )
            : _buildBloodPressureHero(l10n),
        const SizedBox(height: 12),
        _isLoading
            ? SkeletonShimmer(
                highContrast: highContrast,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(_secondaryMetrics.length, (_) => const SkeletonMetricTile()),
                ),
              )
            : Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _secondaryMetrics.map((metric) {
                  final reading = _latest?[metric] as Map<String, dynamic>?;
                  return SizedBox(
                    width: 150,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(metricLabel(l10n, metric), style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: 4),
                            Text(_valueLine(l10n, reading), style: Theme.of(context).textTheme.titleMedium),
                            if (metric == 'heart_rate')
                              Text(l10n.fromBandNote,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: HumsafarColors.muted)),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
        const SizedBox(height: 12),
        // UI-06 fix: the mockup's own disclaimer line, missing before.
        Text(
          l10n.vitalsNumbersDisclaimerNote,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: HumsafarColors.muted),
        ),
        const SizedBox(height: 20),
        Text(l10n.vitalsHistoryHeader, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip(l10n, null, l10n.recordCategoryAll),
              for (final metric in _allMetrics) _buildFilterChip(l10n, metric, metricLabel(l10n, metric)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (_isLoading)
          SkeletonShimmer(
            highContrast: highContrast,
            child: const Column(
              children: [
                SkeletonListCard(leadingIsCircle: false),
                SkeletonListCard(leadingIsCircle: false),
                SkeletonListCard(leadingIsCircle: false),
                SkeletonListCard(leadingIsCircle: false),
              ],
            ),
          )
        else if (_history.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(l10n.noVitalsReadingsMessage, textAlign: TextAlign.center),
          )
        else
          ..._history.map((reading) {
            final readingId = reading['reading_id'] as String;
            final canDelete = reading['can_delete'] as bool? ?? false;
            final recordedAt = DateTime.tryParse(reading['recorded_at'] as String? ?? '')?.toLocal();
            final isBand = reading['source'] == 'wearable';
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(isBand ? Icons.watch_outlined : Icons.edit_note),
                title: Text('${metricLabel(l10n, reading['metric_type'] as String? ?? '')} · ${_valueLine(l10n, reading)}'),
                // Bug fix (P-05, QA 5.10 Results v1.0, H-01): this
                // showed the date only, no time, and never read
                // `recorded_by_name` (vitals_contract.md) at all — so
                // there was no way to tell apart two readings on the
                // same day, or see who typed a Guardian-entered one
                // (null for a band reading, which already has its own
                // watch icon above).
                subtitle: Text(recordedAt == null
                    ? ''
                    : '${formatDateDisplay(recordedAt, languageCode)} · ${formatClockTime(recordedAt)}'
                        '${reading['recorded_by_name'] == null ? '' : ' · ${l10n.addedByLabel(reading['recorded_by_name'] as String)}'}'),
                trailing: canDelete
                    ? (_pendingDelete.contains(readingId)
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        // Bug fix (N-08, QA 3.16 Accessibility Results v1.0, C-02): no tooltip.
                        : IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: l10n.deleteButtonLabel,
                            onPressed: () => _delete(reading),
                          ))
                    : null,
              ),
            );
          }),
      ],
    );
  }

  // UI-06 fix: blood_pressure's own hero card (big value + timestamp +
  // who recorded it + a trend chart), matching the mockup — see the
  // class doc comment.
  Widget _buildBloodPressureHero(AppLocalizations l10n) {
    final reading = _latest?['blood_pressure'] as Map<String, dynamic>?;
    final recordedAt = reading == null ? null : DateTime.tryParse(reading['recorded_at'] as String? ?? '')?.toLocal();
    final recordedByName = reading?['recorded_by_name'] as String?;
    final languageCode = Localizations.localeOf(context).languageCode;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(metricLabel(l10n, 'blood_pressure'), style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 4),
                      Text(_valueLine(l10n, reading), style: Theme.of(context).textTheme.headlineSmall),
                    ],
                  ),
                ),
                if (recordedAt != null)
                  Text(
                    '${formatDateDisplay(recordedAt, languageCode)} · ${formatClockTime(recordedAt)}'
                    '${recordedByName == null ? '' : '\n${l10n.addedByLabel(recordedByName)}'}',
                    textAlign: TextAlign.right,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: HumsafarColors.muted),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_bpTrend.length < 2)
              Text(l10n.noVitalsTrendDataMessage, style: Theme.of(context).textTheme.bodySmall)
            else
              SizedBox(height: 90, child: _buildBloodPressureChart()),
          ],
        ),
      ),
    );
  }

  Widget _buildBloodPressureChart() {
    final primary = Theme.of(context).colorScheme.primary;
    return LineChart(
      LineChartData(
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        lineBarsData: [
          LineChartBarData(
            // Systolic (top number) only, same named simplification
            // analytics_screen.dart's own blood-pressure chart already
            // makes ("a second line for diastolic is a nice-to-have").
            spots: [
              for (var i = 0; i < _bpTrend.length; i++) FlSpot(i.toDouble(), (_bpTrend[i]['value'] as num? ?? 0).toDouble()),
            ],
            isCurved: false,
            color: primary,
            dotData: const FlDotData(show: true),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(AppLocalizations l10n, String? metric, String label) {
    final selected = _metricFilter == metric;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          setState(() => _metricFilter = metric);
          _load();
        },
      ),
    );
  }
}
