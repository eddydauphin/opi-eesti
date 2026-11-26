import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opi_eesti/app_scope.dart';
import 'package:opi_eesti/models/course.dart';
import 'package:opi_eesti/models/exercise.dart';
import 'package:opi_eesti/services/progress_store.dart';
import 'package:opi_eesti/services/settings_store.dart';
import 'package:opi_eesti/services/tts_service.dart';
import 'package:opi_eesti/services/update_checker.dart';
import 'package:opi_eesti/widgets/exercises/build_sentence_view.dart';

void main() {
  testWidgets('tapped words appear in tap order and return to their slot', (tester) async {
    final ex = BuildSentenceExercise(
      prompt: 'Translate',
      wordKeys: const [],
      source: 'Head ööd ja nägemist!',
      answerTokens: const ['Good', 'night', 'and', 'see', 'you'],
      bank: const ['four', 'am', 'and', 'apple', 'you', 'see', 'Good', 'night'],
      acceptedAnswers: const ['Good night and see you!'],
      speakText: null,
    );
    var chosen = <int>[];
    late StateSetter setOuter;
    await tester.pumpWidget(MaterialApp(
      home: AppScope(
        course: Course(title: '', language: 'et', learnerLanguages: const ['en'], units: const []),
        progress: ProgressStore(),
        settings: SettingsStore(language: 'en'),
        tts: TtsService(),
        updates: UpdateChecker(fetchRemoteSha: () async => null),
        child: Scaffold(
          body: StatefulBuilder(builder: (context, setState) {
            setOuter = setState;
            return BuildSentenceView(
              exercise: ex,
              chosen: chosen,
              locked: false,
              onChosenChanged: (c) => setState(() => chosen = c),
            );
          }),
        ),
      ),
    ));

    final bankBefore = tester.getTopLeft(find.text('Good').last);
    for (final word in ['Good', 'night', 'and', 'see', 'you']) {
      await tester.tap(find.text(word).last);
      await tester.pump();
    }
    // The bank must stay where it was: a moving bank makes taps land on the
    // wrong chip.
    expect(tester.getTopLeft(find.text('Good').last), bankBefore);
    expect(chosen.map((i) => ex.bank[i]).toList(), ['Good', 'night', 'and', 'see', 'you']);

    // Tap a chosen word in the answer row: it goes back to the bank.
    await tester.tap(find.text('and').first);
    await tester.pump();
    expect(chosen.map((i) => ex.bank[i]).toList(), ['Good', 'night', 'see', 'you']);
    setOuter(() {});
  });
}
