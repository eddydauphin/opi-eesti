import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:opi_eesti/models/course.dart';
import 'package:opi_eesti/models/exercise.dart';
import 'package:opi_eesti/models/progress.dart';
import 'package:opi_eesti/services/exam_session.dart';
import 'package:opi_eesti/services/exercise_generator.dart';
import 'package:opi_eesti/services/lesson_session.dart';
import 'package:opi_eesti/services/text_utils.dart';

void main() {
  late Course course;

  setUpAll(() {
    final raw = File('assets/course/course.json').readAsStringSync();
    course = Course.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  });

  group('answer normalisation', () {
    test('ignores case, punctuation and spacing but keeps diacritics', () {
      expect(answersMatch('tere,  Kuidas läheb', ['Tere, kuidas läheb?']), isTrue);
      expect(answersMatch('tere kuidas laheb', ['Tere, kuidas läheb?']), isFalse);
      expect(answersMatch("I don't understand", ['I do not understand', "I don't understand"]), isTrue);
    });

    test('tokenize drops punctuation', () {
      expect(tokenize('Tere, kuidas läheb?'), ['Tere', 'kuidas', 'läheb']);
    });
  });

  group('exercise generator', () {
    test('builds a full lesson with every exercise type', () {
      final gen = ExerciseGenerator(course, random: Random(1));
      final ex = gen.forLesson(course.lessons.first);
      expect(ex.whereType<ChoiceExercise>(), isNotEmpty);
      expect(ex.whereType<BuildSentenceExercise>(), isNotEmpty);
      expect(ex.whereType<ListenTypeExercise>(), isNotEmpty);
      expect(ex.whereType<MatchPairsExercise>(), isNotEmpty);
    });

    test('choice exercises have four distinct options including the answer', () {
      final gen = ExerciseGenerator(course, random: Random(2));
      for (final lesson in course.lessons) {
        for (final ex in gen.forLesson(lesson).whereType<ChoiceExercise>()) {
          expect(ex.options.length, 4);
          expect(ex.options.toSet().length, 4);
          expect(ex.correctIndex, inInclusiveRange(0, 3));
        }
      }
    });

    test('word bank contains the whole answer plus distractors', () {
      final gen = ExerciseGenerator(course, random: Random(3));
      for (final lesson in course.lessons) {
        for (final ex in gen.forLesson(lesson).whereType<BuildSentenceExercise>()) {
          expect(ex.bank.length, greaterThan(ex.answerTokens.length));
          for (final t in ex.answerTokens) {
            expect(ex.bank, contains(t));
          }
          expect(LessonSession.checkBuild(ex, ex.answerTokens), isTrue);
        }
      }
    });

    test('no distractor is a synonym of the answer', () {
      for (final lang in ['en', 'fr', 'es']) {
        final gen = ExerciseGenerator(course, lang: lang, random: Random(11));
        for (final lesson in course.lessons) {
          for (final ex in gen.forLesson(lesson)) {
            if (ex is ChoiceExercise) {
              final word = course.wordByEt(ex.wordKeys.first)!;
              final accepted = word.accepted(lang).map(normalizeAnswer).toSet();
              for (var i = 0; i < ex.options.length; i++) {
                if (i == ex.correctIndex) continue;
                final opt = ex.options[i];
                final other = course.wordByEt(opt);
                final meanings = other != null
                    ? other.accepted(lang).map(normalizeAnswer)
                    : [normalizeAnswer(opt)];
                expect(meanings.any(accepted.contains), isFalse,
                    reason: '$lang ${lesson.id}: "${ex.question}" offers "$opt" next to "${word.et}"');
              }
            } else if (ex is MatchPairsExercise) {
              final meanings = ex.pairs.map((p) => normalizeAnswer(p.$2)).toList();
              expect(meanings.toSet().length, meanings.length, reason: '$lang ${lesson.id}');
            }
          }
        }
      }
    });

    test('listening can be left out', () {
      final gen = ExerciseGenerator(course, random: Random(4));
      final ex = gen.forLesson(course.lessons.first, includeListening: false);
      expect(ex.whereType<ListenTypeExercise>(), isEmpty);
    });

    test('review session uses the requested words', () {
      final gen = ExerciseGenerator(course, random: Random(5));
      final ex = gen.forReview(['tere', 'aitäh', 'jah']);
      expect(ex, isNotEmpty);
      final keys = ex.expand((e) => e.wordKeys).toSet();
      expect(keys, containsAll(['tere', 'aitäh', 'jah']));
    });

    test('generates valid exercises in French and Spanish too', () {
      for (final lang in ['fr', 'es']) {
        final gen = ExerciseGenerator(course, lang: lang, random: Random(7));
        for (final lesson in course.lessons) {
          final exercises = gen.forLesson(lesson);
          for (final ex in exercises) {
            switch (ex) {
              case ChoiceExercise():
                expect(ex.options.toSet().length, 4, reason: '$lang ${lesson.id} ${ex.question}');
              case BuildSentenceExercise():
                expect(LessonSession.checkBuild(ex, ex.answerTokens), isTrue,
                    reason: '$lang ${lesson.id} ${ex.source}');
              case ListenTypeExercise():
                expect(ex.translation, isNotEmpty);
              case MatchPairsExercise():
                expect(ex.pairs.map((p) => p.$2).toSet().length, ex.pairs.length);
            }
          }
        }
      }
      final fr = ExerciseGenerator(course, lang: 'fr', random: Random(8))
          .forLesson(course.lessons.first)
          .whereType<ChoiceExercise>()
          .first;
      expect(fr.prompt, 'Que veut dire ce mot ?');
    });
  });

  group('lesson session', () {
    test('French answers are checked against French alternatives', () {
      final s = course.lessons.first.sentences
          .firstWhere((s) => s.et == 'Tere, kuidas läheb?');
      expect(answersMatch('salut ça va', s.accepted('fr')), isTrue);
      expect(answersMatch('hola que tal', s.accepted('es')), isFalse);
      expect(answersMatch('Hola, ¿qué tal?', s.accepted('es')), isTrue);
    });

    test('wrong answers are repeated until correct', () {
      final gen = ExerciseGenerator(course, random: Random(6));
      final session = LessonSession(gen.forLesson(course.lessons.first), lessonId: 'u1l1');
      final first = session.current!;
      session.submit(correct: false);
      expect(session.mistakes, 1);
      expect(session.progress, 0);
      var steps = 0;
      while (!session.isFinished) {
        session.submit(correct: true);
        steps++;
      }
      expect(steps, session.totalExercises);
      expect(session.wordResults[first.wordKeys.first], isFalse);
      expect(session.xpEarned, 10);
    });

    test('perfect lesson earns the bonus', () {
      final session = LessonSession([
        ChoiceExercise(prompt: '', wordKeys: ['tere'], question: 'tere', options: ['a', 'hello'], correctIndex: 1, speakText: null),
      ], lessonId: 'x');
      session.submit(correct: true);
      expect(session.isFinished, isTrue);
      expect(session.xpEarned, 15);
      expect(session.accuracy, 1);
    });
  });

  group('exam', () {
    test('exam draws 40 questions from every unit in each language', () {
      for (final lang in ['en', 'fr', 'es']) {
        final gen = ExerciseGenerator(course, lang: lang, random: Random(21));
        final qs = gen.forExam();
        expect(qs.length, 40);
        expect(qs.whereType<ChoiceExercise>().length, 30);
        expect(qs.whereType<BuildSentenceExercise>().length, 10);
        final unitsCovered = <String>{};
        for (final q in qs) {
          for (final k in q.wordKeys) {
            final lesson = course.lessons.firstWhere((l) => l.words.any((w) => w.et == k),
                orElse: () => course.lessons.first);
            unitsCovered.add(course.unitOfLesson(lesson.id)!.id);
          }
        }
        expect(unitsCovered.length, course.units.length, reason: lang);
      }
    });

    test('scores, passes and lists mistakes', () {
      final gen = ExerciseGenerator(course, random: Random(22));
      final start = DateTime(2026, 1, 1, 10);
      final s = ExamSession(gen.forExam(), timeLimit: const Duration(minutes: 20), passMark: 80, startedAt: start);
      expect(s.remaining(start.add(const Duration(minutes: 5))), const Duration(minutes: 15));
      expect(s.remaining(start.add(const Duration(minutes: 25))), Duration.zero);
      var i = 0;
      while (!s.finished) {
        // Get 34 of 40 right (85%).
        s.answer(correct: i < 34, given: 'x');
        i++;
      }
      expect(s.answeredCount, 40);
      expect(s.correctCount, 34);
      expect(s.scorePercent, 85);
      expect(s.passed, isTrue);
      expect(s.mistakes.length, 6);
      expect(s.mistakes.first.expected, isNotEmpty);
    });

    test('an early finish counts unanswered questions as wrong', () {
      final gen = ExerciseGenerator(course, random: Random(23));
      final s = ExamSession(gen.forExam(), timeLimit: const Duration(minutes: 20));
      s.answer(correct: true, given: 'a');
      s.answer(correct: true, given: 'b');
      s.finish();
      expect(s.correctCount, 2);
      expect(s.scorePercent, 5);
      expect(s.passed, isFalse);
      expect(s.mistakes.length, 38);
    });
  });

  group('progress', () {
    test('streak grows on consecutive days and resets after a gap', () {
      final p = Progress();
      p.markActive(DateTime(2026, 1, 1, 9));
      expect(p.streak, 1);
      p.markActive(DateTime(2026, 1, 1, 22));
      expect(p.streak, 1);
      p.markActive(DateTime(2026, 1, 2, 8));
      expect(p.streak, 2);
      expect(p.streakAt(DateTime(2026, 1, 3)), 2);
      expect(p.streakAt(DateTime(2026, 1, 4)), 0);
      p.markActive(DateTime(2026, 1, 5));
      expect(p.streak, 1);
    });

    test('word strength and due dates', () {
      final p = Progress();
      final t0 = DateTime(2026, 1, 1);
      p.recordAnswer('tere', correct: true, now: t0);
      expect(p.words['tere']!.strength, 1);
      expect(p.dueWords(t0), isEmpty);
      expect(p.dueWords(t0.add(const Duration(days: 1))), ['tere']);
      p.recordAnswer('tere', correct: false, now: t0);
      expect(p.words['tere']!.strength, 0);
      expect(p.dueWords(t0), ['tere']);
    });

    test('exam results keep the best score and first pass date', () {
      final p = Progress();
      p.recordExam('A1', scorePercent: 60, passed: false, now: DateTime(2026, 1, 1));
      expect(p.levels['A1']!.passed, isFalse);
      p.recordExam('A1', scorePercent: 90, passed: true, now: DateTime(2026, 1, 2));
      p.recordExam('A1', scorePercent: 85, passed: true, now: DateTime(2026, 1, 3));
      final r = p.levels['A1']!;
      expect(r.attempts, 3);
      expect(r.bestScore, 90);
      expect(r.passedAt, DateTime(2026, 1, 2));
    });

    test('round-trips through JSON', () {
      final p = Progress(xp: 42, streak: 3)
        ..completedLessons.add('u1l1')
        ..lastActiveDay = DateTime(2026, 1, 2)
        ..recordAnswer('tere', correct: true, now: DateTime(2026, 1, 2, 10))
        ..recordExam('A1', scorePercent: 88, passed: true, now: DateTime(2026, 1, 3));
      final back = Progress.decode(p.encode());
      expect(back.levels['A1']!.bestScore, 88);
      expect(back.levels['A1']!.passedAt, DateTime(2026, 1, 3));
      expect(back.xp, 42);
      expect(back.streak, 3);
      expect(back.completedLessons, {'u1l1'});
      expect(back.lastActiveDay, DateTime(2026, 1, 2));
      expect(back.words['tere']!.strength, 1);
    });
  });
}
