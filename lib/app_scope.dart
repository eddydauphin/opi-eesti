import 'package:flutter/widgets.dart';

import 'l10n/strings.dart';
import 'models/course.dart';
import 'services/progress_store.dart';
import 'services/settings_store.dart';
import 'services/tts_service.dart';
import 'services/update_checker.dart';

/// Makes the course, progress, settings and TTS service available to every
/// screen without a state-management package.
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.course,
    required this.progress,
    required this.settings,
    required this.tts,
    required this.updates,
    required super.child,
  });

  final Course course;
  final ProgressStore progress;
  final SettingsStore settings;
  final TtsService tts;
  final UpdateChecker updates;

  /// The learner's language code, e.g. "fr".
  String get lang => settings.language ?? 'en';
  Strings get strings => settings.strings;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope old) =>
      course != old.course ||
      progress != old.progress ||
      settings != old.settings ||
      tts != old.tts ||
      updates != old.updates;
}
