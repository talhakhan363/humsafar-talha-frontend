import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:humsafar_frontend/l10n/app_localizations.dart';

import '../../../core/guardian/dependent_summary.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/network/providers.dart';
import '../../../core/scheduling/schedule_helpers.dart';
import '../../../core/theme/humsafar_colors.dart';
import '../../../shared/widgets/accessibility_toggle_button.dart';
import '../../../shared/widgets/language_switch_button.dart';

/// Keys on each tab's root widget, public so widget tests can scope an
/// otherwise-ambiguous finder (e.g. `Switch`, which both tabs can have)
/// to the tab actually under test — see each tab's `build()` doc
/// comment for why this is needed with `TabBarView`.
const medicinesTabKey = Key('care-schedules-medicines-tab');
const wellnessTabKey = Key('care-schedules-wellness-tab');

/// Task 3.15 — Guardian-side medication + wellness check schedule
/// configuration, as one "Care schedules" screen with two tabs.
///
/// Bug fix (UI-21, Sarim's 1.9.5/1.9.6 retest passes): this used to be
/// two entirely separate screens/routes (`medication_schedule_screen.dart`
/// and `wellness_schedule_screen.dart`, both now folded into this one
/// file and deleted) reached via two separate buttons on
/// `dependent_detail_screen.dart`. Sarim's finding was that the shipped
/// design always showed Medicines/Wellness checks as two tabs of one
/// screen, never as two separate destinations — so this merges them:
/// one `Scaffold` + `AppBar` + `TabBar`, one `FloatingActionButton` that
/// swaps its action (and its own visibility) with whichever tab is
/// frontmost. Each tab's own logic — permission check, load, toggle,
/// delete, add/edit form, and the (drug_name, dosage) card-grouping
/// fix from the earlier UI-21 partial pass — is unchanged line-for-line
/// from the two old screens; only the outer shell is new.
///
/// Grounded in medication_contract.md / wellness_contract.md (see the
/// two tab widgets below for the specific endpoints each uses) and
/// `linkage_contract.md`'s "any Guardian can read" model, which is why
/// neither tab is gated behind the Primary/Secondary branch at the
/// navigation level — both screens always open; only create/edit/toggle
/// need the matching module permission, exactly as before the merge.
///
/// NOTE (left deliberately unaddressed): Sarim's retest also flagged a
/// "reminder note" expected at the bottom of this screen, but the
/// retest pass itself says it "was not checked" what that note should
/// say — there's no mockup or contract text in this repo describing
/// its wording. Rather than invent copy with no source to check it
/// against, nothing was added here for it; this still needs a real
/// answer from Sarim/the design before it can be built.
class CareSchedulesScreen extends ConsumerStatefulWidget {
  const CareSchedulesScreen({super.key, required this.summary});

  final DependentSummary summary;

  @override
  ConsumerState<CareSchedulesScreen> createState() => _CareSchedulesScreenState();
}

class _CareSchedulesScreenState extends ConsumerState<CareSchedulesScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _medicationKey = GlobalKey<_MedicationTabState>();
  final _wellnessKey = GlobalKey<_WellnessTabState>();
  bool _medicationCanManage = false;
  bool _wellnessCanManage = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this)..addListener(_onTabChanged);
  }

  void _onTabChanged() {
    // TabController fires this listener mid-swipe too (indexIsChanging
    // stays true until the swipe settles) — only rebuild once settled,
    // since the FAB only needs to match whichever tab ends up
    // frontmost, not animate mid-swipe.
    if (!_tabController.indexIsChanging) setState(() {});
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  bool get _activeTabCanManage => _tabController.index == 0 ? _medicationCanManage : _wellnessCanManage;

  void _onFabPressed() {
    if (_tabController.index == 0) {
      _medicationKey.currentState?.openAddForm();
    } else {
      _wellnessKey.currentState?.openAddForm();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.careSchedulesScreenTitle),
        actions: const [LanguageSwitchButton(), AccessibilityToggleButton()],
        bottom: TabBar(
          controller: _tabController,
          tabs: [Tab(text: l10n.medicinesTabLabel), Tab(text: l10n.wellnessChecksTabLabel)],
        ),
      ),
      floatingActionButton:
          _activeTabCanManage ? FloatingActionButton(onPressed: _onFabPressed, child: const Icon(Icons.add)) : null,
      body: TabBarView(
        controller: _tabController,
        children: [
          _MedicationTab(
            key: _medicationKey,
            summary: widget.summary,
            onCanManageChanged: (value) => setState(() => _medicationCanManage = value),
          ),
          _WellnessTab(
            key: _wellnessKey,
            summary: widget.summary,
            onCanManageChanged: (value) => setState(() => _wellnessCanManage = value),
          ),
        ],
      ),
    );
  }
}

