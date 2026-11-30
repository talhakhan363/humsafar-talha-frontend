import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:humsafar_frontend/core/guardian/dependent_summary.dart';
import 'package:humsafar_frontend/core/network/api_exception.dart';
import 'package:humsafar_frontend/features/guardian/screens/care_schedules_screen.dart';

import '../../support/fake_api_client.dart';
import '../../support/widget_test_harness.dart';

/// TC-3.15-03..19 — Task 3.15's Guardian-side Medication/Wellness check
/// schedule screen.
///
/// Bug fix (UI-21): this file replaces medication_schedule_screen_test.dart
/// and wellness_schedule_screen_test.dart, which each tested their own
/// standalone screen/route. Both screens were merged into one tabbed
/// `CareSchedulesScreen` (see care_schedules_screen.dart's doc comment),
/// so every test here goes through that screen instead — the Medicines
/// tab is active by default (TC-3.15-03..11, unchanged behaviour), and
/// each Wellness check test (TC-3.15-12..19) first taps the "Wellness
/// checks" tab, matching how a real user would reach it now.
///
/// Two things that weren't a concern for two separate screens/tests need
/// care now that both tabs share one `CareSchedulesScreen` (and one
/// `FakeApiClient`):
///  - `TabBarView` can keep an adjacent (inactive) tab's widgets mounted
///    off-screen rather than disposing them immediately — so a bare
///    `find.byType(Switch)` could match a stray Switch left over in the
///    OTHER tab. Every Switch lookup below is scoped with
///    `find.descendant(of: find.byKey(medicinesTabKey/wellnessTabKey),
///    ...)` for that reason — see those keys' doc comment in
///    care_schedules_screen.dart.
///  - Because the inactive tab may run its own `_load()` in the
///    background regardless of which tab a test is "about", `fakeGet`
///    below always answers EVERY resource path (medications,
///    wellness-checks, permissions/me) with a correctly-shaped response
///    — never just the one path the test cares about — so the other
///    tab's own load can't crash on a missing field (e.g. a medication
///    map has no `grace_period_min`, which the Wellness tab's list
///    rendering reads unconditionally). For the same reason, GET-count
///    assertions are relative (before/after an action) rather than
///    hardcoded absolutes, since they'd otherwise depend on exactly how
///    many background GETs the other tab happened to make.
void main() {
  const primarySummary = DependentSummary(
    dependentId: 'dep-1',
    email: 'dep@example.com',
    phone: '03001234567',
    myRole: 'primary',
    kycStatus: 'verified',
    accountActive: true,
  );
  const secondarySummary = DependentSummary(
    dependentId: 'dep-1',
    email: 'dep@example.com',
    phone: '03001234567',
    myRole: 'secondary',
    kycStatus: 'verified',
    accountActive: true,
  );

  final dailySchedule = {
    'schedule_id': 'ms-1',
    'drug_name': 'Panadol',
    'dosage': '500mg',
    'time': '08:00',
    'frequency': 'daily',
    'active': true,
  };

  final weeklySchedule = {
    'schedule_id': 'ms-2',
    'drug_name': 'Vitamin D',
    'dosage': '1 tablet',
    'time': '20:00',
    'frequency': 'weekly',
    'days': ['mon', 'wed', 'fri'],
    'active': true,
  };

  final morningCheck = {
    'wc_id': 'wc-1',
    'time': '08:00',
    'grace_period_min': 30,
    'active': true,
  };

  /// Builds a `getHandler` that answers every resource path this screen's
  /// two tabs can call — see the file doc comment above for why both
  /// must always be answered, not just the one a given test is "about".
  dynamic Function(String) fakeGet({
    List<Map<String, dynamic>> medications = const [],
    List<Map<String, dynamic>> wellnessChecks = const [],
    int defaultGraceMinutes = 30,
    Map<String, dynamic>? permissionsModules,
  }) {
    return (path) {
      if (path.contains('permissions/me')) {
        return {'guardian_role': 'secondary', 'modules': permissionsModules ?? <String, dynamic>{}};
      }
      if (path.contains('wellness-checks')) {
        return {'items': wellnessChecks, 'default_grace_period_min': defaultGraceMinutes};
      }
      return {'items': medications};
    };
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    required FakeApiClient fakeClient,
    required DependentSummary summary,
  }) async {
    await tester.pumpWidget(wrapWithRouter(
      fakeClient: fakeClient,
      initialLocation: '/guardian/care-schedules-under-test',
      routes: [
        GoRoute(
          path: '/guardian/care-schedules-under-test',
          builder: (context, state) => CareSchedulesScreen(summary: summary),
        ),
      ],
    ));
    await tester.pumpAndSettle();
  }

  Future<void> openWellnessTab(WidgetTester tester) async {
    await tester.tap(find.text('Wellness checks'));
    await tester.pumpAndSettle();
  }

  Finder switchIn(Key tabKey) => find.descendant(of: find.byKey(tabKey), matching: find.byType(Switch));

  // -- Medicines tab (TC-3.15-03..11; active by default, no tab tap needed) --

  testWidgets('TC-3.15-03: Primary sees a daily schedule formatted as "time · Daily"', (tester) async {
    final fakeClient = FakeApiClient(getHandler: fakeGet(medications: [dailySchedule]));
    await pumpScreen(tester, fakeClient: fakeClient, summary: primarySummary);

    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Panadol · 500mg'), findsOneWidget);
    expect(find.text('8:00 AM · Daily'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-04: a weekly schedule shows its days, abbreviated and localized', (tester) async {
    final fakeClient = FakeApiClient(getHandler: fakeGet(medications: [weeklySchedule]));
    await pumpScreen(tester, fakeClient: fakeClient, summary: primarySummary);

    expect(find.text('Vitamin D · 1 tablet'), findsOneWidget);
    expect(find.text('8:00 PM · Weekly (Mon, Wed, Fri)'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-05: a Secondary without medication_management sees a read-only screen', (tester) async {
    final fakeClient = FakeApiClient(
      getHandler: fakeGet(medications: [dailySchedule], permissionsModules: {'medication_management': false}),
    );
    await pumpScreen(tester, fakeClient: fakeClient, summary: secondarySummary);

    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.text("You don't have permission to manage medicines. Ask the Primary Guardian."), findsOneWidget);
    expect(tester.widget<Switch>(switchIn(medicinesTabKey)).onChanged, isNull);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-06: a Secondary WITH medication_management can add and toggle', (tester) async {
    final fakeClient = FakeApiClient(
      getHandler: fakeGet(medications: [dailySchedule], permissionsModules: {'medication_management': true}),
    );
    await pumpScreen(tester, fakeClient: fakeClient, summary: secondarySummary);

    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text("You don't have permission to manage medicines. Ask the Primary Guardian."), findsNothing);
    expect(tester.widget<Switch>(switchIn(medicinesTabKey)).onChanged, isNotNull);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-07: toggling a schedule off PUTs active:false and keeps the new value', (tester) async {
    final fakeClient = FakeApiClient(
      getHandler: fakeGet(medications: [Map<String, dynamic>.from(dailySchedule)]),
      putHandler: (_) => <String, dynamic>{},
    );
    await pumpScreen(tester, fakeClient: fakeClient, summary: primarySummary);

    await tester.tap(switchIn(medicinesTabKey));
    await tester.pumpAndSettle();

    expect(fakeClient.putCalls, 1);
    expect(fakeClient.lastPutPath, '/dependents/dep-1/medications/ms-1');
    expect(fakeClient.lastPutData, {'active': false});
    expect(tester.widget<Switch>(switchIn(medicinesTabKey)).value, isFalse);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-08: a failed toggle reverts the switch and shows the mapped message', (tester) async {
    final fakeClient = FakeApiClient(
      getHandler: fakeGet(medications: [Map<String, dynamic>.from(dailySchedule)]),
      putError: const ApiException(code: 'MODULE_ACCESS_DENIED', message: 'raw message should not show'),
    );
    await pumpScreen(tester, fakeClient: fakeClient, summary: primarySummary);

    await tester.tap(switchIn(medicinesTabKey));
    await tester.pumpAndSettle();

    expect(tester.widget<Switch>(switchIn(medicinesTabKey)).value, isTrue);
    expect(find.text("You don't have permission to manage medicines. Ask the Primary Guardian."), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-09: Add form — empty required fields block Save with an inline error, no POST',
      (tester) async {
    final fakeClient = FakeApiClient(getHandler: fakeGet());
    await pumpScreen(tester, fakeClient: fakeClient, summary: primarySummary);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('This field is required'), findsOneWidget);
    expect(fakeClient.postCalls, 0);
    expect(find.text('Add medicine'), findsOneWidget); // sheet is still open

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-10: Add form — weekly with no day selected blocks Save, no POST', (tester) async {
    final fakeClient = FakeApiClient(getHandler: fakeGet());
    await pumpScreen(tester, fakeClient: fakeClient, summary: primarySummary);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Medicine name'), 'Aspirin');
    await tester.enterText(find.widgetWithText(TextField, 'Dosage'), '100mg');
    await tester.tap(find.text('Weekly'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Pick at least one day for a weekly schedule.'), findsOneWidget);
    expect(fakeClient.postCalls, 0);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-11: Add form — a valid daily entry POSTs the right body and refreshes the list',
      (tester) async {
    final fakeClient = FakeApiClient(getHandler: fakeGet(), postHandler: (_) => <String, dynamic>{});
    await pumpScreen(tester, fakeClient: fakeClient, summary: primarySummary);
    // Bug fix (UI-21 test-isolation): a hardcoded absolute GET count here
    // (as the pre-merge test used) now depends on exactly how eagerly
    // TabBarView mounts the OTHER (Wellness) tab, which shares this same
    // fakeClient and fires its own GET on its own initState — not a
    // detail this test should be coupled to. A relative count (before vs
    // after the save) verifies the thing this test actually cares about
    // ("_load() ran again after the save") regardless of that detail.
    final getCallsBeforeSave = fakeClient.getCalls;

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Medicine name'), 'Aspirin');
    await tester.enterText(find.widgetWithText(TextField, 'Dosage'), '100mg');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
    await tester.pumpAndSettle();

    expect(fakeClient.postCalls, 1);
    expect(fakeClient.lastPostPath, '/dependents/dep-1/medications');
    expect(fakeClient.lastPostData, {'drug_name': 'Aspirin', 'dosage': '100mg', 'frequency': 'daily', 'times': ['08:00']});
    expect(find.text('Saved.'), findsOneWidget);
    expect(fakeClient.getCalls, getCallsBeforeSave + 1); // _load() ran again after the save

    await tester.pumpWidget(const SizedBox());
  });

  // -- Wellness checks tab (TC-3.15-12..19; each taps the tab first) --

  testWidgets('TC-3.15-12: an empty schedule (Primary) offers the default-schedule shortcut', (tester) async {
    final fakeClient = FakeApiClient(getHandler: fakeGet());
    await pumpScreen(tester, fakeClient: fakeClient, summary: primarySummary);
    await openWellnessTab(tester);

    expect(find.text('No wellness check times scheduled yet.'), findsOneWidget);
    expect(find.text('Use default schedule (8am, 2pm, 8pm)'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-13: tapping the default-schedule shortcut posts to default-schedule and refreshes',
      (tester) async {
    final fakeClient = FakeApiClient(getHandler: fakeGet(), postHandler: (_) => <String, dynamic>{});
    await pumpScreen(tester, fakeClient: fakeClient, summary: primarySummary);
    await openWellnessTab(tester);
    // See TC-3.15-11's comment: a relative count sidesteps depending on
    // exactly how many GETs the Medicines tab's own load contributed.
    final getCallsBeforeSave = fakeClient.getCalls;

    await tester.tap(find.text('Use default schedule (8am, 2pm, 8pm)'));
    await tester.pumpAndSettle();

    expect(fakeClient.postCalls, 1);
    expect(fakeClient.lastPostPath, '/dependents/dep-1/wellness-checks/default-schedule');
    expect(find.text('Saved.'), findsOneWidget);
    expect(fakeClient.getCalls, getCallsBeforeSave + 1);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-14: a failed default-schedule call shows the raw server message (no mapping to apply)',
      (tester) async {
    final fakeClient = FakeApiClient(
      getHandler: fakeGet(),
      postError: const ApiException(code: 'unexpected_error', message: 'Something odd happened.'),
    );
    await pumpScreen(tester, fakeClient: fakeClient, summary: primarySummary);
    await openWellnessTab(tester);

    await tester.tap(find.text('Use default schedule (8am, 2pm, 8pm)'));
    await tester.pumpAndSettle();

    expect(find.text('Something odd happened.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-15: a Secondary without emergency_alerts sees a read-only screen, no shortcut either',
      (tester) async {
    final fakeClient = FakeApiClient(
      getHandler: fakeGet(wellnessChecks: [morningCheck], permissionsModules: {'emergency_alerts': false}),
    );
    await pumpScreen(tester, fakeClient: fakeClient, summary: secondarySummary);
    await openWellnessTab(tester);

    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.text("You don't have permission to manage wellness checks. Ask the Primary Guardian."),
        findsOneWidget);
    expect(tester.widget<Switch>(switchIn(wellnessTabKey)).onChanged, isNull);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-16: a Secondary WITH emergency_alerts can add and toggle', (tester) async {
    final fakeClient = FakeApiClient(
      getHandler: fakeGet(wellnessChecks: [morningCheck], permissionsModules: {'emergency_alerts': true}),
    );
    await pumpScreen(tester, fakeClient: fakeClient, summary: secondarySummary);
    await openWellnessTab(tester);

    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text("You don't have permission to manage wellness checks. Ask the Primary Guardian."), findsNothing);
    expect(tester.widget<Switch>(switchIn(wellnessTabKey)).onChanged, isNotNull);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-17: toggling a check off PUTs active:false', (tester) async {
    final fakeClient = FakeApiClient(
      getHandler: fakeGet(wellnessChecks: [Map<String, dynamic>.from(morningCheck)]),
      putHandler: (_) => <String, dynamic>{},
    );
    await pumpScreen(tester, fakeClient: fakeClient, summary: primarySummary);
    await openWellnessTab(tester);

    await tester.tap(switchIn(wellnessTabKey));
    await tester.pumpAndSettle();

    expect(fakeClient.putCalls, 1);
    expect(fakeClient.lastPutPath, '/dependents/dep-1/wellness-checks/wc-1');
    expect(fakeClient.lastPutData, {'active': false});
    expect(tester.widget<Switch>(switchIn(wellnessTabKey)).value, isFalse);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-18: Add form — WELLNESS_LIMIT_REACHED shows the mapped message, not the generic fallback',
      (tester) async {
    final fakeClient = FakeApiClient(
      getHandler: fakeGet(),
      postError: const ApiException(code: 'WELLNESS_LIMIT_REACHED', message: 'raw message should not show'),
    );
    await pumpScreen(tester, fakeClient: fakeClient, summary: primarySummary);
    await openWellnessTab(tester);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('You can have at most 3 wellness check times.'), findsOneWidget);
    expect(find.text('raw message should not show'), findsNothing);
    expect(find.text("Couldn't save. Try again."), findsNothing);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('TC-3.15-19: Add form — a valid new time POSTs the right body and refreshes the list', (tester) async {
    final fakeClient = FakeApiClient(getHandler: fakeGet(), postHandler: (_) => <String, dynamic>{});
    await pumpScreen(tester, fakeClient: fakeClient, summary: primarySummary);
    await openWellnessTab(tester);
    final getCallsBeforeSave = fakeClient.getCalls;

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save'));
    await tester.pumpAndSettle();

    expect(fakeClient.postCalls, 1);
    expect(fakeClient.lastPostPath, '/dependents/dep-1/wellness-checks');
    expect(fakeClient.lastPostData, {'times': ['08:00'], 'grace_period_min': 30});
    expect(find.text('Saved.'), findsOneWidget);
    expect(fakeClient.getCalls, getCallsBeforeSave + 1);

    await tester.pumpWidget(const SizedBox());
  });
}
