import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../l10n/strings.dart';
import '../theme.dart';

/// A simple certificate for a passed level exam.
class CertificateScreen extends StatelessWidget {
  const CertificateScreen({super.key, required this.level});

  final String level;

  static String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final t = scope.strings;
    final result = scope.progress.levelResult(level);
    final date = result?.passedAt;
    return Scaffold(
      appBar: AppBar(title: Text(t.certificate)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: estonianBlue, width: 4),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 16)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 12,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      gradient: const LinearGradient(
                        colors: [estonianBlue, Colors.black, Colors.white],
                        stops: [0.34, 0.67, 1],
                      ),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Õpi eesti keelt', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 2)),
                  const SizedBox(height: 4),
                  Text(t.certificate.toUpperCase(),
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 3)),
                  const SizedBox(height: 20),
                  Text(level,
                      style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w900, color: estonianBlue, height: 1)),
                  const Text('Eesti keel · Estonian', style: TextStyle(color: Colors.black54)),
                  const SizedBox(height: 20),
                  Text(t.certifies, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15)),
                  const SizedBox(height: 6),
                  Text(t.certificateBody(level),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 24),
                  _Row(label: t.date, value: date == null ? '–' : formatDate(date)),
                  _Row(label: t.score, value: result == null ? '–' : '${result.bestScore}%'),
                  _Row(label: t.learnerOf, value: Strings.languageNames[scope.lang] ?? scope.lang),
                  const SizedBox(height: 16),
                  const Icon(Icons.workspace_premium, size: 48, color: Colors.amber),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