/// Medicines tab — was `medication_schedule_screen.dart`'s
/// `MedicationScreen`/`_MedicationScheduleScreenState` in full; only the
/// outer `Scaffold`/`AppBar`/`FloatingActionButton` were lifted up into
/// `CareSchedulesScreen` above. `openAddForm()` is the public entry
/// point the parent's shared FAB calls via `GlobalKey`.
///
/// Grounded in medication_contract.md:
///   GET    /dependents/{id}/medications?include_inactive=true
///   POST   /dependents/{id}/medications
///   PUT    /dependents/{id}/medications/{schedule_id}
/// `DELETE .../medications/{schedule_id}` exists too but has the exact
/// same effect as `PUT {active: false}` (both are a soft-off per the
/// contract) — this uses one Active switch for that rather than a
/// second control that does the same thing under a different name.
class _MedicationTab extends ConsumerStatefulWidget {
  const _MedicationTab({super.key, required this.summary, required this.onCanManageChanged});

  final DependentSummary summary;
  final ValueChanged<bool> onCanManageChanged;

  @override
  ConsumerState<_MedicationTab> createState() => _MedicationTabState();
}

class _MedicationTabState extends ConsumerState<_MedicationTab> {
  List<Map<String, dynamic>> _schedules = [];
  bool _canManage = false;
  bool _isLoading = true;
  String? _loadError;
  final Set<String> _pendingToggle = {};
  final Set<String> _pendingDelete = {};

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
      final response = await apiClient.get<Map<String, dynamic>>(
        '/dependents/${widget.summary.dependentId}/medications',
        queryParameters: {'include_inactive': true},
      );
      var canManage = widget.summary.isPrimary;
      if (!canManage) {
        final permsResponse =
            await apiClient.get<Map<String, dynamic>>('/dependents/${widget.summary.dependentId}/permissions/me');
        final modules = permsResponse.data?['modules'] as Map<String, dynamic>? ?? {};
        canManage = modules['medication_management'] == true;
      }
      if (!mounted) return;
      setState(() {
        _schedules = (response.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        _canManage = canManage;
      });
      widget.onCanManageChanged(_canManage);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadError = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleActive(Map<String, dynamic> schedule, bool active) async {
    final scheduleId = schedule['schedule_id'] as String;
    setState(() {
      _pendingToggle.add(scheduleId);
      schedule['active'] = active; // optimistic
    });
    try {
      await ref.read(apiClientProvider).put(
            '/dependents/${widget.summary.dependentId}/medications/$scheduleId',
            data: {'active': active},
          );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => schedule['active'] = !active); // revert
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_messageFor(e))));
    } finally {
      if (mounted) setState(() => _pendingToggle.remove(scheduleId));
    }
  }

  String _messageFor(ApiException e) {
    final l10n = AppLocalizations.of(context)!;
    if (e.code == 'MODULE_ACCESS_DENIED') return l10n.medicationManagementDeniedNote;
    return e.message;
  }

  // Bug fix (N-15, QA Retest debug-apk-1.8 v1.0): a medicine could only
  // be switched off (the Active switch above), never actually removed —
  // the class doc comment's own note that DELETE "has the exact same
  // effect as PUT {active: false}" is true for what the *Dependent's
  // schedule* does, but Sarim's finding is about the list never
  // shrinking: a Guardian who added a medicine by mistake, or whose
  // Dependent stopped taking it for good, had no way to get it off this
  // screen at all. The backend DELETE (204) already exists; this just
  // gives it a button, with a confirm dialog since it is irreversible
  // (unlike the switch).
  Future<void> _delete(Map<String, dynamic> schedule) async {
    final l10n = AppLocalizations.of(context)!;
    final scheduleId = schedule['schedule_id'] as String;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteMedicationScheduleConfirmTitle),
        content: Text(l10n.deleteMedicationScheduleConfirmBody(schedule['drug_name'] as String? ?? '')),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.cancelButton)),
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.deleteButtonLabel)),
        ],
      ),
    );
    if (shouldDelete != true || !mounted) return;
    setState(() => _pendingDelete.add(scheduleId));
    try {
      await ref.read(apiClientProvider).delete('/dependents/${widget.summary.dependentId}/medications/$scheduleId');
      if (!mounted) return;
      setState(() => _schedules.removeWhere((s) => s['schedule_id'] == scheduleId));
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.medicationScheduleDeletedSnackbar)));
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.code == 'MODULE_ACCESS_DENIED' ? _messageFor(e) : l10n.medicationScheduleDeleteFailedSnackbar),
      ));
    } finally {
      if (mounted) setState(() => _pendingDelete.remove(scheduleId));
    }
  }

  /// Public entry point the shared FAB in `CareSchedulesScreen` calls
  /// via this widget's `GlobalKey` when the Medicines tab is active.
  Future<void> openAddForm() => _openForm();

  Future<void> _openForm({Map<String, dynamic>? existing}) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _MedicationScheduleForm(existing: existing),
    );
    if (result == null || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    try {
      if (existing == null) {
        // Bug fix (2026-10-30, Sarim's N-01): was posting `result` as-is
        // ('time': a bare string) — POST /dependents/{id}/medications
        // needs 'times' as a list, which is why every add-medicine
        // attempt 422'd. This form still only has one time-of-day
        // picker (no UI for multiple doses a day), so this wraps that
        // single time in a one-element list rather than adding
        // multi-time support, which would be a bigger, un-asked-for
        // change. PUT below is deliberately left on singular 'time' —
        // same create-takes-a-list / update-takes-one-value split this
        // same contract family already uses in the Wellness tab's
        // `_openForm`, which was never reported broken, so there's no
        // reason to change it too.
        final createData = {...result, 'times': [result['time']]}..remove('time');
        await ref
            .read(apiClientProvider)
            .post('/dependents/${widget.summary.dependentId}/medications', data: createData);
      } else {
        await ref.read(apiClientProvider).put(
              '/dependents/${widget.summary.dependentId}/medications/${existing['schedule_id']}',
              data: result,
            );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.scheduleSavedSnackbar)));
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      final fallback = existing == null ? l10n.scheduleSaveFailedSnackbar : l10n.scheduleUpdateFailedSnackbar;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.code == 'MODULE_ACCESS_DENIED' ? _messageFor(e) : fallback)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Bug fix (2026-10-30): bottom-nav-bar overlap, see vitals_screen.dart.
    // Bug fix (UI-21 test-isolation): `TabBarView` can keep an adjacent
    // tab's widget subtree mounted (off-screen, within its scroll cache
    // extent) rather than disposing it the instant it's not the active
    // tab, which would otherwise let a widget finder in a test for ONE
    // tab accidentally also match the OTHER tab's same-typed widgets
    // (e.g. both tabs can have a `Switch`). This key lets tests scope a
    // finder to `find.descendant(of: find.byKey(medicinesTabKey), ...)`
    // instead of relying on there being exactly one of something in the
    // whole tree.
    return SafeArea(
      key: medicinesTabKey,
      bottom: true,
      top: false,
      child: RefreshIndicator(onRefresh: _load, child: _buildBody(l10n)),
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
    return ListView(
      // Bug fix (UI-24, Sarim's 2 Dec retest): the single shared
      // FloatingActionButton floats at the Scaffold's default position
      // (bottom-right, ~16 + 56px tall) regardless of which tab is active,
      // but this ListView's own bottom padding was a flat 16 — nowhere near
      // enough clearance, so the last card's trailing Switch/Delete button
      // could sit directly behind the FAB. Extra bottom padding reserves
      // room for it; the same fix applies to both tabs below since they
      // share the one FAB (see build()'s floatingActionButton).
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        if (!_canManage)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(l10n.medicationManagementDeniedNote, style: const TextStyle(color: HumsafarColors.muted)),
          ),
        if (_schedules.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(l10n.noMedicationSchedulesMessage, textAlign: TextAlign.center),
          )
        else
          // Bug fix (UI-21, Sarim's 1.9.5 design-vs-app pass): a medicine
          // with several times a day (this form still only has one
          // time-of-day picker per submission — see _openForm's doc
          // comment — so multiple doses are several schedule_id rows
          // sharing the same drug_name/dosage) used to render as that
          // many separate, identical-looking cards. Grouped here by
          // (drug_name, dosage) into one card per medicine, each
          // scheduled time listed inside it — the add/edit form itself
          // is unchanged, this is purely a list-rendering regroup. Each
          // time keeps its own Switch/Delete, since those act on one
          // schedule_id, not the whole medicine.
          ..._groupedSchedules().entries.map((group) {
            final rows = group.value;
            final first = rows.first;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Text(
                      '${first['drug_name']} · ${first['dosage']}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const Divider(height: 1),
                  ...rows.map((schedule) {
                    final scheduleId = schedule['schedule_id'] as String;
                    final days = (schedule['days'] as List<dynamic>?)?.cast<String>() ?? const <String>[];
                    final frequencyLabel = schedule['frequency'] == 'weekly'
                        ? '${l10n.weeklyLabel} (${days.map((d) => weekdayShortLabel(l10n, d)).join(', ')})'
                        : l10n.dailyLabel;
                    return ListTile(
                      onTap: _canManage ? () => _openForm(existing: schedule) : null,
                      // Bug fix (TC-3.15-03/04 regression during UI-21's
                      // first pass): these two were briefly split into a
                      // separate title/subtitle, but both existing tests
                      // assert on the combined string as ONE Text widget
                      // ('8:00 AM · Daily') — reverted to match, same
                      // single-Text shape the pre-UI-21 flat list always
                      // used for this part of each row.
                      title: Text('${formatHHMM(_scheduleTimeHHMM(schedule) ?? '00:00')} · $frequencyLabel'),
                      // (N-15 fix) delete alongside the existing on/off
                      // switch — see _delete's doc comment.
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: schedule['active'] as bool? ?? true,
                            onChanged: !_canManage || _pendingToggle.contains(scheduleId)
                                ? null
                                : (value) => _toggleActive(schedule, value),
                          ),
                          if (_canManage)
                            _pendingDelete.contains(scheduleId)
                                ? const Padding(
                                    padding: EdgeInsets.all(8),
                                    child:
                                        SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                                  )
                                : IconButton(
                                    icon: const Icon(Icons.delete_outline, color: HumsafarColors.muted),
                                    tooltip: l10n.deleteButtonLabel,
                                    onPressed: () => _delete(schedule),
                                  ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 4),
                ],
              ),
            );
          }),
      ],
    );
  }

  /// (UI-21 fix) See the `else` branch's doc comment above. A plain
  /// `Map` literal already preserves insertion order in Dart, so groups
  /// come out in the same order `_schedules` listed their first member —
  /// no sorting imposed that the backend didn't already choose.
  Map<String, List<Map<String, dynamic>>> _groupedSchedules() {
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final schedule in _schedules) {
      final key = '${schedule['drug_name']}\u0000${schedule['dosage']}';
      grouped.putIfAbsent(key, () => []).add(schedule);
    }
    return grouped;
  }
}

