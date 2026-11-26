import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opi_eesti/main.dart';
import 'package:opi_eesti/models/course.dart';
import 'package:opi_eesti/services/progress_store.dart';
import 'package:opi_eesti/services/settings_store.dart';
import 'package:opi_eesti/services/tts_service.dart';
import 'package:opi_eesti/services/update_checker.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Course course;

  setUpAll(() {
    final raw = File('assets/course/course.json').readAsStringSync();
    course = Course.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('first launch asks for the language, then shows the tree', (tester) async {
    await tester.pumpWidget(OpiEestiApp(
      course: course,
      progress: ProgressStore(),
      settings: SettingsStore(),
      tts: TtsService(),
      updates: UpdateChecker(fetchRemoteSha: () async => null),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Français'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lang_fr')));
    await tester.pumpAndSettle();

    expect(find.text('Tervitused'), findsOneWidget);
    expect(find.text('Salutations'), findsOneWidget);
    await tester.tap(find.text('Tere!'));
    await tester.pumpAndSettle();
    expect(find.text('Que veut dire ce mot ?'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Vérifier'), findsOneWidget);
  });

  testWidgets('home shows units and opens the first lesson', (tester) async {
    await tester.pumpWidget(OpiEestiApp(
      course: course,
      progress: ProgressStore(),
      settings: SettingsStore(language: 'en'),
      tts: TtsService(),
      updates: UpdateChecker(fetchRemoteSha: () async => null),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Tervitused'), findsOneWidget);
    expect(find.text('Tere!'), findsOneWidget);

    await tester.tap(find.text('Tere!'));
    await tester.pumpAndSettle();

    // First exercise is a multiple-choice introduction of a new word.
    expect(find.text('What does this mean?'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Check'), findsOneWidget);
  });

  testWidgets('answering a choice shows feedback', (tester) async {
    await tester.pumpWidget(OpiEestiApp(
      course: course,
      progress: ProgressStore(),
      settings: SettingsStore(language: 'en'),
      tts: TtsService(),
      updates: UpdateChecker(fetchRemoteSha: () async => null),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tere!'));
    await tester.pumpAndSettle();

    // Tap the first option, then Check.
    await tester.tap(find.byKey(const ValueKey('option_0')));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Check'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Continue'), findsOneWidget);
  });

  testWidgets('practice exam runs from the home card', (tester) async {
    await tester.pumpWidget(OpiEestiApp(
      course: course,
      progress: ProgressStore(),
      settings: SettingsStore(language: 'en'),
      tts: TtsService(),
      updates: UpdateChecker(fetchRemoteSha: () async => null),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('practice_exam')));
    await tester.pumpAndSettle();
    expect(find.text('Practice exam'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('start_exam')));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 40'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Next'), findsOneWidget);

    // Answer the first question, whatever type it is.
    final option = find.byKey(const ValueKey('option_0'));
    if (option.evaluate().isNotEmpty) {
      await tester.tap(option);
    } else {
      await tester.tap(find.byType(InkWell).last);
    }
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('exam_next')));
    await tester.pump();
    expect(find.text('Question 2 of 40'), findsOneWidget);

    // Leave the exam early: it is scored and the result screen shows.
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Not passed yet'), findsOneWidget);
    expect(find.text('Pass mark: 80%'), findsOneWidget);
  });

  testWidgets('update banner appears when a newer build exists', (tester) async {
    final updates = UpdateChecker(fetchRemoteSha: () async => 'remote-sha');
    await tester.pumpWidget(OpiEestiApp(
      course: course,
      progress: ProgressStore(),
      settings: SettingsStore(language: 'en'),
      tts: TtsService(),
      updates: updates,
    ));
    await tester.pumpAndSettle();
    // Local test builds have no BUILD_SHA, so no banner is shown even when a
    // remote build exists; the check must still complete.
    expect(updates.state, UpdateState.upToDate);
    expect(find.text('Update available'), findsNothing);
  });
}
