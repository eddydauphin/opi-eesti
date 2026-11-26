import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../theme.dart';
import 'exam_screen.dart';

/// Rules of the level exam and the start button.
class ExamIntroScreen extends StatelessWidget {
  const ExamIntroScreen({super.key, required this.level, this.practice = false});

  final String level;

  /// A practice run is always available and records nothing.
  final bool practice;

  @override
  Widget build(BuildContext context) {
    final t = AppScope.of(context).strings;
    return Scaffold(
      appBar: AppBar(title: Text(practice ? t.practiceExam : t.examTitle(level))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              const Icon(Icons.workspace_premium, size: 80, color: estonianBlue),
              const SizedBox(height: 16),
              Text(level,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: estonianBlue)),
              const SizedBox(height: 8),
              Text(
                t.examIntro(ExamScreen.questionCount, ExamScreen.timeLimit.inMinutes, ExamScreen.passMark),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 24),
              Text(t.examRules, style: const TextStyle(fontSize: 16, height: 1.4)),
              if (practice) ...[
                const SizedBox(height: 16),
                Text(t.practiceNote,
                    style: const TextStyle(color: Colors.black54, fontStyle: FontStyle.italic)),
              ],
              const Spacer(),
              FilledButton(
                key: const ValueKey('start_exam'),
                onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => ExamScreen(level: level, practice: practice)),
                ),
                child: Text(t.startExam),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