/// Localized short label for one of `schedule_helpers.dart`'s
/// `weekdayAbbreviations` ("mon".."sun") — shared by the Medicines tab's
/// list view and its add/edit form below. The Wellness checks tab has
/// no analogous use for this (wellness checks have no `days` field in
/// the contract, only medication schedules do).
/// Bug fix (2026-10-30, Sarim's N-01): reads a schedule's time whether
/// the backend returns the old singular `time` or the `times` list the
/// contract actually documents for this resource — see `_openForm()`
/// above for the matching write-side fix (`times: [timeStr]` instead of
/// `time: timeStr`, which is what made `POST /medications` 422 for every
/// Guardian trying to add a medicine). Defensive on purpose: this repo
/// has no local copy of `medication_contract.md` to confirm whether a
/// GET response was ever changed to match, so this reads either shape
/// instead of assuming one.
String? _scheduleTimeHHMM(Map<String, dynamic> schedule) {
  final time = schedule['time'] as String?;
  if (time != null) return time;
  final times = (schedule['times'] as List<dynamic>?)?.cast<String>();
  if (times != null && times.isNotEmpty) return times.first;
  return null;
}

String weekdayShortLabel(AppLocalizations l10n, String day) {
  switch (day) {
    case 'mon':
      return l10n.dayMonLabel;
    case 'tue':
      return l10n.dayTueLabel;
    case 'wed':
      return l10n.dayWedLabel;
    case 'thu':
      return l10n.dayThuLabel;
    case 'fri':
      return l10n.dayFriLabel;
    case 'sat':
      return l10n.daySatLabel;
    case 'sun':
      return l10n.daySunLabel;
    default:
      return day;
  }
}

