import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

enum UpdateState { idle, checking, upToDate, available, offline }

/// Compares this build with the newest release on GitHub. The app stays
/// fully offline; this only runs when asked, or once at startup, and fails
/// quietly without a connection.
class UpdateChecker extends ChangeNotifier {
  UpdateChecker({Future<String?> Function()? fetchRemoteSha})
      : _fetch = fetchRemoteSha ?? _fetchFromGitHub;

  /// Commit the APK was built from; set by CI with --dart-define=BUILD_SHA.
  static const buildSha = String.fromEnvironment('BUILD_SHA');

  static const releaseBase = 'https://github.com/eddydauphin/opi-eesti/releases/download/latest';
  static const versionUrl = '$releaseBase/version.json';
  static const apkUrl = '$releaseBase/opi-eesti.apk';

  final Future<String?> Function() _fetch;

  UpdateState state = UpdateState.idle;
  String? remoteSha;

  /// Short build id for the About screen, or "dev" for local builds.
  static String get buildLabel => buildSha.isEmpty ? 'dev' : buildSha.substring(0, 7);

  Future<void> check() async {
    state = UpdateState.checking;
    notifyListeners();
    try {
      remoteSha = await _fetch();
    } catch (e) {
      debugPrint('Update check failed: $e');
      remoteSha = null;
    }
    if (remoteSha == null) {
      state = UpdateState.offline;
    } else if (buildSha.isNotEmpty && remoteSha != buildSha) {
      state = UpdateState.available;
    } else {
      state = UpdateState.upToDate;
    }
    notifyListeners();
  }

  static Future<String?> _fetchFromGitHub() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.getUrl(Uri.parse(versionUrl));
      req.followRedirects = true;
      final res = await req.close().timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;
      final body = await res.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      return json['sha'] as String?;
    } finally {
      client.close(force: true);
    }
  }
}
