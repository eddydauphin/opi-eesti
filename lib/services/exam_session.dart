import '../models/exercise.dart';
import 'lesson_session.dart';

/// One answer given in the exam.
class ExamAnswer {
  ExamAnswer({required this.given, required this.correct});
  final String given;
  final bool correct;
}

/// A mistake shown in the result review.
class ExamMistake {
  ExamMistake({required this.question, required this.given, required this.expected});
  final String question;
  final String given;
  final String expected;
}

/// Drives a level exam: fixed question list, one attempt per question, no
/// feedback until the end, a time limit and a pass mark.
class ExamSession {
  ExamSession(
    this.questions, {
    required this.timeLimit,
    this.passMark = 80,
    DateTime? startedAt,
  })  : answers = List<ExamAnswer?>.filled(questions.length, null),
        startedAt = startedAt ?? DateTime.now();

  final List<Exercise> questions;
  final Duration timeLimit;

  /// Minimum score in percent to pass.
  final int passMark;
  final DateTime startedAt;
  final List<ExamAnswer?> answers;

  int index = 0;
  bool finished = false;

  Exercise get current => questions[index];
  bool get isLast => index == questions.length - 1;
  int get total => questions.length;

  Duration remaining(DateTime now) {
    final left = timeLimit - now.difference(startedAt);
    return left.isNegative ? Duration.zero : left;
  }

  /// Records the answer to the current question and moves on. Returns false
  /// when the exam is over.
  bool answer({required bool correct, required String given}) {
    answers[index] = ExamAnswer(given: given, correct: correct);
    if (isLast) {
      finished = true;
      return false;
    }
    index++;
    return true;
  }

  /// Ends the exam early (time up or quit); unanswered questions count wrong.
  void finish() => finished = true;

  int get correctCount => answers.where((a) => a?.correct == true).length;
  int get answeredCount => answers.where((a) => a != null).length;
  int get scorePercent => total == 0 ? 0 : (correctCount * 100 / total).round();
  bool get passed => scorePercent >= passMark;

  List<ExamMistake> get mistakes {
    final out = <ExamMistake>[];
    for (var i = 0; i < questions.length; i++) {
      final a = answers[i];
      if (a?.correct == true) continue;
      final q = questions[i];
      final (question, expected) = switch (q) {
        ChoiceExercise() => (q.question, q.options[q.correctIndex]),
        BuildSentenceExercise() => (q.source, q.acceptedAnswers.first),
        ListenTypeExercise() => (q.translation, q.speakText),
        MatchPairsExercise() => (q.prompt, ''),
      };
      out.add(ExamMistake(question: question, given: a?.given ?? '', expected: expected));
    }
    return out;
  }

  static bool check(Exercise ex, {int? choice, List<String>? tokens, String? typed}) {
    return switch (ex) {
      ChoiceExercise() => LessonSession.checkChoice(ex, choice),
      BuildSentenceExercise() => LessonSession.checkBuild(ex, tokens ?? const []),
      ListenTypeExercise() => LessonSession.checkTyped(ex, typed ?? ''),
      MatchPairsExercise() => true,
    };
  }
}