class _MedicationScheduleForm extends StatefulWidget {
  const _MedicationScheduleForm({this.existing});

  final Map<String, dynamic>? existing;

  @override
  State<_MedicationScheduleForm> createState() => _MedicationScheduleFormState();
}

class _MedicationScheduleFormState extends State<_MedicationScheduleForm> {
  late final TextEditingController _drugController;
  late final TextEditingController _dosageController;
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);
  String _frequency = 'daily';
  final Set<String> _days = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _drugController = TextEditingController(text: existing?['drug_name'] as String? ?? '');
    _dosageController = TextEditingController(text: existing?['dosage'] as String? ?? '');
    if (existing != null) {
      final timeStr = _scheduleTimeHHMM(existing);
      final parts = timeStr?.split(':');
      if (parts != null && parts.length == 2) {
        final h = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        if (h != null && m != null) _time = TimeOfDay(hour: h, minute: m);
      }
      _frequency = existing['frequency'] as String? ?? 'daily';
      _days.addAll((existing['days'] as List<dynamic>?)?.cast<String>() ?? const <String>[]);
    }
  }

  @override
  void dispose() {
    _drugController.dispose();
    _dosageController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _save() {
    final l10n = AppLocalizations.of(context)!;
    if (_drugController.text.trim().isEmpty || _dosageController.text.trim().isEmpty) {
      setState(() => _error = l10n.fieldRequiredError);
      return;
    }
    if (_frequency == 'weekly' && _days.isEmpty) {
      setState(() => _error = l10n.weeklyDaysRequiredError);
      return;
    }
    final timeStr = '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';
    // Kept as a plain singular 'time' here — _openForm (the caller) is
    // the one that reshapes this into 'times': [timeStr] for a create
    // and leaves it as 'time' for an update, matching the POST-takes-a-
    // list / PUT-takes-one-value split this same contract family already
    // uses in the Wellness tab's `_openForm`. See that split's doc
    // comment there, and this tab's own `_openForm` above, for why a
    // single shared shape here would be wrong for one of the two calls.
    Navigator.of(context).pop({
      'drug_name': _drugController.text.trim(),
      'dosage': _dosageController.text.trim(),
      'time': timeStr,
      'frequency': _frequency,
      if (_frequency == 'weekly') 'days': _days.toList(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final timeStr = '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';
    // Bug fix (2026-10-30, final nav-bar-overlap sweep incl. pop-ups/
    // sheets): this only padded for the keyboard (viewInsets.bottom) and
    // never for the phone's own virtual nav bar (viewPadding.bottom) -
    // with the keyboard closed this sheet's bottom content sat right
    // against, or behind, the 3-button nav bar.
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.existing == null ? l10n.addMedicationScheduleTitle : l10n.editMedicationScheduleTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          TextField(controller: _drugController, decoration: InputDecoration(labelText: l10n.drugNameFieldLabel)),
          const SizedBox(height: 12),
          TextField(controller: _dosageController, decoration: InputDecoration(labelText: l10n.dosageFieldLabel)),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.timeFieldLabel),
            trailing: Text(formatHHMM(timeStr)),
            onTap: _pickTime,
          ),
          const SizedBox(height: 4),
          Text(l10n.frequencyFieldLabel, style: Theme.of(context).textTheme.bodyMedium),
          Row(
            children: [
              Expanded(
                child: RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.dailyLabel),
                  value: 'daily',
                  groupValue: _frequency,
                  onChanged: (value) => setState(() => _frequency = value!),
                ),
              ),
              Expanded(
                child: RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.weeklyLabel),
                  value: 'weekly',
                  groupValue: _frequency,
                  onChanged: (value) => setState(() => _frequency = value!),
                ),
              ),
            ],
          ),
          if (_frequency == 'weekly') ...[
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: weekdayAbbreviations.map((day) {
                final selected = _days.contains(day);
                return FilterChip(
                  label: Text(weekdayShortLabel(l10n, day)),
                  selected: selected,
                  onSelected: (value) => setState(() => value ? _days.add(day) : _days.remove(day)),
                );
              }).toList(),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: HumsafarColors.warning)),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancelButton))),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(onPressed: _save, child: Text(l10n.saveButtonLabel))),
            ],
          ),
        ],
      ),
    );
  }
}

