import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';

import '../app_scope.dart';
import '../l10n/strings.dart';
import '../services/update_checker.dart';
import 'language_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final t = scope.strings;
    return Scaffold(
      appBar: AppBar(title: Text(t.settings)),
      body: ListenableBuilder(
        listenable: Listenable.merge([scope.tts, scope.settings, scope.updates]),
        builder: (context, _) {
          final available = scope.tts.isAvailable;
          final upd = scope.updates;
          final updText = switch (upd.state) {
            UpdateState.idle => '',
            UpdateState.checking => t.checking,
            UpdateState.upToDate => t.upToDate,
            UpdateState.available => t.updateAvailable,
            UpdateState.offline => t.updateCheckFailed,
          };
          return ListView(
            children: [
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(t.language),
                subtitle: Text(Strings.languageNames[scope.lang] ?? scope.lang),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LanguageScreen()),
                ),
              ),
              const Divider(),
              ListTile(
                leading: Icon(available ? Icons.volume_up : Icons.volume_off,
                    color: available ? Colors.green : Colors.orange),
                title: Text(t.estonianVoice),
                subtitle: Text(available ? t.voiceInstalled : t.voiceMissing),
                trailing: available
                    ? TextButton(
                        onPressed: () => scope.tts.speak('Tere! Kuidas läheb?'),
                        child: Text(t.test),
                      )
                    : TextButton(
                        onPressed: scope.tts.init,
                        child: Text(t.retry),
                      ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title: Text(t.resetProgress),
                subtitle: Text(t.resetProgressBody),
                onTap: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(t.resetConfirm),
                      content: Text(t.cannotUndo),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t.cancel)),
                        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(t.reset)),
                      ],
                    ),
                  );
                  if (ok == true) await scope.progress.reset();
                },
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  upd.state == UpdateState.available ? Icons.system_update : Icons.update,
                  color: upd.state == UpdateState.available ? Colors.orange : null,
                ),
                title: Text(t.checkForUpdates),
                subtitle: Text('${t.build(UpdateChecker.buildLabel)}${updText.isEmpty ? '' : ' · $updText'}'),
                trailing: upd.state == UpdateState.available
                    ? FilledButton(
                        onPressed: () => launchUrl(Uri.parse(UpdateChecker.apkUrl),
                            mode: LaunchMode.externalApplication),
                        child: Text(t.download),
                      )
                    : null,
                onTap: upd.state == UpdateState.checking ? null : upd.check,
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(t.about),
                subtitle: Text(t.aboutBody),
              ),
            ],
          );
        },
      ),
    );
  }
}
