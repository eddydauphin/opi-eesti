import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../services/exam_session.dart';
import '../theme.dart';
import 'certificate_screen.dart';

class ExamResultScreen extends StatelessWidget {
  const ExamResultScreen({
    super.key,
    required this.level,
    required this.session,
    required this.practice,
  });

  final String level;
  final ExamSession session;
  final bool practice;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final t = scope.strings;
    final passed = session.passed;
    final color = passed ? successGreen : errorRed;
    final mistakes = session.mistakes;
    return Scaffold(
      appBar: AppBar(title: Text(practice ? t.practiceExam : t.examTitle(level)), automaticallyImplyLeading: false),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Icon(passed ? Icons.emoji_events : Icons.replay, size: 88, color: passed ? Colors.amber : color),
                  const SizedBox(height: 12),
                  Text(passed ? t.passed : t.notPassed,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: color)),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: color, width: 2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(t.yourScore, style: const TextStyle(color: Colors.black54)),
                        Text('${session.scorePercent}%',
                            style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: color)),
                        Text(t.correctOf(session.correctCount, session.total),
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(t.passMarkIs(session.passMark), style: const TextStyle(color: Colors.black54)),
                      ],
                    ),
                  ),
                  if (practice) ...[
                    const SizedBox(height: 12),
                    Text(t.practiceNote,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black54, fontStyle: FontStyle.italic)),
                  ],
                  const SizedBox(height: 24),
                  Text(t.mistakes, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  if (mistakes.isEmpty)
                    Text(t.noMistakes, style: const TextStyle(color: successGreen, fontWeight: FontWeight.w700))
                  else
                    for (final m in mistakes)
                      Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.question, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                              const SizedBox(height: 6),
                              Text('${t.yourAnswer}: ${m.given.isEmpty ? t.noAnswer : m.given}',
                                  style: const TextStyle(color: errorRed)),
                              Text('${t.expectedAnswer}: ${m.expected}',
                                  style: const TextStyle(color: successGreen)),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  if (passed && !practice) ...[
                    FilledButton.icon(
                      icon: const Icon(Icons.workspace_premium),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => CertificateScreen(level: level)),
                      ),
                      label: Text(t.viewCertificate),
                    ),
                    const SizedBox(height: 10),
                  ],
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                    child: Text(t.backHome),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