/// Wellness checks tab — was `wellness_schedule_screen.dart`'s
/// `WellnessScheduleScreen`/`_WellnessScheduleScreenState` in full; only
/// the outer `Scaffold`/`AppBar`/`FloatingActionButton` were lifted up
/// into `CareSchedulesScreen` above. `openAddForm()` is the public entry
/// point the parent's shared FAB calls via `GlobalKey`.
///
/// Grounded in wellness_contract.md:
///   GET  /dependents/{id}/wellness-checks?include_inactive=true
///   POST /dependents/{id}/wellness-checks  — req `times` (1–3 "HH:MM"
///        strings) + `grace_period_min`; adds to the existing schedule
///        rather than replacing it (errors `WELLNESS_LIMIT_REACHED` at
///        4+ total, `WELLNESS_TIME_EXISTS` on a duplicate time) — so
///        this tab's "add" form posts exactly one new time at a time,
///        matching that incremental semantics rather than trying to
///        resend the whole list.
///   POST /dependents/{id}/wellness-checks/default-schedule — the
///        08:00/14:00/20:00 @ 30 min convenience shortcut; only offered
///        while the schedule is empty, since calling it with an
///        existing schedule just 409s (`SCHEDULE_ALREADY_EXISTS`) for
///        no benefit.
///   PUT  /dependents/{id}/wellness-checks/{wc_id} — time /
///        grace_period_min / active.
/// `DELETE .../wellness-checks/{wc_id}` exists too but is the same
/// soft-off `PUT {active: false}` already gives, so (as in the
/// Medicines tab) this uses one Active switch rather than two controls
/// for the same effect.
class _WellnessTab extends ConsumerStatefulWidget {
  const _WellnessTab({super.key, required this.summary, required this.onCanManageChanged});

