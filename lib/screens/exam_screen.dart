import 'dart:async';

import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../models/exercise.dart';
import '../services/exam_session.dart';
import '../services/exercise_generator.dart';
import '../theme.dart';
import '../widgets/exercises/build_sentence_view.dart';
import '../widgets/exercises/choice_exercise_view.dart';
import 'exam_result_screen.dart';

/// The timed level exam. One attempt per question, no feedback until the end.
class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key, required this.level, this.practice = false});

  final String level;
  final bool practice;

  static const questionCount = 40;
  static const timeLimit = Duration(minutes: 20);
  static const passMark = 80;
  static const xpForPass = 100;

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  ExamSession? _session;
  Timer? _ticker;
  Duration _remaining = ExamScreen.timeLimit;

  int? _choiceSelected;
  List<int> _bankChosen = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_session != null) return;
    final scope = AppScope.of(context);
    final questions = ExerciseGenerator(scope.course, lang: scope.lang).forExam();
    _session = ExamSession(questions, timeLimit: ExamScreen.timeLimit, passMark: ExamScreen.passMark);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _tick() {
    final s = _session!;
    final left = s.remaining(DateTime.now());
    if (!mounted) return;
    setState(() => _remaining = left);
    if (left == Duration.zero && !s.finished) {
      s.finish();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppScope.of(context).strings.timeUp)),
      );
      _showResult();
    }
  }

  bool get _hasAnswer {
    return switch (_session!.current) {
      ChoiceExercise() => _choiceSelected != null,
      BuildSentenceExercise() => _bankChosen.isNotEmpty,
      _ => true,
    };
  }

  void _submit() {
    final s = _session!;
    final ex = s.current;
    final (correct, given) = switch (ex) {
      ChoiceExercise() => (
          ExamSession.check(ex, choice: _choiceSelected),
          _choiceSelected == null ? '' : ex.options[_choiceSelected!],
        ),
      BuildSentenceExercise() => (
          ExamSession.check(ex, tokens: [for (final i in _bankChosen) ex.bank[i]]),
          [for (final i in _bankChosen) ex.bank[i]].join(' '),
        ),
      _ => (true, ''),
    };
    final more = s.answer(correct: correct, given: given);
    if (more) {
      setState(() {
        _choiceSelected = null;
        _bankChosen = const [];
      });
    } else {
      _showResult();
    }
  }

  Future<void> _showResult() async {
    _ticker?.cancel();
    final s = _session!;
    final scope = AppScope.of(context);
    if (!widget.practice) {
      await scope.progress.completeExam(
        level: widget.level,
        scorePercent: s.scorePercent,
        passed: s.passed,
        xpEarned: s.passed ? ExamScreen.xpForPass : 0,
      );
    }
    if (!mounted) return;
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => ExamResultScreen(level: widget.level, session: s, practice: widget.practice),
    ));
  }

  Future<void> _quit() async {
    final t = AppScope.of(context).strings;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.quitExamTitle),
        content: Text(t.quitExamBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t.keepGoing)),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t.finish)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _session!.finish();
    _showResult();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final s = _session!;
    final t = AppScope.of(context).strings;
    final ex = s.current;
    final urgent = _remaining < const Duration(minutes: 2);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _quit();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(icon: const Icon(Icons.close), onPressed: _quit),
          title: Text(t.questionOf(s.index + 1, s.total), style: const TextStyle(fontSize: 16)),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(children: [
                Icon(Icons.timer_outlined, color: urgent ? errorRed : Colors.black54),
                const SizedBox(width: 4),
                Text(_fmt(_remaining),
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: urgent ? errorRed : Colors.black)),
              ]),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(6),
            child: LinearProgressIndicator(
              value: s.index / s.total,
              minHeight: 6,
              backgroundColor: Colors.grey.shade200,
              color: estonianBlue,
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ex.prompt, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 20),
                      switch (ex) {
                        ChoiceExercise() => ChoiceExerciseView(
                            exercise: ex,
                            selected: _choiceSelected,
                            locked: false,
                            onSelect: (i) => setState(() => _choiceSelected = i),
                          ),
                        BuildSentenceExercise() => BuildSentenceView(
                            exercise: ex,
                            chosen: _bankChosen,
                            locked: false,
                            onChosenChanged: (c) => setState(() => _bankChosen = c),
                          ),
                        _ => const SizedBox.shrink(),
                      },
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: FilledButton(
                  key: const ValueKey('exam_next'),
                  onPressed: _hasAnswer ? _submit : null,
                  child: Text(s.isLast ? t.finish : t.next),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