  final DependentSummary summary;
  final ValueChanged<bool> onCanManageChanged;

  @override
  ConsumerState<_WellnessTab> createState() => _WellnessTabState();
}

class _WellnessTabState extends ConsumerState<_WellnessTab> {
  List<Map<String, dynamic>> _schedules = [];
  int _defaultGraceMinutes = 30;
  bool _canManage = false;
  bool _isLoading = true;
  String? _loadError;
  final Set<String> _pendingToggle = {};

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
      final response = await apiClient.get<Map<String, dynamic>>(
        '/dependents/${widget.summary.dependentId}/wellness-checks',
        queryParameters: {'include_inactive': true},
      );
      var canManage = widget.summary.isPrimary;
      if (!canManage) {
        final permsResponse =
            await apiClient.get<Map<String, dynamic>>('/dependents/${widget.summary.dependentId}/permissions/me');
        final modules = permsResponse.data?['modules'] as Map<String, dynamic>? ?? {};
        canManage = modules['emergency_alerts'] == true;
      }
      if (!mounted) return;
      setState(() {
        _schedules = (response.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        _defaultGraceMinutes = response.data?['default_grace_period_min'] as int? ?? 30;
        _canManage = canManage;
      });
      widget.onCanManageChanged(_canManage);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loadError = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleActive(Map<String, dynamic> schedule, bool active) async {
    final wcId = schedule['wc_id'] as String;
    setState(() {
      _pendingToggle.add(wcId);
      schedule['active'] = active; // optimistic
    });
    try {
      await ref
          .read(apiClientProvider)
          .put('/dependents/${widget.summary.dependentId}/wellness-checks/$wcId', data: {'active': active});
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => schedule['active'] = !active); // revert
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_messageFor(e))));
    } finally {
      if (mounted) setState(() => _pendingToggle.remove(wcId));
    }
  }

  String _messageFor(ApiException e) {
    final l10n = AppLocalizations.of(context)!;
    switch (e.code) {
      case 'MODULE_ACCESS_DENIED':
        return l10n.wellnessManagementDeniedNote;
      case 'WELLNESS_LIMIT_REACHED':
        return l10n.wellnessLimitReachedError;
      case 'WELLNESS_TIME_EXISTS':
        return l10n.wellnessTimeExistsError;
      default:
        return e.message;
    }
  }

  Future<void> _useDefaultSchedule() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await ref
          .read(apiClientProvider)
          .post('/dependents/${widget.summary.dependentId}/wellness-checks/default-schedule');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.scheduleSavedSnackbar)));
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_messageFor(e))));
    }
  }

  /// Public entry point the shared FAB in `CareSchedulesScreen` calls
  /// via this widget's `GlobalKey` when the Wellness checks tab is
  /// active.
  Future<void> openAddForm() => _openForm();

  Future<void> _openForm({Map<String, dynamic>? existing}) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _WellnessScheduleForm(existing: existing, defaultGraceMinutes: _defaultGraceMinutes),
    );
    if (result == null || !mounted) return;
    final l10n = AppLocalizations.of(context)!;
    try {
      if (existing == null) {
        await ref.read(apiClientProvider).post(
              '/dependents/${widget.summary.dependentId}/wellness-checks',
              data: {'times': [result['time']], 'grace_period_min': result['grace_period_min']},
            );
      } else {
        await ref.read(apiClientProvider).put(
              '/dependents/${widget.summary.dependentId}/wellness-checks/${existing['wc_id']}',
              data: {'time': result['time'], 'grace_period_min': result['grace_period_min']},
            );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.scheduleSavedSnackbar)));
      _load();
    } on ApiException catch (e) {
      if (!mounted) return;
      final fallback = existing == null ? l10n.scheduleSaveFailedSnackbar : l10n.scheduleUpdateFailedSnackbar;
      final mapped = _messageFor(e);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mapped == e.message ? fallback : mapped)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Bug fix (2026-10-30): bottom-nav-bar overlap, see vitals_screen.dart.
    // (UI-21 test-isolation) See the Medicines tab's matching comment —
    // same reasoning, same key purpose, other tab.
    return SafeArea(
      key: wellnessTabKey,
      bottom: true,
      top: false,
      child: RefreshIndicator(onRefresh: _load, child: _buildBody(l10n)),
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
    return ListView(
      // Bug fix (UI-24, Sarim's 2 Dec retest): the single shared
      // FloatingActionButton floats at the Scaffold's default position
      // (bottom-right, ~16 + 56px tall) regardless of which tab is active,
      // but this ListView's own bottom padding was a flat 16 — nowhere near
      // enough clearance, so the last card's trailing Switch/Delete button
      // could sit directly behind the FAB. Extra bottom padding reserves
      // room for it; the same fix applies to both tabs below since they
      // share the one FAB (see build()'s floatingActionButton).
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        if (!_canManage)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(l10n.wellnessManagementDeniedNote, style: const TextStyle(color: HumsafarColors.muted)),
          ),
        if (_schedules.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(l10n.noWellnessSchedulesMessage, textAlign: TextAlign.center),
          ),
          if (_canManage)
            Center(
              child: OutlinedButton(onPressed: _useDefaultSchedule, child: Text(l10n.useDefaultScheduleButton)),
            ),
        ] else
          ..._schedules.map((schedule) {
            final wcId = schedule['wc_id'] as String;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                onTap: _canManage ? () => _openForm(existing: schedule) : null,
                title: Text(formatHHMM(schedule['time'] as String)),
                subtitle: Text(l10n.gracePeriodMinutesMessage(schedule['grace_period_min'] as int)),
                trailing: Switch(
                  value: schedule['active'] as bool? ?? true,
                  onChanged: !_canManage || _pendingToggle.contains(wcId)
                      ? null
                      : (value) => _toggleActive(schedule, value),
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _WellnessScheduleForm extends StatefulWidget {
  const _WellnessScheduleForm({this.existing, required this.defaultGraceMinutes});

  final Map<String, dynamic>? existing;
  final int defaultGraceMinutes;

  @override
  State<_WellnessScheduleForm> createState() => _WellnessScheduleFormState();
}

class _WellnessScheduleFormState extends State<_WellnessScheduleForm> {
  late TimeOfDay _time;
  late final TextEditingController _graceController;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _time = const TimeOfDay(hour: 8, minute: 0);
    if (existing != null) {
      final parts = (existing['time'] as String?)?.split(':');
      if (parts != null && parts.length == 2) {
        final h = int.tryParse(parts[0]);
        final m = int.tryParse(parts[1]);
        if (h != null && m != null) _time = TimeOfDay(hour: h, minute: m);
      }
    }
    _graceController = TextEditingController(
      text: (existing?['grace_period_min'] as int? ?? widget.defaultGraceMinutes).toString(),
    );
  }

  @override
  void dispose() {
    _graceController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  void _save() {
    final grace = int.tryParse(_graceController.text.trim()) ?? widget.defaultGraceMinutes;
    final timeStr = '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';
    Navigator.of(context).pop({'time': timeStr, 'grace_period_min': grace});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final timeStr = '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}';
    // Bug fix (2026-10-30, final nav-bar-overlap sweep incl. pop-ups/
    // sheets): this only padded for the keyboard (viewInsets.bottom) and
    // never for the phone's own virtual nav bar (viewPadding.bottom) -
    // with the keyboard closed this sheet's bottom content sat right
    // against, or behind, the 3-button nav bar.
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: 16 + MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).viewPadding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.existing == null ? l10n.addWellnessCheckTitle : l10n.editWellnessCheckTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.timeFieldLabel),
            trailing: Text(formatHHMM(timeStr)),
            onTap: _pickTime,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _graceController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.gracePeriodFieldLabel),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancelButton))),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton(onPressed: _save, child: Text(l10n.saveButtonLabel))),
            ],
          ),
        ],
      ),
    );
  }
}
